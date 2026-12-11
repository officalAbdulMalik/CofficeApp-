/// The three sign-in steps from the design (section 8, screen 2).
sealed class SignInState {
  const SignInState();
}

final class SignInPhone extends SignInState {
  const SignInPhone({this.isSending = false, this.hasError = false});

  final bool isSending;

  /// The number was not accepted; shown under the field.
  final bool hasError;
}

final class SignInCode extends SignInState {
  const SignInCode({
    required this.phone,
    required this.resendIn,
    this.isVerifying = false,
    this.hasError = false,
  });

  /// National number without the country code, e.g. "3001234567".
  final String phone;
  final Duration resendIn;
  final bool isVerifying;

  /// Wrong code; the boxes clear and a message shows.
  final bool hasError;

  SignInCode copyWith({
    Duration? resendIn,
    bool? isVerifying,
    bool? hasError,
  }) => SignInCode(
    phone: phone,
    resendIn: resendIn ?? this.resendIn,
    isVerifying: isVerifying ?? this.isVerifying,
    hasError: hasError ?? this.hasError,
  );
}

final class SignInProfile extends SignInState {
  const SignInProfile({this.isSaving = false});

  final bool isSaving;
}

/// Signed in; the router takes over.
final class SignInDone extends SignInState {
  const SignInDone();
}
