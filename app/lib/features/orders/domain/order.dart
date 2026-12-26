/// Status flow from section 6.4: new → making → ready → picked up.
enum OrderStatus {
  received,
  making,
  ready,
  pickedUp,
  cancelled;

  bool get isActive => this == received || this == making || this == ready;

  /// Index in the customer's 3-step tracker (Received, Making, Ready).
  int get stepIndex => switch (this) {
    received => 0,
    making => 1,
    ready || pickedUp => 2,
    cancelled => 0,
  };
}

/// Where an order came from; every channel lands in the same queue.
enum OrderChannel { app, web, counter, table }

final class OrderLine {
  const OrderLine({
    required this.name,
    this.itemId,
    required this.unitPriceMinor,
    this.qty = 1,
    this.choiceNames = const [],
    this.isDrink = true,
  });

  final String name;

  /// Menu item, for "Order again". Null for items no longer on the menu.
  final int? itemId;

  /// Size first, then milk and extras, in the fixed build order the bar
  /// reads (section 9).
  final List<String> choiceNames;
  final int qty;
  final int unitPriceMinor;
  final bool isDrink;

  int get totalMinor => unitPriceMinor * qty;
}

final class Order {
  const Order({
    required this.id,
    required this.code,
    required this.customerName,
    required this.channel,
    required this.status,
    required this.branchName,
    required this.placedAt,
    required this.pickupAt,
    required this.lines,
    required this.taxMinor,
    this.customerId,
    this.tableLabel,
    this.shelfCode,
    this.statusChangedAt,
    this.paymentLabel,
    this.isFreeReward = false,
    this.tipMinor = 0,
  });

  final int id;

  /// Short code shown to people, e.g. "A-214".
  final String code;

  /// Name on the cup.
  final String customerName;

  /// Signed-in customer who placed it; null for walk-ins.
  final int? customerId;
  final OrderChannel channel;

  /// "Table 5" for table orders.
  final String? tableLabel;
  final OrderStatus status;
  final String branchName;
  final DateTime placedAt;
  final DateTime pickupAt;
  final List<OrderLine> lines;
  final int taxMinor;

  /// Pickup shelf assigned when the order is ready, e.g. "B14".
  final String? shelfCode;

  /// When the current status began; drives the bar's waiting timers.
  final DateTime? statusChangedAt;

  /// "Visa ···· 4417", "Cash".
  final String? paymentLabel;

  /// Paid with a free-drink reward.
  final bool isFreeReward;

  /// Counter tip for the team (section 9).
  final int tipMinor;

  int get subtotalMinor => lines.fold(0, (sum, l) => sum + l.totalMinor);

  int get totalMinor => isFreeReward ? 0 : subtotalMinor + taxMinor + tipMinor;

  int get stampsEarned => status == OrderStatus.pickedUp && !isFreeReward
      ? lines.where((l) => l.isDrink).fold(0, (sum, l) => sum + l.qty)
      : 0;

  bool get isActive => status.isActive;

  /// Since when the current ticket has been waiting in its column.
  DateTime get waitingSince => statusChangedAt ?? placedAt;

  Order copyWith({
    OrderStatus? status,
    DateTime? pickupAt,
    String? shelfCode,
    DateTime? statusChangedAt,
  }) => Order(
    id: id,
    code: code,
    customerName: customerName,
    customerId: customerId,
    channel: channel,
    tableLabel: tableLabel,
    status: status ?? this.status,
    branchName: branchName,
    placedAt: placedAt,
    pickupAt: pickupAt ?? this.pickupAt,
    lines: lines,
    taxMinor: taxMinor,
    shelfCode: shelfCode ?? this.shelfCode,
    statusChangedAt: statusChangedAt ?? this.statusChangedAt,
    paymentLabel: paymentLabel,
    isFreeReward: isFreeReward,
    tipMinor: tipMinor,
  );
}

/// What a client sends to place an order; the server assigns code, status
/// and shelf.
final class OrderDraft {
  const OrderDraft({
    required this.customerName,
    required this.channel,
    required this.branchName,
    required this.lines,
    required this.taxMinor,
    this.customerId,
    this.pickupAt,
    this.paymentLabel,
    this.tableLabel,
    this.tipMinor = 0,
  });

  final String customerName;
  final int? customerId;
  final OrderChannel channel;
  final String branchName;
  final List<OrderLine> lines;
  final int taxMinor;

  /// Null means ASAP.
  final DateTime? pickupAt;
  final String? paymentLabel;
  final String? tableLabel;
  final int tipMinor;
}
