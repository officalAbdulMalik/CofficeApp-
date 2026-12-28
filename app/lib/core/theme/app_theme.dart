import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_fonts.dart';
import 'app_palette.dart';
import 'app_radius.dart';
import 'app_sizes.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// The only place that turns an [AppPalette] into [ThemeData], so component
/// styling stays identical across themes. Call it below `ScreenUtilInit`.
abstract final class AppTheme {
  static ThemeData build(AppPalette p) {
    final text = AppTypography.textTheme(p);
    final scheme = ColorScheme(
      brightness: p.brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      secondary: p.accent,
      onSecondary: p.ink,
      tertiary: p.success,
      onTertiary: p.onDanger,
      error: p.danger,
      onError: p.onDanger,
      surface: p.surface,
      onSurface: p.ink,
      onSurfaceVariant: p.inkMuted,
      surfaceContainerLowest: p.bg,
      surfaceContainerLow: p.bg,
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.surfaceMuted,
      surfaceContainerHighest: p.track,
      outline: p.borderStrong,
      outlineVariant: p.border,
      inverseSurface: p.inverse,
      onInverseSurface: p.onInverse,
      scrim: p.scrim,
    );

    final isDark = p.brightness == Brightness.dark;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.button.r),
    );
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.card.r),
      borderSide: BorderSide(color: p.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: scheme,
      extensions: [p],
      fontFamily: AppFonts.body,
      textTheme: text,
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.bg,
      dividerColor: p.divider,
      splashFactory: InkSparkle.splashFactory,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineMedium,
      ),
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          disabledBackgroundColor: p.track,
          disabledForegroundColor: p.inkDisabled,
          minimumSize: Size(
            AppSizes.touchTarget,
            AppSizes.atLeastTouchTarget(AppSizes.primaryButtonHeight.h),
          ),
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.mdl.w),
          shape: buttonShape,
          textStyle: text.titleMedium,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: p.surface,
          foregroundColor: p.ink,
          disabledForegroundColor: p.inkDisabled,
          minimumSize: Size(
            AppSizes.touchTarget,
            AppSizes.atLeastTouchTarget(AppSizes.secondaryButtonHeight.h),
          ),
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.mdl.w),
          side: BorderSide(color: p.borderStrong, width: 1.5),
          shape: buttonShape,
          textStyle: text.titleSmall,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accentText,
          minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs.w),
          textStyle: text.labelLarge,
        ),
      ),
      iconTheme: IconThemeData(color: p.ink, size: AppSizes.icon.r),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        hintStyle: text.bodyMedium?.copyWith(color: p.inkSubtle),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md.w,
          vertical: AppSpacing.smd.h,
        ),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: p.ink, width: 1.5),
        ),
        errorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: p.danger, width: 1.5),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: p.danger, width: 1.5),
        ),
        errorStyle: text.bodySmall?.copyWith(color: p.danger),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.primary : p.surface,
        ),
        checkColor: WidgetStatePropertyAll(p.onPrimary),
        side: BorderSide(color: p.borderStrong, width: 1.5),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.onPrimary : p.inkSubtle,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.primary : p.track,
        ),
        trackOutlineColor: WidgetStatePropertyAll(p.borderStrong),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.accent,
        linearTrackColor: p.track,
        circularTrackColor: p.track,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        modalBackgroundColor: p.surface,
        modalBarrierColor: p.scrim,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet.r),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        // Always the opposite of the screen, so it stands out on the bar too.
        backgroundColor: isDark ? p.ink : p.inverse,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: isDark ? p.bg : p.onInverse,
        ),
        actionTextColor: isDark ? p.accent : p.accentLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip.r),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.inverse,
          borderRadius: BorderRadius.circular(AppRadius.xs.r),
        ),
        textStyle: text.labelMedium?.copyWith(color: p.onInverse),
      ),
    );
  }
}
