import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/session_controller.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/on_inverse.dart';
import '../../../menu/domain/menu_item.dart';

/// Dark category rail with the signed-in barista and Day close.
class PosRail extends ConsumerWidget {
  const PosRail({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  final List<MenuCategory> categories;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final barista = ref.watch(sessionControllerProvider)?.displayName ?? '';
    return ColoredBox(
      color: c.inverse,
      child: OnInverse(
        child: Builder(
          builder: (context) => Padding(
            padding: EdgeInsets.all(AppSpacing.smd.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(l10n.posTitle, style: context.text.titleMedium),
                ),
                SizedBox(height: AppSpacing.smd.h),
                Expanded(
                  child: ListView(
                    children: [
                      for (final category in categories)
                        _RailItem(
                          label: category.name,
                          isSelected: category.id == selectedId,
                          onTap: () => onSelected(category.id),
                        ),
                    ],
                  ),
                ),
                Text(l10n.posSignedIn(barista), style: context.text.bodySmall),
                SizedBox(height: AppSpacing.sm.h),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: c.inverse,
                    foregroundColor: c.onInverse,
                    side: BorderSide(color: c.inverseBorder),
                  ),
                  onPressed: () => context.goNamed(AppRoutes.staffQueue.name),
                  child: Text(l10n.staffOpenQueue),
                ),
                SizedBox(height: AppSpacing.sm.h),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: c.inverse,
                    foregroundColor: c.onInverse,
                    side: BorderSide(color: c.inverseBorder),
                  ),
                  onPressed: () =>
                      context.goNamed(AppRoutes.staffDayClose.name),
                  child: Text(l10n.posDayClose),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.xs.h),
      child: Semantics(
        button: true,
        selected: isSelected,
        child: Material(
          color: isSelected ? c.accentLight : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.chipSm.r),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.chipSm.r),
            child: Container(
              constraints: const BoxConstraints(
                minHeight: AppSizes.touchTarget,
              ),
              alignment: AlignmentDirectional.centerStart,
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.smd.w),
              child: Text(
                label,
                style: context.text.labelLarge?.copyWith(
                  color: isSelected ? c.inverse : c.onInverse,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
