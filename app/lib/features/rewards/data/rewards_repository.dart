import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/live_query.dart';
import '../../../core/network/live_updates.dart';
import '../domain/rewards_summary.dart';

/// Stamps and free drinks (section 7 `GET /me/rewards`).
abstract interface class RewardsRepository {
  /// Emits the balance at once, then again after orders change it.
  Stream<RewardsSummary> watchSummary();
}

final class ApiRewardsRepository implements RewardsRepository {
  const ApiRewardsRepository(this._dio, this._live);

  final Dio _dio;
  final LiveUpdates _live;

  @override
  Stream<RewardsSummary> watchSummary() => liveQuery(
    _live,
    topics: const {LiveTopic.orders, LiveTopic.notifications},
    pollEvery: const Duration(seconds: 30),
    fetch: () => apiCall(() async {
      final response = await _dio.get<Map<String, Object?>>('/me/rewards');
      return RewardsSummary.fromJson(response.data!);
    }),
  );
}

final rewardsRepositoryProvider = Provider<RewardsRepository>(
  (ref) => ApiRewardsRepository(
    ref.watch(apiClientProvider),
    ref.watch(liveUpdatesProvider),
  ),
);
