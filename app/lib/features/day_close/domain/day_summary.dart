/// Today's sales at one branch, for closing the drawer (section 9).
final class DaySummary {
  const DaySummary({
    required this.date,
    required this.orderCount,
    required this.salesMinor,
    required this.tipsMinor,
    required this.refundsMinor,
    required this.cashMinor,
    required this.cardMinor,
    required this.qrMinor,
    required this.openOrderCount,
    this.isClosed = false,
    this.countedCashMinor,
  });

  factory DaySummary.fromJson(Map<String, Object?> json) => DaySummary(
    date: DateTime.parse(json['date']! as String),
    orderCount: json['orders']! as int,
    salesMinor: json['sales']! as int,
    tipsMinor: json['tips']! as int,
    refundsMinor: json['refunds']! as int,
    cashMinor: json['cash']! as int,
    cardMinor: json['card']! as int,
    qrMinor: json['qr']! as int,
    openOrderCount: json['open_orders']! as int,
    isClosed: json['is_closed']! as bool,
    countedCashMinor: json['counted_cash'] as int?,
  );

  final DateTime date;
  final int orderCount;
  final int salesMinor;
  final int tipsMinor;
  final int refundsMinor;

  /// Cash the drawer should hold from today's orders.
  final int cashMinor;
  final int cardMinor;
  final int qrMinor;

  /// Tickets still on the queue; the day can't close until there are none.
  final int openOrderCount;
  final bool isClosed;

  /// What was counted when the day closed.
  final int? countedCashMinor;
}
