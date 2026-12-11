import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Themes the app can render. Role shells pick one; brand.json may override
/// accent values on top (ADR-009).
enum AppThemeId { light, barDark }

/// The only place hex values live. Values come from the design canvas
/// (INSTRUCTIONS.md section 0 and the color table in section 4).
abstract final class AppPalettes {
  static AppPalette of(AppThemeId id) => switch (id) {
    AppThemeId.light => light,
    AppThemeId.barDark => barDark,
  };

  /// [of] with the brand.json accent applied, when the café sets one.
  static AppPalette branded(AppThemeId id, {Color? accent}) =>
      accent == null ? of(id) : of(id).copyWith(accent: accent);

  /// Customer app, staff POS and owner screens.
  static const light = AppPalette(
    brightness: Brightness.light,
    bg: Color(0xFFFBFAF8),
    bgPanel: Color(0xFFF6F3EF),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF3EFEA),
    track: Color(0xFFEFE9E2),
    ink: Color(0xFF1F1A17),
    inkMuted: Color(0xFF5C534D),
    inkSubtle: Color(0xFF7A716B),
    inkDisabled: Color(0xFF8A817B),
    border: Color(0xFFECE6DF),
    borderStrong: Color(0xFFDDD6CF),
    borderChip: Color(0xFFE3DCD4),
    divider: Color(0xFFF0EBE5),
    primary: Color(0xFF1F1A17),
    onPrimary: Color(0xFFFBFAF8),
    accent: Color(0xFFC8742B),
    accentLight: Color(0xFFF2B872),
    accentSoft: Color(0xFFF6E7D6),
    onAccentSoft: Color(0xFF5E3410),
    accentText: Color(0xFF9A5418),
    accentSurface: Color(0xFFFFF7EE),
    success: Color(0xFF2F6B55),
    successSoft: Color(0xFFE6F1EC),
    onSuccessSoft: Color(0xFF1F4D3C),
    danger: Color(0xFF8C3B2E),
    dangerSoft: Color(0xFFFBE9E6),
    onDanger: Color(0xFFFFFFFF),
    inverse: Color(0xFF1F1A17),
    inverseRaised: Color(0xFF2E2622),
    inverseBorder: Color(0xFF3A2E27),
    inverseTrack: Color(0xFF4A423D),
    onInverse: Color(0xFFFBFAF8),
    onInverseMuted: Color(0xFFCFC6BE),
    onInverseSuccess: Color(0xFF7FC8A9),
    scrim: Color(0x8C1F1A17),
  );

  /// Staff tablet bar queue (dark, landscape).
  static const barDark = AppPalette(
    brightness: Brightness.dark,
    bg: Color(0xFF161210),
    bgPanel: Color(0xFF161210),
    surface: Color(0xFF231D1A),
    surfaceMuted: Color(0xFF2A2320),
    track: Color(0xFF3A2E27),
    ink: Color(0xFFFBFAF8),
    inkMuted: Color(0xFFCFC6BE),
    inkSubtle: Color(0xFFA89F98),
    inkDisabled: Color(0xFF6B625C),
    border: Color(0xFF3A2E27),
    borderStrong: Color(0xFF6B625C),
    borderChip: Color(0xFF4A423D),
    divider: Color(0xFF3A2E27),
    primary: Color(0xFFF2B872),
    onPrimary: Color(0xFF1F1A17),
    accent: Color(0xFFC8742B),
    accentLight: Color(0xFFF2B872),
    accentSoft: Color(0xFF3A2E27),
    onAccentSoft: Color(0xFFF2B872),
    accentText: Color(0xFFF2B872),
    accentSurface: Color(0xFF2A2320),
    success: Color(0xFF7FC8A9),
    successSoft: Color(0xFF1F4D3C),
    onSuccessSoft: Color(0xFFE6F1EC),
    danger: Color(0xFFF3B7AC),
    dangerSoft: Color(0xFF3A1D18),
    onDanger: Color(0xFF1F1A17),
    inverse: Color(0xFF231D1A),
    inverseRaised: Color(0xFF2E2622),
    inverseBorder: Color(0xFF3A2E27),
    inverseTrack: Color(0xFF4A423D),
    onInverse: Color(0xFFFBFAF8),
    onInverseMuted: Color(0xFFCFC6BE),
    onInverseSuccess: Color(0xFF7FC8A9),
    scrim: Color(0x99000000),
  );
}
