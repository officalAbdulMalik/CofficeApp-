import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/account_repository.dart';
import 'account_providers.dart';

/// Turns order notifications on or off. State is the value being saved, so
/// the switch moves at once, or null when nothing is saving.
final orderNotificationsProvider =
    NotifierProvider.autoDispose<OrderNotificationsController, bool?>(
      OrderNotificationsController.new,
    );

class OrderNotificationsController extends Notifier<bool?> {
  @override
  bool? build() => null;

  /// Throws an `ApiException` when it couldn't be saved.
  Future<void> save({required bool isOn}) async {
    if (state != null) return;
    state = isOn;
    try {
      await ref
          .read(accountRepositoryProvider)
          .updateProfile(isOrderNotificationsOn: isOn);
      ref.invalidate(customerProfileProvider);
      await ref.read(customerProfileProvider.future);
    } finally {
      if (ref.mounted) state = null;
    }
  }
}
