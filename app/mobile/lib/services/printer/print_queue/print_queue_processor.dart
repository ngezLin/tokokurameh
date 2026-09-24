import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../printer_adapter.dart';
import '../printer_connection_manager.dart';
import 'print_queue_repository.dart';

class PrintQueueProcessor {
  final PrintQueueRepository repository;
  final PrinterConnectionManager connectionManager;
  bool _isProcessing = false;

  PrintQueueProcessor({
    required this.repository,
    required this.connectionManager,
  });

  Future<void> processQueue() async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      final jobs = await repository.getPendingJobs();

      for (final job in jobs) {
        if (connectionManager.status != PrinterStatus.connected) {
          break;
        }

        await repository.markJobPrinting(job.id);

        final cutCommand = [0x1D, 0x56, 0x01];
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

        final bytes = [
          ...openDrawer,
          ...utf8.encode(job.receiptData),
          ...cutCommand,
        ];

        final success = await connectionManager.printBytes(bytes);

        if (success) {
          await repository.markJobCompleted(job.id);
        } else {
          await repository.markJobFailed(
            job.id,
            connectionManager.lastError ?? 'Unknown error',
          );
          break;
        }
      }
    } catch (e) {
      debugPrint('Print queue processing error: $e');
    } finally {
      _isProcessing = false;
    }
  }
}
