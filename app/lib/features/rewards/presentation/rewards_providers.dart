import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/rewards_repository.dart';
import '../domain/rewards_summary.dart';

final rewardsSummaryProvider = FutureProvider<RewardsSummary>(
  (ref) => ref.watch(rewardsRepositoryProvider).fetchSummary(),
);
