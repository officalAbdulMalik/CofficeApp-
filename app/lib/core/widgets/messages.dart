import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../network/api_error_message.dart';
import '../theme/app_sizes.dart';
import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';

/// Brief confirmation at the bottom of the screen. Replaces the one showing,
/// so messages never queue up.
void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          margin: EdgeInsets.fromLTRB(
            AppSpacing.md.w,
            0,
            AppSpacing.md.w,
            AppSizes.snackBarClearance.h,
          ),
        ),
      );

/// Says why something failed, in words from `ApiErrorMessage`.
void showError(BuildContext context, Object error) =>
    showMessage(context, errorMessage(error, context.l10n));
