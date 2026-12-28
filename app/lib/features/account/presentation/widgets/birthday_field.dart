import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/context_ext.dart';

/// Day and month picker for the birthday drink. Shared by sign-in and the
/// profile screen.
class BirthdayField extends StatelessWidget {
  const BirthdayField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final day = value;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => _pick(context),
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
    );
  }
}
