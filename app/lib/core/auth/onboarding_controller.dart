import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/key_value_store.dart';
import '../storage/storage_keys.dart';

/// Whether the onboarding slides were seen; they show once (section 8).
final onboardingControllerProvider =
    NotifierProvider<OnboardingController, bool>(OnboardingController.new);

class OnboardingController extends Notifier<bool> {
  @override
  bool build() =>
      ref.watch(keyValueStoreProvider).getBool(StorageKeys.hasSeenOnboarding) ??
      false;

  Future<void> markSeen() async {
    await ref
        .read(keyValueStoreProvider)
        .setBool(StorageKeys.hasSeenOnboarding, value: true);
    state = true;
  }
}
