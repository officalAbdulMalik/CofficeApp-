import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../core/brand/brand_config.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/brew_card.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/screen_title_bar.dart';
import '../../../core/widgets/stamp_bar.dart';
import '../domain/rewards_summary.dart';
import 'rewards_providers.dart';

/// Stamp card, ready rewards, Coffee Pass entry and how it works
/// (section 8, screen 10).
class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(rewardsSummaryProvider);
    return Scaffold(
      body: SafeArea(
        child: ContentColumn(
          child: Column(
            children: [
              ScreenTitleBar(title: context.l10n.rewardsTitle),
              Expanded(
                child: switch (summary) {
                  AsyncData(:final value) => _Rewards(summary: value),
                  AsyncError() => ErrorState(
                    onRetry: () => ref.invalidate(rewardsSummaryProvider),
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

class _Rewards extends ConsumerWidget {
  const _Rewards({required this.summary});

  final RewardsSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final hasPass = ref.watch(brandConfigProvider).features.hasCoffeePass;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen.w,
        AppSpacing.sm.h,
        AppSpacing.screen.w,
        AppSpacing.lg.h,
      ),
      children: [
        BrewCard(
          tone: BrewCardTone.inverse,
          child: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: AppSpacing.sm.w,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: '${summary.stamps}',
                        style: AppTypography.numeric(
                          34,
                          display: true,
                        ).copyWith(color: c.onInverse),
                        children: [
                          TextSpan(
                            text: ' / ${summary.goal}',
                            style: context.text.titleMedium?.copyWith(
                              color: c.onInverseMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(l10n.rewardsStamps, style: context.text.bodySmall),
                  ],
                ),
                SizedBox(height: AppSpacing.smd.h),
                StampBar(
                  stamps: summary.stamps,
                  goal: summary.goal,
                  style: StampBarStyle.cells,
                  semanticLabel: l10n.homeStampsProgress(
                    summary.stamps,
                    summary.goal,
                  ),
                ),
                SizedBox(height: AppSpacing.smd.h),
                Text(
                  l10n.rewardsNextFree(summary.stampsToGo),
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
        ),
        for (final reward in summary.rewards) ...[
          SizedBox(height: AppSpacing.smd.h),
          _RewardCard(reward: reward),
        ],
        if (summary.rewards.isEmpty) ...[
          SizedBox(height: AppSpacing.smd.h),
          Text(l10n.rewardsEmpty, style: context.text.bodySmall),
        ],
        if (summary.inviteCode case final String code) ...[
          SizedBox(height: AppSpacing.smd.h),
          _InviteCard(code: code),
        ],
        if (hasPass) ...[
          SizedBox(height: AppSpacing.smd.h),
          const _CoffeePassCard(),
        ],
        SizedBox(height: AppSpacing.lg.h),
        Semantics(
          header: true,
          child: Text(l10n.rewardsHowItWorks, style: context.text.titleSmall),
        ),
        SizedBox(height: AppSpacing.xs.h),
        Text(
          l10n.rewardsHowStamps(summary.goal),
          style: context.text.bodySmall,
        ),
        Text(l10n.rewardsHowInvite, style: context.text.bodySmall),
      ],
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard({required this.reward});

  final Reward reward;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final expires = reward.expiresAt;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final detail = expires == null
        ? reward.detail
        : l10n.rewardsUseBefore(
            reward.detail,
            DateFormat('d MMM', locale).format(expires),
          );
    return BrewCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: AppSizes.iconSm.r,
                color: context.colors.success,
              ),
              SizedBox(width: AppSpacing.xs.w),
              Text(
                l10n.rewardsReady,
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.success,
                ),
              ),
            ],
          ),
          Text(reward.title, style: context.text.titleSmall),
          Text(detail, style: context.text.bodySmall),
        ],
      ),
    );
  }
}

/// The customer's own code to give to friends.
class _InviteCard extends StatelessWidget {
  const _InviteCard({required this.code});

  final String code;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    showMessage(context, context.l10n.rewardsInviteCopied);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BrewCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.rewardsInviteTitle, style: context.text.bodySmall),
                Text(code, style: context.text.titleLarge),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.rewardsInviteCopy,
            onPressed: () => _copy(context),
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
    );
  }
}

class _CoffeePassCard extends StatelessWidget {
  const _CoffeePassCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BrewCard(
      tone: BrewCardTone.feature,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.rewardsCoffeePass, style: context.text.headlineSmall),
          SizedBox(height: AppSpacing.xs.h),
          Text(l10n.rewardsCoffeePassBody, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}
