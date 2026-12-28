import '../domain/order.dart';

/// Reads one order as the API sends it.
Order orderFromJson(Map<String, Object?> json) {
  final branch = json['branch']! as Map<String, Object?>;
  final payment = json['payment']! as Map<String, Object?>;
  return Order(
    id: json['id']! as int,
    code: json['code']! as String,
    customerName: json['customer_name']! as String,
    customerId: json['customer_id'] as int?,
    channel: OrderChannel.values.byName(json['channel']! as String),
    tableLabel: json['table_label'] as String?,
    status: _statuses[json['status']] ?? OrderStatus.received,
    branchId: branch['id'] as int?,
    branchName: branch['name']! as String,
    placedAt: _time(json['placed_at'])!,
    pickupAt: _time(json['pickup_at'])!,
    statusChangedAt: _time(json['status_changed_at']),
    shelfCode: json['shelf_code'] as String?,
    cancelReason: json['cancel_reason'] as String?,
    lateMinutes: json['late_minutes'] as int? ?? 0,
    lines: [
      for (final line in json['lines']! as List<Object?>)
        _line(line! as Map<String, Object?>),
    ],
    discountMinor: json['discount']! as int,
    taxMinor: json['tax']! as int,
    tipMinor: json['tip']! as int,
    hasUsedReward: json['used_reward']! as bool,
    paymentStatus: _paymentStatuses[payment['status']] ?? PaymentStatus.pending,
    paymentMethod: PaymentMethod.values
        .where((method) => method.name == payment['method'])
        .firstOrNull,
    receiptUrl: json['receipt_url'] as String?,
    stampsEarned: json['stamps_earned'] as int?,
  );
}

/// Status names the API uses for staff changes.
String orderStatusToJson(OrderStatus status) =>
    _statuses.entries.firstWhere((entry) => entry.value == status).key;

const _statuses = {
  'new': OrderStatus.received,
  'making': OrderStatus.making,
  'ready': OrderStatus.ready,
  'picked_up': OrderStatus.pickedUp,
  'cancelled': OrderStatus.cancelled,
};

const _paymentStatuses = {
  'pending': PaymentStatus.pending,
  'paid': PaymentStatus.paid,
  'refunded': PaymentStatus.refunded,
  'void': PaymentStatus.voided,
};

DateTime? _time(Object? value) =>
    value is String ? DateTime.parse(value).toLocal() : null;

OrderLine _line(Map<String, Object?> json) {
  final choices = (json['choices'] as List<Object?>? ?? const [])
      .cast<Map<String, Object?>>();
  return OrderLine(
    itemId: json['item_id'] as int?,
    name: json['name']! as String,
    qty: json['qty']! as int,
    unitPriceMinor: json['unit_price']! as int,
    isDrink: json['is_drink']! as bool,
    choiceNames: [for (final choice in choices) choice['name']! as String],
    choiceIds: [for (final choice in choices) '${choice['id']}'],
  );
}
