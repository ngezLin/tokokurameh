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

class StoreRepository {
  final Ref ref;
  StoreRepository(this.ref);

  Future<StoreModel> createStore({
    required String name,
    String? address,
    String? phone,
    bool isCashSessionEnabled = true,
  }) async {
    final dio = ref.read(dioProvider);
    final response = await dio.post(
      '/stores/',
      data: {
        'name': name,
        if (address != null && address.isNotEmpty) 'address': address,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        'is_cash_session_enabled': isCashSessionEnabled,
      },
    );
    ref.invalidate(storesProvider);
    final data = response.data;
    final map =
        data is Map<String, dynamic> && data['data'] is Map<String, dynamic>
        ? data['data'] as Map<String, dynamic>
        : data as Map<String, dynamic>;
    return StoreModel.fromJson(map);
  }

  Future<StoreModel> updateStore({
    required int id,
    required String name,
    String? address,
    String? phone,
    bool isCashSessionEnabled = true,
  }) async {
    final dio = ref.read(dioProvider);
    final Map<String, dynamic> body = {
      'name': name,
      'address': address,
      'phone': phone,
      'is_cash_session_enabled': isCashSessionEnabled,
    };

    final response = await dio.put('/stores/$id', data: body);
    ref.invalidate(storesProvider);
    ref.invalidate(currentStoreProvider);
    final data = response.data;
    final map =
        data is Map<String, dynamic> && data['data'] is Map<String, dynamic>
        ? data['data'] as Map<String, dynamic>
        : data as Map<String, dynamic>;
    return StoreModel.fromJson(map);
  }

  Future<void> setStoreActive({
    required int storeId,
    required bool isActive,
  }) async {
    final dio = ref.read(dioProvider);
    await dio.put('/stores/$storeId/activation', data: {'is_active': isActive});
    ref.invalidate(storesProvider);
    ref.invalidate(currentStoreProvider);
  }

  Future<void> deleteStore(int id) async {
    final dio = ref.read(dioProvider);
    await dio.delete('/stores/$id');
    ref.invalidate(storesProvider);
    ref.invalidate(currentStoreProvider);
  }
}

final storeRepositoryProvider = Provider<StoreRepository>((ref) {
  return StoreRepository(ref);
});
