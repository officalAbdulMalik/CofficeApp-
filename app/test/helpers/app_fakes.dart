import 'dart:convert';

import 'package:brewline_app/core/auth/app_role.dart';
import 'package:brewline_app/core/auth/session.dart';
import 'package:brewline_app/core/network/live_updates.dart';
import 'package:brewline_app/core/storage/in_memory_key_value_store.dart';
import 'package:brewline_app/core/storage/key_value_store.dart';
import 'package:brewline_app/core/storage/storage_keys.dart';
import 'package:brewline_app/features/account/data/account_repository.dart';
import 'package:brewline_app/features/auth/data/auth_repository.dart';
import 'package:brewline_app/features/branches/data/branch_repository.dart';
import 'package:brewline_app/features/cart/data/slot_repository.dart';
import 'package:brewline_app/features/day_close/data/day_close_repository.dart';
import 'package:brewline_app/features/menu/data/menu_repository.dart';
import 'package:brewline_app/features/notifications/data/notifications_repository.dart';
import 'package:brewline_app/features/orders/data/order_repository.dart';
import 'package:brewline_app/features/rewards/data/loyalty_lookup_repository.dart';
import 'package:brewline_app/features/rewards/data/rewards_repository.dart';
import 'package:brewline_app/features/shifts/data/shift_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'fake_live_updates.dart';
import 'samples/sample_order_repository.dart';
import 'samples/sample_repositories.dart';

export 'samples/sample_menu.dart';
export 'samples/sample_order_repository.dart';
export 'samples/sample_repositories.dart';

const sara = Session(userId: 1, displayName: 'Sara', role: AppRole.customer);
const nida = Session(
  userId: 2,
  displayName: 'Nida',
  role: AppRole.staff,
  branchId: 1,
);

/// A fixed "now" so seeded orders and timers are predictable.
final testNow = DateTime(2026, 12, 11, 8, 30);

/// Fresh in-memory data for one test; nothing touches the network. Read a
/// fake back with e.g. `container.read(accountRepositoryProvider)`.
List<Override> appOverrides({
  Session? session,
  bool hasSeenOnboarding = true,
  SampleOrderRepository? orders,
  SampleMenuRepository? menu,
  SampleBranchRepository? branches,
}) {
  final store = InMemoryKeyValueStore({
    StorageKeys.hasSeenOnboarding: hasSeenOnboarding,
    if (session != null) StorageKeys.session: jsonEncode(session.toJson()),
  });
  return [
    keyValueStoreProvider.overrideWithValue(store),
    liveUpdatesProvider.overrideWithValue(FakeLiveUpdates()),
    orderRepositoryProvider.overrideWithValue(
      orders ?? SampleOrderRepository(clock: () => testNow),
    ),
    menuRepositoryProvider.overrideWithValue(menu ?? SampleMenuRepository()),
    branchRepositoryProvider.overrideWithValue(
      branches ?? SampleBranchRepository(),
    ),
    authRepositoryProvider.overrideWithValue(SampleAuthRepository()),
    accountRepositoryProvider.overrideWithValue(SampleAccountRepository()),
    slotRepositoryProvider.overrideWithValue(
      SampleSlotRepository(testNow.add(const Duration(minutes: 10))),
    ),
    rewardsRepositoryProvider.overrideWithValue(
      SampleRewardsRepository(testNow),
    ),
    loyaltyLookupRepositoryProvider.overrideWithValue(
      SampleLoyaltyLookupRepository(),
    ),
    notificationsRepositoryProvider.overrideWithValue(
      SampleNotificationsRepository(testNow),
    ),
    shiftRepositoryProvider.overrideWithValue(SampleShiftRepository()),
    dayCloseRepositoryProvider.overrideWithValue(SampleDayCloseRepository()),
  ];
}

ProviderContainer appContainer({
  Session? session,
  SampleOrderRepository? orders,
}) => ProviderContainer(
  retry: (_, _) => null,
  overrides: appOverrides(session: session, orders: orders),
);
