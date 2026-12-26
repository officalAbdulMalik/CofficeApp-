import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_error_message.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/context_ext.dart';
import '../../data/auth_repository.dart';
import '../../domain/sign_in_state.dart';
import '../sign_in_controller.dart';
import 'step_header.dart';

/// Four code boxes over one hidden field, so paste and autofill work and the
/// code submits itself when the last digit lands.
class CodeStep extends StatelessWidget {
  const CodeStep({
    super.key,
    required this.state,
    required this.controller,
    required this.onCompleted,
    required this.onResend,
  });

  final SignInCode state;
  final TextEditingController controller;
  final ValueChanged<String> onCompleted;
  final VoidCallback onResend;

  /// "+92 300 1234567".
  static String displayPhone(String countryCode, String digits) =>
      digits.length <= 3
      ? '$countryCode $digits'
      : '$countryCode ${digits.substring(0, 3)} ${digits.substring(3)}';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final seconds = state.resendIn.inSeconds;
    final failure = state.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StepHeader(
          step: 2,
          title: l10n.signInCodeTitle,
          body: l10n.signInCodeSentTo(
            displayPhone(l10n.signInCountryCode, state.phone),
          ),
        ),
        _CodeBoxes(controller: controller, onCompleted: onCompleted),
        if (failure != null) ...[
          SizedBox(height: AppSpacing.sm.h),
          Semantics(
            liveRegion: true,
            child: Text(switch (failure) {
              InvalidCodeException() => l10n.signInCodeError,
              RateLimitedException() => l10n.signInRateLimited,
              _ => errorMessage(failure, l10n),
            }, style: context.text.bodySmall?.copyWith(color: c.danger)),
          ),
        ],
        SizedBox(height: AppSpacing.smd.h),
        Row(
          children: [
            Flexible(
              child: Text(
                l10n.signInCodeMissing,
                style: context.text.bodySmall,
              ),
            ),
            SizedBox(width: AppSpacing.xs.w),
            if (seconds > 0)
              Text(
                l10n.signInResendIn('0:${seconds.toString().padLeft(2, '0')}'),
                style: context.text.labelMedium,
              )
            else
              TextButton(onPressed: onResend, child: Text(l10n.signInResend)),
          ],
        ),
        Text(l10n.signInStaffHint, style: context.text.bodySmall),
      ],
    );
  }
}

class _CodeBoxes extends StatelessWidget {
  const _CodeBoxes({required this.controller, required this.onCompleted});

  final TextEditingController controller;
  final ValueChanged<String> onCompleted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final code = controller.text;
    const length = SignInController.codeLength;
    return Stack(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < length; i++) ...[
                if (i > 0) SizedBox(width: AppSpacing.smd.w),
                Expanded(
                  child: Container(
                    height: AppSizes.codeBox.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.surface,
                      border: Border.all(
                        color: i == code.length ? c.ink : c.border,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.chip.r),
                    ),
                    child: Text(
                      i < code.length ? code[i] : '',
                      style: AppTypography.numeric(24).copyWith(color: c.ink),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            // Screen readers still need the field under the boxes.
            alwaysIncludeSemantics: true,
            child: TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              showCursor: false,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(length),
              ],
              decoration: InputDecoration(
                labelText: context.l10n.signInCodeLabel,
              ),
              onChanged: (value) {
                if (value.length == length) onCompleted(value);
              },
            ),
          ),
        ),
      ],
    );
  }
}
