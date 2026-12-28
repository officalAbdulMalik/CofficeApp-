import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/key_value_store.dart';
import '../storage/storage_keys.dart';
import '../storage/token_store.dart';
import 'session.dart';

/// Current session, or null for a guest. The router redirects on changes.
final sessionControllerProvider = NotifierProvider<SessionController, Session?>(
  SessionController.new,
);

class SessionController extends Notifier<Session?> {
  @override
  Session? build() {
    final raw = ref.watch(keyValueStoreProvider).getString(StorageKeys.session);
    if (raw == null) return null;
    try {
      return Session.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on FormatException {
      // A corrupt cache must not lock the user out; they sign in again.
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> signIn(Session session, {required String token}) async {
    await ref.read(tokenStoreProvider).write(token);
    await update(session);
  }

  /// Keeps the token and changes the cached profile, e.g. after a rename.
  Future<void> update(Session session) async {
    await ref
        .read(keyValueStoreProvider)
        .setString(StorageKeys.session, jsonEncode(session.toJson()));
    state = session;
  }

  Future<void> signOut() async {
    await ref.read(tokenStoreProvider).clear();
    await ref.read(keyValueStoreProvider).remove(StorageKeys.session);
    state = null;
  }
}
