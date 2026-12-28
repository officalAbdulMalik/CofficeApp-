import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_sizes.dart';
import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';

/// Title and content of a bottom sheet. Scrolls, keeps clear of the
/// keyboard, and stays a readable width on tablets.
class SheetBody extends StatelessWidget {
  const SheetBody({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  /// Opens [builder] as a sheet tall enough for its content.
  static Future<T?> show<T>(BuildContext context, WidgetBuilder builder) =>
      showModalBottomSheet<T>(
        context: context,
        // Above the tab bar, so nothing behind the sheet can be tapped.
        useRootNavigator: true,
        isScrollControlled: true,
        useSafeArea: true,
        constraints: const BoxConstraints(maxWidth: AppSizes.sheetMaxWidth),
        builder: builder,
      );

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen.w,
        AppSpacing.lg.h,
        AppSpacing.screen.w,
        AppSpacing.lg.h + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: context.text.headlineMedium),
          ),
          SizedBox(height: AppSpacing.smd.h),
          ...children,
        ],
      ),
    ),
  );
}
