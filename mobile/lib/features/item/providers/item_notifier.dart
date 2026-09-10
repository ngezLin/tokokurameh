import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../transaction/models/transaction_models.dart';
import '../data/item_repository.dart';

class PaginatedItemsState {
  final List<ItemModel> items;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final String? error;

  PaginatedItemsState({
    required this.items,
    required this.page,
    required this.hasMore,
    required this.isLoading,
    this.error,
  });

  PaginatedItemsState copyWith({
    List<ItemModel>? items,
    int? page,
    bool? hasMore,
    bool? isLoading,
    String? error,
  }) {
    return PaginatedItemsState(
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

enum ItemFilterType {
  all,
  missingBuyPrice,
  lowStock,
}

class PaginatedItemsNotifier extends StateNotifier<PaginatedItemsState> {
  final ItemRepository repository;
  final String search;
  final ItemFilterType filterType;

  PaginatedItemsNotifier({
    required this.repository,
    required this.search,
    this.filterType = ItemFilterType.all,
  }) : super(
         PaginatedItemsState(
           items: [],
           page: 1,
           hasMore: true,
           isLoading: false,
         ),
       ) {
    loadNextPage();
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final isMissingBuyPrice = filterType == ItemFilterType.missingBuyPrice;
      var newItems = await repository.getItems(
        page: state.page,
        pageSize: 20,
        search: search,
        missingBuyPrice: isMissingBuyPrice,
      );

      // Client-side filtering check for robust results
      if (filterType == ItemFilterType.missingBuyPrice) {
        newItems = newItems
            .where((item) => item.buyPrice == null || item.buyPrice! <= 0)
            .toList();
      } else if (filterType == ItemFilterType.lowStock) {
        newItems = newItems
            .where((item) => item.isStockManaged && item.stock <= 5)
            .toList();
      }

      if (!mounted) return;
      state = state.copyWith(
        items: [...state.items, ...newItems],
        page: state.page + 1,
        hasMore: newItems.length == 20,
        isLoading: false,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        hasMore: false,
      );
    }
  }

  Future<void> refresh() async {
    state = PaginatedItemsState(
      items: [],
      page: 1,
      hasMore: true,
      isLoading: false,
    );
    await loadNextPage();
  }

  Future<bool> deleteItem(int id) async {
    final success = await repository.deleteItem(id);
    if (success) {
      state = state.copyWith(
        items: state.items.where((item) => item.id != id).toList(),
      );
    }
    return success;
  }
}
