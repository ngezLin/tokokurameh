import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../services/printer/printer_service.dart';
import '../../../../core/theme/notification_helper.dart';

class PrinterSetupDialog extends ConsumerStatefulWidget {
  const PrinterSetupDialog({super.key});

  @override
  ConsumerState<PrinterSetupDialog> createState() => _PrinterSetupDialogState();
}

class _PrinterSetupDialogState extends ConsumerState<PrinterSetupDialog> {
  List<PrinterDevice> _devices = [];
  bool _isScanning = false;
  String? _connectingAddress;
  final _ipController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scan();
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    setState(() => _isScanning = true);
    try {
      final printer = ref.read(printerServiceProvider);
      final devices = await printer.scanPrinters(
        onUpdate: (updatedDevices) {
          if (mounted) {
            setState(() {
              _devices = updatedDevices;
            });
          }
        },
      );
      if (mounted) {
        setState(() {
          _devices = devices;
        });
      }
    } catch (e) {
      debugPrint('Error scanning printers: $e');
    } finally {
      if (mounted) {
        setState(() => _isScanning = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final printer = ref.watch(printerServiceProvider);

    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Pengaturan Printer'),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Connection status
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: printer.isConnected
                    ? const Color(0xFFE5F7EE)
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: printer.isConnected
                      ? const Color(0xFF00AA5B)
                      : Colors.grey[300]!,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    printer.isConnected
                        ? Icons.check_circle
                        : Icons.print_disabled,
                    color: printer.isConnected
                        ? const Color(0xFF00AA5B)
                        : Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      printer.isConnected
                          ? 'Terhubung: ${printer.connectedPrinter?.name}'
                          : 'Belum terhubung',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: printer.isConnected
                            ? const Color(0xFF00AA5B)
                            : Colors.grey[600],
                      ),
                    ),
                  ),
                  if (printer.isConnected)
                    TextButton(
                      onPressed: () => printer.disconnect(),
                      child: const Text(
                        'Putuskan',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                ],
              ),
            ),

            if (!printer.isConnected) ...[
              const SizedBox(height: 16),

              // Manual IP input
              TextField(
                controller: _ipController,
                decoration: InputDecoration(
                  labelText: 'IP Printer (contoh: 192.168.1.100)',
                  hintText: '192.168.1.100:9100',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.link),
                    onPressed: () async {
                      final ip = _ipController.text.trim();
                      if (ip.isNotEmpty) {
                        final device = PrinterDevice(
                          name: 'Network Printer',
                          address: ip.contains(':') ? ip : '$ip:9100',
                          type: PrinterConnectionType.network,
                        );
                        final success = await printer.designatePrinter(
                          device,
                          'receipt',
                        );
                        if (!context.mounted) return;
                        if (success) {
                          showTopSnackBar(context, 'Printer terhubung!');
                        }
                      }
                    },
                  ),
                ),
              ),

              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),

              // Discovered printers
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Printer Ditemukan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  _isScanning
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : IconButton(
                          icon: const Icon(Icons.refresh),
                          onPressed: _scan,
                        ),
                ],
              ),

              if (_devices.isEmpty && !_isScanning)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 18,
                              color: Colors.blue[700],
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Printer tidak ditemukan?',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Untuk printer Bluetooth (RPP02N):\n'
                          '1. Pastikan printer menyala dan Bluetooth HP aktif.\n'
                          '2. Buka Pengaturan Bluetooth HP, cari printer lalu pasangkan / Pair (PIN default: 0000 atau 1234).\n'
                          '3. Setelah ter-pair di HP, tekan tombol refresh di kanan atas.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[700],
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              ..._devices.map((device) {
                final isThisConnecting = _connectingAddress == device.address;
                final isThisConnected =
                    printer.connectedPrinter?.address == device.address;

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  leading: Icon(
                    device.type == PrinterConnectionType.bluetooth
                        ? Icons.bluetooth
                        : Icons.wifi,
                    color: isThisConnected
                        ? const Color(0xFF00AA5B)
                        : Theme.of(context).primaryColor,
                  ),
                  title: Text(
                    device.name,
                    style: TextStyle(
                      fontWeight: isThisConnected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    device.address,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: isThisConnecting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : isThisConnected
                      ? const Icon(
                          Icons.check_circle,
                          color: Color(0xFF00AA5B),
                          size: 20,
                        )
                      : const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: _connectingAddress != null
                      ? null
                      : () async {
                          setState(() => _connectingAddress = device.address);
                          final success = await printer.designatePrinter(
                            device,
                            'receipt',
                          );
                          if (!context.mounted) return;
                          setState(() => _connectingAddress = null);
                          if (success) {
                            showTopSnackBar(
                              context,
                              'Printer ${device.name} terhubung!',
                            );
                          } else {
                            showTopSnackBar(
                              context,
                              'Gagal terhubung ke ${device.name}: ${printer.lastError ?? "Periksa koneksi printer"}',
                              backgroundColor: Colors.red[700],
                            );
                          }
                        },
                );
              }),
            ],

            if (printer.isConnected) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.print),
                label: const Text('Test Print'),
                onPressed: () async {
                  final success = await printer.printReceipt({
                    'id': 0,
                    'created_at': DateTime.now().toIso8601String(),
                    'items': [
                      {
                        'item_name': 'Test Item',
                        'quantity': 1,
                        'price': 10000,
                        'subtotal': 10000,
                      },
                    ],
                    'subtotal': 10000,
                    'discount': 0,
                    'total': 10000,
                    'payment_type': 'cash',
                    'payment': 10000,
                    'change': 0,
                  });
                  if (!context.mounted) return;
                  showTopSnackBar(
                    context,
                    success
                        ? 'Test print berhasil!'
                        : 'Gagal print: ${printer.lastError}',
                    backgroundColor: success ? null : Colors.red[700],
                  );
                },
              ),
            ],

            if (printer.lastError != null) ...[
              const SizedBox(height: 8),
              Text(
                'Error: ${printer.lastError}',
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
