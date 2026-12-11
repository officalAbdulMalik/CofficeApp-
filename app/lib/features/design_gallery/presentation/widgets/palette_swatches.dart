import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';

/// Token swatches. Labels are code identifiers, shown for developers only.
class PaletteSwatches extends StatelessWidget {
  const PaletteSwatches({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tokens = <(String, Color)>[
      ('bg', c.bg),
      ('surface', c.surface),
      ('ink', c.ink),
      ('inkMuted', c.inkMuted),
      ('border', c.border),
      ('primary', c.primary),
      ('accent', c.accent),
      ('accentLight', c.accentLight),
      ('accentSoft', c.accentSoft),
      ('accentText', c.accentText),
      ('success', c.success),
      ('successSoft', c.successSoft),
      ('danger', c.danger),
      ('dangerSoft', c.dangerSoft),
      ('inverse', c.inverse),
      ('track', c.track),
    ];
    const perRow = 4;
    final gap = AppSpacing.sm.w;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - gap * (perRow - 1)) / perRow;
        return Wrap(
          spacing: gap,
          runSpacing: AppSpacing.smd.h,
          children: [
            for (final (name, color) in tokens)
              SizedBox(
                width: width,
                child: _Swatch(name: name, color: color),
              ),
          ],
        );
      },
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final hex = color.toARGB32().toRadixString(16).substring(2).toUpperCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: AppSizes.iconButton.h,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: context.colors.border),
            borderRadius: BorderRadius.circular(AppRadius.chipSm.r),
          ),
        ),
        SizedBox(height: AppSpacing.xs.h),
        Text(name, style: context.text.labelSmall),
        Text('#$hex', style: context.text.bodySmall),
      ],
    );
  }
}
