import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../providers/po_bill_provider.dart';
import '../models/po_bill.dart';
import '../../item/providers/item_provider.dart';
import '../../transaction/models/transaction_models.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/theme/notification_helper.dart';
import '../../../core/ui/item_image.dart';

class POBillsScreen extends ConsumerStatefulWidget {
  const POBillsScreen({super.key});

  @override
  ConsumerState<POBillsScreen> createState() => _POBillsScreenState();
}

class _POBillsScreenState extends ConsumerState<POBillsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy', 'id_ID');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      final status = _tabController.index == 0 ? 'pending' : 'paid';
      ref.read(poBillsProvider.notifier).setStatusFilter(status);
    });

    // Initial load for pending bills
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(poBillsProvider.notifier).setStatusFilter('pending');
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Helper to calculate countdown status
  Map<String, dynamic> _getCountdownInfo(DateTime dueDate, String status) {
    if (status == 'paid') {
      return {
        'text': 'Paid',
        'color': const Color(0xFF6B7280),
        'bgColor': const Color(0xFFF3F4F6),
      };
    }

    final now = DateTime.now();
    // Normalize date parts to compare days only
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final difference = due.difference(today).inDays;

    if (difference < 0) {
      return {
        'text': '${-difference}d overdue',
        'color': const Color(0xFFDC2626),
        'bgColor': const Color(0xFFFEF2F2),
      };
    } else if (difference == 0) {
      return {
        'text': 'Due today',
        'color': const Color(0xFFD97706),
        'bgColor': const Color(0xFFFEF3C7),
      };
    } else if (difference == 1) {
      return {
        'text': 'Due tomorrow',
        'color': const Color(0xFFD97706),
        'bgColor': const Color(0xFFFEF3C7),
      };
    } else if (difference <= 7) {
      return {
        'text': 'Due in ${difference}d',
        'color': const Color(0xFFB45309),
        'bgColor': const Color(0xFFFFFBEB),
      };
    } else {
      return {
        'text': 'Due in ${difference}d',
        'color': const Color(0xFF047857),
        'bgColor': const Color(0xFFECFDF5),
      };
    }
  }

  void _showImageLightbox(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.black,
              ),
              clipBehavior: Clip.antiAlias,
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: ItemImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.7,
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openBillFormScreen([POBillModel? initialBill]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => POBillFormScreen(
          initialBill: initialBill,
          onSaved: () {
            ref.read(poBillsProvider.notifier).loadBills();
          },
        ),
      ),
    );
  }

  void _openFormBottomSheet([POBillModel? initialBill]) =>
      _openBillFormScreen(initialBill);

  Future<void> _confirmReceiveGoods(POBillModel bill) async {
    final totalUnits = bill.items.fold<int>(0, (sum, i) => sum + i.quantity);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Receive Goods'),
        content: Text(
          'Receive goods for invoice ${bill.invoiceNumber.isNotEmpty ? bill.invoiceNumber : bill.vendorName}?\n\n'
          'This will immediately restock ${bill.items.length} products ($totalUnits units) and update their inventory cost prices.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00AA5B),
              elevation: 0,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Receive Goods',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await ref
          .read(poBillsProvider.notifier)
          .receiveBill(bill.id!);
      if (success && mounted) {
        showTopSnackBar(
          context,
          'Goods received and inventory stock updated successfully!',
        );
      } else if (mounted) {
        showTopSnackBar(
          context,
          'Failed to receive goods.',
          backgroundColor: Colors.red[700],
        );
      }
    }
  }

  void _showBillDetail(POBillModel bill) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => POBillDetailScreen(bill: bill)),
    );
  }

  void _showBillItemsSheet(POBillModel bill) => _showBillDetail(bill);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(poBillsProvider);
    final notifier = ref.read(poBillsProvider.notifier);
    final filteredList = notifier.filteredBills;

    // Calculate Summary Metrics
    double totalUnpaid = 0;
    int overdueCount = 0;
    int dueSoonCount = 0;

    for (final b in state.bills) {
      if (b.status == 'pending') {
        totalUnpaid += b.amount;
        final difference =
            DateTime(b.dueDate.year, b.dueDate.month, b.dueDate.day)
                .difference(
                  DateTime(
                    DateTime.now().year,
                    DateTime.now().month,
                    DateTime.now().day,
                  ),
                )
                .inDays;
        if (difference < 0) {
          overdueCount++;
        } else if (difference <= 7) {
          dueSoonCount++;
        }
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text(
          'PO Bills',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => notifier.loadBills(),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFF00AA5B),
              labelColor: const Color(0xFF00AA5B),
              unselectedLabelColor: const Color(0xFF6B7280),
              labelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              tabs: const [
                Tab(text: 'Unpaid'),
                Tab(text: 'Paid'),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // ─── Metrics Dashboard Header ───
          if (state.statusFilter == 'pending')
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5E7EB)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Unpaid',
                          style: TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _currencyFormat.format(totalUnpaid),
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 32,
                    width: 1,
                    color: const Color(0xFFE5E7EB),
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  // Overdue
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Overdue',
                        style: TextStyle(
                          color: overdueCount > 0
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF6B7280),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: overdueCount > 0
                              ? const Color(0xFFFEF2F2)
                              : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '$overdueCount',
                          style: TextStyle(
                            color: overdueCount > 0
                                ? const Color(0xFFDC2626)
                                : const Color(0xFF374151),
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  // Due Soon
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Due Soon',
                        style: TextStyle(
                          color: dueSoonCount > 0
                              ? const Color(0xFFD97706)
                              : const Color(0xFF6B7280),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: dueSoonCount > 0
                              ? const Color(0xFFFEF3C7)
                              : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '$dueSoonCount',
                          style: TextStyle(
                            color: dueSoonCount > 0
                                ? const Color(0xFFD97706)
                                : const Color(0xFF374151),
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // ─── Search Bar ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) =>
                  ref.read(poBillsProvider.notifier).setSearchQuery(val),
              decoration: InputDecoration(
                hintText: 'Search invoice or supplier...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF9CA3AF)),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Color(0xFF9CA3AF)),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(poBillsProvider.notifier).setSearchQuery('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF00AA5B),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),

          // ─── Invoice List ───
          Expanded(
            child: state.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF00AA5B),
                      ),
                    ),
                  )
                : filteredList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          state.searchQuery.isNotEmpty
                              ? 'No bills found'
                              : 'No bills recorded yet',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final bill = filteredList[index];
                      final countdown = _getCountdownInfo(
                        bill.dueDate,
                        bill.status,
                      );

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.01),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: () => _showBillDetail(bill),
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header: Vendor & Countdown Badge
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          bill.vendorName,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF111827),
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: countdown['bgColor'],
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          countdown['text'],
                                          style: TextStyle(
                                            color: countdown['color'],
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  // Invoice Number
                                  Text(
                                    'Inv: ${bill.invoiceNumber}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                  if (bill.items.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    InkWell(
                                      onTap: () => _showBillItemsSheet(bill),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF9FAFB),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFE5E7EB),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.inventory_2_outlined,
                                                  size: 14,
                                                  color: Color(0xFF4B5563),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  '${bill.items.length} ${bill.items.length == 1 ? 'item' : 'items'} (${bill.items.fold<int>(0, (s, i) => s + i.quantity)} pcs)',
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: Color(0xFF374151),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: bill.isReceived
                                                        ? const Color(
                                                            0xFFECFDF5,
                                                          )
                                                        : const Color(
                                                            0xFFFFFBEB,
                                                          ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        bill.isReceived
                                                            ? Icons
                                                                  .check_circle_outline
                                                            : Icons
                                                                  .local_shipping_outlined,
                                                        size: 11,
                                                        color: bill.isReceived
                                                            ? const Color(
                                                                0xFF047857,
                                                              )
                                                            : const Color(
                                                                0xFFB45309,
                                                              ),
                                                      ),
                                                      const SizedBox(width: 3),
                                                      Text(
                                                        bill.isReceived
                                                            ? 'Received'
                                                            : 'Pending',
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: bill.isReceived
                                                              ? const Color(
                                                                  0xFF047857,
                                                                )
                                                              : const Color(
                                                                  0xFFB45309,
                                                                ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 2),
                                                const Icon(
                                                  Icons.chevron_right,
                                                  size: 14,
                                                  color: Color(0xFF9CA3AF),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ] else ...[
                                    const SizedBox(height: 8),
                                    InkWell(
                                      onTap: () => _openFormBottomSheet(bill),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF9FAFB),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFE5E7EB),
                                          ),
                                        ),
                                        child: const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.inventory_2_outlined,
                                                  size: 14,
                                                  color: Color(0xFF9CA3AF),
                                                ),
                                                SizedBox(width: 6),
                                                Text(
                                                  'No products attached',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w500,
                                                    color: Color(0xFF9CA3AF),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                Text(
                                                  '+ Attach Products',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF00AA5B),
                                                  ),
                                                ),
                                                SizedBox(width: 2),
                                                Icon(
                                                  Icons.chevron_right,
                                                  size: 14,
                                                  color: Color(0xFF00AA5B),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                  const Divider(
                                    height: 24,
                                    color: Color(0xFFF3F4F6),
                                  ),

                                  // Middle: Dates & Amount
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Due Date',
                                            style: TextStyle(
                                              color: Color(0xFF9CA3AF),
                                              fontSize: 10,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            _dateFormat.format(bill.dueDate),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF374151),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          const Text(
                                            'Total Amount',
                                            style: TextStyle(
                                              color: Color(0xFF9CA3AF),
                                              fontSize: 10,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            _currencyFormat.format(bill.amount),
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF111827),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  if (bill.notes.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF9FAFB),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        bill.notes,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF4B5563),
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                  ],

                                  // Footer actions & Receipt image thumbnail
                                  const Divider(
                                    height: 24,
                                    color: Color(0xFFF3F4F6),
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      // Receipt Preview
                                      bill.receiptImage.isNotEmpty
                                          ? GestureDetector(
                                              onTap: () => _showImageLightbox(
                                                bill.receiptImage,
                                              ),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 6,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFFE5F7EE,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xFFC2F0D5,
                                                    ),
                                                  ),
                                                ),
                                                child: const Row(
                                                  children: [
                                                    Icon(
                                                      Icons.image_outlined,
                                                      size: 14,
                                                      color: Color(0xFF00AA5B),
                                                    ),
                                                    SizedBox(width: 4),
                                                    Text(
                                                      'View Receipt',
                                                      style: TextStyle(
                                                        color: Color(
                                                          0xFF00AA5B,
                                                        ),
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            )
                                          : const Text(
                                              'No receipt image',
                                              style: TextStyle(
                                                color: Color(0xFF9CA3AF),
                                                fontSize: 11,
                                                fontStyle: FontStyle.italic,
                                              ),
                                            ),

                                      // Edit / Actions Row
                                      Row(
                                        children: [
                                          if (!bill.isReceived &&
                                              bill.items.isNotEmpty) ...[
                                            OutlinedButton.icon(
                                              onPressed: () =>
                                                  _confirmReceiveGoods(bill),
                                              icon: const Icon(
                                                Icons.inventory_2_outlined,
                                                size: 14,
                                              ),
                                              label: const Text(
                                                'Receive',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: const Color(
                                                  0xFF00AA5B,
                                                ),
                                                side: const BorderSide(
                                                  color: Color(0xFF00AA5B),
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                visualDensity:
                                                    VisualDensity.compact,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                          ],
                                          if (bill.status == 'pending') ...[
                                            TextButton.icon(
                                              onPressed: () async {
                                                final confirm = await showDialog<bool>(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    title: const Text(
                                                      'Confirm Payment',
                                                    ),
                                                    content: Text(
                                                      'Mark bill ${bill.invoiceNumber} (${_currencyFormat.format(bill.amount)}) as paid?',
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.of(
                                                              context,
                                                            ).pop(false),
                                                        child: const Text(
                                                          'Cancel',
                                                          style: TextStyle(
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ),
                                                      ElevatedButton(
                                                        style:
                                                            ElevatedButton.styleFrom(
                                                              backgroundColor:
                                                                  const Color(
                                                                    0xFF00AA5B,
                                                                  ),
                                                              elevation: 0,
                                                            ),
                                                        onPressed: () =>
                                                            Navigator.of(
                                                              context,
                                                            ).pop(true),
                                                        child: const Text(
                                                          'Mark as Paid',
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                if (confirm == true) {
                                                  final success = await ref
                                                      .read(
                                                        poBillsProvider
                                                            .notifier,
                                                      )
                                                      .markBillAsPaid(bill.id!);
                                                  if (success && mounted) {
                                                    showTopSnackBar(
                                                      this.context,
                                                      'Bill marked as paid',
                                                    );
                                                  }
                                                }
                                              },
                                              icon: const Icon(
                                                Icons.check_circle_outline,
                                                size: 16,
                                              ),
                                              label: const Text(
                                                'Mark Paid',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              style: TextButton.styleFrom(
                                                foregroundColor: const Color(
                                                  0xFF00AA5B,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                          ],
                                          PopupMenuButton<String>(
                                            icon: const Icon(
                                              Icons.more_vert,
                                              size: 20,
                                              color: Color(0xFF6B7280),
                                            ),
                                            padding: EdgeInsets.zero,
                                            onSelected: (val) async {
                                              if (val == 'receive_goods') {
                                                _confirmReceiveGoods(bill);
                                              } else if (val == 'view_items') {
                                                _showBillItemsSheet(bill);
                                              } else if (val ==
                                                  'attach_items') {
                                                _openFormBottomSheet(bill);
                                              } else if (val == 'mark_unpaid') {
                                                final confirm = await showDialog<bool>(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    title: const Text(
                                                      'Mark as Unpaid?',
                                                    ),
                                                    content: Text(
                                                      'Revert bill ${bill.invoiceNumber} to unpaid status?',
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.of(
                                                              context,
                                                            ).pop(false),
                                                        child: const Text(
                                                          'Cancel',
                                                          style: TextStyle(
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ),
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.of(
                                                              context,
                                                            ).pop(true),
                                                        child: const Text(
                                                          'Revert',
                                                          style: TextStyle(
                                                            color: Color(
                                                              0xFFD97706,
                                                            ),
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                if (confirm == true) {
                                                  final success = await ref
                                                      .read(
                                                        poBillsProvider
                                                            .notifier,
                                                      )
                                                      .updateBill(
                                                        bill.id!,
                                                        bill.copyWith(
                                                          status: 'pending',
                                                        ),
                                                      );
                                                  if (success && mounted) {
                                                    showTopSnackBar(
                                                      this.context,
                                                      'Bill status reverted to unpaid',
                                                    );
                                                  }
                                                }
                                              } else if (val == 'edit') {
                                                _openFormBottomSheet(bill);
                                              } else if (val == 'delete') {
                                                final confirm = await showDialog<bool>(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    title: const Text(
                                                      'Delete Bill?',
                                                    ),
                                                    content: const Text(
                                                      'Are you sure you want to delete this bill? This action cannot be undone.',
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.of(
                                                              context,
                                                            ).pop(false),
                                                        child: const Text(
                                                          'Cancel',
                                                          style: TextStyle(
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ),
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.of(
                                                              context,
                                                            ).pop(true),
                                                        child: const Text(
                                                          'Delete',
                                                          style: TextStyle(
                                                            color: Colors.red,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                if (confirm == true) {
                                                  final success = await ref
                                                      .read(
                                                        poBillsProvider
                                                            .notifier,
                                                      )
                                                      .deleteBill(bill.id!);
                                                  if (success && mounted) {
                                                    showTopSnackBar(
                                                      this.context,
                                                      'Bill deleted successfully',
                                                    );
                                                  }
                                                }
                                              }
                                            },
                                            itemBuilder: (context) => [
                                              if (!bill.isReceived &&
                                                  bill.items.isNotEmpty)
                                                const PopupMenuItem(
                                                  value: 'receive_goods',
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        Icons
                                                            .inventory_2_outlined,
                                                        size: 18,
                                                        color: Color(
                                                          0xFF00AA5B,
                                                        ),
                                                      ),
                                                      SizedBox(width: 8),
                                                      Text(
                                                        'Receive Goods',
                                                        style: TextStyle(
                                                          fontSize: 13,
                                                          color: Color(
                                                            0xFF00AA5B,
                                                          ),
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              if (bill.items.isNotEmpty)
                                                const PopupMenuItem(
                                                  value: 'view_items',
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        Icons.list_alt_outlined,
                                                        size: 18,
                                                        color: Color(
                                                          0xFF4B5563,
                                                        ),
                                                      ),
                                                      SizedBox(width: 8),
                                                      Text(
                                                        'View Products',
                                                        style: TextStyle(
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              if (bill.items.isEmpty)
                                                const PopupMenuItem(
                                                  value: 'attach_items',
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        Icons.add_shopping_cart,
                                                        size: 18,
                                                        color: Color(
                                                          0xFF00AA5B,
                                                        ),
                                                      ),
                                                      SizedBox(width: 8),
                                                      Text(
                                                        'Attach Products',
                                                        style: TextStyle(
                                                          fontSize: 13,
                                                          color: Color(
                                                            0xFF00AA5B,
                                                          ),
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              if (bill.status == 'paid')
                                                const PopupMenuItem(
                                                  value: 'mark_unpaid',
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        Icons.undo,
                                                        size: 18,
                                                        color: Color(
                                                          0xFFD97706,
                                                        ),
                                                      ),
                                                      SizedBox(width: 8),
                                                      Text(
                                                        'Mark as Unpaid',
                                                        style: TextStyle(
                                                          fontSize: 13,
                                                          color: Color(
                                                            0xFFD97706,
                                                          ),
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              const PopupMenuItem(
                                                value: 'edit',
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.edit_outlined,
                                                      size: 18,
                                                      color: Colors.blue,
                                                    ),
                                                    SizedBox(width: 8),
                                                    Text(
                                                      'Edit Details',
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const PopupMenuItem(
                                                value: 'delete',
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.delete_outline,
                                                      size: 18,
                                                      color: Colors.red,
                                                    ),
                                                    SizedBox(width: 8),
                                                    Text(
                                                      'Delete Bill',
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        color: Colors.red,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openFormBottomSheet(),
        backgroundColor: const Color(0xFF00AA5B),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// ─── Sub-widget: PO Bill Detail Screen ───
class POBillDetailScreen extends ConsumerStatefulWidget {
  final POBillModel bill;

  const POBillDetailScreen({super.key, required this.bill});

  @override
  ConsumerState<POBillDetailScreen> createState() => _POBillDetailScreenState();
}

class _POBillDetailScreenState extends ConsumerState<POBillDetailScreen> {
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy', 'id_ID');

  void _showImageLightbox(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.black,
              ),
              clipBehavior: Clip.antiAlias,
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: ItemImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.7,
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReceiveGoods(POBillModel bill) async {
    final totalUnits = bill.items.fold<int>(0, (sum, i) => sum + i.quantity);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Receive Goods'),
        content: Text(
          'Receive goods for invoice ${bill.invoiceNumber.isNotEmpty ? bill.invoiceNumber : bill.vendorName}?\n\n'
          'This will immediately restock ${bill.items.length} products ($totalUnits units) and update their inventory cost prices.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00AA5B),
              elevation: 0,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Receive Goods',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await ref
          .read(poBillsProvider.notifier)
          .receiveBill(bill.id!);
      if (success && mounted) {
        showTopSnackBar(
          context,
          'Goods received and inventory stock updated successfully!',
        );
      } else if (mounted) {
        showTopSnackBar(
          context,
          'Failed to receive goods.',
          backgroundColor: Colors.red[700],
        );
      }
    }
  }

  Future<void> _markAsPaid(POBillModel bill) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Payment'),
        content: Text(
          'Mark bill ${bill.invoiceNumber} (${_currencyFormat.format(bill.amount)}) as paid?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00AA5B),
              elevation: 0,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Mark as Paid',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final success = await ref
          .read(poBillsProvider.notifier)
          .markBillAsPaid(bill.id!);
      if (success && mounted) {
        showTopSnackBar(context, 'Bill marked as paid');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final billsState = ref.watch(poBillsProvider);
    final bill = billsState.bills.firstWhere(
      (b) => b.id == widget.bill.id,
      orElse: () => widget.bill,
    );

    final totalUnits = bill.items.fold<int>(0, (s, i) => s + i.quantity);
    final isPaid = bill.status.toLowerCase() == 'paid';
    final isOverdue =
        bill.status.toLowerCase() == 'overdue' ||
        (!isPaid && bill.dueDate.isBefore(DateTime.now()));

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: Text(
          bill.invoiceNumber.isNotEmpty
              ? 'Invoice: ${bill.invoiceNumber}'
              : 'PO Bill Details',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Color(0xFF111827),
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Bill',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => POBillFormScreen(
                    initialBill: bill,
                    onSaved: () {
                      ref.read(poBillsProvider.notifier).loadBills();
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vendor & Status Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          bill.vendorName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isPaid
                              ? const Color(0xFFECFDF5)
                              : (isOverdue
                                    ? const Color(0xFFFEF2F2)
                                    : const Color(0xFFFFFBEB)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isPaid ? 'PAID' : (isOverdue ? 'OVERDUE' : 'PENDING'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isPaid
                                ? const Color(0xFF047857)
                                : (isOverdue
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFFB45309)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (bill.invoiceNumber.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Invoice #${bill.invoiceNumber}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Due Date',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _dateFormat.format(bill.dueDate),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF374151),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Total Bill Amount',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _currencyFormat.format(bill.amount),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Goods Delivery Status Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: bill.isReceived
                    ? const Color(0xFFECFDF5)
                    : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: bill.isReceived
                      ? const Color(0xFFC2F0D5)
                      : const Color(0xFFFDE68A),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    bill.isReceived
                        ? Icons.check_circle_outline
                        : Icons.local_shipping_outlined,
                    color: bill.isReceived
                        ? const Color(0xFF047857)
                        : const Color(0xFFB45309),
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bill.isReceived
                              ? 'Goods Received'
                              : 'Awaiting Arrival',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: bill.isReceived
                                ? const Color(0xFF047857)
                                : const Color(0xFFB45309),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          bill.isReceived
                              ? 'Stock added to inventory${bill.receivedAt != null ? ' on ${_dateFormat.format(bill.receivedAt!)}' : ''}'
                              : 'Scheduled arrival: ${_dateFormat.format(bill.receivedDate)} (Stock will be added automatically on arrival)',
                          style: TextStyle(
                            fontSize: 12,
                            color: bill.isReceived
                                ? const Color(0xFF047857)
                                : const Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Items Breakdown Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Items Breakdown',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                      Text(
                        '${bill.items.length} items ($totalUnits pcs)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 12),
                  if (bill.items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'No products attached to this bill.',
                          style: TextStyle(
                            color: Color(0xFF9CA3AF),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: bill.items.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 16, color: Color(0xFFF3F4F6)),
                      itemBuilder: (context, index) {
                        final item = bill.items[index];
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.inventory_2_outlined,
                                size: 18,
                                color: Color(0xFF4B5563),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.itemName.isNotEmpty
                                        ? item.itemName
                                        : 'Item #${item.itemId}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: Color(0xFF111827),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${item.quantity} pcs × ${_currencyFormat.format(item.costPrice)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              _currencyFormat.format(item.subtotal),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFE5E7EB)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Items Total ($totalUnits units)',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF374151),
                        ),
                      ),
                      Text(
                        _currencyFormat.format(
                          bill.items.fold<double>(
                            0.0,
                            (s, i) => s + i.subtotal,
                          ),
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF00AA5B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Receipt Photo Preview
            if (bill.receiptImage.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Attached Receipt Photo',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => _showImageLightbox(bill.receiptImage),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            ItemImage(
                              imageUrl: bill.receiptImage,
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                            Container(
                              margin: const EdgeInsets.all(8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.zoom_in,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Tap to zoom',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Notes
            if (bill.notes.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Notes',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      bill.notes,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF4B5563),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar:
          (!bill.isReceived && bill.items.isNotEmpty) ||
              (bill.status == 'pending')
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    if (!bill.isReceived && bill.items.isNotEmpty)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _confirmReceiveGoods(bill),
                          icon: const Icon(
                            Icons.inventory_2_outlined,
                            size: 18,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Receive Goods',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00AA5B),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    if (!bill.isReceived &&
                        bill.items.isNotEmpty &&
                        bill.status == 'pending')
                      const SizedBox(width: 12),
                    if (bill.status == 'pending')
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _markAsPaid(bill),
                          icon: const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                          ),
                          label: const Text(
                            'Mark Paid',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF00AA5B),
                            side: const BorderSide(color: Color(0xFF00AA5B)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

// ─── Sub-widget: Form Screen ───
class POBillFormScreen extends ConsumerStatefulWidget {
  final POBillModel? initialBill;
  final VoidCallback onSaved;

  const POBillFormScreen({super.key, this.initialBill, required this.onSaved});

  @override
  ConsumerState<POBillFormScreen> createState() => _POBillFormScreenState();
}

class _POBillFormScreenState extends ConsumerState<POBillFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _invoiceController;
  late TextEditingController _vendorController;
  late TextEditingController _amountController;
  late TextEditingController _notesController;
  late TextEditingController _customTermController;
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  List<POBillItemModel> _items = [];
  final List<TextEditingController> _costControllers = [];

  DateTime _receivedDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 30));
  String _receiptImageUrl = '';
  bool _isUploading = false;
  int _selectedTermDays = 30;
  String _status = 'pending';

  @override
  void initState() {
    super.initState();
    _status = widget.initialBill?.status ?? 'pending';
    _invoiceController = TextEditingController(
      text: widget.initialBill?.invoiceNumber ?? '',
    );
    _vendorController = TextEditingController(
      text: widget.initialBill?.vendorName ?? '',
    );
    _amountController = TextEditingController(
      text: widget.initialBill != null
          ? widget.initialBill!.amount.toStringAsFixed(0)
          : '',
    );
    _notesController = TextEditingController(
      text: widget.initialBill?.notes ?? '',
    );

    if (widget.initialBill != null) {
      _receivedDate = widget.initialBill!.receivedDate;
      _dueDate = widget.initialBill!.dueDate;
      _receiptImageUrl = widget.initialBill!.receiptImage;

      // Initialize items from initial bill
      _items = widget.initialBill!.items.map((i) => i.copyWith()).toList();
      for (final item in _items) {
        _costControllers.add(
          TextEditingController(text: item.costPrice.toStringAsFixed(0)),
        );
      }

      // Attempt to calculate selected term days to highlight buttons
      final diff = _dueDate.difference(_receivedDate).inDays;
      _selectedTermDays = diff;
      if (diff == 30 || diff == 45 || diff == 60) {
        _customTermController = TextEditingController();
      } else {
        _customTermController = TextEditingController(text: diff.toString());
      }
    } else {
      _customTermController = TextEditingController();
      _updateDueDate(30);
    }
  }

  @override
  void dispose() {
    _invoiceController.dispose();
    _vendorController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _customTermController.dispose();
    for (final c in _costControllers) {
      c.dispose();
    }
    super.dispose();
  }

  double get _itemsTotalAmount =>
      _items.fold<double>(0.0, (sum, i) => sum + i.subtotal);

  void _syncTotalAmount() {
    setState(() {
      _amountController.text = _itemsTotalAmount.toStringAsFixed(0);
    });
    showTopSnackBar(context, 'Total amount updated from products list');
  }

  void _addOrIncrementItem(ItemModel selectedItem) {
    final existingIndex = _items.indexWhere((i) => i.itemId == selectedItem.id);
    if (existingIndex >= 0) {
      setState(() {
        final current = _items[existingIndex];
        final newQty = current.quantity + 1;
        _items[existingIndex] = current.copyWith(
          quantity: newQty,
          subtotal: newQty * current.costPrice,
        );
      });
    } else {
      final double initialCost =
          (selectedItem.buyPrice != null && selectedItem.buyPrice! > 0)
          ? selectedItem.buyPrice!
          : selectedItem.price;
      setState(() {
        _items.add(
          POBillItemModel(
            itemId: selectedItem.id,
            itemName: selectedItem.name,
            quantity: 1,
            costPrice: initialCost,
            subtotal: initialCost,
          ),
        );
        _costControllers.add(
          TextEditingController(text: initialCost.toStringAsFixed(0)),
        );

        // If amount is empty or 0, auto-fill it
        final currentAmt = double.tryParse(_amountController.text.trim()) ?? 0;
        if (currentAmt == 0) {
          _amountController.text = _itemsTotalAmount.toStringAsFixed(0);
        }
      });
    }
  }

  Future<void> _openProductPicker() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => _ProductPickerSheet(
          currentItems: _items,
          onItemAdded: (item) {
            _addOrIncrementItem(item);
            setSheetState(() {});
          },
        ),
      ),
    );
    setState(() {});
  }

  void _removeItem(int index) {
    setState(() {
      _costControllers[index].dispose();
      _costControllers.removeAt(index);
      _items.removeAt(index);
    });
  }

  void _updateItemQuantity(int index, int newQty) {
    if (newQty <= 0) return;
    setState(() {
      final current = _items[index];
      _items[index] = current.copyWith(
        quantity: newQty,
        subtotal: newQty * current.costPrice,
      );
    });
  }

  void _updateDueDate(int days) {
    setState(() {
      _selectedTermDays = days;
      _dueDate = _receivedDate.add(Duration(days: days));
      if (days == 30 || days == 45 || days == 60) {
        _customTermController.clear();
      } else {
        _customTermController.text = days.toString();
      }
    });
  }

  Future<void> _pickAndUploadReceipt(ImageSource source) async {
    final picker = ImagePicker();
    try {
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 50,
      );
      if (file == null) return;

      setState(() => _isUploading = true);

      final bytes = await file.readAsBytes();
      final fileName = file.name;

      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(bytes, filename: fileName),
      });

      final dio = ref.read(dioProvider);
      final response = await dio.post('/upload/image', data: formData);

      if (response.data != null && response.data['url'] != null) {
        setState(() {
          _receiptImageUrl = response.data['url'];
          _isUploading = false;
        });
        if (mounted) {
          showTopSnackBar(context, 'Receipt uploaded successfully!');
        }
      } else {
        throw Exception('Invalid response format');
      }
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        showTopSnackBar(
          context,
          'Failed to upload receipt: $e',
          backgroundColor: Colors.red[700],
        );
      }
    }
  }

  Future<void> _selectReceivedDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _receivedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF00AA5B),
            onPrimary: Colors.white,
            onSurface: Color(0xFF111827),
          ),
        ),
        child: child!,
      ),
    );
    if (selected != null) {
      setState(() {
        _receivedDate = selected;
        // Keep terms calculated based on new received date
        if (_selectedTermDays > 0) {
          _dueDate = _receivedDate.add(Duration(days: _selectedTermDays));
        } else if (_dueDate.isBefore(_receivedDate)) {
          _dueDate = _receivedDate.add(const Duration(days: 1));
        }
      });
    }
  }

  Future<void> _selectDueDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate.isBefore(_receivedDate)
          ? _receivedDate.add(const Duration(days: 1))
          : _dueDate,
      firstDate: _receivedDate,
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        key: const Key('due_date_theme'),
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF00AA5B),
            onPrimary: Colors.white,
            onSurface: Color(0xFF111827),
          ),
        ),
        child: child!,
      ),
    );
    if (selected != null) {
      setState(() {
        _dueDate = selected;
        final diff = _dueDate.difference(_receivedDate).inDays;
        _selectedTermDays = diff;
        if (diff == 30 || diff == 45 || diff == 60) {
          _customTermController.clear();
        } else {
          _customTermController.text = diff.toString();
        }
      });
    }
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    final double amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (amount <= 0) {
      showTopSnackBar(
        context,
        'Bill amount must be greater than 0',
        backgroundColor: Colors.red[700],
      );
      return;
    }

    final bill = POBillModel(
      id: widget.initialBill?.id,
      invoiceNumber: _invoiceController.text.trim(),
      vendorName: _vendorController.text.trim(),
      amount: amount,
      receivedDate: _receivedDate,
      dueDate: _dueDate,
      status: _status,
      receiptImage: _receiptImageUrl,
      notes: _notesController.text.trim(),
      items: _items,
    );

    bool success;
    if (widget.initialBill != null) {
      success = await ref
          .read(poBillsProvider.notifier)
          .updateBill(widget.initialBill!.id!, bill);
    } else {
      success = await ref.read(poBillsProvider.notifier).createBill(bill);
    }

    if (success) {
      if (mounted) {
        showTopSnackBar(
          context,
          widget.initialBill != null
              ? 'Bill updated successfully'
              : 'New bill created successfully',
        );
        widget.onSaved();
        Navigator.of(context).pop();
      }
    } else {
      if (mounted) {
        showTopSnackBar(
          context,
          'Failed to save bill.',
          backgroundColor: Colors.red[700],
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialBill != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit PO Bill' : 'New PO Bill',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF111827),
          ),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isEditing) ...[
                  const Text(
                    'Payment Status',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 6),
                  RadioGroup<String>(
                    groupValue: _status,
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _status = val);
                      }
                    },
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => setState(() => _status = 'pending'),
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Radio<String>(
                                  value: 'pending',
                                  activeColor: Color(0xFFD97706),
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Unpaid',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        InkWell(
                          onTap: () => setState(() => _status = 'paid'),
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Radio<String>(
                                  value: 'paid',
                                  activeColor: Color(0xFF00AA5B),
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Paid',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Distributor / Supplier Name
                const Text(
                  'Supplier Name *',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _vendorController,
                  validator: (val) => val == null || val.trim().isEmpty
                      ? 'Supplier name is required'
                      : null,
                  decoration: InputDecoration(
                    hintText: 'E.g. PT. Sumber Jaya',
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Color(0xFF00AA5B),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Invoice Number & Amount Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Invoice Number (Optional)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Color(0xFF374151),
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _invoiceController,
                            validator: null,
                            decoration: InputDecoration(
                              hintText: 'E.g. INV/2026/001',
                              filled: true,
                              fillColor: const Color(0xFFF9FAFB),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE5E7EB),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFF00AA5B),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Amount (Rp) *',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Color(0xFF374151),
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            validator: (val) =>
                                val == null || val.trim().isEmpty
                                ? 'Amount is required'
                                : null,
                            decoration: InputDecoration(
                              hintText: 'E.g. 5000000',
                              filled: true,
                              fillColor: const Color(0xFFF9FAFB),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE5E7EB),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFF00AA5B),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Received Date & Due Date Picker
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Received Date',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Color(0xFF374151),
                            ),
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: _selectReceivedDate,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFE5E7EB),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat(
                                      'dd/MM/yyyy',
                                    ).format(_receivedDate),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF374151),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 16,
                                    color: Color(0xFF6B7280),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Due Date',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Color(0xFF374151),
                            ),
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: _selectDueDate,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFE5E7EB),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat('dd/MM/yyyy').format(_dueDate),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF374151),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 16,
                                    color: Color(0xFF6B7280),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Quick Terms Selector
                const Text(
                  'Payment Term',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _buildTermChip(30, '+30 Days'),
                    _buildTermChip(45, '+45 Days'),
                    _buildTermChip(60, '+60 Days'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text(
                      'Or Custom:',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 140,
                      height: 38,
                      child: TextFormField(
                        controller: _customTermController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111827),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Days',
                          hintStyle: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9CA3AF),
                          ),
                          prefixText: '+ ',
                          prefixStyle: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00AA5B),
                          ),
                          suffixText: ' Days',
                          suffixStyle: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 0,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFD1D5DB),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFF00AA5B),
                              width: 1.5,
                            ),
                          ),
                        ),
                        onChanged: (val) {
                          final trimmed = val.trim();
                          if (trimmed.isEmpty) {
                            if (_selectedTermDays != 30 &&
                                _selectedTermDays != 45 &&
                                _selectedTermDays != 60) {
                              setState(() {
                                _selectedTermDays = 0;
                                _dueDate = _receivedDate;
                              });
                            }
                            return;
                          }
                          final days = int.tryParse(trimmed);
                          if (days != null && days >= 0) {
                            if (days != _selectedTermDays) {
                              setState(() {
                                _selectedTermDays = days;
                                _dueDate = _receivedDate.add(
                                  Duration(days: days),
                                );
                              });
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ─── Products / Items Section (Under Payment Term) ───
                const Divider(height: 24, color: Color(0xFFE5E7EB)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Products / Items',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.initialBill?.isReceived == true
                              ? 'Goods received • Products locked'
                              : 'Auto-restocked on received date',
                          style: TextStyle(
                            fontSize: 11,
                            color: widget.initialBill?.isReceived == true
                                ? const Color(0xFF047857)
                                : const Color(0xFF6B7280),
                            fontWeight: widget.initialBill?.isReceived == true
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    if (widget.initialBill?.isReceived != true)
                      OutlinedButton.icon(
                        onPressed: _openProductPicker,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text(
                          'Add Product',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF00AA5B),
                          side: const BorderSide(color: Color(0xFF00AA5B)),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                if (_items.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 24,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: Color(0xFFE5F7EE),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.inventory_2_outlined,
                            size: 28,
                            color: Color(0xFF00AA5B),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'No products added yet',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Attach products from your inventory catalog to automatically update their stock when goods arrive.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _openProductPicker,
                          icon: const Icon(Icons.add_shopping_cart, size: 18),
                          label: const Text(
                            'Select Products to Add',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00AA5B),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      final isLocked = widget.initialBill?.isReceived == true;

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.itemName.isNotEmpty
                                        ? item.itemName
                                        : 'Item #${item.itemId}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Color(0xFF111827),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (!isLocked)
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: Colors.red,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () => _removeItem(index),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Qty stepper
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Quantity',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF6B7280),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    if (isLocked)
                                      Text(
                                        '${item.quantity} pcs',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: Color(0xFF111827),
                                        ),
                                      )
                                    else
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFD1D5DB),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            InkWell(
                                              onTap: item.quantity > 1
                                                  ? () => _updateItemQuantity(
                                                      index,
                                                      item.quantity - 1,
                                                    )
                                                  : null,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                child: Icon(
                                                  Icons.remove,
                                                  size: 14,
                                                  color: item.quantity > 1
                                                      ? const Color(0xFF374151)
                                                      : const Color(0xFF9CA3AF),
                                                ),
                                              ),
                                            ),
                                            Container(
                                              constraints: const BoxConstraints(
                                                minWidth: 28,
                                              ),
                                              alignment: Alignment.center,
                                              child: Text(
                                                '${item.quantity}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                  color: Color(0xFF111827),
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () => _updateItemQuantity(
                                                index,
                                                item.quantity + 1,
                                              ),
                                              child: const Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                child: Icon(
                                                  Icons.add,
                                                  size: 14,
                                                  color: Color(0xFF374151),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                // Cost Price
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Unit Cost Price (Rp)',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF6B7280),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      if (isLocked)
                                        Text(
                                          _currencyFormat.format(
                                            item.costPrice,
                                          ),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: Color(0xFF111827),
                                          ),
                                        )
                                      else
                                        SizedBox(
                                          height: 36,
                                          child: TextFormField(
                                            controller: _costControllers[index],
                                            keyboardType: TextInputType.number,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF111827),
                                            ),
                                            decoration: InputDecoration(
                                              filled: true,
                                              fillColor: Colors.white,
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 0,
                                                  ),
                                              prefixText: 'Rp ',
                                              prefixStyle: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF6B7280),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                borderSide: const BorderSide(
                                                  color: Color(0xFFD1D5DB),
                                                ),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                borderSide: const BorderSide(
                                                  color: Color(0xFF00AA5B),
                                                  width: 1.5,
                                                ),
                                              ),
                                            ),
                                            onChanged: (val) {
                                              final cost =
                                                  double.tryParse(val) ?? 0;
                                              setState(() {
                                                _items[index] = _items[index]
                                                    .copyWith(
                                                      costPrice: cost,
                                                      subtotal:
                                                          cost *
                                                          _items[index]
                                                              .quantity,
                                                    );
                                              });
                                            },
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Subtotal Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Subtotal:',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                                Text(
                                  _currencyFormat.format(item.subtotal),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF00AA5B),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  // Summary and Sync Button
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5F7EE),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFC2F0D5)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Products Total (${_items.fold<int>(0, (s, i) => s + i.quantity)} pcs):',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF047857),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _currencyFormat.format(_itemsTotalAmount),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF047857),
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          onPressed: _syncTotalAmount,
                          icon: const Icon(Icons.sync, size: 14),
                          label: const Text(
                            'Apply to Bill Total',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00AA5B),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            visualDensity: VisualDensity.compact,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                // Upload Receipt section
                const Text(
                  'Receipt Photo / Bill',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 8),
                _isUploading
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF00AA5B),
                            ),
                          ),
                        ),
                      )
                    : _receiptImageUrl.isNotEmpty
                    ? Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            ItemImage(
                              imageUrl: _receiptImageUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: CircleAvatar(
                                backgroundColor: Colors.black54,
                                radius: 16,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  onPressed: () =>
                                      setState(() => _receiptImageUrl = ''),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () =>
                                  _pickAndUploadReceipt(ImageSource.camera),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: const Color(0xFFE5E7EB),
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Column(
                                  children: [
                                    Icon(
                                      Icons.camera_alt_outlined,
                                      color: Color(0xFF6B7280),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Camera',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF4B5563),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: () =>
                                  _pickAndUploadReceipt(ImageSource.gallery),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: const Color(0xFFE5E7EB),
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Column(
                                  children: [
                                    Icon(
                                      Icons.image_outlined,
                                      color: Color(0xFF6B7280),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Gallery',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF4B5563),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                const SizedBox(height: 16),

                // Notes
                const Text(
                  'Notes',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'E.g. Water filter purchase from main supplier',
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Color(0xFF00AA5B),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Save button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _saveForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00AA5B),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      isEditing ? 'Update Bill' : 'Save Bill',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTermChip(int days, String label) {
    final isSelected = _selectedTermDays == days;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          _updateDueDate(days);
        }
      },
      selectedColor: const Color(0xFFE5F7EE),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFF00AA5B) : const Color(0xFF4B5563),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? const Color(0xFF00AA5B) : const Color(0xFFD1D5DB),
        ),
      ),
    );
  }
}

// ─── Sub-widget: Product Picker Sheet ───
class _ProductPickerSheet extends ConsumerStatefulWidget {
  final List<POBillItemModel> currentItems;
  final ValueChanged<ItemModel> onItemAdded;

  const _ProductPickerSheet({
    required this.currentItems,
    required this.onItemAdded,
  });

  @override
  ConsumerState<_ProductPickerSheet> createState() =>
      _ProductPickerSheetState();
}

class _ProductPickerSheetState extends ConsumerState<_ProductPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(itemsProvider(_searchQuery));

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Select Existing Product',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
                onPressed: () => Navigator.of(context).pop(),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val.trim()),
            decoration: InputDecoration(
              hintText: 'Search product by name or SKU...',
              prefixIcon: const Icon(
                Icons.search,
                size: 20,
                color: Color(0xFF9CA3AF),
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.clear,
                        size: 18,
                        color: Color(0xFF9CA3AF),
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 0,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF00AA5B),
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: itemsAsync.when(
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 44,
                          color: Colors.grey[350],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'No products matching "$_searchQuery"'
                              : 'No products in store catalog yet',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                        if (_searchQuery.isEmpty) ...[
                          const SizedBox(height: 4),
                          const Text(
                            'Add items in Item Management first to attach them here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: items.length,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final existingIndex = widget.currentItems.indexWhere(
                      (i) => i.itemId == item.id,
                    );
                    final isAlreadySelected = existingIndex >= 0;
                    final qty = isAlreadySelected
                        ? widget.currentItems[existingIndex].quantity
                        : 0;

                    return InkWell(
                      onTap: () => widget.onItemAdded(item),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isAlreadySelected
                              ? const Color(0xFFF0FDF4)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isAlreadySelected
                                ? const Color(0xFF00AA5B).withOpacity(0.35)
                                : const Color(0xFFE2E8F0),
                            width: isAlreadySelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Product Image
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child:
                                  item.imageUrl != null &&
                                      item.imageUrl!.isNotEmpty
                                  ? ItemImage(
                                      imageUrl: item.imageUrl!,
                                      fit: BoxFit.cover,
                                    )
                                  : const Icon(
                                      Icons.inventory_2_outlined,
                                      color: Color(0xFF94A3B8),
                                      size: 22,
                                    ),
                            ),
                            const SizedBox(width: 12),
                            // Name, Stock & Buy Price
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: Color(0xFF0F172A),
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          'Stock: ${item.stock}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF475569),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          item.buyPrice != null &&
                                                  item.buyPrice! > 0
                                              ? _currencyFormat.format(
                                                  item.buyPrice!,
                                                )
                                              : _currencyFormat.format(
                                                  item.price,
                                                ),
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF00AA5B),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Add / Added Button
                            if (isAlreadySelected)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE5F7EE),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Added ($qty)',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF00AA5B),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.add_circle,
                                      color: Color(0xFF00AA5B),
                                      size: 22,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () => widget.onItemAdded(item),
                                  ),
                                ],
                              )
                            else
                              SizedBox(
                                width: 60,
                                height: 32,
                                child: ElevatedButton(
                                  onPressed: () => widget.onItemAdded(item),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF00AA5B),
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.zero,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  child: const Icon(Icons.add, size: 18),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00AA5B)),
                ),
              ),
              error: (err, _) => Center(
                child: Text(
                  'Failed to load products: $err',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00AA5B),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                widget.currentItems.isEmpty
                    ? 'Done'
                    : 'Done (${widget.currentItems.fold<int>(0, (s, i) => s + i.quantity)} units added)',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
