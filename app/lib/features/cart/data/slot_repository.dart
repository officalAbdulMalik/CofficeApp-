import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/pickup.dart';

/// Pickup slots for a branch (section 7 `GET /slots`).
abstract interface class SlotRepository {
  Future<List<PickupSlot>> fetchSlots({
    required int branchId,
    required DateTime now,
  });
}

/// Five-minute slots from the next round time; every third is full, so the
/// disabled state is visible in the prototype.
final class SampleSlotRepository implements SlotRepository {
  const SampleSlotRepository();

  static const slotCount = 6;
  static const slotMinutes = 5;

  @override
  Future<List<PickupSlot>> fetchSlots({
    required int branchId,
    required DateTime now,
  }) async {
    final roundedUp = now.minute - now.minute % slotMinutes + slotMinutes;
    final first = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      roundedUp,
    ).add(const Duration(minutes: slotMinutes));
    return [
      for (var i = 0; i < slotCount; i++)
        PickupSlot(
          start: first.add(Duration(minutes: slotMinutes * i)),
          isFull: i % 3 == 1,
        ),
    ];
  }
}

final slotRepositoryProvider = Provider<SlotRepository>(
  (ref) => const SampleSlotRepository(),
);
