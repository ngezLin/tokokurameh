import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../store/models/store_model.dart';

class UserModel {
  final int id;
  final String username;
  final String role;
  final int? storeId;
  final StoreModel? store;

  const UserModel({
    required this.id,
    required this.username,
    required this.role,
    this.storeId,
    this.store,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id'].toString()) ?? 0,
      username: json['username'] as String? ?? '',
      role: (json['role'] as String? ?? 'cashier').toLowerCase(),
      storeId: json['store_id'] is int
          ? json['store_id'] as int
          : (json['store_id'] != null
                ? int.tryParse(json['store_id'].toString())
                : null),
      store: json['store'] != null && json['store'] is Map<String, dynamic>
          ? StoreModel.fromJson(json['store'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'role': role,
      'store_id': storeId,
      if (store != null) 'store': store!.toJson(),
    };
  }
}

class UsersState {
  final List<UserModel> users;
  final bool isLoading;
  final String? error;

  const UsersState({this.users = const [], this.isLoading = false, this.error});

  UsersState copyWith({
    List<UserModel>? users,
    bool? isLoading,
    String? error,
  }) {
    return UsersState(
      users: users ?? this.users,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class UsersNotifier extends StateNotifier<UsersState> {
  final Ref ref;

  UsersNotifier(this.ref) : super(const UsersState()) {
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/users/');
      final data = response.data;
      final List<dynamic> list = data is List
          ? data
          : (data is Map && data['data'] is List ? data['data'] as List : []);
      final users = list
          .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
          .toList();
      state = state.copyWith(users: users, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to fetch users: $e',
      );
    }
  }

  Future<bool> createUser({
    required String username,
    required String password,
    required String role,
    int? storeId,
  }) async {
    try {
      final dio = ref.read(dioProvider);
      final payload = <String, dynamic>{
        'username': username,
        'password': password,
        'role': role,
      };
      if (storeId != null && storeId > 0) {
        payload['store_id'] = storeId;
      }
      await dio.post('/users/', data: payload);
      await fetchUsers();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> updateUser({
    required int id,
    String? username,
    String? password,
    String? role,
    int? storeId,
  }) async {
    try {
      final dio = ref.read(dioProvider);
      final data = <String, dynamic>{};
      if (username != null && username.isNotEmpty) data['username'] = username;
      if (password != null && password.isNotEmpty) data['password'] = password;
      if (role != null && role.isNotEmpty) data['role'] = role;
      if (storeId != null) {
        data['store_id'] = storeId;
      }

      await dio.put('/users/$id', data: data);
      await fetchUsers();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> deleteUser(int id) async {
    try {
      final dio = ref.read(dioProvider);
      await dio.delete('/users/$id');
      await fetchUsers();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final usersProvider =
    StateNotifierProvider.autoDispose<UsersNotifier, UsersState>((ref) {
      return UsersNotifier(ref);
    });
