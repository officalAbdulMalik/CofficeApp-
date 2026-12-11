import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/context_ext.dart';

/// One line per text role, plus the numeric style.
class TypeSpecimen extends StatelessWidget {
  const TypeSpecimen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final heading = context.l10n.gallerySampleHeading;
    final body = context.l10n.gallerySampleBody;
    final styles = <TextStyle?>[
      t.displayLarge,
      t.displayMedium,
      t.displaySmall,
      t.headlineMedium,
      t.headlineSmall,
    ];
    final bodyStyles = <TextStyle?>[
      t.titleLarge,
      t.titleMedium,
      t.titleSmall,
      t.bodyMedium,
      t.bodySmall,
      t.labelSmall,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final s in styles)
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
            child: Text(heading, style: s),
          ),
        for (final s in bodyStyles)
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
            child: Text(body, style: s),
          ),
        Text(
          context.l10n.galleryStampsProgress(7, 10),
          style: AppTypography.numeric(
            44,
            display: true,
          ).copyWith(color: context.colors.ink),
        ),
      ],
    );
  }
}
