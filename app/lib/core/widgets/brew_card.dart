import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';
import 'on_inverse.dart';

enum BrewCardTone {
  /// White card with a hairline border.
  surface,

  /// Dark hero card inside a light screen ("Your usual", stamp card).
  inverse,

  /// Amber-outlined promo card (Coffee Pass).
  feature,
}

/// Card container used by every list and panel. Tappable when [onTap] is set.
class BrewCard extends StatelessWidget {
  const BrewCard({
    super.key,
    required this.child,
    this.onTap,
    this.tone = BrewCardTone.surface,
    this.padding,
  });

  final Widget child;
  final VoidCallback? onTap;
  final BrewCardTone tone;

  /// Defaults to 16 on all sides (20 for hero tones).
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color bg, BorderSide side, double radius) = switch (tone) {
      BrewCardTone.surface => (
        c.surface,
        BorderSide(color: c.border),
        AppRadius.card,
      ),
      BrewCardTone.inverse => (c.inverse, BorderSide.none, AppRadius.hero),
      BrewCardTone.feature => (
        c.accentSurface,
        BorderSide(color: c.accent, width: 1.5),
        AppRadius.feature,
      ),
    };
    final inset = tone == BrewCardTone.surface ? AppSpacing.md : AppSpacing.mdl;

    return Semantics(
      button: onTap != null,
      child: Material(
        color: bg,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          side: side,
          borderRadius: BorderRadius.circular(radius.r),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding:
                padding ??
                EdgeInsets.symmetric(horizontal: inset.w, vertical: inset.h),
            child: tone == BrewCardTone.inverse
                ? OnInverse(child: child)
                : child,
          ),
        ),
      ),
    );
  }
}
