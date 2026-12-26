import '../../cart/domain/cart.dart';
import '../../rewards/data/loyalty_lookup_repository.dart';

/// The counter order being built on the tablet.
final class PosTicket {
  const PosTicket({
    required this.cart,
    this.tipPercent = 0,
    this.member,
    this.isLookupMissed = false,
    this.customerName = '',
    this.tableLabel = '',
  });

  final Cart cart;

  /// 0, 5, 10 or 15.
  final int tipPercent;

  /// Loyalty member attached by phone lookup.
  final LoyaltyMember? member;

  /// The last lookup found nobody; shown under the phone field.
  final bool isLookupMissed;

  /// Name for the cup; empty uses the member's name or "Walk-in".
  final String customerName;

  /// Empty means takeaway.
  final String tableLabel;

  static const tipOptions = [0, 5, 10, 15];

  int get tipMinor => (cart.subtotalMinor * tipPercent + 50) ~/ 100;

  int get totalMinor => cart.totalMinor + tipMinor;

  PosTicket copyWith({
    Cart? cart,
    int? tipPercent,
    LoyaltyMember? member,
    bool clearMember = false,
    bool? isLookupMissed,
    String? customerName,
    String? tableLabel,
  }) => PosTicket(
    cart: cart ?? this.cart,
    tipPercent: tipPercent ?? this.tipPercent,
    member: clearMember ? null : member ?? this.member,
    isLookupMissed: isLookupMissed ?? this.isLookupMissed,
    customerName: customerName ?? this.customerName,
    tableLabel: tableLabel ?? this.tableLabel,
  );
}
