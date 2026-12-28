import 'package:dio/dio.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/live_query.dart';
import '../../../core/network/live_updates.dart';
import '../domain/menu_item.dart';
import 'menu_json.dart';
import 'menu_repository.dart';

final class ApiMenuRepository implements MenuRepository {
  const ApiMenuRepository(this._dio, this._live);

  final Dio _dio;
  final LiveUpdates _live;

  @override
  Stream<Menu> watchMenu({
    required int branchId,
    required MenuChannel channel,
  }) => liveQuery(
    _live,
    topics: const {LiveTopic.menu},
    pollEvery: const Duration(seconds: 30),
    fetch: () => apiCall(() async {
      final response = await _dio.get<Map<String, Object?>>(
        '/menu',
        queryParameters: {'branch_id': branchId, 'channel': channel.name},
      );
      return menuFromJson(response.data!);
    }),
  );

  @override
  Future<void> setSoldOut(
    int itemId, {
    required int branchId,
    required bool isSoldOut,
  }) async {
    await apiCall(
      () => _dio.post<Object?>(
        '/staff/items/$itemId/sold-out',
        data: {'branch_id': branchId, 'sold_out': isSoldOut},
      ),
    );
    _live.nudge(LiveTopic.menu);
  }
}
