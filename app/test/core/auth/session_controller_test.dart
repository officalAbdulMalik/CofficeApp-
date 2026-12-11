import 'package:brewline_app/core/auth/app_role.dart';
import 'package:brewline_app/core/auth/onboarding_controller.dart';
import 'package:brewline_app/core/auth/session.dart';
import 'package:brewline_app/core/auth/session_controller.dart';
import 'package:brewline_app/core/storage/in_memory_key_value_store.dart';
import 'package:brewline_app/core/storage/in_memory_token_store.dart';
import 'package:brewline_app/core/storage/key_value_store.dart';
import 'package:brewline_app/core/storage/storage_keys.dart';
import 'package:brewline_app/core/storage/token_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const sara = Session(userId: 7, displayName: 'Sara', role: AppRole.customer);

void main() {
  late InMemoryKeyValueStore store;
  late InMemoryTokenStore tokens;

  ProviderContainer makeContainer() => ProviderContainer.test(
    overrides: [
      keyValueStoreProvider.overrideWithValue(store),
      tokenStoreProvider.overrideWithValue(tokens),
    ],
  );

  setUp(() {
    store = InMemoryKeyValueStore();
    tokens = InMemoryTokenStore();
  });

  group('SessionController', () {
    test('starts as a guest', () {
      expect(makeContainer().read(sessionControllerProvider), isNull);
    });

    test('signIn stores the token and restores on next launch', () async {
      final container = makeContainer();
      await container
          .read(sessionControllerProvider.notifier)
          .signIn(sara, token: 'secret');

      expect(container.read(sessionControllerProvider), sara);
      expect(await tokens.read(), 'secret');
      expect(makeContainer().read(sessionControllerProvider), sara);
    });

    test('signOut clears token and cached profile', () async {
      final container = makeContainer();
      final controller = container.read(sessionControllerProvider.notifier);
      await controller.signIn(sara, token: 'secret');
      await controller.signOut();

      expect(container.read(sessionControllerProvider), isNull);
      expect(await tokens.read(), isNull);
      expect(store.getString(StorageKeys.session), isNull);
    });

    test('a corrupt cache falls back to guest', () {
      store = InMemoryKeyValueStore({StorageKeys.session: '{not json'});
      expect(makeContainer().read(sessionControllerProvider), isNull);

      store = InMemoryKeyValueStore({StorageKeys.session: '{"user_id":"x"}'});
      expect(makeContainer().read(sessionControllerProvider), isNull);
    });
  });

  group('OnboardingController', () {
    test('is unseen until marked, then persists', () async {
      final container = makeContainer();
      expect(container.read(onboardingControllerProvider), isFalse);

      await container.read(onboardingControllerProvider.notifier).markSeen();

      expect(container.read(onboardingControllerProvider), isTrue);
      expect(makeContainer().read(onboardingControllerProvider), isTrue);
    });
  });
}
