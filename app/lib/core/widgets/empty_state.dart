import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';
import 'secondary_button.dart';
import 'state_icon_tile.dart';

/// Shown when a list loads successfully but has nothing in it.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final body = message;
    final action = actionLabel;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg.w,
          vertical: AppSpacing.xl.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StateIconTile(
              icon: icon,
              background: c.surfaceMuted,
              foreground: c.inkMuted,
            ),
            SizedBox(height: AppSpacing.md.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.text.headlineSmall,
            ),
            if (body != null) ...[
              SizedBox(height: AppSpacing.sm.h),
              Text(
                body,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(color: c.inkMuted),
              ),
            ],
            if (action != null) ...[
              SizedBox(height: AppSpacing.lg.h),
              SecondaryButton(label: action, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
