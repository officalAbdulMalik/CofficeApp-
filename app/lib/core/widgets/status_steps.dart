import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_radius.dart';
import '../theme/app_sizes.dart';
import '../theme/app_spacing.dart';
import '../theme/context_ext.dart';

enum _StepState { done, current, pending }

/// Horizontal order progress: Received → Making → Ready.
///
/// Drawn for the dark order-status screen by default; set [isOnInverse] to
/// false to place it on a light surface.
class StatusSteps extends StatelessWidget {
  const StatusSteps({
    super.key,
    required this.labels,
    required this.currentIndex,
    this.isOnInverse = true,
  });

  final List<String> labels;

  /// Index of the step in progress. Steps before it are done.
  final int currentIndex;
  final bool isOnInverse;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) SizedBox(width: AppSpacing.sm.w),
          Expanded(
            child: _Step(
              label: labels[i],
              state: i < currentIndex
                  ? _StepState.done
                  : i == currentIndex
                  ? _StepState.current
                  : _StepState.pending,
              isOnInverse: isOnInverse,
            ),
          ),
        ],
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.label,
    required this.state,
    required this.isOnInverse,
  });

  final String label;
  final _StepState state;
  final bool isOnInverse;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final bar = switch (state) {
      _StepState.done => isOnInverse ? c.onInverseSuccess : c.success,
      _StepState.current => isOnInverse ? c.accentLight : c.accent,
      _StepState.pending => isOnInverse ? c.inverseTrack : c.track,
    };
    final fg = state == _StepState.pending
        ? c.inkDisabled
        : (isOnInverse ? c.onInverse : c.ink);
    final semantic = switch (state) {
      _StepState.done => l10n.commonStepDone(label),
      _StepState.current => l10n.commonStepCurrent(label),
      _StepState.pending => l10n.commonStepPending(label),
    };

    return Semantics(
      label: semantic,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: AppSizes.statusStep.h,
            decoration: BoxDecoration(
              color: bar,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            label,
            style: context.text.labelMedium?.copyWith(
              color: fg,
              fontWeight: state == _StepState.current
                  ? FontWeight.w700
                  : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
