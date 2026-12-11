import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';

class StateSamples extends StatelessWidget {
  const StateSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gap = SizedBox(height: AppSpacing.smd.h);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BrewCard(child: LoadingSkeleton(itemCount: 2)),
        gap,
        BrewCard(
          child: EmptyState(
            icon: Icons.receipt_long_outlined,
            title: l10n.galleryEmptyTitle,
            message: l10n.galleryEmptyMessage,
            actionLabel: l10n.galleryBrowseMenu,
            onAction: () {},
          ),
        ),
        gap,
        BrewCard(child: ErrorState(onRetry: () {})),
      ],
    );
  }
}
