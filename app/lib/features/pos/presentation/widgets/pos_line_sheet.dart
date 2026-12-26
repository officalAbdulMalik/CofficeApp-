import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/option_chip_group.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/sheet_body.dart';
import '../../../cart/domain/cart.dart';
import '../../../menu/domain/menu_item.dart';

/// Size, milk and extras of one line on the counter ticket.
class PosLineSheet extends ConsumerStatefulWidget {
  const PosLineSheet({super.key, required this.item, required this.line});

  final MenuItem item;
  final CartLine line;

  /// Resolves to the edited line, or null when closed.
  static Future<CartLine?> show(
    BuildContext context, {
    required MenuItem item,
    required CartLine line,
  }) => SheetBody.show(context, (_) => PosLineSheet(item: item, line: line));

  @override
  ConsumerState<PosLineSheet> createState() => _PosLineSheetState();
}

class _PosLineSheetState extends ConsumerState<PosLineSheet> {
  late final Map<String, List<OptionChoice>> _picked = {
    for (final group in widget.item.groups)
      group.id: [
        for (final choice in group.choices)
          if (widget.line.choices.contains(choice)) choice,
      ],
  };

  CartLine get _line => CartLine.fromItem(
    widget.item,
    choices: [
      for (final group in widget.item.primaryGroups)
        _picked[group.id]!.firstOrNull ?? group.defaultChoice,
      for (final group in widget.item.extraGroups) ..._picked[group.id]!,
    ],
    qty: widget.line.qty,
  );

  void _toggleExtra(OptionGroup group, OptionChoice choice) => setState(() {
    final picked = _picked[group.id]!;
    if (!picked.remove(choice) && picked.length < group.max) {
      picked.add(choice);
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final money = ref.watch(moneyFormatProvider);
    return SheetBody(
      title: widget.item.name,
      children: [
        for (final group in widget.item.primaryGroups) ...[
          Text(group.name, style: context.text.titleSmall),
          SizedBox(height: AppSpacing.sm.h),
          OptionChipGroup<OptionChoice>(
            selected: _picked[group.id]!.firstOrNull ?? group.defaultChoice,
            onChanged: (choice) => setState(() => _picked[group.id] = [choice]),
            options: [
              for (final choice in group.choices)
                OptionChip(value: choice, label: choice.name),
            ],
          ),
          SizedBox(height: AppSpacing.md.h),
        ],
        for (final group in widget.item.extraGroups) ...[
          Text(group.name, style: context.text.titleSmall),
          SizedBox(height: AppSpacing.sm.h),
          Wrap(
            spacing: AppSpacing.sm.w,
            runSpacing: AppSpacing.sm.h,
            children: [
              for (final choice in group.choices)
                FilterChip(
                  label: Text(choice.name),
                  selected: _picked[group.id]!.contains(choice),
                  onSelected:
                      _picked[group.id]!.contains(choice) ||
                          _picked[group.id]!.length < group.max
                      ? (_) => _toggleExtra(group, choice)
                      : null,
                ),
            ],
          ),
          SizedBox(height: AppSpacing.md.h),
        ],
        PrimaryButton(
          label: l10n.posLineSave,
          trailing: money(_line.totalMinor),
          onPressed: () => Navigator.pop(context, _line),
        ),
      ],
    );
  }
}
