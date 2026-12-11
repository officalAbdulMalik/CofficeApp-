import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_palettes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/bottom_nav.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/option_chip_group.dart';
import 'widgets/button_samples.dart';
import 'widgets/card_samples.dart';
import 'widgets/gallery_section.dart';
import 'widgets/palette_swatches.dart';
import 'widgets/picker_samples.dart';
import 'widgets/progress_samples.dart';
import 'widgets/state_samples.dart';
import 'widgets/type_specimen.dart';

/// Living reference of every token and shared widget, in both palettes.
/// Debug builds only, at `AppRoutes.designGallery`.
class DesignGalleryScreen extends StatefulWidget {
  const DesignGalleryScreen({super.key});

  @override
  State<DesignGalleryScreen> createState() => _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends State<DesignGalleryScreen> {
  AppThemeId _themeId = AppThemeId.light;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.build(AppPalettes.of(_themeId)),
      child: Builder(
        builder: (context) => Scaffold(
          bottomNavigationBar: BottomNav(
            currentIndex: _tab,
            onSelected: (i) => setState(() => _tab = i),
          ),
          body: SafeArea(
            bottom: false,
            child: ContentColumn(
              child: _GalleryBody(
                themeId: _themeId,
                onThemeChanged: (id) => setState(() => _themeId = id),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GalleryBody extends StatelessWidget {
  const _GalleryBody({required this.themeId, required this.onThemeChanged});

  final AppThemeId themeId;
  final ValueChanged<AppThemeId> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gap = SizedBox(height: AppSpacing.lg.h);
    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.screen.w,
        vertical: AppSpacing.lg.h,
      ),
      children: [
        Text(l10n.galleryTitle, style: context.text.displayMedium),
        SizedBox(height: AppSpacing.md.h),
        OptionChipGroup<AppThemeId>(
          columns: 2,
          style: OptionChipStyle.solid,
          selected: themeId,
          onChanged: onThemeChanged,
          options: [
            OptionChip(value: AppThemeId.light, label: l10n.themeLight),
            OptionChip(value: AppThemeId.barDark, label: l10n.themeBarDark),
          ],
        ),
        gap,
        GallerySection(
          title: l10n.gallerySectionColors,
          child: const PaletteSwatches(),
        ),
        gap,
        GallerySection(
          title: l10n.gallerySectionType,
          child: const TypeSpecimen(),
        ),
        gap,
        GallerySection(
          title: l10n.gallerySectionButtons,
          child: const ButtonSamples(),
        ),
        gap,
        GallerySection(
          title: l10n.gallerySectionCards,
          child: const CardSamples(),
        ),
        gap,
        GallerySection(
          title: l10n.gallerySectionPickers,
          child: const PickerSamples(),
        ),
        gap,
        GallerySection(
          title: l10n.gallerySectionProgress,
          child: const ProgressSamples(),
        ),
        gap,
        GallerySection(
          title: l10n.gallerySectionStates,
          child: const StateSamples(),
        ),
      ],
    );
  }
}
