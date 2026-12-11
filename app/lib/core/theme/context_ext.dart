import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'app_palette.dart';

extension BrewContext on BuildContext {
  /// Color tokens of the active palette.
  AppPalette get colors => Theme.of(this).extension<AppPalette>()!;

  /// Text styles (see `AppTypography` for the role table).
  TextTheme get text => Theme.of(this).textTheme;

  /// Localized strings.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
