import 'dart:math' as math;

/// Fixed component sizes from the design, in design px.
abstract final class AppSizes {
  /// Minimum tap area required by the accessibility rules (dp).
  static const double touchTarget = 48;

  /// Smallest control drawn in the design (back button, stepper keys).
  static const double minTouchTarget = 44;

  static const double primaryButtonHeight = 56;
  static const double secondaryButtonHeight = 52;
  static const double iconButton = 44;
  static const double iconSm = 18;
  static const double icon = 22;
  static const double iconLg = 28;
  static const double statusDot = 10;
  static const double progressBar = 10;
  static const double statusStep = 6;
  static const double stampCell = 26;
  static const double avatar = 56;

  /// Round illustration on onboarding slides, and its icon.
  static const double heroArt = 190;
  static const double heroArtIcon = 72;

  /// One box of the sign-in code.
  static const double codeBox = 62;

  /// Item picture on the customize screen.
  static const double itemHero = 200;

  /// POS item tile height.
  static const double posTile = 150;

  /// Staff tablet side rail width.
  static const double posRail = 160;

  /// Staff tablet order panel width.
  static const double posPanel = 380;

  /// Widest a bottom sheet gets on tablets.
  static const double sheetMaxWidth = 560;

  /// Unread dot on the messages button.
  static const double badge = 10;

  /// Text scale at which side-by-side controls stack vertically.
  static const double stackTextScale = 1.5;

  /// Never let a scaled size shrink below the accessible tap area.
  static double atLeastTouchTarget(double scaled) =>
      math.max(scaled, touchTarget);

  /// Space under a snack bar, so it never covers a screen's pinned button.
  static const double snackBarClearance = 88;
}
