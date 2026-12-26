import 'package:flutter/material.dart';

import '../network/api_error_message.dart';
import '../theme/context_ext.dart';

/// Brief confirmation at the bottom of the screen. Replaces the one showing,
/// so messages never queue up.
void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

/// Says why something failed, in words from `ApiErrorMessage`.
void showError(BuildContext context, Object error) =>
    showMessage(context, errorMessage(error, context.l10n));
