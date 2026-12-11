import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A loyalty member found by phone at the counter.
final class LoyaltyMember {
  const LoyaltyMember({
    required this.name,
    required this.maskedPhone,
    required this.stamps,
    this.goal = 10,
  });

  /// "Usman K."
  final String name;

  /// "0300 •••• 812"
  final String maskedPhone;
  final int stamps;
  final int goal;

  /// The next drink is free once the card is one stamp short of full.
  bool get isNextDrinkFree => stamps >= goal - 1;
}

/// Counter loyalty lookup by phone (section 9).
abstract interface class LoyaltyLookupRepository {
  /// Null when nobody has that number.
  Future<LoyaltyMember?> findByPhone(String digits);
}

final class SampleLoyaltyLookupRepository implements LoyaltyLookupRepository {
  const SampleLoyaltyLookupRepository();

  static const _members = {
    '3001234567': LoyaltyMember(
      name: 'Sara K.',
      maskedPhone: '0300 •••• 567',
      stamps: 7,
    ),
    '3004561812': LoyaltyMember(
      name: 'Usman K.',
      maskedPhone: '0300 •••• 812',
      stamps: 9,
    ),
  };

  @override
  Future<LoyaltyMember?> findByPhone(String digits) async {
    final national = digits.startsWith('0') ? digits.substring(1) : digits;
    return _members[national];
  }
}

final loyaltyLookupRepositoryProvider = Provider<LoyaltyLookupRepository>(
  (ref) => const SampleLoyaltyLookupRepository(),
);
