import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/auth_provider.dart';

class AuthInterceptor extends Interceptor {
  final Ref ref;
  Completer<void>? _logoutCompleter;

  AuthInterceptor(this.ref);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = ref.read(authProvider).token;
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 &&
        !err.requestOptions.path.contains('/login')) {
      if (_logoutCompleter != null && !_logoutCompleter!.isCompleted) {
        await _logoutCompleter!.future;
      } else {
        _logoutCompleter = Completer<void>();
        try {
          await ref.read(authProvider.notifier).logout();
        } finally {
          _logoutCompleter!.complete();
          _logoutCompleter = null;
        }
      }
    }
    handler.next(err);
  }
}
