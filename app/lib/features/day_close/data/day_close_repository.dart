import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/api_client.dart';
import '../domain/day_summary.dart';

/// End-of-day totals and drawer count (section 9).
abstract interface class DayCloseRepository {
  Future<DaySummary> fetchToday(int branchId);

  Future<DaySummary> closeDay(
    int branchId, {
    required int countedCashMinor,
    String? note,
  });
}

final class ApiDayCloseRepository implements DayCloseRepository {
  const ApiDayCloseRepository(this._dio);

  final Dio _dio;

  @override
  Future<DaySummary> fetchToday(int branchId) => apiCall(
    () async => _day(
      await _dio.get<Map<String, Object?>>(
        '/staff/day',
        queryParameters: {'branch_id': branchId},
      ),
    ),
  );

  @override
  Future<DaySummary> closeDay(
    int branchId, {
    required int countedCashMinor,
    String? note,
  }) => apiCall(
    () async => _day(
      await _dio.post<Map<String, Object?>>(
        '/staff/day/close',
        data: {
          'branch_id': branchId,
          'counted_cash': countedCashMinor,
          'note': ?note,
        },
      ),
    ),
  );

  static DaySummary _day(Response<Map<String, Object?>> response) =>
      DaySummary.fromJson(response.data!['day']! as Map<String, Object?>);
}

final dayCloseRepositoryProvider = Provider<DayCloseRepository>(
  (ref) => ApiDayCloseRepository(ref.watch(apiClientProvider)),
);
