import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_radius.dart';
import '../theme/app_sizes.dart';
import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';

/// Placeholder rows shaped like menu / order list items while data loads.
/// Pulses gently unless the system asks for reduced motion.
class LoadingSkeleton extends StatefulWidget {
  const LoadingSkeleton({super.key, this.itemCount = 3});

  final int itemCount;

  @override
  State<LoadingSkeleton> createState() => _LoadingSkeletonState();
}

class _LoadingSkeletonState extends State<LoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: context.l10n.commonLoading,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) {
          final fill = Color.lerp(c.track, c.surfaceMuted, _pulse.value)!;
          // Placeholders may be taller than a short slot (small phone,
          // large text); clip them instead of overflowing.
          return SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < widget.itemCount; i++)
                  _SkeletonRow(fill: fill),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.fill});

  final Color fill;

  @override
  Widget build(BuildContext context) {
    Widget block({required double height, double? width}) => Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppRadius.xs.r),
      ),
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.smd.h),
      child: Row(
        children: [
          Container(
            width: AppSizes.avatar.r,
            height: AppSizes.avatar.r,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(AppRadius.chip.r),
            ),
          ),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.6,
                  child: block(height: AppSpacing.md.h),
                ),
                SizedBox(height: AppSpacing.sm.h),
                FractionallySizedBox(
                  widthFactor: 0.4,
                  child: block(height: AppSpacing.smd.h),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
