import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/menu_item.dart';

/// Optional extras behind an "Add" row, capped by the group's max
/// (section 4 UX rules).
class ExtrasRow extends StatelessWidget {
  const ExtrasRow({
    super.key,
    required this.group,
    required this.selected,
    required this.onChanged,
  });

  final OptionGroup group;
  final List<OptionChoice> selected;
  final ValueChanged<List<OptionChoice>> onChanged;

  Future<void> _open(BuildContext context) async {
    final picked = await showModalBottomSheet<List<OptionChoice>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ExtrasSheet(group: group, initial: selected),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = selected.isEmpty
        ? l10n.customizeExtrasHint
        : selected.map((c) => c.name).join(', ');
    return BrewCard(
      onTap: () => _open(context),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(group.name, style: context.text.titleSmall),
                Text(summary, style: context.text.bodySmall),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.sm.w),
          Text(
            selected.isEmpty
                ? l10n.customizeExtrasAdd
                : l10n.customizeExtrasEdit,
            style: context.text.labelLarge?.copyWith(
              color: context.colors.accentText,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExtrasSheet extends ConsumerStatefulWidget {
  const _ExtrasSheet({required this.group, required this.initial});

  final OptionGroup group;
  final List<OptionChoice> initial;

  @override
  ConsumerState<_ExtrasSheet> createState() => _ExtrasSheetState();
}

class _ExtrasSheetState extends ConsumerState<_ExtrasSheet> {
  late final List<OptionChoice> _picked = [...widget.initial];

  bool get _isFull => _picked.length >= widget.group.max;

  void _toggle(OptionChoice choice) => setState(() {
    if (_picked.any((c) => c.id == choice.id)) {
      _picked.removeWhere((c) => c.id == choice.id);
    } else if (!_isFull) {
      _picked.add(choice);
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final money = ref.watch(moneyFormatProvider);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen.w,
        AppSpacing.lg.h,
        AppSpacing.screen.w,
        AppSpacing.xl.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.customizeExtrasSheetTitle,
            style: context.text.headlineMedium,
          ),
          SizedBox(height: AppSpacing.xs.h),
          Text(
            l10n.customizeExtrasLimit(widget.group.max),
            style: context.text.bodySmall,
          ),
          SizedBox(height: AppSpacing.smd.h),
          for (final choice in widget.group.choices)
            Builder(
              builder: (context) {
                final isOn = _picked.any((c) => c.id == choice.id);
                final delta = choice.priceDeltaMinor;
                return CheckboxListTile(
                  value: isOn,
                  contentPadding: EdgeInsets.zero,
                  onChanged: isOn || !_isFull ? (_) => _toggle(choice) : null,
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          choice.name,
                          style: context.text.titleSmall,
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm.w),
                      Text(
                        delta > 0
                            ? l10n.customizePriceDelta(money(delta))
                            : l10n.customizeFree,
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                );
              },
            ),
          SizedBox(height: AppSpacing.mdl.h),
          PrimaryButton(
            label: l10n.customizeExtrasDone,
            onPressed: () => Navigator.pop(context, _picked),
          ),
        ],
      ),
    );
  }
}
