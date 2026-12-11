import 'package:flutter/widgets.dart';

/// Which role shell is running; decides the design artboard size.
enum AppShell { customer, staff }

abstract final class AppConfig {
  static const Size customerDesignSize = Size(390, 844);
  static const Size staffDesignSize = Size(1194, 834);

  /// Customer screens never scale past this, even on tablets.
  static const double customerMaxScale = 1.3;

  /// Customer content is centred in a column this wide on large screens.
  static const double customerMaxContentWidth = 520;

  /// Design size to hand to `ScreenUtilInit` for [screen].
  ///
  /// For the customer shell on wide screens the design size grows with the
  /// screen so the scale factor stays at [customerMaxScale]; content is then
  /// centred by `ContentColumn`.
  static Size designSizeFor(AppShell shell, Size screen) {
    switch (shell) {
      case AppShell.staff:
        return staffDesignSize;
      case AppShell.customer:
        final base = customerDesignSize;
        final scale = screen.width / base.width;
        if (scale <= customerMaxScale || screen.isEmpty) return base;
        return Size(
          screen.width / customerMaxScale,
          screen.height / customerMaxScale,
        );
    }
  }
}
