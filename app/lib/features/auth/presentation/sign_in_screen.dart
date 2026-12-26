import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_config.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/open_link.dart';
import '../../../core/widgets/pinned_action_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../domain/sign_in_state.dart';
import 'sign_in_controller.dart';
import 'widgets/code_step.dart';
import 'widgets/phone_step.dart';
import 'widgets/profile_step.dart';

/// Phone → 4-digit code → name and optional birthday. Guests may browse
/// instead (section 8, screen 2).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _invite = TextEditingController();
  DateTime? _birthday;

  @override
  void initState() {
    super.initState();
    for (final c in [_phone, _code, _name]) {
      c.addListener(_rebuild);
    }
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    for (final c in [_phone, _code, _name, _invite]) {
      c.dispose();
    }
    super.dispose();
  }

  SignInController get _controller =>
      ref.read(signInControllerProvider.notifier);

  void _onBack(SignInState state) {
    if (state is SignInPhone) {
      if (context.canPop()) return context.pop();
      // Opened from a tab, so there is nothing to pop: go back there.
      final from = GoRouterState.of(context).uri.queryParameters['from'];
      final isOpenToGuests =
          from != null && AppRoutes.match(from)?.access == RouteAccess.customer;
      return context.go(isOpenToGuests ? from : AppRoutes.home.path);
    }
    _code.clear();
    _controller.restart();
  }

  (Widget, String, VoidCallback?, bool) _profileStep(
    bool isSaving, [
    Object? error,
  ]) => (
    ProfileStep(
      nameController: _name,
      inviteController: _invite,
      error: error,
      birthday: _birthday,
      onBirthdayChanged: (d) => setState(() => _birthday = d),
    ),
    context.l10n.signInStartOrdering,
    _name.text.trim().isEmpty
        ? null
        : () => _controller.saveProfile(
            name: _name.text,
            birthday: _birthday,
            inviteCode: _invite.text,
          ),
    isSaving,
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(signInControllerProvider);
    ref.listen(signInControllerProvider, (previous, next) {
      if (next is SignInCode && next.error != null) _code.clear();
    });
    final l10n = context.l10n;

    final (
      Widget step,
      String label,
      VoidCallback? action,
      bool busy,
    ) = switch (state) {
      SignInPhone(:final isSending, :final error) => (
        PhoneStep(controller: _phone, error: error),
        l10n.signInSendCode,
        SignInController.isValidPhone(_phone.text)
            ? () => _controller.sendCode(_phone.text)
            : null,
        isSending,
      ),
      SignInCode() => (
        CodeStep(
          state: state,
          controller: _code,
          onCompleted: _controller.verify,
          onResend: _controller.resend,
        ),
        l10n.signInVerify,
        _code.text.length == SignInController.codeLength
            ? () => _controller.verify(_code.text)
            : null,
        state.isVerifying,
      ),
      SignInProfile(:final isSaving, :final error) => _profileStep(
        isSaving,
        error,
      ),
      SignInDone() => _profileStep(true),
    };

    return Scaffold(
      body: SafeArea(
        child: ContentColumn(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screen.w,
                    AppSpacing.smd.h,
                    AppSpacing.screen.w,
                    AppSpacing.lg.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppBackButton(onPressed: () => _onBack(state)),
                      SizedBox(height: AppSpacing.lg.h),
                      step,
                    ],
                  ),
                ),
              ),
              PinnedActionBar(
                secondary: const _GuestFooter(),
                child: PrimaryButton(
                  label: label,
                  isLoading: busy,
                  onPressed: action,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuestFooter extends StatelessWidget {
  const _GuestFooter();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        SizedBox(height: AppSpacing.xs.h),
        TextButton(
          onPressed: () => context.goNamed(AppRoutes.home.name),
          child: Text(l10n.signInBrowseAsGuest),
        ),
        TextButton(
          onPressed: () => openLink(context, ApiConfig.siteUri('/privacy')),
          child: Text(
            l10n.signInLegal,
            textAlign: TextAlign.center,
            style: context.text.bodySmall,
          ),
        ),
      ],
    );
  }
}
