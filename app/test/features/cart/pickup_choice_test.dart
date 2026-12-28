import 'package:brewline_app/core/auth/session_controller.dart';
import 'package:brewline_app/features/branches/presentation/branch_providers.dart';
import 'package:brewline_app/features/cart/domain/pickup.dart';
import 'package:brewline_app/features/cart/presentation/cart_controller.dart';
import 'package:brewline_app/features/cart/presentation/checkout_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_fakes.dart';
import '../../helpers/pump_screen.dart';

void main() {
  late ProviderContainer container;

  setUp(() async {
    container = ProviderContainer(overrides: appOverrides());
    addTearDown(container.dispose);
    sampleCartLines.forEach(
      container.read(cartControllerProvider.notifier).add,
    );
    container.listen(pickupChoiceProvider, (_, _) {});
    await container.read(branchesProvider.future);
    container
        .read(pickupChoiceProvider.notifier)
        .pick(PickupAt(PickupSlot(start: testNow, isFull: false)));
  });

  test('the time a guest picked is still there after signing in', () async {
    await container
        .read(sessionControllerProvider.notifier)
        .signIn(sara, token: 'token');
    await pumpEventQueue();
    expect(container.read(pickupChoiceProvider), isA<PickupAt>());
  });

  test('an emptied cart goes back to ASAP', () async {
    container.read(cartControllerProvider.notifier).clear();
    await pumpEventQueue();
    expect(container.read(pickupChoiceProvider), isA<PickupAsap>());
  });

  test('another branch goes back to ASAP', () async {
    final branches = container.read(branchesProvider).requireValue;
    container.read(selectedBranchIdProvider.notifier).select(branches.last.id);
    await pumpEventQueue();
    expect(container.read(pickupChoiceProvider), isA<PickupAsap>());
  });
}
