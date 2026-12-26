import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../data/rewards_repository.dart';
import '../domain/rewards_summary.dart';

/// Stamps and rewards of the signed-in customer; starts over when someone
/// else signs in.
final rewardsSummaryProvider = StreamProvider<RewardsSummary>((ref) {
  ref.watch(sessionControllerProvider.select((s) => s?.userId));
  return ref.watch(rewardsRepositoryProvider).watchSummary();
});
