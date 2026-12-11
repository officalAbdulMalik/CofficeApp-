import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/confirm_sheet.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';

class ButtonSamples extends StatelessWidget {
  const ButtonSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final price = NumberFormat.simpleCurrency(
      locale: Localizations.localeOf(context).toString(),
      name: 'USD',
    ).format(540 / 100);
    final gap = SizedBox(height: AppSpacing.smd.h);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppBackButton(onPressed: _noop),
        ),
        gap,
        PrimaryButton(
          label: l10n.galleryAddToCart,
          trailing: price,
          onPressed: _noop,
        ),
        gap,
        PrimaryButton(label: l10n.galleryOrderAgain, onPressed: null),
        gap,
        PrimaryButton(
          label: l10n.galleryOrderAgain,
          isLoading: true,
          onPressed: _noop,
        ),
        gap,
        SecondaryButton(
          label: l10n.galleryLogOut,
          onPressed: () => ConfirmSheet.show(
            context,
            title: l10n.galleryLogOutTitle,
            message: l10n.galleryLogOutMessage,
            confirmLabel: l10n.galleryLogOut,
          ),
        ),
        gap,
        PrimaryButton(
          label: l10n.galleryDeleteAccount,
          tone: PrimaryButtonTone.danger,
          onPressed: _noop,
        ),
      ],
    );
  }
}

void _noop() {}
