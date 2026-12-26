import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/live_query.dart';
import '../../../core/network/live_updates.dart';
import '../domain/app_notification.dart';

/// The customer's in-app inbox (section 7 `GET /me/notifications`).
abstract interface class NotificationsRepository {
  /// Emits the newest messages at once, then again when one arrives.
  Stream<List<AppNotification>> watchNotifications();

  Future<void> markAllRead();
}

final class ApiNotificationsRepository implements NotificationsRepository {
  const ApiNotificationsRepository(this._dio, this._live);

  final Dio _dio;
  final LiveUpdates _live;

  @override
  Stream<List<AppNotification>> watchNotifications() => liveQuery(
    _live,
    topics: const {LiveTopic.notifications},
    pollEvery: const Duration(seconds: 15),
    fetch: () => apiCall(() async {
      final response = await _dio.get<Map<String, Object?>>(
        '/me/notifications',
      );
      return [
        for (final item in response.data!['notifications']! as List<Object?>)
          AppNotification.fromJson(item! as Map<String, Object?>),
      ];
    }),
  );

  @override
  Future<void> markAllRead() async {
    await apiCall(() => _dio.post<Object?>('/me/notifications/read'));
    _live.nudge(LiveTopic.notifications);
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => ApiNotificationsRepository(
    ref.watch(apiClientProvider),
    ref.watch(liveUpdatesProvider),
  ),
);
