/// The signed-in customer's profile and preferences (section 8, screen 11).
final class CustomerProfile {
  const CustomerProfile({
    required this.name,
    required this.phone,
    this.birthday,
    this.favouriteBranchId,
    this.isOrderNotificationsOn = true,
  });

  factory CustomerProfile.fromJson(Map<String, Object?> json) =>
      CustomerProfile(
        name: json['name']! as String,
        phone: json['phone'] as String? ?? '',
        birthday: DateTime.tryParse(json['birthday'] as String? ?? ''),
        favouriteBranchId: json['favourite_branch_id'] as int?,
        isOrderNotificationsOn: json['order_notifications']! as bool,
      );

  final String name;

  /// With country code, e.g. "+923001234567".
  final String phone;
  final DateTime? birthday;
  final int? favouriteBranchId;
  final bool isOrderNotificationsOn;

  /// Letter shown in the avatar.
  String get initial => name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();

  CustomerProfile copyWith({
    String? name,
    DateTime? birthday,
    int? favouriteBranchId,
    bool? isOrderNotificationsOn,
  }) => CustomerProfile(
    name: name ?? this.name,
    phone: phone,
    birthday: birthday ?? this.birthday,
    favouriteBranchId: favouriteBranchId ?? this.favouriteBranchId,
    isOrderNotificationsOn:
        isOrderNotificationsOn ?? this.isOrderNotificationsOn,
  );
}
