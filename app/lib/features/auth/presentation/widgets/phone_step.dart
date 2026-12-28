import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_error_message.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/field_label.dart';
import '../../domain/sign_in_state.dart';
import '../sign_in_controller.dart';
import 'step_header.dart';

class PhoneStep extends StatelessWidget {
  const PhoneStep({super.key, required this.controller, this.error});

  final TextEditingController controller;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = error;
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
            // Drawn like a field, so it is always as tall as the one beside it.
            IntrinsicWidth(
              child: InputDecorator(
                decoration: const InputDecoration(),
                child: Text(
                  l10n.signInCountryCode,
                  style: context.text.titleMedium,
                ),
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
                    SignInController.phoneDigits + 3,
                  ),
                ],
                style: context.text.titleMedium,
                decoration: InputDecoration(
                  hintText: l10n.signInPhoneHint,
                  errorMaxLines: 3,
                  errorText: switch (failure) {
                    null => null,
                    InvalidPhoneException() => l10n.signInPhoneError,
                    _ => errorMessage(failure, l10n),
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
