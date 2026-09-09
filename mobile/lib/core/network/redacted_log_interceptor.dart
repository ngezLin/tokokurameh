import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class RedactedLogInterceptor extends Interceptor {
  final bool verbose;

  static const _sensitiveHeaders = [
    'authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
  ];
  static const _sensitiveBodyKeys = [
    'password',
    'token',
    'refresh_token',
    'secret',
    'payment',
    'card_number',
    'cvv',
  ];

  RedactedLogInterceptor({this.verbose = false});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint('--> ${options.method.toUpperCase()} ${options.path}');

    if (verbose) {
      final headers = Map<String, dynamic>.from(options.headers);
      _redactMap(headers, _sensitiveHeaders);
      debugPrint('Headers: $headers');

      if (options.data != null) {
        final data = _redactData(options.data);
        debugPrint('Body: $data');
      }
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint('<-- ${response.statusCode} ${response.requestOptions.path}');

    if (verbose) {
      if (response.data != null) {
        final data = _redactData(response.data);
        debugPrint('Response Body: $data');
      }
    }

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint(
      '<-- Error ${err.type} ${err.response?.statusCode ?? ''} ${err.requestOptions.path}',
    );
    handler.next(err);
  }

  dynamic _redactData(dynamic data) {
    if (data is Map) {
      final copy = Map<String, dynamic>.from(data);
      _redactMap(copy, _sensitiveBodyKeys);
      return copy;
    } else if (data is List) {
      return data.map((e) => _redactData(e)).toList();
    } else if (data is FormData) {
      return '[FormData]';
    }
    return data;
  }

  void _redactMap(Map<String, dynamic> map, List<String> sensitiveKeys) {
    for (final key in map.keys) {
      if (sensitiveKeys.contains(key.toLowerCase())) {
        map[key] = '[REDACTED]';
      } else if (map[key] is Map) {
        map[key] = _redactData(map[key]);
      } else if (map[key] is List) {
        map[key] = _redactData(map[key]);
      }
    }
  }
}
