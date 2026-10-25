import 'package:intl/intl.dart';

/// Configuration class for Receipt Customizer (Receipt Format Maker)
class ReceiptFormatConfig {
  final bool showLogo;
  final bool showAddress;
  final bool showPhone;
  final bool showFooter;
  final bool showNotes;
  final String customHeaderMessage;
  final String customFooterMessage;
  final int paperWidth; // lineWidth: 32 (58mm) or 48 (80mm)

  ReceiptFormatConfig({
    this.showLogo = true,
    this.showAddress = true,
    this.showPhone = true,
    this.showFooter = true,
    this.showNotes = true,
    this.customHeaderMessage = '',
    this.customFooterMessage = 'Thank you for\nyour purchase!',
    this.paperWidth = 32,
  });

  ReceiptFormatConfig copyWith({
    bool? showLogo,
    bool? showAddress,
    bool? showPhone,
    bool? showFooter,
    bool? showNotes,
    String? customHeaderMessage,
    String? customFooterMessage,
    int? paperWidth,
  }) {
    return ReceiptFormatConfig(
      showLogo: showLogo ?? this.showLogo,
      showAddress: showAddress ?? this.showAddress,
      showPhone: showPhone ?? this.showPhone,
      showFooter: showFooter ?? this.showFooter,
      showNotes: showNotes ?? this.showNotes,
      customHeaderMessage: customHeaderMessage ?? this.customHeaderMessage,
      customFooterMessage: customFooterMessage ?? this.customFooterMessage,
      paperWidth: paperWidth ?? this.paperWidth,
    );
  }

  Map<String, dynamic> toJson() => {
    'showLogo': showLogo,
    'showAddress': showAddress,
    'showPhone': showPhone,
    'showFooter': showFooter,
    'showNotes': showNotes,
    'customHeaderMessage': customHeaderMessage,
    'customFooterMessage': customFooterMessage,
    'paperWidth': paperWidth,
  };

  factory ReceiptFormatConfig.fromJson(Map<String, dynamic> json) =>
      ReceiptFormatConfig(
        showLogo: json['showLogo'] ?? true,
        showAddress: json['showAddress'] ?? true,
        showPhone: json['showPhone'] ?? true,
        showFooter: json['showFooter'] ?? true,
        showNotes: json['showNotes'] ?? true,
        customHeaderMessage: json['customHeaderMessage'] ?? '',
        customFooterMessage:
            json['customFooterMessage'] ?? 'Thank you for\nyour purchase!',
        paperWidth: json['paperWidth'] ?? 32,
      );
}

/// Generates ESC/POS receipt text (plain text layout for any printer)
class ReceiptFormatter {
  static final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  static final _dateFormat = DateFormat('dd/MM/yyyy HH:mm');

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  /// Parses date from dynamic value (String ISO, num epoch, or DateTime) and ensures local timezone
  static DateTime parseDateTime(dynamic raw) {
    if (raw == null) return DateTime.now();
    if (raw is DateTime) return raw.toLocal();
    if (raw is num) {
      return DateTime.fromMillisecondsSinceEpoch(raw.toInt() * 1000).toLocal();
    }
    final str = raw.toString().trim();
    if (str.isEmpty) return DateTime.now();
    final parsedInt = int.tryParse(str);
    if (parsedInt != null) {
      return DateTime.fromMillisecondsSinceEpoch(parsedInt * 1000).toLocal();
    }
    try {
      if (!str.contains('Z') &&
          !str.contains('+') &&
          !RegExp(r'-\d{2}:\d{2}$').hasMatch(str)) {
        final formatted = '${str.replaceAll(' ', 'T')}Z';
        return DateTime.parse(formatted).toLocal();
      }
      return DateTime.parse(str).toLocal();
    } catch (_) {
      try {
        return DateTime.parse(str).toLocal();
      } catch (_) {
        return DateTime.now();
      }
    }
  }

