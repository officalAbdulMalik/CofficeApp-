import 'package:dio/dio.dart';

import '../../../core/models/branch.dart';
import '../../../core/network/api_call.dart';
import '../../../core/network/live_query.dart';
import '../../../core/network/live_updates.dart';
import 'branch_repository.dart';

final class ApiBranchRepository implements BranchRepository {
  const ApiBranchRepository(this._dio, this._live);

  final Dio _dio;
  final LiveUpdates _live;

  @override
  Stream<List<Branch>> watchBranches() => liveQuery(
    _live,
    topics: const {LiveTopic.branches},
    pollEvery: const Duration(seconds: 30),
    fetch: () => apiCall(() async {
      final response = await _dio.get<Map<String, Object?>>('/branches');
      return [
        for (final branch in response.data!['branches']! as List<Object?>)
          Branch.fromJson(branch! as Map<String, Object?>),
      ];
    }),
  );

  @override
  Future<void> setOrderingMode(int branchId, AppOrderingMode mode) async {
    await apiCall(
      () => _dio.post<Object?>(
        '/staff/branch/mode',
        data: {'branch_id': branchId, 'mode': mode.name},
      ),
    );
    _live.nudge(LiveTopic.branches);
  }
}
