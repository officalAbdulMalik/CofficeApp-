import 'dart:convert';

import 'package:brewline_app/core/auth/app_role.dart';
import 'package:brewline_app/core/auth/session.dart';
import 'package:brewline_app/core/storage/in_memory_key_value_store.dart';
import 'package:brewline_app/core/storage/key_value_store.dart';
import 'package:brewline_app/core/storage/storage_keys.dart';
import 'package:brewline_app/features/menu/data/menu_repository.dart';
import 'package:brewline_app/features/orders/data/order_repository.dart';
import 'package:brewline_app/features/orders/data/sample_order_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

const sara = Session(userId: 1, displayName: 'Sara', role: AppRole.customer);
const nida = Session(userId: 2, displayName: 'Nida', role: AppRole.staff);

/// A fixed "now" so seeded orders and timers are predictable.
final testNow = DateTime(2026, 12, 11, 8, 30);

/// Fresh in-memory data for one test. Sample repositories never touch the
/// network; the simulated barista is off so no timers outlive a test.
List<Override> appOverrides({
  Session? session,
  bool hasSeenOnboarding = true,
  SampleOrderRepository? orders,
  SampleMenuRepository? menu,
}) {
  final store = InMemoryKeyValueStore({
    StorageKeys.hasSeenOnboarding: hasSeenOnboarding,
    if (session != null) StorageKeys.session: jsonEncode(session.toJson()),
  });
  return [
    keyValueStoreProvider.overrideWithValue(store),
    orderRepositoryProvider.overrideWithValue(
      orders ?? SampleOrderRepository(clock: () => testNow),
    ),
    menuRepositoryProvider.overrideWithValue(menu ?? SampleMenuRepository()),
  ];
}

ProviderContainer appContainer({
  Session? session,
  SampleOrderRepository? orders,
}) {
  final container = ProviderContainer(
    overrides: appOverrides(session: session, orders: orders),
  );
  return container;
}
