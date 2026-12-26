import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';

/// "Step 1 of 3", the step title and its explanation.
class StepHeader extends StatelessWidget {
  const StepHeader({
    super.key,
    required this.step,
    required this.title,
    required this.body,
  });

  final int step;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.signInStepOf(step, 3),
          style: context.text.labelMedium?.copyWith(color: c.accentText),
        ),
        SizedBox(height: AppSpacing.xs.h),
        Semantics(
          header: true,
          child: Text(title, style: context.text.displaySmall),
        ),
        SizedBox(height: AppSpacing.sm.h),
        Text(body, style: context.text.bodyMedium?.copyWith(color: c.inkMuted)),
        SizedBox(height: AppSpacing.lg.h),
      ],
    );
  }
}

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
