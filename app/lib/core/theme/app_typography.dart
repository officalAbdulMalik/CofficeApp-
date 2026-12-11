import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_fonts.dart';
import 'app_palette.dart';

/// Text styles from the design. Sizes are design px, scaled with `.sp`.
///
/// | Role             | Font      | Size | Used for                       |
/// |------------------|-----------|------|--------------------------------|
/// | displayLarge     | Bricolage | 34   | Order status hero              |
/// | displayMedium    | Bricolage | 30   | Tab screen titles              |
/// | displaySmall     | Bricolage | 28   | Item / confirm titles          |
/// | headlineMedium   | Bricolage | 24   | Pushed screen titles, sheets   |
/// | headlineSmall    | Bricolage | 19   | Section headings               |
/// | titleLarge       | Inter 700 | 17   | Profile name                   |
/// | titleMedium      | Inter 700 | 16   | Buttons, list item names       |
/// | titleSmall       | Inter 700 | 15   | Card titles, field labels      |
/// | bodyLarge        | Inter 400 | 16   | Long text                      |
/// | bodyMedium       | Inter 400 | 15   | Default body                   |
/// | bodySmall        | Inter 400 | 13   | Secondary lines (muted)        |
/// | labelLarge       | Inter 700 | 14   | Inline actions ("Change")      |
/// | labelMedium      | Inter 600 | 13   | Tabs, chips sublabels          |
/// | labelSmall       | Inter 600 | 12   | Nav labels, overlines          |
abstract final class AppTypography {
  static const double _headingTracking = -0.5;

  static TextTheme textTheme(AppPalette p) {
    TextStyle display(double size, {double height = 1.15}) => TextStyle(
      fontFamily: AppFonts.display,
      fontWeight: FontWeight.w800,
      fontSize: size.sp,
      height: height,
      letterSpacing: _headingTracking,
      color: p.ink,
    );
    TextStyle body(
      double size,
      FontWeight weight, {
      double height = 1.35,
      Color? color,
    }) => TextStyle(
      fontFamily: AppFonts.body,
      fontWeight: weight,
      fontSize: size.sp,
      height: height,
      color: color ?? p.ink,
    );

    final displayMedium = display(30);
    final headlineMedium = display(24);
    return TextTheme(
      displayLarge: display(34, height: 1.1),
      displayMedium: displayMedium,
      displaySmall: display(28, height: 1.1),
      headlineLarge: headlineMedium,
      headlineMedium: headlineMedium,
      headlineSmall: display(19),
      titleLarge: body(17, FontWeight.w700),
      titleMedium: body(16, FontWeight.w700),
      titleSmall: body(15, FontWeight.w700),
      bodyLarge: body(16, FontWeight.w400, height: 1.5),
      bodyMedium: body(15, FontWeight.w400, height: 1.5),
      bodySmall: body(13, FontWeight.w400, height: 1.45, color: p.inkMuted),
      labelLarge: body(14, FontWeight.w700),
      labelMedium: body(13, FontWeight.w600),
      labelSmall: body(12, FontWeight.w600),
    );
  }

  /// Prices, timers and stamp counts: tabular figures so digits don't jump.
  /// Use [display] for big hero numbers (shelf code, stamp total).
  static TextStyle numeric(
    double size, {
    bool display = false,
    FontWeight? weight,
  }) {
    return TextStyle(
      fontFamily: display ? AppFonts.display : AppFonts.body,
      fontWeight: weight ?? (display ? FontWeight.w800 : FontWeight.w700),
      fontSize: size.sp,
      height: display ? 1 : 1.3,
      letterSpacing: display ? _headingTracking : 0,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
