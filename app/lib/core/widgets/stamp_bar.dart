import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_radius.dart';
import '../theme/app_sizes.dart';
import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';

enum StampBarStyle {
  /// Thin progress bar on a light card (Home).
  bar,

  /// One cell per stamp on a dark inverse card (Rewards).
  cells,
}

/// Loyalty stamp progress, e.g. 7 of 10.
///
/// [semanticLabel] is read by screen readers instead of the drawing, so pass
/// the same localized text the screen shows ("7 of 10 stamps").
class StampBar extends StatelessWidget {
  const StampBar({
    super.key,
    required this.stamps,
    required this.semanticLabel,
    this.goal = 10,
    this.style = StampBarStyle.bar,
  }) : assert(goal > 0);

  final int stamps;
  final int goal;
  final String semanticLabel;
  final StampBarStyle style;

  @override
  Widget build(BuildContext context) {
    final filled = stamps.clamp(0, goal);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: switch (style) {
        StampBarStyle.bar => _Bar(fraction: filled / goal),
        StampBarStyle.cells => _Cells(filled: filled, goal: goal),
      },
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: SizedBox(
        height: AppSizes.progressBar.h,
        child: ColoredBox(
          color: c.track,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: fraction,
              heightFactor: 1,
              child: ColoredBox(color: c.accent),
            ),
          ),
        ),
      ),
    );
  }
}

class _Cells extends StatelessWidget {
  const _Cells({required this.filled, required this.goal});

  final int filled;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(AppRadius.xs.r);
    return Row(
      children: [
        for (var i = 0; i < goal; i++) ...[
          if (i > 0) SizedBox(width: AppSpacing.xs.w),
          Expanded(
            child: Container(
              height: AppSizes.stampCell.h,
              decoration: BoxDecoration(
                color: i < filled ? c.accentLight : c.inverseBorder,
                borderRadius: radius,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
