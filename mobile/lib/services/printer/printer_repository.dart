import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'printer_adapter.dart';
import 'receipt_formatter.dart';

class PrinterRepository {
  final FlutterSecureStorage _storage;

  PrinterRepository({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  Future<ReceiptFormatConfig> loadFormatConfig() async {
    try {
      final jsonStr = await _storage.read(key: 'receipt_format_config');
      if (jsonStr != null) {
        return ReceiptFormatConfig.fromJson(jsonDecode(jsonStr));
      }
    } catch (e) {
      // Ignore parse error
    }
    return ReceiptFormatConfig();
  }

  Future<void> saveFormatConfig(ReceiptFormatConfig config) async {
    await _storage.write(
      key: 'receipt_format_config',
      value: jsonEncode(config.toJson()),
    );
  }

  Future<PrinterDevice?> loadSavedPrinter({String role = 'receipt'}) async {
    try {
      final key = 'designated_${role}_printer';
      final printerStr = await _storage.read(key: key);
      if (printerStr != null) {
        final data = jsonDecode(printerStr);
        return PrinterDevice.fromJson(data);
      }
    } catch (e) {
      // Ignore parse error
    }
    return null;
  }

  Future<void> savePrinter(
    PrinterDevice printer, {
    String role = 'receipt',
  }) async {
    final key = 'designated_${role}_printer';
    await _storage.write(key: key, value: jsonEncode(printer.toJson()));
  }

  Future<void> clearSavedPrinter({String role = 'receipt'}) async {
    final key = 'designated_${role}_printer';
    await _storage.delete(key: key);
  }
}
