import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/branch.dart';
import '../data/branch_repository.dart';

final branchesProvider = StreamProvider<List<Branch>>(
  (ref) => ref.watch(branchRepositoryProvider).watchBranches(),
);

/// The branch the customer orders from (and the tablet belongs to).
final selectedBranchIdProvider = NotifierProvider<SelectedBranchId, int>(
  SelectedBranchId.new,
);

class SelectedBranchId extends Notifier<int> {
  @override
  int build() => 1;

  void select(int branchId) => state = branchId;
}

/// The selected branch, or null while branches load.
final selectedBranchProvider = Provider<Branch?>((ref) {
  final id = ref.watch(selectedBranchIdProvider);
  final branches = ref.watch(branchesProvider).value;
  if (branches == null || branches.isEmpty) return null;
  return branches.firstWhere((b) => b.id == id, orElse: () => branches.first);
});
