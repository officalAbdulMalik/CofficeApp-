import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/customer_profile.dart';

/// Profile, preferences and account deletion (section 7 `PATCH /me`,
/// `DELETE /me`).
abstract interface class AccountRepository {
  Future<CustomerProfile> fetchProfile();

  Future<CustomerProfile> updateProfile({String? name, DateTime? birthday});

  Future<CustomerProfile> setOrderNotifications({required bool isOn});

  /// Soft-deletes now; personal data is purged within 30 days (section 6.9).
  Future<void> deleteAccount();
}

final class SampleAccountRepository implements AccountRepository {
  CustomerProfile _profile = const CustomerProfile(
    name: 'Sara Khan',
    phone: '+92 300 1234567',
    paymentLabel: 'Visa ···· 4417',
  );

  @override
  Future<CustomerProfile> fetchProfile() async => _profile;

  @override
  Future<CustomerProfile> updateProfile({
    String? name,
    DateTime? birthday,
  }) async => _profile = _profile.copyWith(name: name, birthday: birthday);

  @override
  Future<CustomerProfile> setOrderNotifications({required bool isOn}) async =>
      _profile = _profile.copyWith(isOrderNotificationsOn: isOn);

  @override
  Future<void> deleteAccount() async {}
}

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => SampleAccountRepository(),
);
