import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../providers/item_provider.dart';
import '../../transaction/models/transaction_models.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/theme/notification_helper.dart';

import 'widgets/item_card.dart';
import 'widgets/item_form_dialog.dart';
import 'widgets/csv_export_button.dart';

class ItemListScreen extends ConsumerStatefulWidget {
  const ItemListScreen({super.key});

  @override
  ConsumerState<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends ConsumerState<ItemListScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final searchQuery = ref.read(itemManagementSearchQueryProvider);
      final activeFilter = ref.read(itemManagementFilterProvider);
      final params = ItemQueryParams(search: searchQuery, filter: activeFilter);
      ref.read(paginatedFilteredItemsProvider(params).notifier).loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(itemManagementSearchQueryProvider);
    final activeFilter = ref.watch(itemManagementFilterProvider);
    final queryParams = ItemQueryParams(
      search: searchQuery,
      filter: activeFilter,
    );
    final paginatedState = ref.watch(
      paginatedFilteredItemsProvider(queryParams),
    );
    final auth = ref.watch(authProvider);
    final isOwnerOrAdmin = auth.role == 'owner' || auth.role == 'admin';
    final showExport = isOwnerOrAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Item Management'),
        actions: [
          if (showExport)
            IconButton(
              icon: const Icon(Icons.download_outlined),
              tooltip: 'Export CSV',
              onPressed: () =>
                  InventoryCsvExporter.exportAndShare(context, ref),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search items...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          ref
                                  .read(
                                    itemManagementSearchQueryProvider.notifier,
                                  )
                                  .state =
                              '';
                        },
                      )
                    : null,
              ),
              onChanged: (val) {
                if (_debounce?.isActive ?? false) _debounce!.cancel();
                _debounce = Timer(const Duration(milliseconds: 500), () {
                  if (mounted) {
                    ref.read(itemManagementSearchQueryProvider.notifier).state =
                        val;
                  }
                });
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  showCheckmark: false,
                  selected: activeFilter == ItemFilterType.all,
                  onSelected: (selected) {
                    if (selected) {
                      ref.read(itemManagementFilterProvider.notifier).state =
                          ItemFilterType.all;
                    }
                  },
                ),
                if (isOwnerOrAdmin) ...[
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Missing Buy Price'),
                    showCheckmark: false,
                    selected: activeFilter == ItemFilterType.missingBuyPrice,
                    selectedColor: Colors.orange.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: activeFilter == ItemFilterType.missingBuyPrice
                          ? Colors.orange[900]
                          : null,
                      fontWeight: activeFilter == ItemFilterType.missingBuyPrice
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                    onSelected: (selected) {
                      ref
                          .read(itemManagementFilterProvider.notifier)
                          .state = selected
                          ? ItemFilterType.missingBuyPrice
                          : ItemFilterType.all;
                    },
                  ),
                ],
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Low Stock (≤ 5)'),
                  showCheckmark: false,
                  selected: activeFilter == ItemFilterType.lowStock,
                  onSelected: (selected) {
                    ref.read(itemManagementFilterProvider.notifier).state =
                        selected ? ItemFilterType.lowStock : ItemFilterType.all;
                  },
                ),
              ],
            ),
          ),
          if (isOwnerOrAdmin && activeFilter == ItemFilterType.missingBuyPrice)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade300),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 18,
                    color: Colors.orange.shade900,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Showing items without a buy price. Accurate buy prices are needed to calculate store profits correctly.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: paginatedState.items.isEmpty && paginatedState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : paginatedState.items.isEmpty
                ? Center(
                    child: Text(
                      activeFilter == ItemFilterType.missingBuyPrice
                          ? 'No items missing buy prices! 🎉'
                          : 'No items found.',
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () async {
                      await ref
                          .read(
                            paginatedFilteredItemsProvider(
                              queryParams,
                            ).notifier,
                          )
                          .refresh();
                    },
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount:
                          paginatedState.items.length +
                          (paginatedState.isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= paginatedState.items.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final item = paginatedState.items[index];
                        return ItemCard(
                          item: item,
                          canEdit: isOwnerOrAdmin,
                          canSeeBuyPrice: isOwnerOrAdmin,
                          onEdit: () =>
                              _openItemForm(context, ref, initialItem: item),
                          onDelete: () => _deleteItem(context, ref, item),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: isOwnerOrAdmin
          ? FloatingActionButton(
              onPressed: () => _openItemForm(context, ref),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  void _openItemForm(
    BuildContext context,
    WidgetRef ref, {
    ItemModel? initialItem,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ItemFormSheet(initialItem: initialItem),
    );
  }

  void _deleteItem(BuildContext context, WidgetRef ref, ItemModel item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item?'),
        content: Text(
          'Delete "${item.name}"? This item will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final itemCrud = ref.read(itemCrudProvider);
      final success = await itemCrud.deleteItem(item.id);

      if (context.mounted) {
        if (success) {
          showTopSnackBar(
            context,
            'Item deleted successfully!',
            backgroundColor: const Color(0xFF00AA5B),
          );
          ref.invalidate(paginatedItemsProvider);
          ref.invalidate(paginatedFilteredItemsProvider);
        } else {
          showTopSnackBar(
            context,
            'Failed to delete item',
            backgroundColor: Colors.red[700],
          );
        }
      }
    }
  }
}
