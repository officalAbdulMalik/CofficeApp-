import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/storage/key_value_store.dart';
import 'core/storage/preferences_store.dart';
import 'core/storage/secure_token_store.dart';
import 'core/storage/storage_keys.dart';
import 'core/storage/token_store.dart';
import 'features/auth/presentation/session_actions.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await PreferencesStore.open();
  final tokens = SecureTokenStore();
  await _matchTokenAndSession(settings, tokens);

  final container = ProviderContainer(
    overrides: [
      keyValueStoreProvider.overrideWithValue(settings),
      tokenStoreProvider.overrideWithValue(tokens),
    ],
    // Requests already retry in RetryInterceptor, and live data on its own
    // timer. Retrying whole providers would only hide errors for longer.
    retry: (_, _) => null,
  );
  runApp(
    UncontrolledProviderScope(container: container, child: const BrewlineApp()),
  );
  unawaited(syncSession(container));
}

/// The keychain outlives a reinstall and a backup can lose it, so a token
/// without a profile (or the reverse) means signed out.
Future<void> _matchTokenAndSession(
  KeyValueStore settings,
  TokenStore tokens,
) async {
  final hasSession = settings.getString(StorageKeys.session) != null;
  final hasToken = await tokens.read() != null;
  if (hasSession == hasToken) return;
  await settings.remove(StorageKeys.session);
  await tokens.clear();
}
