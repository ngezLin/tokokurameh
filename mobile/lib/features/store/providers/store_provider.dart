import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../models/store_model.dart';

export '../models/store_model.dart';

final storesProvider = FutureProvider.autoDispose<List<StoreModel>>((
  ref,
) async {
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

final currentStoreProvider = FutureProvider.autoDispose<StoreModel?>((
  ref,
) async {
  final dio = ref.read(dioProvider);
  try {
    final response = await dio.get('/stores/current');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final storeMap =
          data.containsKey('data') && data['data'] is Map<String, dynamic>
          ? data['data'] as Map<String, dynamic>
          : data;
      return StoreModel.fromJson(storeMap);
    }
  } catch (_) {}
  return null;
});
