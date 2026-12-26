import 'dart:async';

import '../domain/order.dart';
import 'order_repository.dart';
import 'sample_orders.dart';

/// In-memory queue used until the API and Reverb exist. With
/// [simulateBarista] on, new app orders move to Making and Ready on their
/// own so the customer flow can be tried end to end on one phone.
final class SampleOrderRepository implements OrderRepository {
  SampleOrderRepository({
    DateTime Function()? clock,
    this.simulateBarista = false,
    this.makingAfter = const Duration(seconds: 12),
    this.readyAfter = const Duration(seconds: 25),
    List<Order>? seed,
  }) : _clock = clock ?? DateTime.now {
    _orders = seed ?? SampleOrders.seed(_clock());
  }

  final DateTime Function() _clock;
  final bool simulateBarista;
  final Duration makingAfter;
  final Duration readyAfter;

  late List<Order> _orders;
  final _byIdempotencyKey = <String, Order>{};
  final _timers = <Timer>[];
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
  Stream<List<Order>> watchOrders() async* {
    yield _sorted;
    yield* _changes.stream;
  }

  List<Order> get _sorted =>
      [..._orders]..sort((a, b) => b.placedAt.compareTo(a.placedAt));

  @override
  Future<Order> placeOrder(
    OrderDraft draft, {
    required String idempotencyKey,
  }) async {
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
      paymentLabel: draft.paymentLabel,
      tipMinor: draft.tipMinor,
    );
    _orders = [..._orders, order];
    _byIdempotencyKey[idempotencyKey] = order;
    _emit();

    final isRemote =
        draft.channel == OrderChannel.app || draft.channel == OrderChannel.web;
    if (simulateBarista && isRemote) {
      _timers
        ..add(Timer(makingAfter, () => _advance(id, OrderStatus.making)))
        ..add(Timer(readyAfter, () => _advance(id, OrderStatus.ready)));
    }
    return order;
  }

  @override
  Future<void> setStatus(int orderId, OrderStatus status) async =>
      _apply(orderId, status);

  @override
  Future<void> delayPickup(int orderId, Duration by) async {
    _update(orderId, (o) => o.copyWith(pickupAt: o.pickupAt.add(by)));
  }

  /// Simulated barista steps never move an order backwards.
  void _advance(int orderId, OrderStatus status) {
    final current = _find(orderId);
    if (current == null || current.status.index >= status.index) return;
    _apply(orderId, status);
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

  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    unawaited(_changes.close());
  }
}
