import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/api_exception.dart';
import '../../cart/presentation/cart_controller.dart';
import '../data/auth_repository.dart';

/// Signs out here and on the server. Being offline never keeps anyone
/// signed in on this device.
Future<void> logOut(ProviderContainer container) async {
  try {
    await container
        .read(authRepositoryProvider)
        .signOut()
        .timeout(const Duration(seconds: 5));
  } on ApiException {
    // The local sign-out below is what matters to the person.
  } on TimeoutException {
    // Same.
  }
  container.read(cartControllerProvider.notifier).clear();
  await container.read(sessionControllerProvider.notifier).signOut();
}

/// Picks up changes the owner made since the last launch, such as a new name,
/// role or branch. A revoked token signs the device out on its own.
Future<void> syncSession(ProviderContainer container) async {
  final before = container.read(sessionControllerProvider);
  if (before == null) return;
  try {
    final latest = await container.read(authRepositoryProvider).fetchSession();
    // Someone may have signed out while this was loading.
    if (container.read(sessionControllerProvider)?.userId != latest.userId) {
      return;
    }
    if (latest != before) {
      await container.read(sessionControllerProvider.notifier).update(latest);
    }
  } on ApiException {
    // Offline: keep the remembered profile.
  }
}
