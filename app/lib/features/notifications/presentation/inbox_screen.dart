import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/screen_title_bar.dart';
import '../../orders/presentation/widgets/order_dates.dart';
import '../data/notifications_repository.dart';
import '../domain/app_notification.dart';
import 'notification_providers.dart';

/// Order updates, rewards and offers, newest first. Opening it marks
/// everything read on the server, but new messages keep their dot until the
/// screen closes.
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  final _unreadOnOpen = <int>{};

  @override
  void initState() {
    super.initState();
    ref.listenManual(notificationsProvider, (_, next) {
      final unread = [
        for (final n in next.value ?? const <AppNotification>[])
          if (!n.isRead) n.id,
      ];
      if (unread.isEmpty) return;
      _unreadOnOpen.addAll(unread);
      unawaited(_markRead());
    }, fireImmediately: true);
  }

  Future<void> _markRead() async {
    try {
      await ref.read(notificationsRepositoryProvider).markAllRead();
    } on ApiException {
      // The dot simply stays until the next visit.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ContentColumn(
          child: Column(
            children: [
              ScreenTitleBar(title: l10n.inboxTitle),
              Expanded(
                child: switch (ref.watch(notificationsProvider)) {
                  AsyncData(value: []) => EmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: l10n.inboxEmptyTitle,
                    message: l10n.inboxEmptyMessage,
                  ),
                  AsyncData(:final value) => ListView.separated(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen.w,
                      vertical: AppSpacing.sm.h,
                    ),
                    itemCount: value.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (_, i) => _MessageRow(
                      message: value[i],
                      isNew: _unreadOnOpen.contains(value[i].id),
                    ),
                  ),
                  AsyncError() => ErrorState(
                    onRetry: () => ref.invalidate(notificationsProvider),
                  ),
                  _ => Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen.w,
                    ),
                    child: const LoadingSkeleton(),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageRow extends StatelessWidget {
  const _MessageRow({required this.message, required this.isNew});

  final AppNotification message;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final orderId = message.orderId;
    final at = message.createdAt;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: orderId == null
          ? null
          : () => context.pushNamed(
              AppRoutes.orderStatus.name,
              pathParameters: {'orderId': '$orderId'},
            ),
      leading: Badge(
        isLabelVisible: isNew,
        backgroundColor: context.colors.accent,
        child: Icon(
          orderId == null ? Icons.redeem_rounded : Icons.local_cafe_outlined,
        ),
      ),
      title: Text(message.title, style: context.text.titleSmall),
      subtitle: Text(
        [
          if (message.body.isNotEmpty) message.body,
          '${orderDayLabel(context, at)}, ${orderTimeLabel(context, at)}',
        ].join('\n'),
        style: context.text.bodySmall,
      ),
    );
  }
}
