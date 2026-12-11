/// Feature flags from brand.json `features` (ADR-009).
final class BrandFeatures {
  const BrandFeatures({
    this.hasRewards = true,
    this.hasCoffeePass = false,
    this.hasOnlinePayments = false,
  });

  /// Reads the define value. `--dart-define-from-file` passes a nested object
  /// as Dart's map text (`{rewards: true, coffeePass: false}`), not JSON, so
  /// both forms are accepted. Missing or unreadable flags keep defaults.
  factory BrandFeatures.parse(String raw) {
    const defaults = BrandFeatures();
    final flags = <String, bool>{};
    final body = raw.trim().replaceAll(RegExp(r'^\{|\}$'), '');
    for (final pair in body.split(',')) {
      final parts = pair.split(':');
      if (parts.length != 2) continue;
      final key = parts[0].trim().replaceAll('"', '');
      final value = parts[1].trim();
      if (value == 'true' || value == 'false') flags[key] = value == 'true';
    }
    return BrandFeatures(
      hasRewards: flags['rewards'] ?? defaults.hasRewards,
      hasCoffeePass: flags['coffeePass'] ?? defaults.hasCoffeePass,
      hasOnlinePayments: flags['onlinePayments'] ?? defaults.hasOnlinePayments,
    );
  }

  final bool hasRewards;
  final bool hasCoffeePass;
  final bool hasOnlinePayments;
}
