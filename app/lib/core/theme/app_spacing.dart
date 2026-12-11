/// Spacing scale in design px. Scale at the call site: `.w` horizontally,
/// `.h` vertically. Where the design shows 14 px use [smd] or [md].
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double smd = 12;
  static const double md = 16;
  static const double mdl = 20;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Side padding for every customer screen.
  static const double screen = mdl;
}
