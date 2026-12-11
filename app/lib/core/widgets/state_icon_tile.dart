import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_radius.dart';
import '../theme/app_sizes.dart';

/// 56 px rounded icon tile that heads empty, error and confirm screens.
class StateIconTile extends StatelessWidget {
  const StateIconTile({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.avatar.r,
      height: AppSizes.avatar.r,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.button.r),
      ),
      child: Icon(icon, size: AppSizes.iconLg.r, color: foreground),
    );
  }
}
