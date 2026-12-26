import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session_controller.dart';
import '../storage/token_store.dart';
import 'api_config.dart';
import 'auth_interceptor.dart';
import 'connection.dart';
import 'debug_log_interceptor.dart';
import 'retry_interceptor.dart';

/// The one Dio instance every repository uses (section 14.8).
final apiClientProvider = Provider<Dio>((ref) {
  final dio = createApiClient(
    baseUrl: ApiConfig.baseUrl,
    tokens: ref.watch(tokenStoreProvider),
    onUnauthorized: () =>
        ref.read(sessionControllerProvider.notifier).signOut(),
    onConnection: ref.read(isOnlineProvider.notifier).report,
  );
  ref.onDispose(dio.close);
  return dio;
});

Dio createApiClient({
  required String baseUrl,
  required TokenStore tokens,
  required Future<void> Function() onUnauthorized,
  void Function({required bool isOnline})? onConnection,
  HttpClientAdapter? adapter,
  Future<void> Function(Duration)? retryWait,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: const {'Accept': 'application/json'},
      contentType: Headers.jsonContentType,
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;

  dio.interceptors.addAll([
    AuthInterceptor(tokens: tokens, onUnauthorized: onUnauthorized),
    RetryInterceptor(dio: dio, wait: retryWait),
    if (onConnection != null) ConnectionInterceptor(onConnection),
    if (kDebugMode) DebugLogInterceptor(),
  ]);
  return dio;
}
