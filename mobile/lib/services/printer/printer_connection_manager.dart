import 'dart:async';
import 'package:flutter/foundation.dart';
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
  Future<List<PrinterDevice>> discover(PrinterConnectionType type) async {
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

    try {
      if (_manager == null) return discovered;
      _lastError = null;

      final devices = await _manager
          .scanPrinters(
            timeout: const Duration(seconds: 4),
            types: {
              esc.PrinterConnectionType.bluetooth,
              esc.PrinterConnectionType.ble,
              esc.PrinterConnectionType.network,
              esc.PrinterConnectionType.usb,
            },
          )
          .timeout(
            const Duration(seconds: 6),
            onTimeout: () {
              debugPrint('Printer scan timed out after 6 seconds');
              return [];
            },
          );

      for (final dev in devices) {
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

        // Avoid adding duplicate devices
        if (address.isNotEmpty && discovered.any((d) => d.address == address)) {
          continue;
        }

        discovered.add(
          PrinterDevice(
            name: dev.name.isEmpty ? 'Unknown Printer' : dev.name,
            address: address,
            type: appType,
          ),
        );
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
