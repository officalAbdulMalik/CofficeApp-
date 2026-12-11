import 'package:flutter/material.dart';

import '../config/app_config.dart';

/// Centres customer content in a column no wider than 520 px on tablets.
/// Has no effect on phones.
class ContentColumn extends StatelessWidget {
  const ContentColumn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppConfig.customerMaxContentWidth,
        ),
        child: child,
      ),
    );
  }
}
