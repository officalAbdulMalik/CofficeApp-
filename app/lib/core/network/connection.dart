import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the last request reached the server. Staff see it on the queue so
/// they know when tickets may be missing.
final isOnlineProvider = NotifierProvider<ConnectionStatus, bool>(
  ConnectionStatus.new,
);

class ConnectionStatus extends Notifier<bool> {
  @override
  bool build() => true;

  void report({required bool isOnline}) {
    if (state != isOnline) state = isOnline;
  }
}

/// Reports reachability after every request. Any HTTP answer counts as
/// online, even an error status.
class ConnectionInterceptor extends Interceptor {
  ConnectionInterceptor(this.report);

  final void Function({required bool isOnline}) report;

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    report(isOnline: true);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.type != DioExceptionType.cancel) {
      report(isOnline: err.response != null);
    }
    handler.next(err);
  }
}
