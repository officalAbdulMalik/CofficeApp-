import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/option_chip_group.dart';
import '../../../../core/widgets/qty_stepper.dart';

/// Local-only demo state; real screens hold this in their controller.
class PickerSamples extends StatefulWidget {
  const PickerSamples({super.key});

  @override
  State<PickerSamples> createState() => _PickerSamplesState();
}

class _PickerSamplesState extends State<PickerSamples> {
  int _sizeOz = 12;
  int _slot = 0;
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loc = MaterialLocalizations.of(context);
    final slotTimes = [
      for (var m = 40; m <= 60; m += 5)
        loc.formatTimeOfDay(TimeOfDay(hour: 8 + m ~/ 60, minute: m % 60)),
    ];
    final gap = SizedBox(height: AppSpacing.smd.h);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.gallerySize, style: context.text.titleSmall),
        gap,
        OptionChipGroup<int>(
          selected: _sizeOz,
          onChanged: (v) => setState(() => _sizeOz = v),
          options: [
            for (final (oz, label) in [
              (8, l10n.gallerySizeSmall),
              (12, l10n.gallerySizeMedium),
              (16, l10n.gallerySizeLarge),
            ])
              OptionChip(
                value: oz,
                label: label,
                sublabel: l10n.galleryOunces(oz),
              ),
          ],
        ),
        SizedBox(height: AppSpacing.mdl.h),
        Text(l10n.galleryPickupTime, style: context.text.titleSmall),
        gap,
        OptionChipGroup<int>(
          style: OptionChipStyle.solid,
          selected: _slot,
          onChanged: (v) => setState(() => _slot = v),
          options: [
            OptionChip(value: 0, label: l10n.gallerySlotAsap),
            for (var i = 0; i < slotTimes.length; i++)
              OptionChip(
                value: i + 1,
                label: slotTimes[i],
                sublabel: i == 1 ? l10n.gallerySlotFull : null,
                isEnabled: i != 1,
              ),
          ],
        ),
        SizedBox(height: AppSpacing.mdl.h),
        QtyStepper(value: _qty, onChanged: (v) => setState(() => _qty = v)),
      ],
    );
  }
}
