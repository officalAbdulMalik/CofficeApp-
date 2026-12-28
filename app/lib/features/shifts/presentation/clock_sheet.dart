import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../core/network/api_error_message.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/field_label.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/sheet_body.dart';
import '../../branches/presentation/branch_providers.dart';
import '../data/shift_repository.dart';

final myShiftsProvider = FutureProvider.autoDispose<List<Shift>>(
  (ref) => ref.watch(shiftRepositoryProvider).fetchMyShifts(),
);

/// Clock in or out with a PIN on the shared tablet, and the signed-in
/// person's next shifts.
class ClockSheet extends ConsumerStatefulWidget {
  const ClockSheet({super.key});

  static Future<void> show(BuildContext context) =>
      SheetBody.show<void>(context, (_) => const ClockSheet());

  @override
  ConsumerState<ClockSheet> createState() => _ClockSheetState();
}

class _ClockSheetState extends ConsumerState<ClockSheet> {
  static const _pinLength = 4;

  final _pin = TextEditingController();
  bool _isSending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _pin.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _clock(ClockType type) async {
    final l10n = context.l10n;
    final branchId = ref.read(currentBranchIdProvider).value;
    if (branchId == null) return;
    setState(() {
      _isSending = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(shiftRepositoryProvider)
          .clock(type, pin: _pin.text, branchId: branchId);
      if (!mounted) return;
      final time = TimeOfDay.fromDateTime(result.at).format(context);
      showMessage(context, switch (type) {
        ClockType.clockIn => l10n.clockedIn(result.name, time),
        ClockType.clockOut => l10n.clockedOut(result.name, time),
      });
      Navigator.pop(context);
    } on ApiException catch (error) {
      if (!mounted) return;
      _pin.clear();
      setState(() {
        _isSending = false;
        _error = error is ValidationException
            ? l10n.clockPinError
            : error.message(l10n);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReady = _pin.text.length == _pinLength && !_isSending;
    return SheetBody(
      title: l10n.clockTitle,
      children: [
        FieldLabel(text: l10n.clockPin, hint: l10n.clockPinHint),
        TextField(
          controller: _pin,
          autofocus: true,
          obscureText: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(_pinLength),
          ],
          decoration: InputDecoration(errorText: _error, errorMaxLines: 2),
        ),
        SizedBox(height: AppSpacing.md.h),
        PrimaryButton(
          label: l10n.clockIn,
          onPressed: isReady ? () => _clock(ClockType.clockIn) : null,
        ),
        SizedBox(height: AppSpacing.smd.h),
        SecondaryButton(
          label: l10n.clockOut,
          onPressed: isReady ? () => _clock(ClockType.clockOut) : null,
        ),
        SizedBox(height: AppSpacing.lg.h),
        const _MyShifts(),
      ],
    );
  }
}

class _MyShifts extends ConsumerWidget {
  const _MyShifts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final shifts = ref.watch(myShiftsProvider).value;
    if (shifts == null) return const SizedBox.shrink();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final day = DateFormat('EEE d MMM', locale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.shiftsTitle, style: context.text.titleSmall),
        SizedBox(height: AppSpacing.xs.h),
        if (shifts.isEmpty)
          Text(l10n.shiftsEmpty, style: context.text.bodySmall),
        for (final shift in shifts)
          Text(
            l10n.shiftTime(day.format(shift.date), shift.starts, shift.ends),
            style: context.text.bodyMedium,
          ),
      ],
    );
  }
}
