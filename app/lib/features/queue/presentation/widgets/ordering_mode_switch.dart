import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/branch.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/segmented_control.dart';

/// App orders On / Busy / Off with a one-line explanation (section 9).
class OrderingModeSwitch extends StatelessWidget {
  const OrderingModeSwitch({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final AppOrderingMode mode;
  final ValueChanged<AppOrderingMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.queueAppOrders, style: context.text.labelMedium),
        SizedBox(width: AppSpacing.smd.w),
        SegmentedControl<AppOrderingMode>(
          isAccent: true,
          selected: mode,
          onChanged: onChanged,
          segments: [
            (AppOrderingMode.on, l10n.queueModeOn),
            (AppOrderingMode.busy, l10n.queueModeBusy),
            (AppOrderingMode.off, l10n.queueModeOff),
          ],
        ),
      ],
    );
  }
}

/// The explanation line under the header for the current mode.
class OrderingModeNote extends StatelessWidget {
  const OrderingModeNote({super.key, required this.mode});

  final AppOrderingMode mode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final (text, color) = switch (mode) {
      AppOrderingMode.on => (l10n.queueModeOnNote, c.success),
      AppOrderingMode.busy => (l10n.queueModeBusyNote, c.accentLight),
      AppOrderingMode.off => (l10n.queueModeOffNote, c.danger),
    };
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: context.text.labelMedium?.copyWith(color: color),
      ),
    );
  }
}
