import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/theme/notification_helper.dart';
import '../../../services/printer/printer_service.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  DateTime _selectedDate = DateTime.now();
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final _dateFormat = DateFormat('dd/MM/yyyy HH:mm');
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final historyDate = DateFormat('yyyy-MM-dd').format(_selectedDate);
      ref.read(paginatedHistoryProvider(historyDate).notifier).loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final historyDate = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final paginatedState = ref.watch(paginatedHistoryProvider(historyDate));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref
                  .read(paginatedHistoryProvider(historyDate).notifier)
                  .refresh();
            },
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (picked != null) setState(() => _selectedDate = picked);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Text(
                  'Date: ${DateFormat('dd MMMM yyyy').format(_selectedDate)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await ref
                    .read(paginatedHistoryProvider(historyDate).notifier)
                    .refresh();
              },
              child: paginatedState.history.isEmpty && paginatedState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : paginatedState.history.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('No transactions on this date.')),
                      ],
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount:
                          paginatedState.history.length +
                          (paginatedState.isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= paginatedState.history.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final tx = paginatedState.history[index];
                        final status = tx['status'];
                        final isRefund = status == 'refunded';
                        final paymentType =
                            (tx['payment_type'] as String? ?? 'cash')
                                .toLowerCase();
                        final isKasbon = paymentType == 'kasbon';

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '#${tx['id']}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isKasbon) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade100,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          'KASBON',
                                          style: TextStyle(
                                            color: Colors.amber.shade900,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                    ] else ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: paymentType == 'qris'
                                              ? Colors.purple.shade50
                                              : paymentType == 'transfer'
                                              ? Colors.blue.shade50
                                              : Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: paymentType == 'qris'
                                                ? Colors.purple.shade200
                                                : paymentType == 'transfer'
                                                ? Colors.blue.shade200
                                                : Colors.grey.shade300,
                                          ),
                                        ),
                                        child: Text(
                                          paymentType.toUpperCase(),
                                          style: TextStyle(
                                            color: paymentType == 'qris'
                                                ? Colors.purple.shade800
                                                : paymentType == 'transfer'
                                                ? Colors.blue.shade800
                                                : Colors.grey.shade700,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isRefund
                                            ? Colors.red[50]
                                            : Colors.green[50],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        status.toUpperCase(),
                                        style: TextStyle(
                                          color: isRefund
                                              ? Colors.red
                                              : Colors.green,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  _currencyFormat.format(tx['total']),
                                  style: TextStyle(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  _dateFormat.format(
                                    _parseDateTime(tx['created_at']),
                                  ),
                                ),
                              ],
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      TransactionDetailScreen(tx: tx),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class PaginatedHistoryState {
  final List<dynamic> history;
  final int page;
  final bool hasMore;
  final bool isLoading;

  PaginatedHistoryState({
    required this.history,
    required this.page,
    required this.hasMore,
    required this.isLoading,
  });

  PaginatedHistoryState copyWith({
    List<dynamic>? history,
    int? page,
    bool? hasMore,
    bool? isLoading,
  }) {
    return PaginatedHistoryState(
      history: history ?? this.history,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class PaginatedHistoryNotifier extends StateNotifier<PaginatedHistoryState> {
  final Ref ref;
  final String date;

  PaginatedHistoryNotifier(this.ref, this.date)
    : super(
        PaginatedHistoryState(
          history: [],
          page: 1,
          hasMore: true,
          isLoading: false,
        ),
      ) {
    loadNextPage();
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true);
    final dio = ref.read(dioProvider);

    try {
      final response = await dio.get(
        '/transactions/history/by-date',
        queryParameters: {'date': date, 'page': state.page, 'limit': 10},
      );

      final List data = response.data['data'] ?? [];
      final List<dynamic> newHistory = data;

      if (!mounted) return;
      state = state.copyWith(
        history: [...state.history, ...newHistory],
        page: state.page + 1,
        hasMore: newHistory.length == 10,
        isLoading: false,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, hasMore: false);
    }
  }

  Future<void> refresh() async {
    state = PaginatedHistoryState(
      history: [],
      page: 1,
      hasMore: true,
      isLoading: false,
    );
    await loadNextPage();
  }
}

final paginatedHistoryProvider = StateNotifierProvider.autoDispose
    .family<PaginatedHistoryNotifier, PaginatedHistoryState, String>((
      ref,
      date,
    ) {
      return PaginatedHistoryNotifier(ref, date);
    });

final historyProvider = FutureProvider.family<List<dynamic>, String>((
  ref,
  date,
) async {
  final dio = ref.read(dioProvider);
  try {
    final response = await dio.get(
      '/transactions/history/by-date',
      queryParameters: {'date': date},
    );
    return response.data['data'];
  } catch (e) {
    return [];
  }
});

class TransactionDetailScreen extends ConsumerWidget {
  final Map<String, dynamic> tx;
  const TransactionDetailScreen({super.key, required this.tx});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    final int id = tx['id'];
    final String status = tx['status'];
    final double total = (tx['total'] as num).toDouble();
    final double discount = (tx['discount'] as num?)?.toDouble() ?? 0.0;
    final dynamic dateVal = tx['created_at'];
    final String formattedDate = dateFormat.format(_parseDateTime(dateVal));
    final String? note = tx['note'];
    final String paymentType = tx['payment_type'] ?? 'CASH';
    final double? paymentAmount = tx['payment'] != null
        ? (tx['payment'] as num).toDouble()
        : null;
    final double? change = tx['change'] != null
        ? (tx['change'] as num).toDouble()
        : null;
    final List items = tx['items'] ?? [];

    final double itemsTotal = items.fold(
      0.0,
      (sum, it) =>
          sum +
          ((it['price'] as num).toDouble() * (it['quantity'] as num).toInt()),
    );

    final GlobalKey receiptKey = GlobalKey();
    final printer = ref.watch(printerServiceProvider);

    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            title: Text(
              'Transaction #$id',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF0F172A),
            elevation: 0,
            actions: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: status == 'refunded'
                        ? Colors.red.shade50
                        : const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      color: status == 'refunded'
                          ? Colors.red.shade700
                          : const Color(0xFF047857),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Time: $formattedDate'),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Text('Status: '),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: status == 'refunded'
                                  ? Colors.red[50]
                                  : Colors.green[50],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: TextStyle(
                                color: status == 'refunded'
                                    ? Colors.red
                                    : Colors.green,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      const Text(
                        'ITEM LIST',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...items.map((it) {
                        final itemObj = it['item'] ?? {};
                        final String itemName = itemObj['name'] ?? '-';
                        final int qty = it['quantity'] ?? 1;
                        final double price = (it['price'] as num).toDouble();
                        final double subtotal = (it['subtotal'] as num)
                            .toDouble();

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      itemName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '$qty x ${currencyFormat.format(price)}',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(currencyFormat.format(subtotal)),
                            ],
                          ),
                        );
                      }),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal'),
                          Text(currencyFormat.format(itemsTotal)),
                        ],
                      ),
                      if (discount > 0) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Discount',
                              style: TextStyle(color: Colors.red),
                            ),
                            Text(
                              '- ${currencyFormat.format(discount)}',
                              style: const TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'TOTAL',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            currencyFormat.format(total),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Payment Method: ${paymentType.toUpperCase()}'),
                          if (paymentType.toLowerCase() == 'kasbon')
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'KASBON (UNPAID)',
                                style: TextStyle(
                                  color: Colors.amber.shade900,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (paymentAmount != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Cash Received: ${currencyFormat.format(paymentAmount)}',
                        ),
                      ],
                      if (change != null && change > 0) ...[
                        const SizedBox(height: 4),
                        Text('Change: ${currencyFormat.format(change)}'),
                      ],
                      if (note != null && note.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Notes: $note',
                          style: const TextStyle(
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                      if (status == 'completed') ...[
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.print),
                            label: const Text('PRINT RECEIPT (REPRINT)'),
                            onPressed: () async {
                              final printer = ref.read(printerServiceProvider);
                              if (printer.connectedPrinter != null ||
                                  printer.receiptPrinter != null) {
                                final success = await printer.printReceipt(tx);
                                if (context.mounted) {
                                  showTopSnackBar(
                                    context,
                                    success
                                        ? 'Receipt printed successfully!'
                                        : 'Failed to print: ${printer.lastError}',
                                    backgroundColor: success
                                        ? null
                                        : Colors.red[700],
                                  );
                                }
                              } else {
                                showTopSnackBar(
                                  context,
                                  '⚠️ Printer is not connected! Please connect a printer from the Transaction menu.',
                                  backgroundColor: Colors.amber[800],
                                );
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.share),
                            label: const Text('SHARE RECEIPT (DIGITAL)'),
                            onPressed: () async {
                              try {
                                final ctx = receiptKey.currentContext;
                                if (ctx == null) {
                                  if (context.mounted) {
                                    await ref
                                        .read(printerServiceProvider)
                                        .shareReceipt(tx);
                                  }
                                  return;
                                }
                                RenderRepaintBoundary boundary =
                                    ctx.findRenderObject()
                                        as RenderRepaintBoundary;
                                ui.Image image = await boundary.toImage(
                                  pixelRatio: 3.0,
                                );
                                ByteData? byteData = await image.toByteData(
                                  format: ui.ImageByteFormat.png,
                                );
                                ui
                                    .PlatformDispatcher
                                    .instance
                                    .views
                                    .first; // Warm up ui metrics if needed
                                Uint8List pngBytes = byteData!.buffer
                                    .asUint8List();

                                final tempDir = await getTemporaryDirectory();
                                final file = await File(
                                  '${tempDir.path}/struk_$id.png',
                                ).create();
                                await file.writeAsBytes(pngBytes);

                                await SharePlus.instance.share(
                                  ShareParams(
                                    files: [XFile(file.path)],
                                    subject: 'Receipt #$id',
                                  ),
                                );
                              } catch (e) {
                                debugPrint('Error sharing receipt image: $e');
                                if (context.mounted) {
                                  await ref
                                      .read(printerServiceProvider)
                                      .shareReceipt(tx);
                                }
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.undo),
                            label: const Text('REFUND TRANSACTION'),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Refund Transaction?'),
                                  content: const Text(
                                    'Are you sure you want to refund this transaction? This will return items to stock and cannot be undone.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                      ),
                                      child: const Text('Refund'),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true && context.mounted) {
                                try {
                                  final dio = ref.read(dioProvider);
                                  await dio.post('/transactions/$id/refund');

                                  if (context.mounted) {
                                    Navigator.pop(
                                      context,
                                    ); // Close receipt dialog
                                    showTopSnackBar(
                                      context,
                                      'Transaction refunded successfully!',
                                    );
                                    // Refresh history list
                                    ref.invalidate(paginatedHistoryProvider);
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    showTopSnackBar(
                                      context,
                                      'Failed to refund: $e',
                                      backgroundColor: Colors.red[700],
                                    );
                                  }
                                }
                              }
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        Positioned(
          left: -9999,
          child: RepaintBoundary(
            key: receiptKey,
            child: Container(
              width: 320,
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Material(
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Text(
                        printer.storeName.toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    if (printer.formatConfig.showAddress &&
                        printer.storeAddress != null)
                      Center(
                        child: Text(
                          printer.storeAddress!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    if (printer.formatConfig.showPhone &&
                        printer.storePhone != null)
                      Center(
                        child: Text(
                          printer.storePhone!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    const Text(
                      '================================',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                    Text(
                      'Time: $formattedDate',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black,
                        fontFamily: 'monospace',
                      ),
                    ),
                    Text(
                      'Transaction No: #$id',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const Text(
                      '--------------------------------',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const Text(
                      'ITEMS',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        color: Colors.black,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 4),
                    ...items.map((it) {
                      final itemObj = it['item'] ?? {};
                      final String itemName = itemObj['name'] ?? '-';
                      final int qty = it['quantity'] ?? 1;
                      final double price = (it['price'] as num).toDouble();
                      final double subtotal = (it['subtotal'] as num)
                          .toDouble();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            itemName,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black,
                              fontFamily: 'monospace',
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '  $qty x ${currencyFormat.format(price)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              Text(
                                currencyFormat.format(subtotal),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    }),
                    const Text(
                      '--------------------------------',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Subtotal',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.black,
                            fontFamily: 'monospace',
                          ),
                        ),
                        Text(
                          currencyFormat.format(itemsTotal),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                    if (discount > 0)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Discount',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black,
                              fontFamily: 'monospace',
                            ),
                          ),
                          Text(
                            '- ${currencyFormat.format(discount)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    const Text(
                      '--------------------------------',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'TOTAL',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Colors.black,
                            fontFamily: 'monospace',
                          ),
                        ),
                        Text(
                          currencyFormat.format(total),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Colors.black,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      '================================',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Paid (${paymentType.toUpperCase()})',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black,
                            fontFamily: 'monospace',
                          ),
                        ),
                        if (paymentAmount != null)
                          Text(
                            currencyFormat.format(paymentAmount),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black,
                              fontFamily: 'monospace',
                            ),
                          ),
                      ],
                    ),
                    if (change != null && change > 0)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Change',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black,
                              fontFamily: 'monospace',
                            ),
                          ),
                          Text(
                            currencyFormat.format(change),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    if (note != null && note.isNotEmpty) ...[
                      const Text(
                        '--------------------------------',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 11,
                          fontFamily: 'monospace',
                        ),
                      ),
                      Text(
                        'Notes: $note',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                    const Text(
                      '================================',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                    if (printer.formatConfig.showFooter &&
                        printer.formatConfig.customFooterMessage.isNotEmpty)
                      ...printer.formatConfig.customFooterMessage
                          .split('\n')
                          .map(
                            (line) => Center(
                              child: Text(
                                line,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

DateTime _parseDateTime(dynamic raw) {
  if (raw == null) return DateTime.now();
  if (raw is DateTime) return raw;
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
