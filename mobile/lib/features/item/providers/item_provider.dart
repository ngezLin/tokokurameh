import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../../transaction/models/transaction_models.dart';
import '../../../core/network/dio_client.dart';
import '../data/item_remote_data_source.dart';
import '../data/item_repository.dart';
import 'item_notifier.dart';

export 'item_notifier.dart';
export '../data/item_repository.dart';

final transactionSearchQueryProvider = StateProvider.autoDispose<String>(
  (ref) => '',
);
final itemManagementSearchQueryProvider = StateProvider.autoDispose<String>(
  (ref) => '',
);
final itemManagementFilterProvider = StateProvider.autoDispose<ItemFilterType>(
  (ref) => ItemFilterType.all,
);

class ItemQueryParams {
  final String search;
  final ItemFilterType filter;

  const ItemQueryParams({this.search = '', this.filter = ItemFilterType.all});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ItemQueryParams &&
          runtimeType == other.runtimeType &&
          search == other.search &&
          filter == other.filter;

  @override
  int get hashCode => search.hashCode ^ filter.hashCode;
}

final itemRemoteDataSourceProvider = Provider<ItemRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return ItemRemoteDataSource(dio);
});

final itemRepositoryProvider = Provider<ItemRepository>((ref) {
  final remote = ref.read(itemRemoteDataSourceProvider);
  return ItemRepository(remoteDataSource: remote);
});

final itemsProvider = FutureProvider.autoDispose
    .family<List<ItemModel>, String>((ref, search) async {
      final auth = ref.watch(authProvider);
      final storeId = auth.storeId;
      final repository = ref.read(itemRepositoryProvider);
      return repository.getItems(
        search: search,
        page: 1,
        pageSize: 100,
        storeId: storeId,
      );
    });

final paginatedItemsProvider = StateNotifierProvider.autoDispose
    .family<PaginatedItemsNotifier, PaginatedItemsState, String>((ref, search) {
      final repository = ref.read(itemRepositoryProvider);
      return PaginatedItemsNotifier(repository: repository, search: search);
    });

final paginatedFilteredItemsProvider = StateNotifierProvider.autoDispose
    .family<PaginatedItemsNotifier, PaginatedItemsState, ItemQueryParams>((
      ref,
      params,
    ) {
      final repository = ref.read(itemRepositoryProvider);
      return PaginatedItemsNotifier(
        repository: repository,
        search: params.search,
        filterType: params.filter,
      );
    });

final itemCrudProvider = Provider((ref) => ItemCrud(ref));

class ItemCrud {
  final Ref ref;
  ItemCrud(this.ref);

  Future<bool> createItem(ItemModel item) async {
    final repository = ref.read(itemRepositoryProvider);
    final success = await repository.createItem(item);
    if (success) ref.invalidate(itemsProvider);
    return success;
  }

  Future<bool> updateItem(ItemModel item) async {
    final repository = ref.read(itemRepositoryProvider);
    final success = await repository.updateItem(item);
    if (success) ref.invalidate(itemsProvider);
    return success;
  }

  Future<bool> deleteItem(int id) async {
    final repository = ref.read(itemRepositoryProvider);
    final success = await repository.deleteItem(id);
    if (success) ref.invalidate(itemsProvider);
    return success;
  }
}
