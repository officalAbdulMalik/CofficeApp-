import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_radius.dart';
import '../theme/app_sizes.dart';
import '../theme/context_ext.dart';

/// Square back button drawn at the top-left of pushed screens.
class AppBackButton extends StatelessWidget {
  const AppBackButton({
    super.key,
    this.onPressed,
    this.tooltip,
    this.isOnInverse = false,
  });

  /// Defaults to popping the current route.
  final VoidCallback? onPressed;

  /// Defaults to the localized "Back".
  final String? tooltip;

  /// Use on the dark order-status screen.
  final bool isOnInverse;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = AppSizes.atLeastTouchTarget(AppSizes.iconButton.r);
    return IconButton(
      onPressed: onPressed ?? () => Navigator.maybePop(context),
      tooltip: tooltip ?? context.l10n.commonBack,
      icon: const Icon(Icons.chevron_left_rounded),
      iconSize: AppSizes.icon.r,
      style: IconButton.styleFrom(
        backgroundColor: isOnInverse ? c.inverseRaised : c.surface,
        foregroundColor: isOnInverse ? c.onInverse : c.ink,
        fixedSize: Size.square(size),
        minimumSize: Size.square(size),
        side: isOnInverse ? BorderSide.none : BorderSide(color: c.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip.r),
        ),
      ),
    );
  }
}
