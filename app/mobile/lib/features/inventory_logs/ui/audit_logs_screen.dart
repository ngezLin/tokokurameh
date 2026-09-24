import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/theme/notification_helper.dart';
import '../../store/ui/widgets/upgrade_pro_sheet.dart';

class AuditLogsScreen extends ConsumerStatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  ConsumerState<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends ConsumerState<AuditLogsScreen> {
  final List<dynamic> _logs = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _page = 1;
  final int _limit = 20;
  final ScrollController _scrollController = ScrollController();

  // Filters
  String _selectedType = ''; // '' means all
  DateTimeRange? _selectedDateRange;

  bool get _hasActiveFilters =>
      _selectedType.isNotEmpty || _selectedDateRange != null;

  @override
  void initState() {
    super.initState();
    _loadMore();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 120) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);

    try {
      final dio = ref.read(dioProvider);
      final Map<String, dynamic> params = {'page': _page, 'limit': _limit};

      if (_selectedType.isNotEmpty) {
        params['type'] = _selectedType;
      }

      if (_selectedDateRange != null) {
        final df = DateFormat('yyyy-MM-dd');
        params['start_date'] = df.format(_selectedDateRange!.start);
        params['end_date'] = df.format(_selectedDateRange!.end);
      }

      final response = await dio.get(
        '/inventory/history',
        queryParameters: params,
      );

      final dataMap = response.data as Map<String, dynamic>;
      final List<dynamic> newLogs = dataMap['data'] ?? [];

      setState(() {
        _logs.addAll(newLogs);
        _page++;
        _isLoading = false;
        _hasMore = newLogs.length == _limit;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        if (e is DioException && e.response?.statusCode == 403) {
          UpgradeProSheet.show(context, featureName: 'Audit Log Stok');
          return;
        }
        showTopSnackBar(
          context,
          'Failed to load audit logs: $e',
          backgroundColor: Colors.red[700],
        );
      }
    }
  }

  void _onFilterChanged() {
    setState(() {
      _logs.clear();
      _page = 1;
      _hasMore = true;
    });
    _loadMore();
  }

  void _resetFilters() {
    setState(() {
      _selectedType = '';
      _selectedDateRange = null;
      _logs.clear();
      _page = 1;
      _hasMore = true;
    });
    _loadMore();
  }

  DateTime _parseDateTime(dynamic raw) {
    if (raw == null) return DateTime.now();
    if (raw is DateTime) return raw;
    if (raw is num) {
      return DateTime.fromMillisecondsSinceEpoch(raw.toInt() * 1000);
    }
    return DateTime.tryParse(raw.toString()) ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm');

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Inventory Audit Logs',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: _resetFilters,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Toolbar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _TypeChip(
                        label: 'All Types',
                        isSelected: _selectedType.isEmpty,
                        onTap: () {
                          if (_selectedType.isNotEmpty) {
                            setState(() => _selectedType = '');
                            _onFilterChanged();
                          }
                        },
                      ),
                      const SizedBox(width: 8),
                      _TypeChip(
                        label: 'Stock In (IN)',
                        isSelected:
                            _selectedType == 'restock' || _selectedType == 'IN',
                        color: const Color(0xFF10B981),
                        onTap: () {
                          setState(() => _selectedType = 'restock');
                          _onFilterChanged();
                        },
                      ),
                      const SizedBox(width: 8),
                      _TypeChip(
                        label: 'Stock Out (SALE)',
                        isSelected:
                            _selectedType == 'sale' || _selectedType == 'OUT',
                        color: const Color(0xFF3B82F6),
                        onTap: () {
                          setState(() => _selectedType = 'sale');
                          _onFilterChanged();
                        },
                      ),
                      const SizedBox(width: 8),
                      _TypeChip(
                        label: 'Adjustment',
                        isSelected:
                            _selectedType == 'adjustment' ||
                            _selectedType == 'ADJUST',
                        color: const Color(0xFFF59E0B),
                        onTap: () {
                          setState(() => _selectedType = 'adjustment');
                          _onFilterChanged();
                        },
                      ),
                      const SizedBox(width: 8),
                      _TypeChip(
                        label: 'Refund',
                        isSelected: _selectedType == 'refund',
                        color: const Color(0xFF8B5CF6),
                        onTap: () {
                          setState(() => _selectedType = 'refund');
                          _onFilterChanged();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF334155),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      icon: const Icon(Icons.date_range_rounded, size: 16),
                      label: Text(
                        _selectedDateRange == null
                            ? 'Filter by Date'
                            : '${DateFormat('dd/MM').format(_selectedDateRange!.start)} - ${DateFormat('dd/MM').format(_selectedDateRange!.end)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () async {
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                          initialDateRange: _selectedDateRange,
                        );
                        if (picked != null) {
                          setState(() => _selectedDateRange = picked);
                          _onFilterChanged();
                        }
                      },
                    ),
                    if (_hasActiveFilters) ...[
                      const SizedBox(width: 8),
                      TextButton.icon(
                        icon: const Icon(Icons.clear, size: 16),
                        label: const Text(
                          'Reset',
                          style: TextStyle(fontSize: 12),
                        ),
                        onPressed: _resetFilters,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Log items list
          Expanded(
            child: _logs.isEmpty && _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _logs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.fact_check_outlined,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No audit logs found',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () async {
                      _resetFilters();
                    },
                    child: ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: _logs.length + (_hasMore ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        if (index == _logs.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        }

                        final log = _logs[index] as Map<String, dynamic>;
                        final String rawType = (log['type'] ?? '').toString();
                        final String type = rawType.toLowerCase();
                        final num qtyChange =
                            (log['change'] ??
                                log['quantity_change'] ??
                                log['difference'] as num?) ??
                            0;
                        final num newStock =
                            (log['final_stock'] ?? log['new_stock'] as num?) ??
                            0;
                        final num previousStock =
                            (log['previous_stock'] as num?) ??
                            (newStock - qtyChange);
                        final String notes = (log['note'] ?? log['notes'] ?? '')
                            .toString();
                        final String createdAtStr = (log['created_at'] ?? '')
                            .toString();
                        final item = log['item'] as Map<String, dynamic>? ?? {};
                        final String itemName =
                            (item['name'] ?? 'Item #${log['item_id']}')
                                .toString();

                        Color typeColor = const Color(0xFF64748B);
                        if (type == 'in' || type == 'restock')
                          typeColor = const Color(0xFF10B981);
                        if (type == 'out' || type == 'sale')
                          typeColor = const Color(0xFF3B82F6);
                        if (type == 'adjust' || type == 'adjustment')
                          typeColor = const Color(0xFFF59E0B);
                        if (type == 'refund')
                          typeColor = const Color(0xFF8B5CF6);
                        if (type == 'delete')
                          typeColor = const Color(0xFFEF4444);

                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      itemName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Color(0xFF0F172A),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: typeColor.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      rawType.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: typeColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Stock: $previousStock → $newStock',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  Text(
                                    qtyChange > 0
                                        ? '+$qtyChange'
                                        : '$qtyChange',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: qtyChange > 0
                                          ? const Color(0xFF10B981)
                                          : (qtyChange < 0
                                                ? const Color(0xFFEF4444)
                                                : Colors.grey),
                                    ),
                                  ),
                                ],
                              ),
                              if (notes.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  'Note: $notes',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF64748B),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                dateFormat.format(_parseDateTime(createdAtStr)),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ],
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

class _TypeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.isSelected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? const Color(0xFF0F172A);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withOpacity(0.12)
              : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? activeColor : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}
