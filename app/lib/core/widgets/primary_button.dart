import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_sizes.dart';
import '../theme/app_typography.dart';
import '../theme/context_ext.dart';

enum PrimaryButtonTone {
  /// Ink fill (light palette) or amber fill (bar dark palette).
  normal,

  /// Confirming a destructive action, e.g. "Delete my account".
  danger,

  /// Light button on a dark inverse screen, e.g. order status.
  inverse,
}

/// The one main action of a screen. Full width, 56 px, pinned to the bottom.
///
/// Pass [trailing] for a value shown on the right ("Add to cart · $5.40").
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailing,
    this.tone = PrimaryButtonTone.normal,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? trailing;
  final PrimaryButtonTone tone;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color bg, Color fg) = switch (tone) {
      PrimaryButtonTone.normal => (c.primary, c.onPrimary),
      PrimaryButtonTone.danger => (c.danger, c.onDanger),
      PrimaryButtonTone.inverse => (c.onInverse, c.inverse),
    };
    final style = FilledButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      disabledBackgroundColor: isLoading ? bg : null,
      disabledForegroundColor: isLoading ? fg : null,
    );

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        style: style,
        child: isLoading
            ? _Spinner(color: fg, semanticLabel: label)
            : _Label(label: label, trailing: trailing),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.label, required this.trailing});

  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final value = trailing;
    if (value == null) return Text(label, textAlign: TextAlign.center);
    return Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: AppTypography.numeric(16)),
      ],
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner({required this.color, required this.semanticLabel});

  final Color color;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final size = AppSizes.icon.r;
    return Semantics(
      label: semanticLabel,
      child: SizedBox.square(
        dimension: size,
        child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
      ),
    );
  }
}
