import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'in_memory_token_store.dart';

/// Holds the Sanctum bearer token. Production must back this with the
/// platform keychain / keystore, never plain preferences.
abstract interface class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

/// Memory only until a secure storage package is approved
/// (INSTRUCTIONS.md 14.12). Override it in `main` once one exists.
final tokenStoreProvider = Provider<TokenStore>((ref) => InMemoryTokenStore());
