import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_palette.dart';
import '../theme/app_radius.dart';
import '../theme/app_sizes.dart';
import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';

/// One choice in an [OptionChipGroup].
@immutable
class OptionChip<T> {
  const OptionChip({
    required this.value,
    required this.label,
    this.sublabel,
    this.isEnabled = true,
  });

  final T value;
  final String label;

  /// Second line, e.g. "12 oz" or "+$0.60".
  final String? sublabel;

  /// Disabled chips stay visible (full pickup slots) and are struck through,
  /// so the state is not shown by color alone.
  final bool isEnabled;
}

enum OptionChipStyle {
  /// Size / milk pickers: soft amber fill when selected.
  soft,

  /// Pickup time slots: solid ink fill when selected.
  solid,
}

/// Single-choice grid of equal-width chips.
class OptionChipGroup<T> extends StatelessWidget {
  const OptionChipGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.columns = 3,
    this.style = OptionChipStyle.soft,
  });

  final List<OptionChip<T>> options;
  final T? selected;
  final ValueChanged<T> onChanged;
  final int columns;
  final OptionChipStyle style;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var start = 0; start < options.length; start += columns) {
      final cells = <Widget>[];
      for (var i = start; i < start + columns; i++) {
        if (i > start) cells.add(SizedBox(width: AppSpacing.sm.w));
        cells.add(
          Expanded(
            child: i < options.length
                ? _ChipTile<T>(
                    option: options[i],
                    isSelected: options[i].value == selected,
                    style: style,
                    onTap: () => onChanged(options[i].value),
                  )
                : const SizedBox.shrink(),
          ),
        );
      }
      if (rows.isNotEmpty) rows.add(SizedBox(height: AppSpacing.sm.h));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: cells,
          ),
        ),
      );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

class _ChipTile<T> extends StatelessWidget {
  const _ChipTile({
    required this.option,
    required this.isSelected,
    required this.style,
    required this.onTap,
  });

  final OptionChip<T> option;
  final bool isSelected;
  final OptionChipStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final colors = _colorsFor(c);
    final isSoft = style == OptionChipStyle.soft;
    final labelStyle =
        (isSoft ? context.text.titleSmall : context.text.labelLarge)?.copyWith(
          color: colors.fg,
          decoration: option.isEnabled ? null : TextDecoration.lineThrough,
        );
    final sub = option.sublabel;

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: option.isEnabled,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: colors.bg,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.border, width: 1.5),
          borderRadius: BorderRadius.circular(
            (isSoft ? AppRadius.chip : AppRadius.chipSm).r,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: option.isEnabled && !isSelected ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: (isSoft ? AppSpacing.smd : AppSpacing.sm).h,
                horizontal: AppSpacing.xs.w,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    option.label,
                    style: labelStyle,
                    textAlign: TextAlign.center,
                  ),
                  if (sub != null)
                    Text(
                      sub,
                      textAlign: TextAlign.center,
                      style: context.text.labelSmall?.copyWith(
                        fontWeight: FontWeight.w400,
                        color: option.isEnabled ? c.inkMuted : c.inkDisabled,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  ({Color bg, Color border, Color fg}) _colorsFor(AppPalette c) {
    if (!option.isEnabled) {
      return (bg: c.surfaceMuted, border: c.track, fg: c.inkDisabled);
    }
    if (!isSelected) return (bg: c.surface, border: c.borderChip, fg: c.ink);
    return switch (style) {
      OptionChipStyle.soft => (bg: c.accentSoft, border: c.ink, fg: c.ink),
      OptionChipStyle.solid => (
        bg: c.primary,
        border: c.primary,
        fg: c.onPrimary,
      ),
    };
  }
}
