import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:pos_app/features/item/providers/item_provider.dart';
import 'package:pos_app/core/theme/notification_helper.dart';

class InventoryCsvExporter {
  static Future<void> exportAndShare(
    BuildContext context,
    WidgetRef ref,
  ) async {
    try {
      showTopSnackBar(
        context,
        'Mengunduh data inventoris...',
        backgroundColor: const Color(0xFF00AA5B),
      );

      final repository = ref.read(itemRepositoryProvider);
      final csvData = await repository.exportInventoryCsv();

      final Directory? dir =
          await getExternalStorageDirectory() ??
          await getApplicationDocumentsDirectory();
      if (dir == null) {
        if (context.mounted) {
          showTopSnackBar(
            context,
            'Gagal mengakses penyimpanan perangkat.',
            backgroundColor: Colors.red[700],
          );
        }
        return;
      }

      final String timestamp = DateFormat(
        'yyyyMMdd_HHmmss',
      ).format(DateTime.now());
      final String filePath =
          '${dir.path}/KlampisDepo_Inventory_$timestamp.csv';
      final File file = File(filePath);
      await file.writeAsString(csvData);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(filePath)],
          subject: 'Ekspor Inventoris KlampisDepo',
        ),
      );

      if (context.mounted) {
        showTopSnackBar(
          context,
          '✅ Inventoris berhasil diekspor!',
          backgroundColor: const Color(0xFF00AA5B),
        );
      }
    } catch (e) {
      if (context.mounted) {
        showTopSnackBar(
          context,
          'Gagal mengekspor inventoris: $e',
          backgroundColor: Colors.red[700],
        );
      }
    }
  }
}
