import 'package:dio/dio.dart';

import '../../../core/auth/app_role.dart';
import '../../../core/auth/session.dart';
import '../../../core/network/api_call.dart';
import '../../../core/network/api_exception.dart';
import 'auth_repository.dart';

final class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._dio);

  final Dio _dio;

  @override
  Future<void> requestCode(String phone) => apiCall(
    () => _dio.post<Object?>('/auth/otp/request', data: {'phone': phone}),
  );

  @override
  Future<VerifiedUser> verifyCode(String phone, String code) async {
    try {
      return await apiCall(() async {
        final response = await _dio.post<Map<String, Object?>>(
          '/auth/otp/verify',
          data: {'phone': phone, 'code': code},
        );
        final data = response.data!;
        return (
          session: _session(data),
          token: data['token']! as String,
          isNewUser: data['is_new']! as bool,
        );
      });
    } on ValidationException {
      throw const InvalidCodeException();
    }
  }

  @override
  Future<Session> fetchSession() => apiCall(() async {
    final response = await _dio.get<Map<String, Object?>>('/me');
    return _session(response.data!);
  });

  @override
  Future<void> signOut() => apiCall(() => _dio.post<Object?>('/auth/logout'));

  static Session _session(Map<String, Object?> data) {
    final user = data['user']! as Map<String, Object?>;
    final role = AppRole.fromApi(user['role'] as String?);
    return Session(
      userId: user['id']! as int,
      displayName: user['name']! as String,
      role: role,
      branchId:
          user[role == AppRole.customer ? 'favourite_branch_id' : 'branch_id']
              as int?,
    );
  }
}
