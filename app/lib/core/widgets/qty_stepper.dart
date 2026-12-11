import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_radius.dart';
import '../theme/app_sizes.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/context_ext.dart';

/// − value + stepper used beside "Add to cart".
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int? max;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final upper = max;
    final canDecrease = value > min;
    final canIncrease = upper == null || value < upper;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(AppRadius.card.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xs.r),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StepKey(
              icon: Icons.remove_rounded,
              tooltip: l10n.commonDecreaseQuantity,
              onPressed: canDecrease ? () => onChanged(value - 1) : null,
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minWidth: AppSpacing.mdl.w),
              child: Semantics(
                liveRegion: true,
                label: l10n.commonQuantityValue(value),
                excludeSemantics: true,
                child: Text(
                  '$value',
                  textAlign: TextAlign.center,
                  style: AppTypography.numeric(16).copyWith(color: c.ink),
                ),
              ),
            ),
            _StepKey(
              icon: Icons.add_rounded,
              tooltip: l10n.commonIncreaseQuantity,
              onPressed: canIncrease ? () => onChanged(value + 1) : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepKey extends StatelessWidget {
  const _StepKey({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = AppSizes.atLeastTouchTarget(AppSizes.minTouchTarget.r);
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon),
      iconSize: AppSizes.icon.r,
      style: IconButton.styleFrom(
        foregroundColor: c.ink,
        disabledForegroundColor: c.inkDisabled,
        fixedSize: Size.square(size),
        minimumSize: Size.square(size),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip.r),
        ),
      ),
    );
  }
}
