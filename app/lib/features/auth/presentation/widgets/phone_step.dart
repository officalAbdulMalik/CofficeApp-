import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../sign_in_controller.dart';
import 'step_header.dart';

class PhoneStep extends StatelessWidget {
  const PhoneStep({
    super.key,
    required this.controller,
    required this.hasError,
  });

  final TextEditingController controller;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StepHeader(
          step: 1,
          title: l10n.signInPhoneTitle,
          body: l10n.signInPhoneBody,
        ),
        FieldLabel(text: l10n.signInPhoneLabel),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              constraints: BoxConstraints(
                minHeight: AppSizes.primaryButtonHeight.h,
                minWidth: AppSizes.primaryButtonHeight.w,
              ),
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.smd.w),
              decoration: BoxDecoration(
                color: c.surface,
                border: Border.all(color: c.border),
                borderRadius: BorderRadius.circular(AppRadius.chip.r),
              ),
              child: Text(
                l10n.signInCountryCode,
                style: context.text.titleSmall,
              ),
            ),
            SizedBox(width: AppSpacing.sm.w),
            Expanded(
              child: TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d ]')),
                  LengthLimitingTextInputFormatter(
                    SignInController.phoneDigits + 2,
                  ),
                ],
                style: context.text.titleMedium,
                decoration: InputDecoration(
                  hintText: l10n.signInPhoneHint,
                  errorText: hasError ? l10n.signInPhoneError : null,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
