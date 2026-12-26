import '../../cart/domain/cart.dart';
import '../../rewards/data/loyalty_lookup_repository.dart';

/// How the counter customer pays (section 9).
enum PosPayment { card, cash, qr }

/// The counter order being built on the tablet.
final class PosTicket {
  const PosTicket({
    required this.cart,
    this.tipPercent = 0,
    this.member,
    this.isLookupMissed = false,
  });

  final Cart cart;

  /// 0, 5, 10 or 15.
  final int tipPercent;

  /// Loyalty member attached by phone lookup.
  final LoyaltyMember? member;

  /// The last lookup found nobody; shown under the phone field.
  final bool isLookupMissed;

  static const tipOptions = [0, 5, 10, 15];

  int get tipMinor => (cart.subtotalMinor * tipPercent + 50) ~/ 100;

  int get totalMinor => cart.totalMinor + tipMinor;

  PosTicket copyWith({
    Cart? cart,
    int? tipPercent,
    LoyaltyMember? member,
    bool clearMember = false,
    bool? isLookupMissed,
  }) => PosTicket(
    cart: cart ?? this.cart,
    tipPercent: tipPercent ?? this.tipPercent,
    member: clearMember ? null : member ?? this.member,
    isLookupMissed: isLookupMissed ?? this.isLookupMissed,
  );
}
