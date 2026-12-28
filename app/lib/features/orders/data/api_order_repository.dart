import 'package:dio/dio.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/live_query.dart';
import '../../../core/network/live_updates.dart';
import '../../../core/network/retry_interceptor.dart';
import '../domain/order.dart';
import 'order_json.dart';
import 'order_repository.dart';

final class ApiOrderRepository implements OrderRepository {
  const ApiOrderRepository(this._dio, this._live);

  final Dio _dio;
  final LiveUpdates _live;

  @override
  Stream<List<Order>> watchOrders(OrderScope scope) => liveQuery(
    _live,
    topics: const {LiveTopic.orders},
    fetch: () async => switch (scope) {
      MyOrders() => (await fetchHistory(1)).orders,
      BranchQueue(:final branchId) => await _fetchQueue(branchId),
    },
  );

  Future<List<Order>> _fetchQueue(int branchId) => apiCall(() async {
    final response = await _dio.get<Map<String, Object?>>(
      '/staff/queue',
      queryParameters: {'branch_id': branchId},
    );
    return _orders(response);
  });

  @override
  Future<OrderPage> fetchHistory(int page) => apiCall(() async {
    final response = await _dio.get<Map<String, Object?>>(
      '/orders',
      queryParameters: {'page': page},
    );
    return (
      orders: _orders(response),
      hasMore: response.data!['has_more']! as bool,
    );
  });

  @override
  Future<Order> fetchOrder(int orderId) => apiCall(
    () async =>
        _order(await _dio.get<Map<String, Object?>>('/orders/$orderId')),
  );

  @override
  Future<Order> placeOrder(
    OrderDraft draft, {
    required String idempotencyKey,
  }) async {
    final order = await apiCall(
      () async => _order(
        await _dio.post<Map<String, Object?>>(
          draft.isCounter ? '/staff/orders' : '/orders',
          data: _body(draft),
          options: Options(
            headers: {RetryInterceptor.idempotencyHeader: idempotencyKey},
          ),
        ),
      ),
    );
    _live.nudge(LiveTopic.orders);
    return order;
  }

  static Map<String, Object?> _body(OrderDraft draft) => {
    'branch_id': draft.branchId,
    'lines': [
      for (final line in draft.lines)
        {
          'item_id': line.itemId,
          'choice_ids': [for (final id in line.choiceIds) int.parse(id)],
          'qty': line.qty,
        },
    ],
    'reward_id': ?draft.rewardId,
    if (draft.isCounter) ...{
      'member_id': ?draft.customerId,
      'customer_name': draft.customerName,
      'table_label': ?draft.tableLabel,
      'tip_percent': draft.tipPercent,
      'payment_method': draft.paymentMethod?.name,
    } else
      'pickup_at': draft.pickupAt?.toUtc().toIso8601String(),
  };

  @override
  Future<void> setStatus(
    int orderId,
    OrderStatus status, {
    PaymentMethod? payment,
  }) => _changeStatus(orderId, {
    'status': orderStatusToJson(status),
    'payment_method': ?payment?.name,
  });

  @override
  Future<void> cancelOrder(
    int orderId, {
    required String reason,
    String? managerPin,
  }) => _changeStatus(orderId, {
    'status': orderStatusToJson(OrderStatus.cancelled),
    'reason': reason,
    'manager_pin': ?managerPin,
  });

  Future<void> _changeStatus(int orderId, Map<String, Object?> body) async {
    try {
      await apiCall(
        () => _dio.post<Object?>('/staff/orders/$orderId/status', data: body),
      );
    } finally {
      // Refresh after a refusal too: another tablet may have moved it first.
      _live.nudge(LiveTopic.orders);
    }
  }

  @override
  Future<Order> delayPickup(int orderId) async {
    final order = await apiCall(
      () async => _order(
        await _dio.post<Map<String, Object?>>('/orders/$orderId/late'),
      ),
    );
    _live.nudge(LiveTopic.orders);
    return order;
  }

  static Order _order(Response<Map<String, Object?>> response) =>
      orderFromJson(response.data!['order']! as Map<String, Object?>);

  static List<Order> _orders(Response<Map<String, Object?>> response) => [
    for (final order in response.data!['orders']! as List<Object?>)
      orderFromJson(order! as Map<String, Object?>),
  ];
}
