import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';

/// Bold label above a form field, with an optional hint line.
class FieldLabel extends StatelessWidget {
  const FieldLabel({super.key, required this.text, this.hint});

  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final extra = hint;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: context.text.titleSmall),
          if (extra != null) Text(extra, style: context.text.bodySmall),
        ],
      ),
    );
  }
}
