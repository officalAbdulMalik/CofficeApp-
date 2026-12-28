/// Status flow from section 6.4: new → making → ready → picked up.
enum OrderStatus {
  received,
  making,
  ready,
  pickedUp,
  cancelled;

  bool get isActive => this == received || this == making || this == ready;

  /// Index in the customer's 3-step tracker (Received, Making, Ready). One
  /// past the end once picked up, so every step reads as done.
  int get stepIndex => switch (this) {
    received => 0,
    making => 1,
    ready => 2,
    pickedUp => 3,
    cancelled => 0,
  };
}

/// Where an order came from; every channel lands in the same queue.
enum OrderChannel { app, web, counter, table }

/// How an order was paid (section 9). `reward` means a free drink covered it.
enum PaymentMethod { cash, card, qr, reward }

enum PaymentStatus {
  /// Pay at the counter on pickup.
  pending,
  paid,
  refunded,

  /// Cancelled before anything was paid.
  voided,
}

final class OrderLine {
  const OrderLine({
    required this.name,
    this.itemId,
    required this.unitPriceMinor,
    this.qty = 1,
    this.choiceNames = const [],
    this.choiceIds = const [],
    this.isDrink = true,
  });

  final String name;

  /// Menu item, for "Order again". Null for items no longer on the menu.
  final int? itemId;

  /// Size first, then milk and extras, in the fixed build order the bar
  /// reads (section 9).
  final List<String> choiceNames;

  /// Ids matching [choiceNames]; the server prices the drink from these.
  final List<String> choiceIds;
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
    this.branchId,
    this.tableLabel,
    this.shelfCode,
    this.statusChangedAt,
    this.paymentMethod,
    this.paymentStatus = PaymentStatus.paid,
    this.hasUsedReward = false,
    this.discountMinor = 0,
    this.tipMinor = 0,
    this.lateMinutes = 0,
    this.cancelReason,
    this.receiptUrl,
    int? stampsEarned,
  }) : _stampsEarned = stampsEarned;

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
  final int? branchId;
  final String branchName;
  final DateTime placedAt;
  final DateTime pickupAt;
  final List<OrderLine> lines;
  final int taxMinor;

  /// Pickup shelf assigned when the order is ready, e.g. "B14".
  final String? shelfCode;

  /// When the current status began; drives the bar's waiting timers.
  final DateTime? statusChangedAt;

  /// Null until the customer pays.
  final PaymentMethod? paymentMethod;
  final PaymentStatus paymentStatus;

  /// A free-drink reward was used on this order.
  final bool hasUsedReward;

  /// What the reward took off.
  final int discountMinor;

  /// Counter tip for the team (section 9).
  final int tipMinor;

  /// How long the customer asked the bar to hold it.
  final int lateMinutes;
  final String? cancelReason;

  /// Printable receipt on the café website.
  final String? receiptUrl;
  final int? _stampsEarned;

  int get subtotalMinor => lines.fold(0, (sum, l) => sum + l.totalMinor);

  int get totalMinor => subtotalMinor - discountMinor + taxMinor + tipMinor;

  /// The reward covered the whole order.
  bool get isFreeReward => hasUsedReward && totalMinor == 0;

  bool get isPaymentDue => paymentStatus == PaymentStatus.pending;

  int get stampsEarned {
    final fromServer = _stampsEarned;
    if (fromServer != null) return fromServer;
    if (status != OrderStatus.pickedUp) return 0;
    final drinks = lines
        .where((l) => l.isDrink)
        .fold(0, (sum, l) => sum + l.qty);
    return hasUsedReward && drinks > 0 ? drinks - 1 : drinks;
  }

  bool get isActive => status.isActive;

  /// Since when the current ticket has been waiting in its column.
  DateTime get waitingSince => statusChangedAt ?? placedAt;

  Order copyWith({
    OrderStatus? status,
    DateTime? pickupAt,
    String? shelfCode,
    DateTime? statusChangedAt,
    PaymentMethod? paymentMethod,
    PaymentStatus? paymentStatus,
    int? lateMinutes,
    String? cancelReason,
  }) => Order(
    id: id,
    code: code,
    customerName: customerName,
    customerId: customerId,
    channel: channel,
    tableLabel: tableLabel,
    status: status ?? this.status,
    branchId: branchId,
    branchName: branchName,
    placedAt: placedAt,
    pickupAt: pickupAt ?? this.pickupAt,
    lines: lines,
    taxMinor: taxMinor,
    shelfCode: shelfCode ?? this.shelfCode,
    statusChangedAt: statusChangedAt ?? this.statusChangedAt,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    paymentStatus: paymentStatus ?? this.paymentStatus,
    hasUsedReward: hasUsedReward,
    discountMinor: discountMinor,
    tipMinor: tipMinor,
    lateMinutes: lateMinutes ?? this.lateMinutes,
    cancelReason: cancelReason ?? this.cancelReason,
    receiptUrl: receiptUrl,
    stampsEarned: _stampsEarned,
  );
}

/// What a client sends to place an order; the server assigns code, status
/// and shelf.
final class OrderDraft {
  const OrderDraft({
    required this.branchId,
    required this.branchName,
    required this.customerName,
    required this.channel,
    required this.lines,
    this.taxMinor = 0,
    this.customerId,
    this.pickupAt,
    this.rewardId,
    this.paymentMethod,
    this.tableLabel,
    this.tipPercent = 0,
  });

  final int branchId;
  final String branchName;
  final String customerName;

  /// The customer placing it, or the loyalty member at the counter.
  final int? customerId;
  final OrderChannel channel;
  final List<OrderLine> lines;

  /// Expected tax, for display only; the server works out the real one.
  final int taxMinor;

  /// Null means ASAP.
  final DateTime? pickupAt;

  /// Free-drink reward to spend on this order.
  final int? rewardId;

  /// Counter orders are paid at once; app orders on pickup.
  final PaymentMethod? paymentMethod;

  /// "Table 5"; turns a counter order into a table order.
  final String? tableLabel;

  /// 0, 5, 10 or 15.
  final int tipPercent;

  bool get isCounter =>
      channel == OrderChannel.counter || channel == OrderChannel.table;
}
