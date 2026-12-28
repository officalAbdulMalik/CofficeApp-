import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../rewards/presentation/rewards_providers.dart';
import '../cart_controller.dart';

/// Switch that spends a free drink on this cart. Hidden without a reward.
class CartRewardCard extends ConsumerWidget {
  const CartRewardCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reward = ref.watch(rewardsSummaryProvider).value?.rewards.firstOrNull;
    if (reward == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.smd.h),
      child: BrewCard(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: ref.watch(cartControllerProvider.select((c) => c.hasReward)),
          onChanged: (isOn) =>
              ref.read(cartControllerProvider.notifier).setReward(isUsed: isOn),
          title: Text(
            context.l10n.cartUseReward,
            style: context.text.titleSmall,
          ),
          subtitle: Text(reward.title, style: context.text.bodySmall),
        ),
      ),
    );
  }
}
