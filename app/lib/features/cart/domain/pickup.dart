/// A 5-minute pickup window (section 6.2). Full slots stay visible but
/// cannot be picked.
final class PickupSlot {
  const PickupSlot({required this.start, required this.isFull});

  final DateTime start;
  final bool isFull;

  /// Same time even after the slots load again.
  @override
  bool operator ==(Object other) => other is PickupSlot && other.start == start;

  @override
  int get hashCode => start.hashCode;
}

/// ASAP by default; a slot only after the customer taps "Change".
sealed class PickupChoice {
  const PickupChoice();
}

final class PickupAsap extends PickupChoice {
  const PickupAsap();
}

final class PickupAt extends PickupChoice {
  const PickupAt(this.slot);

  final PickupSlot slot;
}
