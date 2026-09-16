import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:unified_esc_pos_printer/src/platform/bluetooth_platform_channel.dart'; // ignore: implementation_imports
import 'package:unified_esc_pos_printer/unified_esc_pos_printer.dart' as esc;
import 'printer_adapter.dart';

class PrinterConnectionManager implements PrinterAdapter {
  final esc.PrinterManager? _manager = kIsWeb ? null : esc.PrinterManager();

  PrinterDevice? _connectedPrinter;
  PrinterStatus _status = PrinterStatus.disconnected;
  String? _lastError;
  Timer? _reconnectTimer;

  PrinterDevice? get connectedPrinter => _connectedPrinter;
  PrinterStatus get status => _status;
  String? get lastError => _lastError;

  // connection callbacks
  void Function(PrinterStatus)? onStatusChanged;

  PrinterConnectionManager({this.onStatusChanged});

  void updateStatus(PrinterStatus newStatus, {String? error}) {
    _status = newStatus;
    _lastError = error;
    onStatusChanged?.call(_status);
  }

  void startAutoReconnectTimer() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer.periodic(const Duration(seconds: 15), (
      timer,
    ) async {
      if (_connectedPrinter != null && _status == PrinterStatus.disconnected) {
        debugPrint('Auto-reconnect timer: attempting background reconnect...');
        await connect(_connectedPrinter!);
      }
    });
  }

  void stopAutoReconnectTimer() {
    _reconnectTimer?.cancel();
  }

  @override
  Future<bool> connect(PrinterDevice device) async {
    updateStatus(PrinterStatus.connecting);

    try {
      if (kIsWeb || device.address == 'browser') {
        _connectedPrinter = device;
        updateStatus(PrinterStatus.connected);
        return true;
      }

      if (device.address == 'manual') {
        updateStatus(PrinterStatus.disconnected);
        return false;
      }

      esc.PrinterDevice escDevice;
      if (device.type == PrinterConnectionType.bluetooth) {
        if (device.address.contains('-')) {
          escDevice = esc.BlePrinterDevice(
            name: device.name,
            deviceId: device.address,
          );
        } else {
          escDevice = esc.BluetoothPrinterDevice(
            name: device.name,
            address: device.address,
          );
        }
      } else if (device.type == PrinterConnectionType.network) {
        final parts = device.address.split(':');
        final host = parts[0];
        final port = parts.length > 1 ? (int.tryParse(parts[1]) ?? 9100) : 9100;
        escDevice = esc.NetworkPrinterDevice(
          name: device.name,
          host: host,
          port: port,
        );
      } else {
        escDevice = esc.UsbPrinterDevice(
          name: device.name,
          identifier: device.address,
          usbPlatform: esc.UsbPlatform.android,
        );
      }

      if (_manager == null) return false;
      await _manager.connect(escDevice);

      _connectedPrinter = device;
      updateStatus(PrinterStatus.connected);
      return true;
    } catch (e) {
      updateStatus(PrinterStatus.error, error: e.toString());
      return false;
    }
  }

  @override
  Future<void> disconnect() async {
    try {
      if (_manager != null) {
        _manager.disconnect();
      }
    } catch (e) {
      debugPrint('Error disconnecting manager: $e');
    }
    _connectedPrinter = null;
    updateStatus(PrinterStatus.disconnected);
  }

  @override
  Future<bool> printBytes(List<int> bytes) async {
    if (_status != PrinterStatus.connected) return false;
    if (kIsWeb || _connectedPrinter?.address == 'browser') return true;
    if (_manager == null) return false;

    try {
      await _manager.printBytes(bytes);
      return true;
    } catch (e) {
      debugPrint('Print bytes failed: $e');
      updateStatus(PrinterStatus.error, error: e.toString());
      return false;
    }
  }

  @override
  Future<bool> printText(String text) async {
    return printBytes(text.codeUnits);
  }

  @override
  Future<List<PrinterDevice>> discover(
    PrinterConnectionType type, {
    void Function(List<PrinterDevice> devices)? onUpdate,
  }) async {
    if (kIsWeb) {
      return [
        PrinterDevice(
          name: 'Browser Print (Preview)',
          address: 'browser',
          type: PrinterConnectionType.network,
        ),
      ];
    }

    final List<PrinterDevice> discovered = [];
    _lastError = null;

    void notifyUpdate() {
      onUpdate?.call(List<PrinterDevice>.from(discovered));
    }

    // 1. Request Bluetooth permissions sequentially first on Android
    // This avoids the concurrency race in PermissionHandler where simultaneous
    // BLE + Classic BT permission requests overwrite pendingResult and hang.
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        final granted = await BluetoothPlatformChannel.instance
            .requestBluetoothPermissions();
        if (!granted) {
          debugPrint('Bluetooth permissions were not granted');
          _lastError =
              'Izin Bluetooth diperlukan untuk mencari printer. Mohon aktifkan izin Bluetooth di pengaturan HP.';
        }
      } catch (e) {
        debugPrint('Error requesting Bluetooth permissions: $e');
      }
    }

    // 2. Query bonded (paired) Bluetooth Classic and BLE devices immediately!
    // Thermal printers like RPP02N are typically paired in Android Bluetooth settings.
    // Querying bonded devices takes < 50ms and guarantees paired printers show up instantly.
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        final bondedClassic = await BluetoothPlatformChannel.instance
            .getBondedDevices();
        for (final dev in bondedClassic) {
          final address = dev['address'] as String? ?? '';
          if (address.isNotEmpty &&
              !discovered.any((d) => d.address == address)) {
            discovered.add(
              PrinterDevice(
                name: dev['name'] as String? ?? 'Unknown Printer',
                address: address,
                type: PrinterConnectionType.bluetooth,
              ),
            );
          }
        }
        if (discovered.isNotEmpty) notifyUpdate();
      } catch (e) {
        debugPrint('Error getting bonded Classic Bluetooth devices: $e');
      }

      try {
        final bondedBle = await BluetoothPlatformChannel.instance
            .getBondedBleDevices();
        for (final dev in bondedBle) {
          final address = dev['deviceId'] as String? ?? '';
          if (address.isNotEmpty &&
              !discovered.any((d) => d.address == address)) {
            discovered.add(
              PrinterDevice(
                name: dev['name'] as String? ?? 'Unknown Printer',
                address: address,
                type: PrinterConnectionType.bluetooth,
              ),
            );
          }
        }
        if (discovered.isNotEmpty) notifyUpdate();
      } catch (e) {
        debugPrint('Error getting bonded BLE devices: $e');
      }
    }

    // 3. Scan for active devices (Bluetooth Classic, BLE, USB, Network)
    try {
      if (_manager != null) {
        final scanStream = _manager.scanAll(
          timeout: const Duration(seconds: 4),
          types: {
            esc.PrinterConnectionType.bluetooth,
            esc.PrinterConnectionType.ble,
            esc.PrinterConnectionType.usb,
            esc.PrinterConnectionType.network,
          },
        );

        await for (final batch in scanStream.timeout(
          const Duration(seconds: 6),
          onTimeout: (sink) {
            debugPrint('Printer scan timed out, closing stream gracefully');
            sink.close();
          },
        )) {
          bool addedAny = false;
          for (final dev in batch) {
            PrinterConnectionType appType = PrinterConnectionType.network;
            String address = '';

            if (dev is esc.BluetoothPrinterDevice) {
              appType = PrinterConnectionType.bluetooth;
              address = dev.address;
            } else if (dev is esc.BlePrinterDevice) {
              appType = PrinterConnectionType.bluetooth;
              address = dev.deviceId;
            } else if (dev is esc.NetworkPrinterDevice) {
              appType = PrinterConnectionType.network;
              address = '${dev.host}:${dev.port}';
            } else if (dev is esc.UsbPrinterDevice) {
              appType = PrinterConnectionType.usb;
              address = dev.identifier;
            }

            if (address.isNotEmpty &&
                !discovered.any((d) => d.address == address)) {
              discovered.add(
                PrinterDevice(
                  name: dev.name.isEmpty ? 'Unknown Printer' : dev.name,
                  address: address,
                  type: appType,
                ),
              );
              addedAny = true;
            }
          }
          if (addedAny) notifyUpdate();
        }
      }
    } catch (e) {
      debugPrint('Error scanning printers: $e');
      _lastError = e.toString();
      if (e.toString().contains('Permission') ||
          e.toString().contains('denied')) {
        _lastError =
            'Izin Bluetooth diperlukan untuk mencari printer. Mohon aktifkan izin Bluetooth di pengaturan HP.';
      }
    }

    return discovered;
  }
}
