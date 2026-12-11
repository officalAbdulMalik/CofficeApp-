import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_radius.dart';
import '../theme/app_sizes.dart';
import '../theme/context_ext.dart';

/// Square picture tile for a menu item. Shows an icon until the API serves
/// photos; dimmed for sold-out items.
class ItemThumb extends StatelessWidget {
  const ItemThumb({
    super.key,
    required this.icon,
    this.size = AppSizes.avatar,
    this.isDimmed = false,
  });

  final IconData icon;

  /// Design px; scaled with `.r`.
  final double size;
  final bool isDimmed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: Container(
        width: size.r,
        height: size.r,
        decoration: BoxDecoration(
          color: isDimmed ? c.surfaceMuted : c.accentSoft,
          borderRadius: BorderRadius.circular(AppRadius.chip.r),
        ),
        child: Icon(
          icon,
          size: (size * 0.45).r,
          color: isDimmed ? c.inkDisabled : c.accentText,
        ),
      ),
    );
  }
}
