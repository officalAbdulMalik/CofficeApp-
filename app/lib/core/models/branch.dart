/// How the branch is taking app and website orders (section 6.3).
enum AppOrderingMode {
  /// Normal.
  on,

  /// New app orders get +10 min on pickup.
  busy,

  /// App ordering paused; the counter still works.
  off,
}

/// A café location. Shared by Home, checkout and the staff tablet.
final class Branch {
  const Branch({
    required this.id,
    required this.name,
    required this.area,
    required this.isOpen,
    required this.waitMinutes,
    this.orderingMode = AppOrderingMode.on,
  });

  final int id;

  /// Café brand name, e.g. "Ember".
  final String name;

  /// Neighbourhood shown after the name, e.g. "Saddar".
  final String area;
  final bool isOpen;

  /// Current ready-in estimate for an ASAP order.
  final int waitMinutes;
  final AppOrderingMode orderingMode;

  Branch copyWith({int? waitMinutes, AppOrderingMode? orderingMode}) => Branch(
    id: id,
    name: name,
    area: area,
    isOpen: isOpen,
    waitMinutes: waitMinutes ?? this.waitMinutes,
    orderingMode: orderingMode ?? this.orderingMode,
  );
}
