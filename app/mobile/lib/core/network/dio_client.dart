import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../../features/auth/providers/auth_provider.dart';
import 'retry_interceptor.dart';

const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');
String get apiBaseUrl {
  if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
  if (kDebugMode) return 'http://localhost:8080';
  return 'https://api.klampisdepo.com';
}

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
});

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final auth = ref.read(authProvider);
        if (auth.token != null) {
          options.headers['Authorization'] = 'Bearer ${auth.token}';
        }
        if (auth.storeId != null && auth.storeId! > 0) {
          options.headers['X-Store-ID'] = auth.storeId.toString();
        }
        return handler.next(options);
      },
      onError: (e, handler) {
        if (e.response?.statusCode == 401 &&
            !e.requestOptions.path.contains('/login')) {
          ref.read(authProvider.notifier).logout();
        }
        return handler.next(e);
      },
    ),
  );

  dio.interceptors.add(SafeRetryInterceptor(dio: dio));

  if (kDebugMode) {
    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        compact: false,
      ),
    );
  }

  return dio;
});
