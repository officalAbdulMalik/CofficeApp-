import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/section_row.dart';

class CardSamples extends StatelessWidget {
  const CardSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: AppSpacing.smd.h);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _BranchCard(),
        gap,
        const _UsualCard(),
        gap,
        const _SettingsCard(),
        gap,
        BrewCard(
          tone: BrewCardTone.feature,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.galleryCoffeePass,
                style: context.text.headlineSmall,
              ),
              SizedBox(height: AppSpacing.sm.h),
              Text(
                context.l10n.galleryCoffeePassBody,
                style: context.text.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BranchCard extends StatelessWidget {
  const _BranchCard();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return BrewCard(
      onTap: () {},
      child: Row(
        children: [
          Container(
            width: AppSizes.statusDot.r,
            height: AppSizes.statusDot.r,
            decoration: BoxDecoration(
              color: c.success,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
          SizedBox(width: AppSpacing.smd.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.galleryBranchName, style: context.text.titleSmall),
                Text(l10n.galleryBranchStatus, style: context.text.bodySmall),
              ],
            ),
          ),
          Text(
            l10n.galleryChange,
            style: context.text.labelLarge?.copyWith(color: c.accentText),
          ),
        ],
      ),
    );
  }
}

class _UsualCard extends StatelessWidget {
  const _UsualCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BrewCard(
      tone: BrewCardTone.inverse,
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.galleryYourUsual.toUpperCase(),
              style: context.text.labelSmall?.copyWith(
                color: context.colors.onInverseMuted,
                letterSpacing: 0.6,
              ),
            ),
            SizedBox(height: AppSpacing.xs.h),
            Text(l10n.galleryUsualItem, style: context.text.headlineSmall),
            SizedBox(height: AppSpacing.md.h),
            PrimaryButton(
              label: l10n.galleryOrderAgain,
              tone: PrimaryButtonTone.inverse,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BrewCard(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
      child: Column(
        children: [
          SectionRow(
            title: l10n.galleryPaymentMethods,
            subtitle: l10n.galleryPaymentCard,
            onTap: () {},
          ),
          SectionRow(
            title: l10n.galleryOrderNotifications,
            subtitle: l10n.galleryOrderNotificationsHint,
            showDivider: false,
            trailing: Switch(value: true, onChanged: (_) {}),
          ),
        ],
      ),
    );
  }
}
