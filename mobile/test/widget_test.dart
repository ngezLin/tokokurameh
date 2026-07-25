import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/services/printer/printer_service.dart';

void main() {
  group('PrinterDevice Unit Tests', () {
    test('should create PrinterDevice with correct properties', () {
      final device = PrinterDevice(
        name: 'Test Bluetooth Printer',
        address: '00:11:22:33:44:55',
        type: PrinterConnectionType.bluetooth,
      );

      expect(device.name, 'Test Bluetooth Printer');
      expect(device.address, '00:11:22:33:44:55');
      expect(device.type, PrinterConnectionType.bluetooth);
    });

    test('should output correct toString representation', () {
      final device = PrinterDevice(
        name: 'Test Network Printer',
        address: '192.168.1.100:9100',
        type: PrinterConnectionType.network,
      );

      expect(device.toString(), 'Test Network Printer (192.168.1.100:9100)');
    });
  });
}
