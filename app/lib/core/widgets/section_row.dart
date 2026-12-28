import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_sizes.dart';
import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';

/// A row inside a grouped card list (Account screen). Shows a chevron by
/// default; pass [trailing] for a switch or a value instead.
///
/// Place rows in a `BrewCard` with zero vertical padding; the last row in a
/// group sets [showDivider] to false.
class SectionRow extends StatelessWidget {
  const SectionRow({
    super.key,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.showDivider = true,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final sub = subtitle;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            padding: EdgeInsets.symmetric(vertical: AppSpacing.smd.h),
            decoration: BoxDecoration(
              border: showDivider
                  ? Border(bottom: BorderSide(color: c.divider))
                  : null,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (sub != null) Text(sub, style: context.text.bodySmall),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.smd.w),
                trailing ??
                    Icon(
                      Icons.chevron_right_rounded,
                      size: AppSizes.icon.r,
                      color: c.inkSubtle,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
