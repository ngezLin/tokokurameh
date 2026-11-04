import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../cash_session/providers/cash_session_provider.dart';
import '../models/auth_state.dart';
export '../models/auth_state.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref ref;
  FlutterSecureStorage get _storage => ref.read(secureStorageProvider);

  AuthNotifier(this.ref) : super(AuthState.initial()) {
    _init();
  }

  Future<void> _init() async {
    try {
      final token = await _storage.read(key: 'token');
      if (token != null) {
        if (!JwtDecoder.isExpired(token)) {
          final payload = JwtDecoder.decode(token);
          final username = payload['username'] as String?;
          final role = payload['role'];
          final tokenStoreId = (payload['store_id'] as num?)?.toInt();
          final savedActiveStoreId = await _storage.read(
            key: 'active_store_id',
          );
          final storeId = (role == 'dev' && savedActiveStoreId != null)
              ? int.tryParse(savedActiveStoreId) ?? tokenStoreId
              : tokenStoreId;
          if (role != 'dev' && savedActiveStoreId != null) {
            await _storage.delete(key: 'active_store_id');
          }
          state = AuthState(
            token: token,
            role: role,
            username: username,
            userId: (payload['user_id'] as num?)?.toInt(),
            storeId: storeId,
            mode: AuthMode.restoredOnline,
            isLoading: false,
          );
          ref.read(cashSessionProvider.notifier).checkActiveSession();
        } else {
          await _storage.delete(key: 'token');
          state = AuthState.unauthenticated();
        }
      } else {
        state = AuthState.unauthenticated();
      }
    } catch (e) {
      try {
        await _storage.delete(key: 'token');
      } catch (_) {}
      state = AuthState.unauthenticated();
    }
  }

  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/login',
        data: {'username': username, 'password': password},
      );

      final token = response.data['token'];
      final role = response.data['role'];
      final payload = JwtDecoder.decode(token);
      final userId = (payload['user_id'] as num?)?.toInt();
      final storeId =
          (payload['store_id'] as num?)?.toInt() ??
          (response.data['store_id'] as num?)?.toInt();

      await _storage.write(key: 'token', value: token);

      if (role != 'dev') {
        await _storage.delete(key: 'active_store_id');
      }

      state = AuthState(
        token: token,
        role: role,
        username: username,
        userId: userId,
        storeId: storeId,
        mode: AuthMode.online,
        isLoading: false,
      );
      ref.read(cashSessionProvider.notifier).checkActiveSession();
      return true;
    } catch (e) {
      String errorMessage =
          'Login failed. Please check your username and password.';
      if (e is DioException) {
        if (e.response != null && e.response?.data is Map) {
          final serverError =
              e.response?.data['error'] ?? e.response?.data['message'];
          if (serverError != null) {
            errorMessage = serverError.toString();
          }
        }
      }
      state = state.copyWith(isLoading: false, error: errorMessage);
      return false;
    }
  }

  Future<bool> registerTenant({
    required String storeName,
    required String username,
    required String password,
    String? ownerName,
    String? phone,
    String? address,
    String? categoryType,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/register',
        data: {
          'store_name': storeName,
          'username': username,
          'password': password,
          if (ownerName != null && ownerName.isNotEmpty)
            'owner_name': ownerName,
          if (phone != null && phone.isNotEmpty) 'phone': phone,
          if (address != null && address.isNotEmpty) 'address': address,
          if (categoryType != null && categoryType.isNotEmpty)
            'category_type': categoryType,
        },
      );

      final token = response.data['token'];
      final role = response.data['role'];
      final payload = JwtDecoder.decode(token);
      final userId = (payload['user_id'] as num?)?.toInt();
      final storeId =
          (payload['store_id'] as num?)?.toInt() ??
          (response.data['store_id'] as num?)?.toInt();

      await _storage.write(key: 'token', value: token);

      state = AuthState(
        token: token,
        role: role,
        username: username,
        userId: userId,
        storeId: storeId,
        mode: AuthMode.online,
        isLoading: false,
      );
      ref.read(cashSessionProvider.notifier).checkActiveSession();
      return true;
    } catch (e) {
      String errorMessage = 'Pendaftaran toko gagal. Silakan coba lagi.';
      if (e is DioException) {
        if (e.response != null && e.response?.data is Map) {
          final serverError =
              e.response?.data['error'] ?? e.response?.data['message'];
          if (serverError != null) {
            errorMessage = serverError.toString();
          }
        }
      }
      state = state.copyWith(isLoading: false, error: errorMessage);
      return false;
    }
  }

  Future<void> switchActiveStore(int newStoreId) async {
    if (state.role != 'dev') return;
    if (state.storeId == newStoreId) return;
    await _storage.write(key: 'active_store_id', value: newStoreId.toString());
    state = state.copyWith(storeId: newStoreId);
    ref.read(cashSessionProvider.notifier).checkActiveSession();
  }

  Future<void> logout() async {
    await _storage.delete(key: 'token');
    await _storage.delete(key: 'active_store_id');
    state = AuthState.unauthenticated();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});
