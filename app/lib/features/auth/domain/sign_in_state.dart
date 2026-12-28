/// The three sign-in steps from the design (section 8, screen 2). An `error`
/// is whatever the last attempt threw; the screen turns it into words.
sealed class SignInState {
  const SignInState();
}

/// The phone number isn't a full mobile number.
final class InvalidPhoneException implements Exception {
  const InvalidPhoneException();
}

final class SignInPhone extends SignInState {
  const SignInPhone({this.isSending = false, this.error});

  final bool isSending;
  final Object? error;
}

final class SignInCode extends SignInState {
  const SignInCode({
    required this.phone,
    required this.resendIn,
    this.isVerifying = false,
    this.error,
  });

  /// National number without the country code, e.g. "3001234567".
  final String phone;
  final Duration resendIn;
  final bool isVerifying;

  /// The code didn't work; the boxes clear and a message shows.
  final Object? error;

  /// Same step a second later.
  SignInCode countDown(Duration resendIn) => SignInCode(
    phone: phone,
    resendIn: resendIn,
    isVerifying: isVerifying,
    error: error,
  );
}

final class SignInProfile extends SignInState {
  const SignInProfile({this.isSaving = false, this.error});

  final bool isSaving;
  final Object? error;
}

/// Signed in; the router takes over.
final class SignInDone extends SignInState {
  const SignInDone();
}
