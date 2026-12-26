import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/brew_card.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/pinned_action_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/state_icon_tile.dart';
import '../../cart/presentation/cart_controller.dart';
import '../../rewards/presentation/rewards_providers.dart';
import '../data/account_repository.dart';

/// What will be lost, a required checkbox, a red button that stays disabled
/// until it's ticked, and "Keep my account" (section 8, screen 12).
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  bool _understood = false;
  bool _isDeleting = false;

  Future<void> _delete() async {
    setState(() => _isDeleting = true);
    try {
      await ref.read(accountRepositoryProvider).deleteAccount();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      return showError(context, error);
    }
    if (!mounted) return;
    ref.read(cartControllerProvider.notifier).clear();
    // Signing out sends the router back to the guest screens.
    await ref.read(sessionControllerProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final rewards = ref.watch(rewardsSummaryProvider).value;
    final losses = [
      if (rewards != null)
        l10n.deleteLoseStamps(rewards.stamps, rewards.rewards.length),
      l10n.deleteLoseHistory,
      l10n.deleteLoseCards,
    ];
    return Scaffold(
      body: SafeArea(
        child: ContentColumn(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screen.w,
                    AppSpacing.smd.h,
                    AppSpacing.screen.w,
                    AppSpacing.lg.h,
                  ),
                  children: [
                    const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AppBackButton(),
                    ),
                    SizedBox(height: AppSpacing.lg.h),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: StateIconTile(
                        icon: Icons.delete_outline_rounded,
                        background: c.dangerSoft,
                        foreground: c.danger,
                      ),
                    ),
                    SizedBox(height: AppSpacing.md.h),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.deleteTitle,
                        style: context.text.displaySmall,
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm.h),
                    Text(
                      l10n.deleteBody,
                      style: context.text.bodyMedium?.copyWith(
                        color: c.inkMuted,
                      ),
                    ),
                    SizedBox(height: AppSpacing.md.h),
                    BrewCard(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md.w,
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < losses.length; i++)
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.smd.h,
                              ),
                              decoration: BoxDecoration(
                                border: i == losses.length - 1
                                    ? null
                                    : Border(
                                        bottom: BorderSide(color: c.divider),
                                      ),
                              ),
                              child: Text(
                                losses[i],
                                style: context.text.bodyMedium,
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.md.h),
                    Text(l10n.deletePurgeNote, style: context.text.bodySmall),
                    SizedBox(height: AppSpacing.sm.h),
                    CheckboxListTile(
                      value: _understood,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      onChanged: (v) =>
                          setState(() => _understood = v ?? false),
                      title: Text(
                        l10n.deleteConfirmCheckbox,
                        style: context.text.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              PinnedActionBar(
                secondary: Padding(
                  padding: EdgeInsets.only(top: AppSpacing.smd.h),
                  child: SecondaryButton(
                    label: l10n.deleteKeep,
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ),
                child: PrimaryButton(
                  label: l10n.deleteConfirm,
                  tone: PrimaryButtonTone.danger,
                  isLoading: _isDeleting,
                  onPressed: _understood ? _delete : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
