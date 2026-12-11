import 'package:dio/dio.dart';

import 'api_exception.dart';

/// Runs a Dio call from a repository and rethrows failures as
/// [ApiException], so controllers only ever see typed errors.
Future<T> apiCall<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (error) {
    // An interceptor may already have converted the failure.
    final inner = error.error;
    if (inner is ApiException) throw inner;
    throw ApiException.fromDio(error);
  }
}
