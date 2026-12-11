import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../account/data/account_repository.dart';
import '../data/auth_repository.dart';
import '../domain/sign_in_state.dart';

final signInControllerProvider =
    NotifierProvider.autoDispose<SignInController, SignInState>(
      SignInController.new,
    );

/// Phone → code → name (section 8, screen 2).
class SignInController extends Notifier<SignInState> {
  static const resendAfter = Duration(seconds: 30);
  static const phoneDigits = 10;
  static const codeLength = 4;

  Timer? _resendTimer;
  VerifiedUser? _pending;

  @override
  SignInState build() {
    ref.onDispose(() => _resendTimer?.cancel());
    return const SignInPhone();
  }

  static String digitsOnly(String raw) => raw.replaceAll(RegExp(r'\D'), '');

  static bool isValidPhone(String raw) => digitsOnly(raw).length == phoneDigits;

  Future<void> sendCode(String rawPhone) async {
    final phone = digitsOnly(rawPhone);
    if (phone.length != phoneDigits) {
      state = const SignInPhone(hasError: true);
      return;
    }
    state = const SignInPhone(isSending: true);
    await ref.read(authRepositoryProvider).requestCode(phone);
    if (!ref.mounted) return;
    state = SignInCode(phone: phone, resendIn: resendAfter);
    _startResendCountdown();
  }

  Future<void> resend() async {
    final current = state;
    if (current is! SignInCode || current.resendIn > Duration.zero) return;
    await ref.read(authRepositoryProvider).requestCode(current.phone);
    if (!ref.mounted) return;
    state = current.copyWith(resendIn: resendAfter, hasError: false);
    _startResendCountdown();
  }

  Future<void> verify(String code) async {
    final current = state;
    if (current is! SignInCode || current.isVerifying) return;
    state = current.copyWith(isVerifying: true, hasError: false);
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .verifyCode(current.phone, code);
      if (!ref.mounted) return;
      _resendTimer?.cancel();
      if (user.isNewUser) {
        _pending = user;
        state = const SignInProfile();
      } else {
        await _complete(user.session, user.token);
      }
    } on InvalidCodeException {
      if (!ref.mounted) return;
      final latest = state;
      if (latest is SignInCode) {
        state = latest.copyWith(isVerifying: false, hasError: true);
      }
    }
  }

  Future<void> saveProfile({required String name, DateTime? birthday}) async {
    final user = _pending;
    final trimmed = name.trim();
    if (user == null || trimmed.isEmpty) return;
    state = const SignInProfile(isSaving: true);
    await ref
        .read(accountRepositoryProvider)
        .updateProfile(name: trimmed, birthday: birthday);
    final session = Session(
      userId: user.session.userId,
      displayName: trimmed,
      role: user.session.role,
    );
    await _complete(session, user.token);
  }

  /// Back from the code or name step to the phone step.
  void restart() {
    _resendTimer?.cancel();
    _pending = null;
    state = const SignInPhone();
  }

  Future<void> _complete(Session session, String token) async {
    await ref
        .read(sessionControllerProvider.notifier)
        .signIn(session, token: token);
    if (ref.mounted) state = const SignInDone();
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final current = state;
      if (current is! SignInCode) {
        timer.cancel();
        return;
      }
      final next = current.resendIn - const Duration(seconds: 1);
      state = current.copyWith(
        resendIn: next.isNegative ? Duration.zero : next,
      );
      if (next <= Duration.zero) timer.cancel();
    });
  }
}
