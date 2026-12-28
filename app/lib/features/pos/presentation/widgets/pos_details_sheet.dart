import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/sheet_body.dart';
import '../pos_controller.dart';

/// Name on the cup, and the table when they sit in.
class PosDetailsSheet extends ConsumerStatefulWidget {
  const PosDetailsSheet({super.key});

  static Future<void> show(BuildContext context) =>
      SheetBody.show<void>(context, (_) => const PosDetailsSheet());

  @override
  ConsumerState<PosDetailsSheet> createState() => _PosDetailsSheetState();
}

class _PosDetailsSheetState extends ConsumerState<PosDetailsSheet> {
  late final _name = TextEditingController(
    text: ref.read(posControllerProvider).customerName,
  );
  late final _table = TextEditingController(
    text: ref.read(posControllerProvider).tableLabel,
  );

  @override
  void dispose() {
    _name.dispose();
    _table.dispose();
    super.dispose();
  }

  void _save() {
    final table = _table.text.trim();
    final isNumber = RegExp(r'^\d+$').hasMatch(table);
    ref
        .read(posControllerProvider.notifier)
        .setDetails(
          name: _name.text,
          table: isNumber ? context.l10n.posTableNumber(table) : table,
        );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SheetBody(
      title: l10n.posDetailsTitle,
      children: [
        FieldLabel(text: l10n.posNameLabel),
        TextField(
          controller: _name,
          autofocus: true,
          maxLength: 80,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            hintText: l10n.posWalkIn,
            counterText: '',
          ),
        ),
        SizedBox(height: AppSpacing.md.h),
        FieldLabel(text: l10n.posTableLabel, hint: l10n.posTableHint),
        TextField(
          controller: _table,
          maxLength: 30,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
          decoration: const InputDecoration(counterText: ''),
        ),
        SizedBox(height: AppSpacing.mdl.h),
        PrimaryButton(label: l10n.commonDone, onPressed: _save),
      ],
    );
  }
}
