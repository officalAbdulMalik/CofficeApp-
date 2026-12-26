import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/branch.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../branches/presentation/branch_providers.dart';

/// Selected branch with its open state and wait; tap to switch branch.
class BranchCard extends ConsumerWidget {
  const BranchCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branch = ref.watch(selectedBranchProvider);
    if (branch == null) return const LoadingSkeleton(itemCount: 1);
    final l10n = context.l10n;
    final c = context.colors;
    final isOpen = branch.isOpen && branch.orderingMode != AppOrderingMode.off;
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
                Text(
                  '${branch.name} · ${branch.area}',
                  style: context.text.titleSmall,
                ),
                Text(
                  isOpen
                      ? l10n.homeBranchOpen(branch.waitMinutes)
                      : l10n.homeBranchPaused,
                  style: context.text.bodySmall,
                ),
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
    final branches = ref.read(branchesProvider).value ?? const [];
    final selected = ref.read(selectedBranchIdProvider);
    final picked = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.lg.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.screen.w),
                child: Text(
                  context.l10n.homePickBranch,
                  style: context.text.headlineMedium,
                ),
              ),
              SizedBox(height: AppSpacing.sm.h),
              RadioGroup<int>(
                groupValue: selected,
                onChanged: (id) => Navigator.pop(context, id),
                child: Column(
                  children: [
                    for (final b in branches)
                      RadioListTile<int>(
                        value: b.id,
                        title: Text('${b.name} · ${b.area}'),
                        subtitle: Text(
                          context.l10n.homeBranchOpen(b.waitMinutes),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) {
      ref.read(selectedBranchIdProvider.notifier).select(picked);
    }
  }
}
