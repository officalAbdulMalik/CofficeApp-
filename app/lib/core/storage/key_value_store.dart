import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'in_memory_key_value_store.dart';

/// Small non-secret settings (onboarding seen, cached session profile).
///
/// Reads are synchronous so the router can decide redirects without waiting;
/// implementations load everything up front, like `SharedPreferencesWithCache`.
abstract interface class KeyValueStore {
  String? getString(String key);
  bool? getBool(String key);
  Future<void> setString(String key, String value);
  Future<void> setBool(String key, {required bool value});
  Future<void> remove(String key);
}

/// Memory only by default, for tests; `main` overrides it with
/// `PreferencesStore`.
final keyValueStoreProvider = Provider<KeyValueStore>(
  (ref) => InMemoryKeyValueStore(),
);
