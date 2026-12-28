import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/api_client.dart';
import '../domain/pickup.dart';

/// Pickup slots for a branch (section 7 `GET /slots`).
abstract interface class SlotRepository {
  Future<List<PickupSlot>> fetchSlots(int branchId);
}

final class ApiSlotRepository implements SlotRepository {
  const ApiSlotRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<PickupSlot>> fetchSlots(int branchId) => apiCall(() async {
    final response = await _dio.get<Map<String, Object?>>(
      '/slots',
      queryParameters: {'branch_id': branchId},
    );
    return [
      for (final slot in response.data!['slots']! as List<Object?>)
        if (slot case {'start': final String start, 'full': final bool full})
          PickupSlot(start: DateTime.parse(start).toLocal(), isFull: full),
    ];
  });
}

final slotRepositoryProvider = Provider<SlotRepository>(
  (ref) => ApiSlotRepository(ref.watch(apiClientProvider)),
);
