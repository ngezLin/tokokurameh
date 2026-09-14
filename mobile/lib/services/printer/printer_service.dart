import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'printer_adapter.dart';
import 'printer_controller.dart';
import 'receipt_formatter.dart';
import '../../core/network/dio_client.dart';

export 'printer_adapter.dart';
export 'receipt_formatter.dart';
export 'printer_controller.dart';

class PrinterService extends ChangeNotifier {
  final Ref _ref;

  // Store info for receipts
  String storeName = 'KlampisDepo';
  String? storeAddress;
  String? storePhone;
  String? cashierName;

  PrinterService(this._ref) {
    _ref.listen<PrinterStatus>(printerControllerProvider, (prev, next) {
      notifyListeners();
    });
  }

  PrinterController get _controller =>
      _ref.read(printerControllerProvider.notifier);

  PrinterStatus get status => _ref.read(printerControllerProvider);
  PrinterDevice? get connectedPrinter => _controller.receiptPrinter;
  PrinterDevice? get receiptPrinter => _controller.receiptPrinter;
  PrinterDevice? get kitchenPrinter => _controller.kitchenPrinter;
  String? get lastError => _controller.lastError;
  bool get isConnected => status == PrinterStatus.connected;
  ReceiptFormatConfig get formatConfig => _controller.formatConfig;

  List<Map<String, dynamic>> get printQueue =>
      []; // Obsolete with persistent queue

  Future<void> fetchStoreInfo(Ref ref) async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/stores/current');
      if (response.statusCode == 200 && response.data != null) {
        final data = (response.data is Map && response.data['store'] != null)
            ? response.data['store']
            : response.data;
        storeName = data['name'] ?? 'KlampisDepo';
        storeAddress = data['address'];
        storePhone = data['phone'];
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to load store info: $e');
    }
  }

  Future<void> loadFormatConfig() async {
    // Loaded automatically by controller
  }

  Future<void> updateFormatConfig(ReceiptFormatConfig newConfig) async {
    await _controller.updateFormatConfig(newConfig);
    notifyListeners();
  }

  Future<List<PrinterDevice>> scanPrinters({
    void Function(List<PrinterDevice> devices)? onUpdate,
  }) =>
      _controller.scanPrinters(onUpdate: onUpdate);

  Future<bool> connectToPrinter(PrinterDevice device) =>
      _controller.connectToPrinter(device);

  void disconnect() => _controller.disconnect();

  Future<bool> designatePrinter(PrinterDevice device, String role) async {
    final res = await _controller.designatePrinter(device, role);
    notifyListeners();
    return res;
  }

  Future<bool> openCashDrawer() => _controller.openCashDrawer();

  Future<bool> printReceipt(
    Map<String, dynamic> transaction, {
    String role = 'receipt',
  }) async {
    return _controller.printReceipt(
      transaction,
      role: role,
      storeName: storeName,
      storeAddress: storeAddress,
      storePhone: storePhone,
      cashierName: cashierName,
    );
  }

  Future<void> processPrintQueue() async {
    _ref.read(printQueueProcessorProvider).processQueue();
  }

  String getReceiptPreview(Map<String, dynamic> transaction) {
    return ReceiptFormatter.formatReceipt(
      storeName: storeName,
      transactionId: (transaction['id'] as num?)?.toInt() ?? 0,
      date: _parseDateTime(transaction['created_at']),
      items: _parseItems(transaction['items']),
      subtotal: _toDouble(transaction['subtotal'] ?? transaction['total']),
      discount: _toDouble(transaction['discount'] ?? 0),
      total: _toDouble(transaction['total'] ?? 0),
      paymentType: transaction['payment_type']?.toString() ?? 'cash',
      paymentAmount: _toDouble(
        transaction['payment'] ?? transaction['total'] ?? 0,
      ),
      change: _toDouble(transaction['change'] ?? 0),
      note: transaction['note']?.toString(),
      cashierName: cashierName,
      storeAddress: storeAddress,
      storePhone: storePhone,
      config: formatConfig,
    );
  }

  Future<bool> printCheckoutReceipt({
    required int transactionId,
    required List<Map<String, dynamic>> cartItems,
    required double subtotal,
    required double discount,
    required double total,
    required String paymentType,
    required double paymentAmount,
    required double change,
    String? note,
  }) async {
    final transaction = {
      'id': transactionId,
      'created_at': DateTime.now().toIso8601String(),
      'items': cartItems,
      'subtotal': subtotal,
      'discount': discount,
      'total': total,
      'payment_type': paymentType,
      'payment': paymentAmount,
      'change': change,
      'note': note,
    };
    return printReceipt(transaction);
  }

  Future<void> shareReceipt(Map<String, dynamic> transaction) async {
    final receipt = getReceiptPreview(transaction);
    await SharePlus.instance.share(
      ShareParams(
        text: receipt,
        subject: 'Struk Belanja #${transaction['id']}',
      ),
    );
  }

  DateTime _parseDateTime(dynamic raw) {
    if (raw == null) return DateTime.now();
    if (raw is DateTime) return raw;
    final str = raw.toString().trim();
    if (str.isEmpty) return DateTime.now();
    try {
      return DateTime.parse(str).toLocal();
    } catch (_) {
      return DateTime.now();
    }
  }

  List<Map<String, dynamic>> _parseItems(dynamic rawItems) {
    final List<Map<String, dynamic>> result = [];
    if (rawItems != null && rawItems is List) {
      for (final it in rawItems) {
        if (it is Map) {
          result.add(Map<String, dynamic>.from(it));
        }
      }
    }
    return result;
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }
}

// Providers
final printerServiceProvider = ChangeNotifierProvider<PrinterService>((ref) {
  final service = PrinterService(ref);
  service.fetchStoreInfo(ref);
  return service;
});

final printerStatusProvider = Provider<PrinterStatus>((ref) {
  return ref.watch(printerControllerProvider);
});

final receiptConfigProvider = Provider<ReceiptFormatConfig>((ref) {
  return ref.watch(printerControllerProvider.notifier).formatConfig;
});

final connectedPrinterProvider = Provider<PrinterDevice?>((ref) {
  return ref.watch(printerControllerProvider.notifier).receiptPrinter;
});
