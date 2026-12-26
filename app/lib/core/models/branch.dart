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
    this.address,
    this.phone,
    this.mapUrl,
    this.hours = '',
  });

  factory Branch.fromJson(Map<String, Object?> json) => Branch(
    id: json['id']! as int,
    name: json['name']! as String,
    area: json['area']! as String,
    isOpen: json['is_open']! as bool,
    waitMinutes: (json['wait_minutes'] as num?)?.round() ?? 0,
    orderingMode: AppOrderingMode.values.firstWhere(
      (mode) => mode.name == json['app_ordering_mode'],
      orElse: () => AppOrderingMode.off,
    ),
    address: json['address'] as String?,
    phone: json['phone'] as String?,
    mapUrl: json['map_url'] as String?,
    hours: [
      for (final row in json['hours'] as List<Object?>? ?? const [])
        if (row case {'days': final String days, 'time': final String time})
          '$days $time',
    ].join('\n'),
  );

  final int id;

  /// Café brand name, e.g. "Ember".
  final String name;

  /// Neighbourhood shown after the name, e.g. "Saddar".
  final String area;
  final bool isOpen;

  /// Current ready-in estimate for an ASAP order.
  final int waitMinutes;
  final AppOrderingMode orderingMode;
  final String? address;
  final String? phone;
  final String? mapUrl;

  /// Opening hours, one line per group of days.
  final String hours;

  /// "Ember · Saddar".
  String get fullName => '$name · $area';

  bool get isTakingAppOrders => isOpen && orderingMode != AppOrderingMode.off;

  Branch copyWith({int? waitMinutes, AppOrderingMode? orderingMode}) => Branch(
    id: id,
    name: name,
    area: area,
    isOpen: isOpen,
    waitMinutes: waitMinutes ?? this.waitMinutes,
    orderingMode: orderingMode ?? this.orderingMode,
    address: address,
    phone: phone,
    mapUrl: mapUrl,
    hours: hours,
  );
}
