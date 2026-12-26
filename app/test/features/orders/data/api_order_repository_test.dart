import 'package:brewline_app/core/network/api_exception.dart';
import 'package:brewline_app/features/orders/data/api_order_repository.dart';
import 'package:brewline_app/features/orders/domain/order.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/fake_live_updates.dart';

const _order = {
  'id': 12,
  'code': 'A-112',
  'customer_name': 'Sara',
  'customer_id': 1,
  'channel': 'app',
  'status': 'picked_up',
  'branch': {'id': 1, 'name': 'Ember Saddar'},
  'placed_at': '2026-12-11T03:30:00.000Z',
  'pickup_at': '2026-12-11T03:40:00.000Z',
  'late_minutes': 10,
  'lines': [
    {
      'item_id': 7,
      'name': 'Latte',
      'qty': 2,
      'unit_price': 650,
      'is_drink': true,
      'choices': [
        {'id': 2, 'name': 'Large'},
      ],
    },
  ],
  'discount': 650,
  'tax': 104,
  'tip': 0,
  'used_reward': true,
  'payment': {'status': 'paid', 'method': 'cash'},
};

const _draft = OrderDraft(
  branchId: 1,
  branchName: 'Ember Saddar',
  customerName: 'Sara',
  customerId: 1,
  channel: OrderChannel.app,
  rewardId: 5,
  taxMinor: 0,
  lines: [
    OrderLine(
      itemId: 7,
      name: 'Latte',
      qty: 2,
      unitPriceMinor: 650,
      choiceIds: ['2'],
    ),
  ],
);

ApiOrderRepository _repository(FakeHttpAdapter adapter) =>
    ApiOrderRepository(Dio()..httpClientAdapter = adapter, FakeLiveUpdates());

void main() {
  test('places an app order without sending any price', () async {
    final adapter = FakeHttpAdapter([
      const FakeReply(201, {'order': _order}),
    ]);
    final order = await _repository(
      adapter,
    ).placeOrder(_draft, idempotencyKey: 'key-1');

    final request = adapter.requests.single;
    expect(request.path, '/orders');
    expect(request.headers['Idempotency-Key'], 'key-1');
    expect(request.data, {
      'branch_id': 1,
      'lines': [
        {
          'item_id': 7,
          'choice_ids': [2],
          'qty': 2,
        },
      ],
      'reward_id': 5,
      'pickup_at': null,
    });
    expect(order.status, OrderStatus.pickedUp);
    expect(order.totalMinor, 754);
    expect(order.paymentMethod, PaymentMethod.cash);
    expect(order.lateMinutes, 10);
    expect(order.lines.single.choiceNames, ['Large']);
  });

  test('a full slot is its own error', () async {
    final adapter = FakeHttpAdapter([
      const FakeReply(409, {
        'error': {'code': 'SLOT_FULL', 'message': 'Full'},
      }),
    ]);
    await expectLater(
      _repository(adapter).placeOrder(_draft, idempotencyKey: 'key-1'),
      throwsA(isA<SlotFullException>()),
    );
  });

  test('hand-over sends how it was paid', () async {
    final adapter = FakeHttpAdapter([const FakeReply(200)]);
    await _repository(
      adapter,
    ).setStatus(12, OrderStatus.pickedUp, payment: PaymentMethod.qr);
    expect(adapter.requests.single.path, '/staff/orders/12/status');
    expect(adapter.requests.single.data, {
      'status': 'picked_up',
      'payment_method': 'qr',
    });
  });
}
