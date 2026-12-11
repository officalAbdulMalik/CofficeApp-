import 'package:flutter/material.dart';

import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/empty_state.dart';

/// Stands in for a routed screen until its feature is built, so navigation
/// and redirects can be exercised end to end. Delete once every route has
/// its real screen.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ContentColumn(
          child: EmptyState(
            icon: Icons.construction_outlined,
            title: title,
            message: context.l10n.comingSoonMessage,
            actionLabel: actionLabel,
            onAction: onAction,
          ),
        ),
      ),
    );
  }
}
