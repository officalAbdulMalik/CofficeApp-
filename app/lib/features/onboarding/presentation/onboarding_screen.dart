import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/onboarding_controller.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/pinned_action_bar.dart';
import '../../../core/widgets/primary_button.dart';

/// Three slides with Skip on each, shown once (section 8, screen 1).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;

  static const _slideCount = 3;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(onboardingControllerProvider.notifier).markSeen();
    if (!mounted) return;
    context.goNamed(AppRoutes.signIn.name);
  }

  void _next() {
    if (_index == _slideCount - 1) {
      _finish();
      return;
    }
    _pages.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final slides = [
      (
        Icons.coffee_outlined,
        c.accentSoft,
        l10n.onboardingOrderTitle,
        l10n.onboardingOrderBody,
      ),
      (
        Icons.schedule_rounded,
        c.successSoft,
        l10n.onboardingPickupTitle,
        l10n.onboardingPickupBody,
      ),
      (
        Icons.star_outline_rounded,
        c.accentSoft,
        l10n.onboardingRewardsTitle,
        l10n.onboardingRewardsBody,
      ),
    ];
    final isLast = _index == _slideCount - 1;

    return Scaffold(
      body: SafeArea(
        child: ContentColumn(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                  child: TextButton(
                    onPressed: _finish,
                    child: Text(l10n.commonSkip),
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (i) => setState(() => _index = i),
                  children: [
                    for (final (icon, tint, title, body) in slides)
                      _Slide(icon: icon, tint: tint, title: title, body: body),
                  ],
                ),
              ),
              _Dots(count: _slideCount, index: _index),
              SizedBox(height: AppSpacing.lg.h),
              PinnedActionBar(
                child: PrimaryButton(
                  label: isLast
                      ? l10n.onboardingGetStarted
                      : l10n.onboardingNext,
                  onPressed: _next,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.icon,
    required this.tint,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color tint;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl.w),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: AppSizes.heroArt.r,
                height: AppSizes.heroArt.r,
                decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                child: Icon(
                  icon,
                  size: AppSizes.heroArtIcon.r,
                  color: context.colors.ink,
                ),
              ),
              SizedBox(height: AppSpacing.xl.h),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.text.displaySmall,
                ),
              ),
              SizedBox(height: AppSpacing.smd.h),
              Text(
                body,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: context.l10n.onboardingPageOf(index + 1, count),
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxs.w),
              width: (i == index ? AppSpacing.lg : AppSizes.statusStep).w,
              height: AppSizes.statusStep.h,
              decoration: BoxDecoration(
                color: i == index ? c.ink : c.track,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
        ],
      ),
    );
  }
}
