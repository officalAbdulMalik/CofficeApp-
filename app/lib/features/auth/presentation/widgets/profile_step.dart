import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_error_message.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../account/presentation/widgets/birthday_field.dart';
import 'step_header.dart';

class ProfileStep extends StatelessWidget {
  const ProfileStep({
    super.key,
    required this.nameController,
    required this.inviteController,
    required this.birthday,
    required this.onBirthdayChanged,
    this.error,
  });

  final TextEditingController nameController;
  final TextEditingController inviteController;
  final DateTime? birthday;
  final ValueChanged<DateTime> onBirthdayChanged;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = error;
    final isInviteWrong =
        failure is ValidationException &&
        failure.fields.containsKey('referral_code');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StepHeader(
          step: 3,
          title: l10n.signInProfileTitle,
          body: l10n.signInProfileBody,
        ),
        FieldLabel(text: l10n.signInNameLabel),
        TextField(
          controller: nameController,
          autofocus: true,
          maxLength: 80,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.givenName],
          style: context.text.titleMedium,
          decoration: InputDecoration(
            hintText: l10n.signInNameHint,
            counterText: '',
          ),
        ),
        SizedBox(height: AppSpacing.mdl.h),
        FieldLabel(
          text: l10n.signInBirthdayLabel,
          hint: l10n.signInBirthdayHint,
        ),
        BirthdayField(value: birthday, onChanged: onBirthdayChanged),
        SizedBox(height: AppSpacing.mdl.h),
        FieldLabel(text: l10n.signInInviteLabel, hint: l10n.signInInviteHint),
        TextField(
          controller: inviteController,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          style: context.text.titleMedium,
          decoration: InputDecoration(
            hintText: l10n.signInInvitePlaceholder,
            errorText: isInviteWrong ? l10n.signInInviteError : null,
          ),
        ),
        if (failure != null && !isInviteWrong) ...[
          SizedBox(height: AppSpacing.smd.h),
          Semantics(
            liveRegion: true,
            child: Text(
              errorMessage(failure, l10n),
              style: context.text.bodySmall?.copyWith(
                color: context.colors.danger,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
