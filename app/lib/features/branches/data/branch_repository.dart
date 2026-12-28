import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/branch.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/live_updates.dart';
import 'api_branch_repository.dart';

/// Branches with their open state, wait time and app ordering mode
/// (section 7 `GET /branches`, `POST /staff/branch/mode`).
abstract interface class BranchRepository {
  Stream<List<Branch>> watchBranches();

  Future<void> setOrderingMode(int branchId, AppOrderingMode mode);
}

final branchRepositoryProvider = Provider<BranchRepository>(
  (ref) => ApiBranchRepository(
    ref.watch(apiClientProvider),
    ref.watch(liveUpdatesProvider),
  ),
);
