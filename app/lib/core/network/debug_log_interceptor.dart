import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Debug-build request log: method, path and status only. Query strings,
/// headers and bodies are skipped because they can carry tokens, OTP codes
/// and phone numbers (section 14.8).
class DebugLogInterceptor extends Interceptor {
  DebugLogInterceptor({void Function(String)? log}) : _log = log ?? debugPrint;

  final void Function(String) _log;

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _log('${response.statusCode} ${_describe(response.requestOptions)}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode ?? err.type.name;
    _log('$status ${_describe(err.requestOptions)}');
    handler.next(err);
  }

  static String _describe(RequestOptions options) =>
      '${options.method} ${Uri.parse(options.path).path}';
}
