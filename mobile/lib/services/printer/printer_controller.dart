import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'printer_adapter.dart';
import 'printer_connection_manager.dart';
import 'printer_repository.dart';
import 'print_queue/print_queue_repository.dart';
import 'print_queue/print_queue_processor.dart';
import 'receipt_formatter.dart';

final printerRepositoryProvider = Provider((ref) => PrinterRepository());

final printerConnectionManagerProvider = Provider<PrinterConnectionManager>((
  ref,
) {
  final manager = PrinterConnectionManager();
  ref.onDispose(() {
    manager.stopAutoReconnectTimer();
    manager.disconnect();
  });
  return manager;
});

final printQueueRepositoryProvider = Provider<PrintQueueRepository>((ref) {
  return PrintQueueRepository();
});

final printQueueProcessorProvider = Provider<PrintQueueProcessor>((ref) {
  final repository = ref.watch(printQueueRepositoryProvider);
  final manager = ref.watch(printerConnectionManagerProvider);
  return PrintQueueProcessor(
    repository: repository,
    connectionManager: manager,
  );
});

final printerControllerProvider =
    StateNotifierProvider<PrinterController, PrinterStatus>((ref) {
      final repo = ref.watch(printerRepositoryProvider);
      final connectionManager = ref.watch(printerConnectionManagerProvider);
      final queueProcessor = ref.watch(printQueueProcessorProvider);
      final queueRepo = ref.watch(printQueueRepositoryProvider);
      return PrinterController(
        repo,
        connectionManager,
        queueProcessor,
        queueRepo,
      );
    });

class PrinterController extends StateNotifier<PrinterStatus> {
  final PrinterRepository _repository;
  final PrinterConnectionManager _connectionManager;
  final PrintQueueProcessor _queueProcessor;
  final PrintQueueRepository _queueRepository;

  ReceiptFormatConfig formatConfig = ReceiptFormatConfig();
  PrinterDevice? receiptPrinter;
  PrinterDevice? kitchenPrinter;
  String? get lastError => _connectionManager.lastError;

  PrinterController(
    this._repository,
    this._connectionManager,
    this._queueProcessor,
    this._queueRepository,
  ) : super(PrinterStatus.disconnected) {
    _connectionManager.onStatusChanged = (status) {
      if (mounted) state = status;
      if (status == PrinterStatus.connected) {
        _queueProcessor.processQueue();
      }
    };
    _init();
  }

  Future<void> _init() async {
    formatConfig = await _repository.loadFormatConfig();
    receiptPrinter = await _repository.loadSavedPrinter(role: 'receipt');
    kitchenPrinter = await _repository.loadSavedPrinter(role: 'kitchen');

    if (receiptPrinter != null) {
      await _connectionManager.connect(receiptPrinter!);
      _connectionManager.startAutoReconnectTimer();
    }
  }

  Future<void> updateFormatConfig(ReceiptFormatConfig config) async {
    formatConfig = config;
    await _repository.saveFormatConfig(config);
  }

  Future<bool> designatePrinter(PrinterDevice device, String role) async {
    await _repository.savePrinter(device, role: role);
    if (role == 'receipt') {
      receiptPrinter = device;
      return await _connectionManager.connect(device);
    } else {
      kitchenPrinter = device;
      return true;
    }
  }

  Future<void> disconnect() async {
    _connectionManager.stopAutoReconnectTimer();
    await _connectionManager.disconnect();
  }

  Future<List<PrinterDevice>> scanPrinters({
    void Function(List<PrinterDevice> devices)? onUpdate,
  }) async {
    return await _connectionManager.discover(
      PrinterConnectionType.bluetooth,
      onUpdate: onUpdate,
    );
  }

  Future<bool> connectToPrinter(PrinterDevice device) async {
    return await _connectionManager.connect(device);
  }

  Future<bool> printReceipt(
    Map<String, dynamic> transaction, {
    String role = 'receipt',
    required String storeName,
    String? cashierName,
    String? storeAddress,
    String? storePhone,
  }) async {
    final targetPrinter = role == 'kitchen'
        ? kitchenPrinter
        : (receiptPrinter ?? _connectionManager.connectedPrinter);

    final receiptData = ReceiptFormatter.formatReceipt(
      storeName: storeName,
      transactionId: (transaction['id'] as num?)?.toInt() ?? 0,
      date:
          DateTime.tryParse(transaction['created_at']?.toString() ?? '') ??
          DateTime.now(),
      items:
          (transaction['items'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [],
      subtotal: (transaction['subtotal'] as num?)?.toDouble() ?? 0.0,
      discount: (transaction['discount'] as num?)?.toDouble() ?? 0.0,
      total: (transaction['total'] as num?)?.toDouble() ?? 0.0,
      paymentType: transaction['payment_type']?.toString() ?? 'cash',
      paymentAmount: (transaction['payment'] as num?)?.toDouble() ?? 0.0,
      change: (transaction['change'] as num?)?.toDouble() ?? 0.0,
      note: transaction['note']?.toString(),
      cashierName: cashierName,
      storeAddress: storeAddress,
      storePhone: storePhone,
      config: formatConfig,
    );

    if (targetPrinter == null) {
      await _queueRepository.enqueueJob(receiptData);
      return false;
    }

    if (_connectionManager.connectedPrinter?.address != targetPrinter.address ||
        state != PrinterStatus.connected) {
      final success = await _connectionManager.connect(targetPrinter);
      if (!success) {
        await _queueRepository.enqueueJob(receiptData);
        return false;
      }
    }

    final cutCommand = [0x1D, 0x56, 0x01];
    final openDrawer = role == 'receipt'
        ? [0x1B, 0x70, 0x00, 0x19, 0x78, 0x1B, 0x70, 0x01, 0x19, 0x78]
        : <int>[];

    final bytes = [...openDrawer, ...utf8.encode(receiptData), ...cutCommand];

    final printed = await _connectionManager.printBytes(bytes);
    if (!printed) {
      await _queueRepository.enqueueJob(receiptData);
    }
    return printed;
  }

  Future<bool> openCashDrawer() async {
    final openDrawer = [
      0x1B,
      0x70,
      0x00,
      0x19,
      0x78,
      0x1B,
      0x70,
      0x01,
      0x19,
      0x78,
    ];
    return await _connectionManager.printBytes(openDrawer);
  }
}