  static String _getItemName(Map<String, dynamic> item) {
    if (item['item_name'] != null) {
      return item['item_name'].toString();
    }
    if (item['item'] != null) {
      final nested = item['item'];
      if (nested is Map && nested['name'] != null) {
        return nested['name'].toString();
      }
    }
    if (item['name'] != null) {
      return item['name'].toString();
    }
    return '-';
  }

  /// Generate a full receipt from transaction data
  static String formatReceipt({
    required String storeName,
    required int transactionId,
    required DateTime date,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    required double discount,
    required double total,
    required String paymentType,
    required double paymentAmount,
    required double change,
    String? note,
    String? cashierName,
    String? storeAddress,
    String? storePhone,
    required ReceiptFormatConfig config,
  }) {
    final buffer = StringBuffer();
    final width = config.paperWidth;

    // ─── HEADER ──────────────────────────
    if (config.customHeaderMessage.isNotEmpty) {
      buffer.writeln(_center(config.customHeaderMessage, width));
    }
    buffer.writeln(_center(storeName.toUpperCase(), width));
    if (config.showAddress && storeAddress != null) {
      buffer.writeln(_center(storeAddress, width));
    }
    if (config.showPhone && storePhone != null) {
      buffer.writeln(_center(storePhone, width));
    }
    buffer.writeln(_divider('=', width));
    buffer.writeln(_dateFormat.format(date.toLocal()));
    buffer.writeln('Transaction No: #$transactionId');
    if (cashierName != null) buffer.writeln('Cashier: $cashierName');
    buffer.writeln(_divider('-', width));

    // ─── ITEMS ───────────────────────────
    for (final item in items) {
      final name = _getItemName(item);
      final qty = (item['quantity'] as num?)?.toInt() ?? 1;
      final price = _toDouble(item['price']);
      final itemSubtotal = _toDouble(item['subtotal'] ?? (qty * price));

      buffer.writeln(name);
      buffer.writeln(
        _columns(
          '  $qty x ${_currencyFormat.format(price)}',
          _currencyFormat.format(itemSubtotal),
          width,
        ),
      );
    }

    buffer.writeln(_divider('-', width));

    // ─── TOTALS ──────────────────────────
    buffer.writeln(
      _columns('Subtotal', _currencyFormat.format(subtotal), width),
    );
    if (discount > 0) {
      buffer.writeln(
        _columns('Discount', '- ${_currencyFormat.format(discount)}', width),
      );
    }
    buffer.writeln(_divider('-', width));
    buffer.writeln(_columns('TOTAL', _currencyFormat.format(total), width));
    buffer.writeln(_divider('=', width));

    // ─── PAYMENT ─────────────────────────
    buffer.writeln(
      _columns(
        'Payment (${paymentType.toUpperCase()})',
        _currencyFormat.format(paymentAmount),
        width,
      ),
    );
    if (paymentType.toLowerCase() == 'cash' && change > 0) {
      buffer.writeln(_columns('Change', _currencyFormat.format(change), width));
    }

    if (config.showNotes && note != null && note.isNotEmpty) {
      buffer.writeln(_divider('-', width));
      buffer.writeln('Note: $note');
    }

    buffer.writeln(_divider('=', width));

    // ─── FOOTER ──────────────────────────
    if (config.showFooter && config.customFooterMessage.isNotEmpty) {
      for (final line in config.customFooterMessage.split('\n')) {
        buffer.writeln(_center(line, width));
      }
    }
    buffer.writeln('');
    buffer.writeln('');
    buffer.writeln('');

    return buffer.toString();
  }

  /// Center text within the receipt width
  static String _center(String text, int width) {
    if (text.length >= width) return text;
    final padding = (width - text.length) ~/ 2;
    return ' ' * padding + text;
  }

  /// Create a divider line
  static String _divider(String char, int width) => char * width;

  /// Two-column layout (left-aligned and right-aligned)
  static String _columns(String left, String right, int width) {
    final available = width - right.length;
    if (left.length > available) {
      left = left.substring(0, available);
    }
    return left.padRight(available) + right;
  }
}
