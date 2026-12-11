/// The signed-in customer's profile and preferences (section 8, screen 11).
final class CustomerProfile {
  const CustomerProfile({
    required this.name,
    required this.phone,
    this.birthday,
    this.paymentLabel,
    this.isOrderNotificationsOn = true,
  });

  final String name;

  /// Display form with country code, e.g. "+92 300 1234567".
  final String phone;
  final DateTime? birthday;

  /// Default payment method, e.g. "Visa ···· 4417". Null when none saved.
  final String? paymentLabel;
  final bool isOrderNotificationsOn;

  /// Letter shown in the avatar.
  String get initial => name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();

  CustomerProfile copyWith({
    String? name,
    DateTime? birthday,
    bool? isOrderNotificationsOn,
  }) => CustomerProfile(
    name: name ?? this.name,
    phone: phone,
    birthday: birthday ?? this.birthday,
    paymentLabel: paymentLabel,
    isOrderNotificationsOn:
        isOrderNotificationsOn ?? this.isOrderNotificationsOn,
  );
}
