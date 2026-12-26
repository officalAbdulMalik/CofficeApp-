import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/live_updates.dart';
import '../domain/menu_item.dart';
import 'api_menu_repository.dart';

/// Which price list to show: the counter may charge differently from the app.
enum MenuChannel { app, counter }

/// Branch menu with live sold-out flags (section 7 `GET /menu`).
abstract interface class MenuRepository {
  /// Emits the current menu at once, then again whenever it changes, e.g.
  /// staff marking an item sold out.
  Stream<Menu> watchMenu({required int branchId, required MenuChannel channel});

  Future<void> setSoldOut(
    int itemId, {
    required int branchId,
    required bool isSoldOut,
  });
}

final menuRepositoryProvider = Provider<MenuRepository>(
  (ref) => ApiMenuRepository(
    ref.watch(apiClientProvider),
    ref.watch(liveUpdatesProvider),
  ),
);
