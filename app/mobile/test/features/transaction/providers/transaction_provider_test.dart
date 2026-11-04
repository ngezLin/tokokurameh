import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/core/network/dio_client.dart';
import 'package:pos_app/features/transaction/models/transaction_models.dart';
import 'package:pos_app/features/transaction/providers/transaction_provider.dart';

class _CheckoutAdapter implements HttpClientAdapter {
  final completer = Completer<ResponseBody>();
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return completer.future;
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('concurrent checkout calls submit once with one stable key', () async {
    final adapter = _CheckoutAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    const item = ItemModel(id: 1, name: 'Item', price: 10000, stock: 5);
    final notifier = container.read(transactionProvider.notifier);
    notifier.addToCart(item);
    notifier.setPaymentAmount(10000);

    final first = notifier.checkout();
    final second = notifier.checkout();
    for (var i = 0; i < 10 && adapter.requests.isEmpty; i++) {
      await Future<void>.delayed(Duration.zero);
    }

    expect(identical(first, second), isTrue);
    expect(adapter.requests, hasLength(1));
    final key = adapter.requests.single.headers['X-Idempotency-Key'];
    expect(key, isA<String>());
    expect((key as String).isNotEmpty, isTrue);
    expect(container.read(transactionProvider).isSubmitting, isTrue);

    adapter.completer.complete(
      ResponseBody.fromString(
        '{"transaction":{"id":42}}',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      ),
    );

    final results = await Future.wait([first, second]);
    expect(results.every((result) => result.success), isTrue);
    expect(results.every((result) => result.transactionId == 42), isTrue);
    expect(adapter.requests, hasLength(1));
    expect(container.read(transactionProvider).cart, isEmpty);
    expect(container.read(transactionProvider).isSubmitting, isFalse);
  });
}
