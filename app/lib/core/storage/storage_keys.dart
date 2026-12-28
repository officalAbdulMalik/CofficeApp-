/// Every key written to [KeyValueStore], in one place so they never collide.
abstract final class StorageKeys {
  static const hasSeenOnboarding = 'onboarding.seen';
  static const session = 'auth.session';
  static const branchId = 'branch.selected';
  static const currency = 'cafe.currency';
}
