import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../../../core/network/api_call.dart';
import '../domain/customer_profile.dart';
import 'account_repository.dart';

final class ApiAccountRepository implements AccountRepository {
  const ApiAccountRepository(this._dio);

  final Dio _dio;

  @override
  Future<CustomerProfile> fetchProfile() => apiCall(() async {
    final response = await _dio.get<Map<String, Object?>>('/me');
    return _profile(response);
  });

  @override
  Future<CustomerProfile> updateProfile({
    String? name,
    DateTime? birthday,
    int? favouriteBranchId,
    bool? isOrderNotificationsOn,
    String? inviteCode,
  }) => apiCall(() async {
    final response = await _dio.patch<Map<String, Object?>>(
      '/me',
      data: {
        'name': ?name,
        if (birthday != null)
          'birthday': DateFormat('yyyy-MM-dd', 'en').format(birthday),
        'favourite_branch_id': ?favouriteBranchId,
        'order_notifications': ?isOrderNotificationsOn,
        'referral_code': ?inviteCode,
      },
    );
    return _profile(response);
  });

  @override
  Future<void> sendMessage(String message, {int? orderId}) => apiCall(
    () => _dio.post<Object?>(
      '/me/support',
      data: {'message': message, 'order_id': ?orderId},
    ),
  );

  @override
  Future<void> deleteAccount() =>
      apiCall(() => _dio.delete<Object?>('/me', data: {'confirm': true}));

  static CustomerProfile _profile(Response<Map<String, Object?>> response) =>
      CustomerProfile.fromJson(response.data!['user']! as Map<String, Object?>);
}
