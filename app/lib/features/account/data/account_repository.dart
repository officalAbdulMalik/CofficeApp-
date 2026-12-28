import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/customer_profile.dart';
import 'api_account_repository.dart';

/// Profile, preferences, help and account deletion (section 7 `PATCH /me`,
/// `DELETE /me`).
abstract interface class AccountRepository {
  Future<CustomerProfile> fetchProfile();

  /// Changes only what is given. [inviteCode] is a friend's code and throws
  /// a `ValidationException` on `referral_code` when it is wrong.
  Future<CustomerProfile> updateProfile({
    String? name,
    DateTime? birthday,
    int? favouriteBranchId,
    bool? isOrderNotificationsOn,
    String? inviteCode,
  });

  /// Sends a message to the café, about [orderId] when given.
  Future<void> sendMessage(String message, {int? orderId});

  /// Soft-deletes now; personal data is purged within 30 days (section 6.9).
  Future<void> deleteAccount();
}

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => ApiAccountRepository(ref.watch(apiClientProvider)),
);
