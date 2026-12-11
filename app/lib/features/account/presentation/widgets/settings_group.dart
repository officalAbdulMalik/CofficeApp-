import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../../core/widgets/section_row.dart';

final class SettingsRowData {
  const SettingsRowData({
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
}

/// A card of [SectionRow]s with dividers between them.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.rows});

  final List<SettingsRowData> rows;

  @override
  Widget build(BuildContext context) {
    return BrewCard(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            SectionRow(
              title: rows[i].title,
              subtitle: rows[i].subtitle,
              onTap: rows[i].onTap,
              trailing: rows[i].trailing,
              showDivider: i < rows.length - 1,
            ),
        ],
      ),
    );
  }
}
