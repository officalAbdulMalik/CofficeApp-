import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import 'step_header.dart';

class ProfileStep extends StatelessWidget {
  const ProfileStep({
    super.key,
    required this.nameController,
    required this.birthday,
    required this.onBirthdayChanged,
  });

  final TextEditingController nameController;
  final DateTime? birthday;
  final ValueChanged<DateTime> onBirthdayChanged;

  Future<void> _pickBirthday(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: birthday ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) onBirthdayChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final day = birthday;
    final locale = Localizations.localeOf(context).toLanguageTag();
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
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.givenName],
          style: context.text.titleMedium,
          decoration: InputDecoration(hintText: l10n.signInNameHint),
        ),
        SizedBox(height: AppSpacing.mdl.h),
        FieldLabel(
          text: l10n.signInBirthdayLabel,
          hint: l10n.signInBirthdayHint,
        ),
        Semantics(
          button: true,
          child: InkWell(
            onTap: () => _pickBirthday(context),
            child: InputDecorator(
              decoration: const InputDecoration(
                suffixIcon: Icon(Icons.cake_outlined),
              ),
              child: Text(
                day == null
                    ? l10n.signInBirthdayPlaceholder
                    : DateFormat.MMMMd(locale).format(day),
                style: day == null
                    ? context.text.bodyMedium?.copyWith(
                        color: context.colors.inkSubtle,
                      )
                    : context.text.titleMedium,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
