import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/app_role.dart';
import '../../../core/auth/session.dart';

/// Wrong or expired one-time code.
final class InvalidCodeException implements Exception {
  const InvalidCodeException();
}

/// Result of a successful code check (`POST /auth/otp/verify`).
typedef VerifiedUser = ({Session session, String token, bool isNewUser});

abstract interface class AuthRepository {
  /// Sends a 4-digit code (`POST /auth/otp/request`).
  Future<void> requestCode(String phone);

  /// Throws [InvalidCodeException] for a wrong code.
  Future<VerifiedUser> verifyCode(String phone, String code);
}

/// Dev sign-in, matching ADR-011's `LogOtpSender`: the code is always 1234.
/// The staff demo number opens the bar tablet.
final class SampleAuthRepository implements AuthRepository {
  const SampleAuthRepository();

  static const devCode = '1234';

  /// Sara, the seeded customer; skips the name step.
  static const customerPhone = '3001234567';

  /// Nida, a barista; lands on the staff queue.
  static const staffPhone = '3000000000';

  @override
  Future<void> requestCode(String phone) async {}

  @override
  Future<VerifiedUser> verifyCode(String phone, String code) async {
    if (code != devCode) throw const InvalidCodeException();
    if (phone == staffPhone) {
      return (
        session: const Session(
          userId: 2,
          displayName: 'Nida',
          role: AppRole.staff,
        ),
        token: 'dev-staff',
        isNewUser: false,
      );
    }
    return (
      session: const Session(
        userId: 1,
        displayName: 'Sara',
        role: AppRole.customer,
      ),
      token: 'dev-customer',
      isNewUser: phone != customerPhone,
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => const SampleAuthRepository(),
);
