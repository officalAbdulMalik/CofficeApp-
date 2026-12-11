import 'package:flutter/material.dart';

/// Outlined full-width 52 px button for the less important action
/// ("Log out", "Keep my account", "Cancel").
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final text = Text(label, textAlign: TextAlign.center);
    final glyph = icon;
    return SizedBox(
      width: double.infinity,
      child: glyph == null
          ? OutlinedButton(onPressed: onPressed, child: text)
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(glyph),
              label: text,
            ),
    );
  }
}
