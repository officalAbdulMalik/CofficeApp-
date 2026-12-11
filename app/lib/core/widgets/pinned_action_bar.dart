import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';

/// Holds a screen's one primary button, pinned to the bottom (section 4).
/// Optional [secondary] content sits under the button.
class PinnedActionBar extends StatelessWidget {
  const PinnedActionBar({
    super.key,
    required this.child,
    this.secondary,
    this.hasDivider = false,
  });

  final Widget child;
  final Widget? secondary;
  final bool hasDivider;

  @override
  Widget build(BuildContext context) {
    final extra = secondary;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: hasDivider
            ? Border(top: BorderSide(color: context.colors.border))
            : null,
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: AppSpacing.md.h),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screen.w,
            AppSpacing.smd.h,
            AppSpacing.screen.w,
            0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [child, ?extra],
          ),
        ),
      ),
    );
  }
}
