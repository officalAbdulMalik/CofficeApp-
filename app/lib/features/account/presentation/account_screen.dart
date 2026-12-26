import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/api_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/confirm_sheet.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/open_link.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../auth/presentation/session_actions.dart';
import '../../branches/presentation/branch_providers.dart';
import '../../branches/presentation/widgets/branch_picker_sheet.dart';
import '../../rewards/presentation/rewards_providers.dart';
import '../data/account_repository.dart';
import '../domain/customer_profile.dart';
import 'account_actions.dart';
import 'account_providers.dart';
import 'widgets/profile_card.dart';
import 'widgets/settings_group.dart';

/// Profile, rewards, payment, branch, notifications, help, privacy, log out
/// and delete account (section 8, screen 11).
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isSignedIn = ref.watch(sessionControllerProvider) != null;
    final profile = ref.watch(customerProfileProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ContentColumn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screen.w,
                  AppSpacing.md.h,
                  AppSpacing.screen.w,
                  AppSpacing.sm.h,
                ),
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.navAccount,
                    style: context.text.displayMedium,
                  ),
                ),
              ),
              Expanded(
                child: !isSignedIn
                    ? EmptyState(
                        icon: Icons.person_outline_rounded,
                        title: l10n.accountGuestTitle,
                        message: l10n.accountGuestMessage,
                        actionLabel: l10n.ordersSignIn,
                        onAction: () => context.goNamed(
                          AppRoutes.signIn.name,
                          queryParameters: {'from': AppRoutes.account.path},
                        ),
                      )
                    : switch (profile) {
                        AsyncData(:final value) => _AccountBody(profile: value),
                        AsyncError() => ErrorState(
                          onRetry: () =>
                              ref.invalidate(customerProfileProvider),
                        ),
                        _ => Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.screen.w,
                          ),
                          child: const LoadingSkeleton(),
                        ),
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountBody extends ConsumerWidget {
  const _AccountBody({required this.profile});

  final CustomerProfile profile;

  Future<void> _logOut(BuildContext context) async {
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context);
    final confirmed = await ConfirmSheet.show(
      context,
      title: l10n.accountLogOutTitle,
      message: l10n.accountLogOutMessage,
      confirmLabel: l10n.accountLogOut,
    );
    if (confirmed) await logOut(container);
  }

  Future<void> _setNotifications(
    BuildContext context,
    WidgetRef ref,
    bool isOn,
  ) async {
    try {
      await ref.read(orderNotificationsProvider.notifier).save(isOn: isOn);
    } on ApiException catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  /// The branch every visit starts at, on this phone and any other.
  Future<void> _pickBranch(BuildContext context, WidgetRef ref) async {
    final picked = await BranchPickerSheet.show(context);
    if (picked == null) return;
    ref.read(selectedBranchIdProvider.notifier).select(picked);
    try {
      await ref
          .read(accountRepositoryProvider)
          .updateProfile(favouriteBranchId: picked);
    } on ApiException catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rewards = ref.watch(rewardsSummaryProvider).value;
    final branch = ref.watch(selectedBranchProvider);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen.w,
        AppSpacing.sm.h,
        AppSpacing.screen.w,
        AppSpacing.lg.h,
      ),
      children: [
        ProfileCard(
          profile: profile,
          onEdit: () => context.pushNamed(AppRoutes.editProfile.name),
        ),
        SizedBox(height: AppSpacing.smd.h),
        SettingsGroup(
          rows: [
            SettingsRowData(
              title: l10n.accountRewards,
              subtitle: rewards == null
                  ? null
                  : l10n.accountRewardsSummary(
                      rewards.stamps,
                      rewards.rewards.length,
                    ),
              onTap: () => context.pushNamed(AppRoutes.rewards.name),
            ),
            SettingsRowData(
              title: l10n.accountPaymentMethods,
              subtitle: l10n.accountPayAtPickup,
              trailing: const SizedBox.shrink(),
            ),
            SettingsRowData(
              title: l10n.accountFavouriteBranch,
              subtitle: branch?.fullName,
              onTap: () => _pickBranch(context, ref),
            ),
            SettingsRowData(
              title: l10n.accountOrderNotifications,
              subtitle: l10n.accountOrderNotificationsHint,
              trailing: Switch(
                value:
                    ref.watch(orderNotificationsProvider) ??
                    profile.isOrderNotificationsOn,
                onChanged: (v) => _setNotifications(context, ref, v),
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.smd.h),
        SettingsGroup(
          rows: [
            SettingsRowData(
              title: l10n.accountHelp,
              onTap: () => context.pushNamed(AppRoutes.help.name),
            ),
            SettingsRowData(
              title: l10n.accountPrivacy,
              onTap: () => openLink(context, ApiConfig.siteUri('/privacy')),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.lg.h),
        SecondaryButton(
          label: l10n.accountLogOut,
          onPressed: () => _logOut(context),
        ),
        SizedBox(height: AppSpacing.sm.h),
        Center(
          child: TextButton(
            style: TextButton.styleFrom(foregroundColor: context.colors.danger),
            onPressed: () => context.pushNamed(AppRoutes.deleteAccount.name),
            child: Text(l10n.accountDelete),
          ),
        ),
      ],
    );
  }
}
