import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/core/network/retry_interceptor.dart';

class _SequenceAdapter implements HttpClientAdapter {
  static const failuresBeforeSuccess = 1;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requests.length <= failuresBeforeSuccess) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: 'offline',
      );
    }
    return ResponseBody.fromString(
      '{"ok":true}',
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _createDio(_SequenceAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  dio.interceptors.add(
    SafeRetryInterceptor(dio: dio, maxRetries: 1, baseDelay: Duration.zero),
  );
  return dio;
}

void main() {
  test('retries an eligible GET request', () async {
    final adapter = _SequenceAdapter();
    final dio = _createDio(adapter);

    final response = await dio.get('/items', queryParameters: {'page': 2});

    expect(response.statusCode, 200);
    expect(adapter.requests, hasLength(2));
    expect(adapter.requests.last.queryParameters, {'page': 2});
  });

  for (final method in ['POST', 'PUT', 'PATCH', 'DELETE']) {
    test('does not retry $method without an idempotency key', () async {
      final adapter = _SequenceAdapter();
      final dio = _createDio(adapter);

      await expectLater(
        dio.request<void>(
          '/transactions',
          data: {'value': 1},
          options: Options(method: method),
        ),
        throwsA(isA<DioException>()),
      );

      expect(adapter.requests, hasLength(1));
    });
  }

  test('retries a keyed mutation with the same key and body', () async {
    final adapter = _SequenceAdapter();
    final dio = _createDio(adapter);
    const key = 'checkout-attempt-123';
    final body = {'total': 15000};

    final response = await dio.post(
      '/transactions',
      data: body,
      options: Options(headers: {'X-Idempotency-Key': key}),
    );

    expect(response.statusCode, 200);
    expect(adapter.requests, hasLength(2));
    expect(
      adapter.requests.map((request) => request.headers['X-Idempotency-Key']),
      everyElement(key),
    );
    expect(adapter.requests.last.data, body);
  });
}
