import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permission.dart';
import '../../../core/auth/session_controller.dart';
import '../data/notifications_repository.dart';
import '../domain/app_notification.dart';

/// The signed-in customer's inbox; empty for guests and staff.
final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final session = ref.watch(sessionControllerProvider);
  if (session == null || session.can(Permission.useStaffQueue)) {
    return Stream.value(const []);
  }
  return ref.watch(notificationsRepositoryProvider).watchNotifications();
});

final unreadCountProvider = Provider<int>(
  (ref) =>
      ref.watch(notificationsProvider).value?.where((n) => !n.isRead).length ??
      0,
);
