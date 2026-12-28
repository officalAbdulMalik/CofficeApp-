import 'dart:async';

import 'package:brewline_app/core/network/api_exception.dart';
import 'package:brewline_app/features/orders/data/order_repository.dart';
import 'package:brewline_app/features/orders/domain/order.dart';

import 'sample_orders.dart';

/// In-memory orders for tests, following the server's rules.
final class SampleOrderRepository implements OrderRepository {
  SampleOrderRepository({DateTime Function()? clock, List<Order>? seed})
    : _clock = clock ?? DateTime.now {
    _orders = seed ?? SampleOrders.seed(_clock());
  }

  final DateTime Function() _clock;

  /// Thrown by the next call that changes something.
  ApiException? nextError;

  final drafts = <OrderDraft>[];
  final keys = <String>[];
  late List<Order> _orders;
  final _byIdempotencyKey = <String, Order>{};
  final _changes = StreamController<List<Order>>.broadcast();

  static const _shelves = [
    'B11',
    'B12',
    'B13',
    'B14',
    'B15',
    'B16',
    'B17',
    'B18',
    'B19',
    'B20',
  ];

  @override
  Stream<List<Order>> watchOrders([
    OrderScope scope = const MyOrders(),
  ]) async* {
    yield _sorted;
    yield* _changes.stream;
  }

  List<Order> get _sorted =>
      [..._orders]..sort((a, b) => b.placedAt.compareTo(a.placedAt));

  void _failIfAsked() {
    final error = nextError;
    nextError = null;
    if (error != null) throw error;
  }

  @override
  Future<OrderPage> fetchHistory(int page) async =>
      (orders: page == 1 ? _sorted : const <Order>[], hasMore: false);

  @override
  Future<Order> fetchOrder(int orderId) async =>
      _find(orderId) ?? (throw const NotFoundException());

  @override
  Future<Order> placeOrder(
    OrderDraft draft, {
    required String idempotencyKey,
  }) async {
    keys.add(idempotencyKey);
    _failIfAsked();
    drafts.add(draft);
    final existing = _byIdempotencyKey[idempotencyKey];
    if (existing != null) return existing;

    final now = _clock();
    final id = _orders.fold(0, (max, o) => o.id > max ? o.id : max) + 1;
    final prefix = switch (draft.channel) {
      OrderChannel.app || OrderChannel.web => 'A',
      OrderChannel.counter => 'C',
      OrderChannel.table => 'T',
    };
    final order = Order(
      id: id,
      code: '$prefix-${id.toString().padLeft(3, '0')}',
      customerName: draft.customerName,
      customerId: draft.customerId,
      channel: draft.channel,
      tableLabel: draft.tableLabel,
      status: OrderStatus.received,
      branchName: draft.branchName,
      placedAt: now,
      pickupAt: draft.pickupAt ?? now.add(const Duration(minutes: 6)),
      statusChangedAt: now,
      lines: draft.lines,
      taxMinor: draft.taxMinor,
      paymentMethod: draft.paymentMethod,
      paymentStatus: draft.isCounter
          ? PaymentStatus.paid
          : PaymentStatus.pending,
      hasUsedReward: draft.rewardId != null,
    );
    _orders = [..._orders, order];
    _byIdempotencyKey[idempotencyKey] = order;
    _emit();

    return order;
  }

  @override
  Future<void> setStatus(
    int orderId,
    OrderStatus status, {
    PaymentMethod? payment,
  }) async {
    _failIfAsked();
    if (payment != null) {
      _update(
        orderId,
        (o) => o.copyWith(
          paymentMethod: payment,
          paymentStatus: PaymentStatus.paid,
        ),
      );
    }
    _apply(orderId, status);
  }

  @override
  Future<void> cancelOrder(
    int orderId, {
    required String reason,
    String? managerPin,
  }) async {
    _failIfAsked();
    _update(
      orderId,
      (o) => o.copyWith(status: OrderStatus.cancelled, cancelReason: reason),
    );
  }

  @override
  Future<Order> delayPickup(int orderId) async {
    _failIfAsked();
    _update(
      orderId,
      (o) => o.copyWith(
        pickupAt: o.pickupAt.add(const Duration(minutes: 10)),
        lateMinutes: o.lateMinutes + 10,
      ),
    );
    return fetchOrder(orderId);
  }

  void _apply(int orderId, OrderStatus status) {
    _update(orderId, (o) {
      final shelf = status == OrderStatus.ready && o.shelfCode == null
          ? _freeShelf()
          : null;
      return o.copyWith(
        status: status,
        statusChangedAt: _clock(),
        shelfCode: shelf,
      );
    });
  }

  String? _freeShelf() {
    final taken = {
      for (final o in _orders)
        if (o.status == OrderStatus.ready) o.shelfCode,
    };
    for (final shelf in _shelves) {
      if (!taken.contains(shelf)) return shelf;
    }
    return null;
  }

  Order? _find(int id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  void _update(int orderId, Order Function(Order) change) {
    _orders = [for (final o in _orders) o.id == orderId ? change(o) : o];
    _emit();
  }

  void _emit() {
    if (!_changes.isClosed) _changes.add(_sorted);
  }

  void dispose() => unawaited(_changes.close());
}
