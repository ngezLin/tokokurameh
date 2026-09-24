import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../transaction/models/transaction_models.dart';

class ItemRemoteDataSource {
  final Dio dio;

  ItemRemoteDataSource(this.dio);

  Future<List<ItemModel>> getItems({
    int page = 1,
    int pageSize = 20,
    String? search,
    bool missingBuyPrice = false,
    int? storeId,
  }) async {
    final queryParams = <String, dynamic>{'page': page, 'page_size': pageSize};
    if (missingBuyPrice) {
      queryParams['missing_buy_price'] = 'true';
    }
    if (storeId != null && storeId > 0) {
      queryParams['store_id'] = storeId;
    }

    final response = (search == null || search.isEmpty)
        ? await dio.get('/items/', queryParameters: queryParams)
        : await dio.get(
            '/items/search',
            queryParameters: {
              ...queryParams,
              'name': search,
              'skip_count': 'true',
            },
          );

    final List data = response.data['data'] ?? [];
    return data.map((e) => ItemModel.fromJson(e)).toList();
  }

  Future<ItemModel> getItem(int id) async {
    final response = await dio.get('/items/$id');
    return ItemModel.fromJson(response.data);
  }

  Future<ItemModel> createItem(ItemModel item) async {
    final response = await dio.post('/items/', data: item.toJson());
    return ItemModel.fromJson(response.data);
  }

  Future<ItemModel> updateItem(ItemModel item) async {
    final response = await dio.put('/items/${item.id}', data: item.toJson());
    return ItemModel.fromJson(response.data);
  }

  Future<void> deleteItem(int id) async {
    await dio.delete('/items/$id');
  }

  Future<String> uploadImage(Uint8List bytes, String filename) async {
    final formData = FormData.fromMap({
      'image': MultipartFile.fromBytes(bytes, filename: filename),
    });
    final response = await dio.post('/upload/image', data: formData);
    return response.data['url'] as String;
  }

  Future<String> getCsvExport() async {
    final response = await dio.get('/items/export/csv');
    return response.data as String;
  }

  Future<List<Map<String, dynamic>>> getStockHistory(int itemId) async {
    final response = await dio.get('/items/$itemId/manual-changes');
    final List data = response.data['data'] ?? [];
    return List<Map<String, dynamic>>.from(data);
  }
}
