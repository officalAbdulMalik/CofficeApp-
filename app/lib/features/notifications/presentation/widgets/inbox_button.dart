import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/context_ext.dart';
import '../notification_providers.dart';

/// Bell that opens the inbox, with a dot while something is unread.
class InboxButton extends ConsumerWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unread = ref.watch(unreadCountProvider);
    return IconButton(
      tooltip: unread == 0 ? l10n.homeInbox : l10n.homeInboxUnread(unread),
      onPressed: () => context.pushNamed(AppRoutes.inbox.name),
      icon: Badge(
        isLabelVisible: unread > 0,
        smallSize: AppSizes.badge,
        backgroundColor: context.colors.accent,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}
