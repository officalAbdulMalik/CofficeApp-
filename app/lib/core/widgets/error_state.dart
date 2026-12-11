import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';
import 'secondary_button.dart';
import 'state_icon_tile.dart';

/// Shown when loading failed. Pass a localized [message] mapped from the
/// `ApiException`; never a raw server message.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.onRetry,
    this.title,
    this.message,
    this.retryLabel,
    this.icon = Icons.error_outline_rounded,
  });

  final VoidCallback? onRetry;
  final String? title;
  final String? message;
  final String? retryLabel;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg.w,
          vertical: AppSpacing.xl.h,
        ),
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StateIconTile(
                icon: icon,
                background: c.dangerSoft,
                foreground: c.danger,
              ),
              SizedBox(height: AppSpacing.md.h),
              Text(
                title ?? l10n.errorGenericTitle,
                textAlign: TextAlign.center,
                style: context.text.headlineSmall,
              ),
              SizedBox(height: AppSpacing.sm.h),
              Text(
                message ?? l10n.errorGenericMessage,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(color: c.inkMuted),
              ),
              if (onRetry != null) ...[
                SizedBox(height: AppSpacing.lg.h),
                SecondaryButton(
                  label: retryLabel ?? l10n.commonRetry,
                  icon: Icons.refresh_rounded,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
