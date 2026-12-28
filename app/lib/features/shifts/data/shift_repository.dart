import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/api_client.dart';

enum ClockType {
  clockIn('in'),
  clockOut('out');

  const ClockType(this.apiName);

  final String apiName;
}

/// Someone just clocked in or out on this tablet.
typedef ClockResult = ({String name, DateTime at});

/// A published shift; times are the branch's own, e.g. "07:00".
typedef Shift = ({DateTime date, String starts, String ends});

/// Clock in and out, and the next two weeks of shifts (section 9).
abstract interface class ShiftRepository {
  /// Any team member can clock on the shared tablet with their own PIN.
  Future<ClockResult> clock(
    ClockType type, {
    required String pin,
    required int branchId,
  });

  Future<List<Shift>> fetchMyShifts();
}

final class ApiShiftRepository implements ShiftRepository {
  const ApiShiftRepository(this._dio);

  final Dio _dio;

  @override
  Future<ClockResult> clock(
    ClockType type, {
    required String pin,
    required int branchId,
  }) => apiCall(() async {
    final response = await _dio.post<Map<String, Object?>>(
      '/staff/clock',
      data: {'type': type.apiName, 'pin': pin, 'branch_id': branchId},
    );
    return (
      name: response.data!['name']! as String,
      at: DateTime.parse(response.data!['at']! as String).toLocal(),
    );
  });

  @override
  Future<List<Shift>> fetchMyShifts() => apiCall(() async {
    final response = await _dio.get<Map<String, Object?>>('/staff/shifts');
    return [
      for (final shift in response.data!['shifts']! as List<Object?>)
        if (shift case {
          'date': final String date,
          'starts': final String starts,
          'ends': final String ends,
        })
          (date: DateTime.parse(date), starts: starts, ends: ends),
    ];
  });
}

final shiftRepositoryProvider = Provider<ShiftRepository>(
  (ref) => ApiShiftRepository(ref.watch(apiClientProvider)),
);
