import 'package:brewline_app/core/network/debug_log_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  test('logs method, path and status but no query, headers or body', () async {
    final lines = <String>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = FakeHttpAdapter([
        const FakeReply(200, {'token': 'abc'}),
        const FakeReply(422, {'phone': '+923001234567'}),
      ])
      ..interceptors.add(DebugLogInterceptor(log: lines.add));

    await dio.post<Object?>(
      '/auth/otp/verify?phone=+923001234567',
      data: {'code': '1234'},
      options: Options(headers: {'Authorization': 'Bearer abc'}),
    );
    await expectLater(
      dio.get<Object?>('/me'),
      throwsA(isA<DioException>()),
    );

    expect(lines, ['200 POST /auth/otp/verify', '422 GET /me']);
  });
}
