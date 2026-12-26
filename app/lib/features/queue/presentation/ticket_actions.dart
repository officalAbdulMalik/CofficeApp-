import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/messages.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/domain/order.dart';
import 'widgets/cancel_ticket_sheet.dart';
import 'widgets/take_payment_sheet.dart';

/// Ids of tickets with a change on its way, so a double tap can't move one
/// two steps.
final ticketActionsProvider = NotifierProvider<TicketActions, Set<int>>(
  TicketActions.new,
);

class TicketActions extends Notifier<Set<int>> {
  @override
  Set<int> build() => const {};

  /// Runs [change] unless this ticket is already busy.
  Future<void> run(int orderId, Future<void> Function() change) async {
    if (state.contains(orderId)) return;
    state = {...state, orderId};
    try {
      await change();
    } finally {
      state = {...state}..remove(orderId);
    }
  }
}

OrderStatus _next(OrderStatus status) => switch (status) {
  OrderStatus.received => OrderStatus.making,
  OrderStatus.making => OrderStatus.ready,
  _ => OrderStatus.pickedUp,
};

/// The ticket's big button: start, ready, or hand over. An unpaid order asks
/// how the customer paid first.
Future<void> advanceTicket(
  BuildContext context,
  WidgetRef ref,
  Order order,
) async {
  final next = _next(order.status);
  PaymentMethod? payment;
  if (next == OrderStatus.pickedUp && order.isPaymentDue) {
    payment = await TakePaymentSheet.show(context, order);
    if (payment == null || !context.mounted) return;
  }
  await _change(
    context,
    ref,
    order,
    (repository) => repository.setStatus(order.id, next, payment: payment),
  );
}

Future<void> cancelTicket(
  BuildContext context,
  WidgetRef ref,
  Order order,
) async {
  final cancel = await CancelTicketSheet.show(context, order);
  if (cancel == null || !context.mounted) return;
  await _change(
    context,
    ref,
    order,
    (repository) => repository.cancelOrder(
      order.id,
      reason: cancel.reason,
      managerPin: cancel.managerPin,
    ),
  );
}

Future<void> _change(
  BuildContext context,
  WidgetRef ref,
  Order order,
  Future<void> Function(OrderRepository repository) change,
) async {
  final repository = ref.read(orderRepositoryProvider);
  try {
    await ref
        .read(ticketActionsProvider.notifier)
        .run(order.id, () => change(repository));
  } on ApiException catch (error) {
    if (context.mounted) showError(context, error);
  }
}
