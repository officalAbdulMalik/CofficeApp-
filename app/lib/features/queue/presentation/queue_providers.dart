import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../orders/domain/order.dart';
import '../../orders/presentation/order_providers.dart';

/// Ticks every 15 s so waiting times on tickets stay current.
final queueClockProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(seconds: 15), (_) => DateTime.now());
});

/// Active tickets by column; the oldest waits at the top.
final queueColumnsProvider =
    Provider<AsyncValue<Map<OrderStatus, List<Order>>>>(
      (ref) => ref.watch(allOrdersProvider).whenData((orders) {
        final columns = {
          OrderStatus.received: <Order>[],
          OrderStatus.making: <Order>[],
          OrderStatus.ready: <Order>[],
        };
        for (final order in orders) {
          columns[order.status]?.add(order);
        }
        for (final list in columns.values) {
          list.sort((a, b) => a.waitingSince.compareTo(b.waitingSince));
        }
        return columns;
      }),
    );
