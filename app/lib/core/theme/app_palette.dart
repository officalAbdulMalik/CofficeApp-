import 'package:flutter/material.dart';

/// Every color the app may use. Widgets read these through `context.colors`
/// and never use hex values or `ColorScheme` directly.
///
/// Token names are semantic so the same widget renders correctly in the
/// customer light palette and the staff bar-dark palette.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brightness,
    required this.bg,
    required this.bgPanel,
    required this.surface,
    required this.surfaceMuted,
    required this.track,
    required this.ink,
    required this.inkMuted,
    required this.inkSubtle,
    required this.inkDisabled,
    required this.border,
    required this.borderStrong,
    required this.borderChip,
    required this.divider,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.accentLight,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.accentText,
    required this.accentSurface,
    required this.success,
    required this.successSoft,
    required this.onSuccessSoft,
    required this.danger,
    required this.dangerSoft,
    required this.onDanger,
    required this.inverse,
    required this.inverseRaised,
    required this.inverseBorder,
    required this.inverseTrack,
    required this.onInverse,
    required this.onInverseMuted,
    required this.onInverseSuccess,
    required this.scrim,
  });

  final Brightness brightness;

  /// App background.
  final Color bg;

  /// Owner panel background, POS item area.
  final Color bgPanel;

  /// Cards, sheets, nav bar.
  final Color surface;

  /// Quiet fills: icon tiles, full time slots.
  final Color surfaceMuted;

  /// Progress tracks, disabled button fill.
  final Color track;

  /// Main text and the primary button on light palettes.
  final Color ink;

  /// Secondary text.
  final Color inkMuted;

  /// Inactive tabs, chevrons, placeholder icons.
  final Color inkSubtle;

  /// Text on disabled controls (exempt from contrast rules).
  final Color inkDisabled;

  /// Card borders.
  final Color border;

  /// Outlined (secondary) button border.
  final Color borderStrong;

  /// Unselected option chip border.
  final Color borderChip;

  /// Hairlines between rows inside a card.
  final Color divider;

  /// Primary button fill and its label color.
  final Color primary;
  final Color onPrimary;

  /// Progress and highlights. Fill only, never body text.
  final Color accent;

  /// Buttons on dark backgrounds.
  final Color accentLight;

  /// Selected chip background, and the text color that sits on it.
  final Color accentSoft;
  final Color onAccentSoft;

  /// Links and "Change" actions.
  final Color accentText;

  /// Highlighted promo card fill (Coffee Pass).
  final Color accentSurface;

  /// Open, healthy, ready.
  final Color success;
  final Color successSoft;
  final Color onSuccessSoft;

  /// Sold out, below target, delete.
  final Color danger;
  final Color dangerSoft;
  final Color onDanger;

  /// Dark feature surfaces inside a light screen ("Your usual", order status)
  /// and the colors used on top of them.
  final Color inverse;
  final Color inverseRaised;
  final Color inverseBorder;
  final Color inverseTrack;
  final Color onInverse;
  final Color onInverseMuted;
  final Color onInverseSuccess;

  /// Modal barrier behind sheets.
  final Color scrim;

  @override
  AppPalette copyWith({
    Color? bg,
    Color? bgPanel,
    Color? surface,
    Color? surfaceMuted,
    Color? track,
    Color? ink,
    Color? inkMuted,
    Color? inkSubtle,
    Color? inkDisabled,
    Color? border,
    Color? borderStrong,
    Color? borderChip,
    Color? divider,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? accentLight,
    Color? accentSoft,
    Color? onAccentSoft,
    Color? accentText,
    Color? accentSurface,
    Color? success,
    Color? successSoft,
    Color? onSuccessSoft,
    Color? danger,
    Color? dangerSoft,
    Color? onDanger,
    Color? inverse,
    Color? inverseRaised,
    Color? inverseBorder,
    Color? inverseTrack,
    Color? onInverse,
    Color? onInverseMuted,
    Color? onInverseSuccess,
    Color? scrim,
  }) {
    return AppPalette(
      brightness: brightness,
      bg: bg ?? this.bg,
      bgPanel: bgPanel ?? this.bgPanel,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      track: track ?? this.track,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkSubtle: inkSubtle ?? this.inkSubtle,
      inkDisabled: inkDisabled ?? this.inkDisabled,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      borderChip: borderChip ?? this.borderChip,
      divider: divider ?? this.divider,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      accentLight: accentLight ?? this.accentLight,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccentSoft: onAccentSoft ?? this.onAccentSoft,
      accentText: accentText ?? this.accentText,
      accentSurface: accentSurface ?? this.accentSurface,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      onSuccessSoft: onSuccessSoft ?? this.onSuccessSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      onDanger: onDanger ?? this.onDanger,
      inverse: inverse ?? this.inverse,
      inverseRaised: inverseRaised ?? this.inverseRaised,
      inverseBorder: inverseBorder ?? this.inverseBorder,
      inverseTrack: inverseTrack ?? this.inverseTrack,
      onInverse: onInverse ?? this.onInverse,
      onInverseMuted: onInverseMuted ?? this.onInverseMuted,
      onInverseSuccess: onInverseSuccess ?? this.onInverseSuccess,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      bg: l(bg, other.bg),
      bgPanel: l(bgPanel, other.bgPanel),
      surface: l(surface, other.surface),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      track: l(track, other.track),
      ink: l(ink, other.ink),
      inkMuted: l(inkMuted, other.inkMuted),
      inkSubtle: l(inkSubtle, other.inkSubtle),
      inkDisabled: l(inkDisabled, other.inkDisabled),
      border: l(border, other.border),
      borderStrong: l(borderStrong, other.borderStrong),
      borderChip: l(borderChip, other.borderChip),
      divider: l(divider, other.divider),
      primary: l(primary, other.primary),
      onPrimary: l(onPrimary, other.onPrimary),
      accent: l(accent, other.accent),
      accentLight: l(accentLight, other.accentLight),
      accentSoft: l(accentSoft, other.accentSoft),
      onAccentSoft: l(onAccentSoft, other.onAccentSoft),
      accentText: l(accentText, other.accentText),
      accentSurface: l(accentSurface, other.accentSurface),
      success: l(success, other.success),
      successSoft: l(successSoft, other.successSoft),
      onSuccessSoft: l(onSuccessSoft, other.onSuccessSoft),
      danger: l(danger, other.danger),
      dangerSoft: l(dangerSoft, other.dangerSoft),
      onDanger: l(onDanger, other.onDanger),
      inverse: l(inverse, other.inverse),
      inverseRaised: l(inverseRaised, other.inverseRaised),
      inverseBorder: l(inverseBorder, other.inverseBorder),
      inverseTrack: l(inverseTrack, other.inverseTrack),
      onInverse: l(onInverse, other.onInverse),
      onInverseMuted: l(onInverseMuted, other.onInverseMuted),
      onInverseSuccess: l(onInverseSuccess, other.onInverseSuccess),
      scrim: l(scrim, other.scrim),
    );
  }
}
