import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

/// Bottom sheet that confirms a destructive or session-ending action.
///
/// ```dart
/// final ok = await ConfirmSheet.show(context, title: ..., message: ...,
///     confirmLabel: ...);
/// ```
class ConfirmSheet extends StatelessWidget {
  const ConfirmSheet({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel,
    this.isDestructive = false,
  });

  final String title;
  final String message;
  final String confirmLabel;

  /// Defaults to the localized "Cancel".
  final String? cancelLabel;

  /// Paints the confirm button in the danger color.
  final bool isDestructive;

  /// Resolves to true only when the user taps the confirm button.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String? cancelLabel,
    bool isDestructive = false,
  }) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      // Above the tab bar, so nothing behind the sheet can be tapped.
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ConfirmSheet(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDestructive: isDestructive,
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen.w,
          AppSpacing.lg.h,
          AppSpacing.screen.w,
          AppSpacing.xl.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: context.text.headlineMedium),
            SizedBox(height: AppSpacing.smd.h),
            Text(
              message,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.inkMuted,
              ),
            ),
            SizedBox(height: AppSpacing.mdl.h),
            PrimaryButton(
              label: confirmLabel,
              tone: isDestructive
                  ? PrimaryButtonTone.danger
                  : PrimaryButtonTone.normal,
              onPressed: () => Navigator.pop(context, true),
            ),
            SizedBox(height: AppSpacing.smd.h),
            SecondaryButton(
              label: cancelLabel ?? context.l10n.commonCancel,
              onPressed: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
  }
}
