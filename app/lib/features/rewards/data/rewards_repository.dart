import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/rewards_summary.dart';

abstract interface class RewardsRepository {
  Future<RewardsSummary> fetchSummary();
}

/// Sara's seed loyalty: 7 of 10 stamps and a birthday drink.
final class SampleRewardsRepository implements RewardsRepository {
  SampleRewardsRepository({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  @override
  Future<RewardsSummary> fetchSummary() async => RewardsSummary(
    stamps: 7,
    rewards: [
      Reward(
        title: 'Free birthday drink',
        detail: 'Any size',
        expiresAt: _clock().add(const Duration(days: 7)),
      ),
    ],
  );
}

final rewardsRepositoryProvider = Provider<RewardsRepository>(
  (ref) => SampleRewardsRepository(),
);
