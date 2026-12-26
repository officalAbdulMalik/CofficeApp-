import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';
import 'app_back_button.dart';

/// Back button followed by a screen title ("‹ Your cart").
class ScreenTitleBar extends StatelessWidget {
  const ScreenTitleBar({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final end = trailing;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen.w,
        AppSpacing.smd.h,
        AppSpacing.screen.w,
        AppSpacing.sm.h,
      ),
      child: Row(
        children: [
          const AppBackButton(),
          SizedBox(width: AppSpacing.smd.w),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.text.headlineMedium),
            ),
          ),
          ?end,
        ],
      ),
    );
  }
}
