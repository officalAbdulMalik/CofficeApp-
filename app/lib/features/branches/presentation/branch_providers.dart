import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permission.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/models/branch.dart';
import '../../../core/network/live_updates.dart';
import '../../../core/storage/key_value_store.dart';
import '../../../core/storage/storage_keys.dart';
import '../data/branch_repository.dart';

final branchesProvider = StreamProvider<List<Branch>>(
  (ref) => ref.watch(branchRepositoryProvider).watchBranches(),
);

/// The branch the customer picked, or the one a staff tablet belongs to.
/// Null until someone picks one.
final selectedBranchIdProvider = NotifierProvider<SelectedBranchId, int?>(
  SelectedBranchId.new,
);

class SelectedBranchId extends Notifier<int?> {
  @override
  int? build() {
    final (home, isFixed) = ref.watch(
      sessionControllerProvider.select(
        (s) => (
          s?.branchId,
          s != null &&
              s.can(Permission.useStaffQueue) &&
              !s.can(Permission.manageAllBranches),
        ),
      ),
    );
    // Staff and managers only ever work at their own branch.
    if (isFixed) return home;
    final saved = ref
        .watch(keyValueStoreProvider)
        .getString(StorageKeys.branchId);
    return int.tryParse(saved ?? '') ?? home;
  }

  void select(int branchId) {
    state = branchId;
    unawaited(
      ref
          .read(keyValueStoreProvider)
          .setString(StorageKeys.branchId, '$branchId'),
    );
    ref.read(liveBranchIdProvider.notifier).listenTo(branchId);
  }
}

/// The selected branch, or the first one while nothing is picked. Null while
/// branches load.
final selectedBranchProvider = Provider<Branch?>((ref) {
  final id = ref.watch(selectedBranchIdProvider);
  return _pick(ref.watch(branchesProvider).value, id);
});

/// Id of [selectedBranchProvider] with its loading and error states, for
/// data that belongs to one branch. Changes only when the branch does.
final currentBranchIdProvider = Provider<AsyncValue<int>>((ref) {
  final id = ref.watch(selectedBranchIdProvider);
  final (branchId, error, stack) = ref.watch(
    branchesProvider.select(
      (branches) => (
        _pick(branches.value, id)?.id,
        branches.hasValue ? null : branches.error,
        branches.hasValue ? null : branches.stackTrace,
      ),
    ),
  );
  if (branchId != null) return AsyncData(branchId);
  if (error != null) return AsyncError(error, stack ?? StackTrace.empty);
  return const AsyncLoading();
});

Branch? _pick(List<Branch>? branches, int? id) {
  if (branches == null || branches.isEmpty) return null;
  return branches.firstWhere((b) => b.id == id, orElse: () => branches.first);
}
