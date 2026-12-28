import 'package:flutter/material.dart';

import '../theme/context_ext.dart';

/// Recolors text and icons for content placed on an inverse (dark) surface,
/// so `context.text` styles read correctly inside it. Put a [Builder] (or a
/// widget of its own) in between: the caller's own `context` keeps the light
/// colors.
class OnInverse extends StatelessWidget {
  const OnInverse({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final theme = Theme.of(context);
    final text = theme.textTheme.apply(
      bodyColor: c.onInverse,
      displayColor: c.onInverse,
    );
    return Theme(
      data: theme.copyWith(
        textTheme: text.copyWith(
          bodySmall: text.bodySmall?.copyWith(color: c.onInverseMuted),
        ),
        iconTheme: theme.iconTheme.copyWith(color: c.onInverse),
        snackBarTheme: theme.snackBarTheme.copyWith(
          backgroundColor: c.onInverse,
          actionTextColor: c.accentText,
          contentTextStyle: theme.snackBarTheme.contentTextStyle?.copyWith(
            color: c.inverse,
          ),
        ),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: c.onInverse),
        child: child,
      ),
    );
  }
}
