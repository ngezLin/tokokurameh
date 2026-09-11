import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../models/store_model.dart';

export '../models/store_model.dart';

final storesProvider = FutureProvider.autoDispose<List<StoreModel>>((ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get('/stores/');
  final data = response.data;
  final List<dynamic> list;
  if (data is Map<String, dynamic> && data['data'] is List) {
    list = data['data'] as List;
  } else if (data is List) {
    list = data;
  } else {
    list = const [];
  }

  return list
      .map((item) => StoreModel.fromJson(item as Map<String, dynamic>))
      .toList();
});
