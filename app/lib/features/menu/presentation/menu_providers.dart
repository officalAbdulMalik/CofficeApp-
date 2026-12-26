import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permission.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/models/money_format.dart';
import '../../branches/presentation/branch_providers.dart';
import '../data/menu_repository.dart';
import '../domain/menu_item.dart';

/// Live menu for the selected branch, with sold-out flags.
final menuProvider = StreamProvider<Menu>((ref) {
  final branchId = ref.watch(currentBranchIdProvider);
  final isCounter = ref.watch(
    sessionControllerProvider.select(
      (s) => s?.can(Permission.useCounterPos) ?? false,
    ),
  );
  return switch (branchId) {
    AsyncData(:final value) =>
      ref
          .watch(menuRepositoryProvider)
          .watchMenu(
            branchId: value,
            channel: isCounter ? MenuChannel.counter : MenuChannel.app,
          )
          .map((menu) {
            final currency = menu.currency;
            if (currency != null) {
              ref.read(cafeCurrencyProvider.notifier).set(currency);
            }
            return menu;
          }),
    AsyncError(:final error, :final stackTrace) => Stream.error(
      error,
      stackTrace,
    ),
    // Stays loading until the branch is known, then this provider rebuilds.
    _ => Stream.fromFuture(Completer<Menu>().future),
  };
});

/// "Try again" on a menu that didn't load; the branches may have failed too.
void reloadMenu(WidgetRef ref) => ref
  ..invalidate(branchesProvider)
  ..invalidate(menuProvider);
