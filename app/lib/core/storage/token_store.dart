import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'in_memory_token_store.dart';

/// Holds the bearer token. Production must back this with the
/// platform keychain / keystore, never plain preferences.
abstract interface class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

/// Memory only by default, for tests; `main` overrides it with
/// `SecureTokenStore`.
final tokenStoreProvider = Provider<TokenStore>((ref) => InMemoryTokenStore());
