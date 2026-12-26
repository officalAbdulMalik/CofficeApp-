import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session.dart';
import '../../../core/network/api_client.dart';
import 'api_auth_repository.dart';

/// Wrong or expired one-time code.
final class InvalidCodeException implements Exception {
  const InvalidCodeException();
}

/// Result of a successful code check (`POST /auth/otp/verify`).
typedef VerifiedUser = ({Session session, String token, bool isNewUser});

abstract interface class AuthRepository {
  /// Sends a 4-digit code (`POST /auth/otp/request`). Staff use their PIN
  /// instead, so nothing is texted to them.
  Future<void> requestCode(String phone);

  /// Throws [InvalidCodeException] for a wrong code or PIN.
  Future<VerifiedUser> verifyCode(String phone, String code);

  /// The signed-in user as the server knows them now.
  Future<Session> fetchSession();

  /// Ends this device's session on the server.
  Future<void> signOut();
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ApiAuthRepository(ref.watch(apiClientProvider)),
);
