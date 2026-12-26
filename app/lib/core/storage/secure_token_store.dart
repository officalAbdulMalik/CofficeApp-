import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'token_store.dart';

/// [TokenStore] in the iOS keychain / Android keystore.
final class SecureTokenStore implements TokenStore {
  SecureTokenStore([this._storage = const FlutterSecureStorage()]);

  static const _key = 'auth.token';

  final FlutterSecureStorage _storage;

  /// Kept in memory so each request doesn't wait for the keychain.
  Future<String?>? _cached;

  @override
  Future<String?> read() => _cached ??= _load();

  Future<String?> _load() async {
    try {
      return await _storage.read(key: _key);
    } on PlatformException {
      // A restored backup can leave a value this phone can't decrypt.
      return null;
    }
  }

  @override
  Future<void> write(String token) async {
    _cached = Future.value(token);
    await _storage.write(key: _key, value: token);
  }

  @override
  Future<void> clear() async {
    _cached = Future.value();
    await _storage.delete(key: _key);
  }
}
