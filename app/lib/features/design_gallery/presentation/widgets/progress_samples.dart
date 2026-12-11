import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../../core/widgets/stamp_bar.dart';
import '../../../../core/widgets/status_steps.dart';

class ProgressSamples extends StatelessWidget {
  const ProgressSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stamps = l10n.galleryStampsProgress(7, 10);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrewCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(stamps, style: context.text.titleSmall),
              SizedBox(height: AppSpacing.smd.h),
              StampBar(stamps: 7, semanticLabel: stamps),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.smd.h),
        BrewCard(
          tone: BrewCardTone.inverse,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StampBar(
                stamps: 7,
                semanticLabel: stamps,
                style: StampBarStyle.cells,
              ),
              SizedBox(height: AppSpacing.lg.h),
              StatusSteps(
                currentIndex: 1,
                labels: [
                  l10n.galleryStepReceived,
                  l10n.galleryStepMaking,
                  l10n.galleryStepReady,
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
