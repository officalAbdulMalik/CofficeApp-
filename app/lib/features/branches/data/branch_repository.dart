import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/branch.dart';

/// Branches with their open state, wait time and app ordering mode
/// (section 7 `GET /branches`, `POST /staff/branch/mode`).
abstract interface class BranchRepository {
  Stream<List<Branch>> watchBranches();

  Future<void> setOrderingMode(int branchId, AppOrderingMode mode);
}

final class SampleBranchRepository implements BranchRepository {
  SampleBranchRepository({List<Branch> branches = sampleBranches})
    : _branches = branches;

  static const sampleBranches = [
    Branch(id: 1, name: 'Ember', area: 'Saddar', isOpen: true, waitMinutes: 6),
    Branch(
      id: 2,
      name: 'Ember',
      area: 'University Rd',
      isOpen: true,
      waitMinutes: 9,
    ),
  ];

  List<Branch> _branches;
  final _changes = StreamController<List<Branch>>.broadcast();

  @override
  Stream<List<Branch>> watchBranches() async* {
    yield _branches;
    yield* _changes.stream;
  }

  @override
  Future<void> setOrderingMode(int branchId, AppOrderingMode mode) async {
    _branches = [
      for (final b in _branches)
        b.id == branchId ? b.copyWith(orderingMode: mode) : b,
    ];
    _changes.add(_branches);
  }

  void dispose() => unawaited(_changes.close());
}

final branchRepositoryProvider = Provider<BranchRepository>((ref) {
  final repository = SampleBranchRepository();
  ref.onDispose(repository.dispose);
  return repository;
});
