import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/menu_item.dart';
import 'sample_menu.dart';

/// Branch menu with live sold-out flags (section 7 `GET /menu`).
abstract interface class MenuRepository {
  /// Emits the current menu at once, then again whenever availability
  /// changes (staff marking an item sold out).
  Stream<Menu> watchMenu();

  Future<void> setSoldOut(int itemId, {required bool isSoldOut});
}

/// In-memory menu used until the API exists. Shared by the customer and staff
/// screens so a sold-out change shows up everywhere.
final class SampleMenuRepository implements MenuRepository {
  SampleMenuRepository({Menu menu = SampleMenu.menu}) : _menu = menu;

  Menu _menu;
  final _changes = StreamController<Menu>.broadcast();

  @override
  Stream<Menu> watchMenu() async* {
    yield _menu;
    yield* _changes.stream;
  }

  @override
  Future<void> setSoldOut(int itemId, {required bool isSoldOut}) async {
    _menu = Menu(
      categories: _menu.categories,
      items: [
        for (final item in _menu.items)
          item.id == itemId ? item.copyWith(isSoldOut: isSoldOut) : item,
      ],
    );
    _changes.add(_menu);
  }

  void dispose() => unawaited(_changes.close());
}

final menuRepositoryProvider = Provider<MenuRepository>((ref) {
  final repository = SampleMenuRepository();
  ref.onDispose(repository.dispose);
  return repository;
});
