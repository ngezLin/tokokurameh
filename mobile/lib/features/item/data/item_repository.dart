import 'package:flutter/foundation.dart';
import '../../transaction/models/transaction_models.dart';
import 'item_remote_data_source.dart';

class ItemRepository {
  final ItemRemoteDataSource remoteDataSource;

  ItemRepository({required this.remoteDataSource});

  Future<List<ItemModel>> getItems({
    int page = 1,
    int pageSize = 20,
    String? search,
    bool missingBuyPrice = false,
    int? storeId,
  }) async {
    try {
      return await remoteDataSource.getItems(
        page: page,
        pageSize: pageSize,
        search: search,
        missingBuyPrice: missingBuyPrice,
        storeId: storeId,
      );
    } catch (e) {
      debugPrint('[ItemRepository] Remote fetch failed: $e');
      return [];
    }
  }

  Future<bool> createItem(ItemModel item) async {
    try {
      await remoteDataSource.createItem(item);
      return true;
    } catch (e) {
      debugPrint('[ItemRepository] createItem failed: $e');
      return false;
    }
  }

  Future<bool> updateItem(ItemModel item) async {
    try {
      await remoteDataSource.updateItem(item);
      return true;
    } catch (e) {
      debugPrint('[ItemRepository] updateItem failed: $e');
      return false;
    }
  }

  Future<bool> deleteItem(int id) async {
    try {
      await remoteDataSource.deleteItem(id);
      return true;
    } catch (e) {
      debugPrint('[ItemRepository] deleteItem failed: $e');
      return false;
    }
  }

  Future<String?> uploadImage(Uint8List bytes, String filename) async {
    try {
      return await remoteDataSource.uploadImage(bytes, filename);
    } catch (e) {
      debugPrint('[ItemRepository] uploadImage failed: $e');
      rethrow;
    }
  }

  Future<String> exportInventoryCsv() async {
    try {
      return await remoteDataSource.getCsvExport();
    } catch (e) {
      debugPrint('[ItemRepository] exportInventoryCsv failed: $e');
      throw Exception('Failed to export CSV: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getStockHistory(int itemId) async {
    try {
      return await remoteDataSource.getStockHistory(itemId);
    } catch (e) {
      debugPrint('[ItemRepository] getStockHistory failed: $e');
      return [];
    }
  }
}
