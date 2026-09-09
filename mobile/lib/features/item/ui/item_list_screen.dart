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
      ref.read(paginatedItemsProvider(searchQuery).notifier).loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(itemManagementSearchQueryProvider);
    final paginatedState = ref.watch(paginatedItemsProvider(searchQuery));
    final auth = ref.watch(authProvider);
    final showExport = auth.role == 'owner' || auth.role == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Item'),
        actions: [
          if (showExport)
            IconButton(
              icon: const Icon(Icons.download_outlined),
              tooltip: 'Ekspor CSV',
              onPressed: () =>
                  InventoryCsvExporter.exportAndShare(context, ref),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Cari item...',
                prefixIcon: Icon(Icons.search),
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
          Expanded(
            child: paginatedState.items.isEmpty && paginatedState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : paginatedState.items.isEmpty
                ? const Center(child: Text('Tidak ada item ditemukan.'))
                : RefreshIndicator(
                    onRefresh: () async {
                      await ref
                          .read(paginatedItemsProvider(searchQuery).notifier)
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openItemForm(context, ref),
        child: const Icon(Icons.add),
      ),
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
        title: const Text('Hapus Item?'),
        content: Text('Hapus "${item.name}"? Data item akan hilang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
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
            'Item berhasil dihapus!',
            backgroundColor: const Color(0xFF00AA5B),
          );
          ref.invalidate(paginatedItemsProvider);
        } else {
          showTopSnackBar(
            context,
            'Gagal menghapus item',
            backgroundColor: Colors.red[700],
          );
        }
      }
    }
  }
}
