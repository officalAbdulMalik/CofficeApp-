import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/session_controller.dart';
import '../../../../core/brand/brand_config.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../../core/widgets/stamp_bar.dart';
import '../../../rewards/presentation/rewards_providers.dart';

/// "7 of 10 stamps" with a bar; opens Rewards. Guests get a sign-in prompt.
class StampsCard extends ConsumerWidget {
  const StampsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(brandConfigProvider).features.hasRewards) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final isSignedIn = ref.watch(sessionControllerProvider) != null;
    if (!isSignedIn) {
      return BrewCard(
        onTap: () => context.goNamed(
          AppRoutes.signIn.name,
          queryParameters: {'from': AppRoutes.home.path},
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(l10n.homeGuestStamps, style: context.text.titleSmall),
            ),
            SizedBox(width: AppSpacing.smd.w),
            Text(
              l10n.ordersSignIn,
              style: context.text.labelLarge?.copyWith(
                color: context.colors.accentText,
              ),
            ),
          ],
        ),
      );
    }
    final summary = ref.watch(rewardsSummaryProvider).value;
    if (summary == null) return const SizedBox.shrink();
    final progress = l10n.homeStampsProgress(summary.stamps, summary.goal);
    return BrewCard(
      onTap: () => context.pushNamed(AppRoutes.rewards.name),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(progress, style: context.text.titleSmall)),
              Text(
                l10n.homeSeeRewards,
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.accentText,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm.h),
          StampBar(
            stamps: summary.stamps,
            goal: summary.goal,
            semanticLabel: progress,
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            l10n.homeStampsToGo(summary.stampsToGo),
            style: context.text.bodySmall,
          ),
        ],
      ),
    );
  }
}
