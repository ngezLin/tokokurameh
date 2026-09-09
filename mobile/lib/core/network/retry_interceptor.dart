import 'dart:async';
import 'dart:math';
import 'package:dio/dio.dart';

class SafeRetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries;
  final Duration baseDelay;

  SafeRetryInterceptor({
    required this.dio,
    this.maxRetries = 3,
    this.baseDelay = const Duration(seconds: 1),
  });

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final cancelToken = options.cancelToken;

    if (cancelToken != null && cancelToken.isCancelled) {
      return handler.next(err);
    }

    if (!_shouldRetry(err) || !_isIdempotent(options)) {
      return handler.next(err);
    }

    final attempt = options.extra['retry_count'] ?? 0;
    if (attempt >= maxRetries) {
      return handler.next(err);
    }

    options.extra['retry_count'] = attempt + 1;

    Duration delay = _getDelay(attempt);

    if (err.response?.statusCode == 429) {
      final retryAfter = err.response?.headers.value('retry-after');
      if (retryAfter != null) {
        final seconds = int.tryParse(retryAfter);
        if (seconds != null) {
          delay = Duration(seconds: seconds);
        }
      }
    }

    await Future.delayed(delay);

    if (cancelToken != null && cancelToken.isCancelled) {
      return handler.next(err);
    }

    try {
      final response = await dio.fetch(options);
      return handler.resolve(response);
    } on DioException catch (e) {
      return handler.next(e);
    } catch (e) {
      final dioError = DioException(
        requestOptions: options,
        error: e,
        type: DioExceptionType.unknown,
      );
      return handler.next(dioError);
    }
  }

  bool _shouldRetry(DioException err) {
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError) {
      return true;
    }

    final statusCode = err.response?.statusCode;
    if (statusCode != null) {
      if (statusCode >= 500) return true;
      if (statusCode == 429) return true;
    }

    return false;
  }

  bool _isIdempotent(RequestOptions options) {
    final method = options.method.toUpperCase();
    if (['GET', 'HEAD', 'OPTIONS', 'DELETE'].contains(method)) {
      return true;
    }

    if (['POST', 'PUT', 'PATCH'].contains(method)) {
      final idempotencyKey =
          options.headers['X-Idempotency-Key'] ??
          options.headers['x-idempotency-key'];
      if (idempotencyKey != null && idempotencyKey.toString().isNotEmpty) {
        return true;
      }
    }

    return false;
  }

  Duration _getDelay(int attempt) {
    final jitter = Random().nextInt(
      baseDelay.inMilliseconds > 0 ? baseDelay.inMilliseconds : 1000,
    );
    final exponentialDelay =
        baseDelay.inMilliseconds * pow(2, attempt) + jitter;
    final totalMillis = min(
      exponentialDelay.toInt(),
      const Duration(seconds: 30).inMilliseconds,
    );
    return Duration(milliseconds: totalMillis);
  }
}
