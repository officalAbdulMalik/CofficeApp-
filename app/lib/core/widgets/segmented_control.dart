import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_radius.dart';
import '../theme/app_sizes.dart';
import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';

/// Pill-shaped single choice: Active / Past tabs, On / Busy / Off.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.isAccent = false,
    this.isExpanded = false,
  });

  final List<(T value, String label)> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Amber selected fill (staff switch) instead of the white tab look.
  final bool isAccent;

  /// Shares the full width equally, for tabs.
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsets.all(AppSpacing.xs.r),
      decoration: BoxDecoration(
        color: c.track,
        borderRadius: BorderRadius.circular(AppRadius.chip.r),
      ),
      child: Row(
        mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (final (value, label) in segments)
            Flexible(
              fit: isExpanded ? FlexFit.tight : FlexFit.loose,
              child: _Segment(
                label: label,
                isSelected: value == selected,
                isAccent: isAccent,
                onTap: () => onChanged(value),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.isSelected,
    required this.isAccent,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isAccent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bg = !isSelected
        ? Colors.transparent
        : (isAccent ? c.accentLight : c.surface);
    final fg = isSelected && isAccent ? c.onPrimary : c.ink;
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.chipSm.r),
        child: InkWell(
          onTap: isSelected ? null : onTap,
          borderRadius: BorderRadius.circular(AppRadius.chipSm.r),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelLarge?.copyWith(
                    color: isSelected ? fg : c.inkMuted,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
