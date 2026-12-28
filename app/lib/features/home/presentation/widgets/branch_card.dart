import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../branches/presentation/branch_providers.dart';
import '../../../branches/presentation/widgets/branch_picker_sheet.dart';
import '../../../branches/presentation/widgets/branch_status_text.dart';

/// Selected branch with its open state and wait; tap to switch branch.
class BranchCard extends ConsumerWidget {
  const BranchCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branch = ref.watch(selectedBranchProvider);
    if (branch == null) {
      return ref.watch(branchesProvider).hasError
          ? ErrorState(onRetry: () => ref.invalidate(branchesProvider))
          : const LoadingSkeleton(itemCount: 1);
    }
    final l10n = context.l10n;
    final c = context.colors;
    final isOpen = branch.isTakingAppOrders;
    return BrewCard(
      onTap: () => _pick(context, ref),
      child: Row(
        children: [
          Container(
            width: AppSizes.statusDot.r,
            height: AppSizes.statusDot.r,
            decoration: BoxDecoration(
              color: isOpen ? c.success : c.danger,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: AppSpacing.smd.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(branch.fullName, style: context.text.titleSmall),
                Text(branch.statusText(l10n), style: context.text.bodySmall),
              ],
            ),
          ),
          Text(
            l10n.cartChange,
            style: context.text.labelLarge?.copyWith(color: c.accentText),
          ),
        ],
      ),
    );
  }

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final picked = await BranchPickerSheet.show(context);
    if (picked != null) {
      ref.read(selectedBranchIdProvider.notifier).select(picked);
    }
  }
}
