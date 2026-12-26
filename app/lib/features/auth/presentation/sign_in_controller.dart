import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_store.dart';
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
  late TokenStore _tokens;

  @override
  SignInState build() {
    _tokens = ref.watch(tokenStoreProvider);
    ref.onDispose(() {
      _resendTimer?.cancel();
      _forgetPending();
    });
    return const SignInPhone();
  }

  /// The number without spaces or the leading 0 people type at home.
  static String digitsOnly(String raw) =>
      raw.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp('^0'), '');

  static bool isValidPhone(String raw) => digitsOnly(raw).length == phoneDigits;

  Future<void> sendCode(String rawPhone) async {
    final phone = digitsOnly(rawPhone);
    if (phone.length != phoneDigits) {
      state = const SignInPhone(error: InvalidPhoneException());
      return;
    }
    state = const SignInPhone(isSending: true);
    try {
      await ref.read(authRepositoryProvider).requestCode(phone);
    } on ValidationException {
      if (ref.mounted) {
        state = const SignInPhone(error: InvalidPhoneException());
      }
      return;
    } on ApiException catch (error) {
      if (ref.mounted) state = SignInPhone(error: error);
      return;
    }
    if (!ref.mounted) return;
    state = SignInCode(phone: phone, resendIn: resendAfter);
    _startResendCountdown();
  }

  Future<void> resend() async {
    final current = state;
    if (current is! SignInCode || current.resendIn > Duration.zero) return;
    // Counting starts at once, so a second tap can't send a second text.
    state = SignInCode(phone: current.phone, resendIn: resendAfter);
    _startResendCountdown();
    try {
      await ref.read(authRepositoryProvider).requestCode(current.phone);
    } on ApiException catch (error) {
      if (ref.mounted && state is SignInCode) {
        _resendTimer?.cancel();
        state = SignInCode(
          phone: current.phone,
          resendIn: Duration.zero,
          error: error,
        );
      }
    }
  }

  Future<void> verify(String code) async {
    final current = state;
    if (current is! SignInCode || current.isVerifying) return;
    state = SignInCode(
      phone: current.phone,
      resendIn: current.resendIn,
      isVerifying: true,
    );
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .verifyCode(current.phone, code);
      if (!ref.mounted) return;
      _resendTimer?.cancel();
      if (user.isNewUser) {
        // Saving the name needs the token, but the router must not leave
        // this screen until there is a name.
        await _tokens.write(user.token);
        _pending = user;
        if (ref.mounted) state = const SignInProfile();
      } else {
        await _complete(user.session, user.token);
      }
    } on Exception catch (error) {
      if (!ref.mounted) return;
      final latest = state;
      if (latest is SignInCode) {
        state = SignInCode(
          phone: latest.phone,
          resendIn: latest.resendIn,
          error: error,
        );
      }
    }
  }

  Future<void> saveProfile({
    required String name,
    DateTime? birthday,
    String inviteCode = '',
  }) async {
    final user = _pending;
    final trimmed = name.trim();
    if (user == null || trimmed.isEmpty) return;
    state = const SignInProfile(isSaving: true);
    try {
      final invite = inviteCode.trim();
      await ref
          .read(accountRepositoryProvider)
          .updateProfile(
            name: trimmed,
            birthday: birthday,
            inviteCode: invite.isEmpty ? null : invite,
          );
    } on UnauthorizedException {
      if (ref.mounted) restart();
      return;
    } on ApiException catch (error) {
      if (ref.mounted) state = SignInProfile(error: error);
      return;
    }
    if (!ref.mounted) return;
    _pending = null;
    await _complete(user.session.renamed(trimmed), user.token);
  }

  /// Back from the code or name step to the phone step.
  void restart() {
    _resendTimer?.cancel();
    _forgetPending();
    state = const SignInPhone();
  }

  /// Leaving before giving a name must not leave a token behind.
  void _forgetPending() {
    if (_pending == null) return;
    _pending = null;
    unawaited(_tokens.clear());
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
      state = current.countDown(next.isNegative ? Duration.zero : next);
      if (next <= Duration.zero) timer.cancel();
    });
  }
}
