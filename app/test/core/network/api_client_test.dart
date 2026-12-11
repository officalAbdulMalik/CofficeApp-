import 'package:brewline_app/core/network/api_client.dart';
import 'package:brewline_app/core/network/api_config.dart';
import 'package:brewline_app/core/network/retry_interceptor.dart';
import 'package:brewline_app/core/storage/in_memory_token_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  late List<Duration> waits;
  late int unauthorizedCalls;

  Dio client(FakeHttpAdapter adapter, {String? token}) => createApiClient(
    baseUrl: 'https://api.test/api/v1',
    tokens: InMemoryTokenStore(token),
    onUnauthorized: () async => unauthorizedCalls++,
    adapter: adapter,
    retryWait: (delay) async => waits.add(delay),
  );

  setUp(() {
    waits = [];
    unauthorizedCalls = 0;
  });

  test('uses 30 s timeouts and asks for JSON', () {
    final dio = client(FakeHttpAdapter([]));
    expect(dio.options.connectTimeout, ApiConfig.connectTimeout);
    expect(dio.options.receiveTimeout, ApiConfig.receiveTimeout);
    expect(ApiConfig.connectTimeout, const Duration(seconds: 30));
    expect(dio.options.headers['Accept'], 'application/json');
  });

  group('auth', () {
    test('sends the bearer token when signed in', () async {
      final adapter = FakeHttpAdapter([const FakeReply(200)]);
      await client(adapter, token: 'abc').get<Object?>('/me/rewards');
      expect(adapter.requests.single.headers['Authorization'], 'Bearer abc');
    });

    test('sends no header for guests', () async {
      final adapter = FakeHttpAdapter([const FakeReply(200)]);
      await client(adapter).get<Object?>('/menu');
      expect(adapter.requests.single.headers, isNot(contains('Authorization')));
    });

    test('a 401 with a token ends the session', () async {
      final adapter = FakeHttpAdapter([const FakeReply(401)]);
      await expectLater(
        client(adapter, token: 'old').get<Object?>('/me/rewards'),
        throwsA(isA<DioException>()),
      );
      expect(unauthorizedCalls, 1);
    });

    test('a guest 401 (wrong OTP flow) does not sign anyone out', () async {
      final adapter = FakeHttpAdapter([const FakeReply(401)]);
      await expectLater(
        client(adapter).post<Object?>('/auth/otp/verify'),
        throwsA(isA<DioException>()),
      );
      expect(unauthorizedCalls, 0);
    });
  });

  group('retry', () {
    test('GET retries transient failures with exponential backoff', () async {
      final adapter = FakeHttpAdapter([
        const FakeReply.offline(),
        const FakeReply(503),
        const FakeReply(200, {'ok': true}),
      ]);
      final response = await client(adapter).get<Object?>('/menu');

      expect(response.data, {'ok': true});
      expect(adapter.requests, hasLength(3));
      expect(waits, const [
        Duration(milliseconds: 500),
        Duration(milliseconds: 1000),
      ]);
    });

    test('gives up after three retries', () async {
      final adapter = FakeHttpAdapter(
        List.filled(4, const FakeReply(502)),
      );
      await expectLater(
        client(adapter).get<Object?>('/menu'),
        throwsA(isA<DioException>()),
      );
      expect(adapter.requests, hasLength(4));
      expect(waits.last, const Duration(seconds: 2));
    });

    test('POST without an idempotency key is never retried', () async {
      final adapter = FakeHttpAdapter([const FakeReply.offline()]);
      await expectLater(
        client(adapter).post<Object?>('/orders'),
        throwsA(isA<DioException>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('POST with an idempotency key is retried', () async {
      final adapter = FakeHttpAdapter([
        const FakeReply(504),
        const FakeReply(201, {'id': 1}),
      ]);
      final response = await client(adapter).post<Object?>(
        '/orders',
        options: Options(
          headers: {RetryInterceptor.idempotencyHeader: 'order-123'},
        ),
      );
      expect(response.statusCode, 201);
      expect(adapter.requests, hasLength(2));
      expect(
        adapter.requests.last.headers[RetryInterceptor.idempotencyHeader],
        'order-123',
      );
    });

    test('client errors are not retried', () async {
      final adapter = FakeHttpAdapter([const FakeReply(422)]);
      await expectLater(
        client(adapter).get<Object?>('/slots'),
        throwsA(isA<DioException>()),
      );
      expect(adapter.requests, hasLength(1));
    });
  });
}
