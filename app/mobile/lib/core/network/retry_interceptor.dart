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

    if (!_shouldRetry(err) || !_canRetry(options)) {
      return handler.next(err);
    }

    final attempt = options.extra['retry_count'] as int? ?? 0;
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
      // Reuse the original RequestOptions so headers (including the
      // idempotency key), body, query parameters, and cancellation survive.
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

  bool _canRetry(RequestOptions options) {
    final method = options.method.toUpperCase();
    if (const {'GET', 'HEAD', 'OPTIONS'}.contains(method)) {
      return true;
    }

    if (const {'POST', 'PUT', 'PATCH', 'DELETE'}.contains(method)) {
      final idempotencyKey =
          options.headers['X-Idempotency-Key'] ??
          options.headers['x-idempotency-key'];
      return idempotencyKey != null &&
          idempotencyKey.toString().trim().isNotEmpty;
    }

    return false;
  }

  Duration _getDelay(int attempt) {
    final baseMilliseconds = baseDelay.inMilliseconds;
    final jitter = baseMilliseconds > 0
        ? Random().nextInt(baseMilliseconds)
        : 0;
    final exponentialDelay = baseMilliseconds * pow(2, attempt) + jitter;
    final totalMillis = min(
      exponentialDelay.toInt(),
      const Duration(seconds: 30).inMilliseconds,
    );
    return Duration(milliseconds: totalMillis);
  }
}
