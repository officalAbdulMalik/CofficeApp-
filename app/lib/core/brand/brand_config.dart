import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'brand_features.dart';

/// White-label settings from brand.json, passed with
/// `flutter run --dart-define-from-file=../brand.json` (ADR-009).
/// Rebranding a café never needs a Dart change.
final class BrandConfig {
  const BrandConfig({
    this.name,
    this.logoAsset,
    this.currency = defaultCurrency,
    this.taxRateBp = 0,
    this.accentColor,
    this.features = const BrandFeatures(),
  });

  /// Reads the compile-time defines. Keys match brand.example.json.
  factory BrandConfig.fromEnvironment() => BrandConfig.parse(const {
    'name': String.fromEnvironment('name'),
    'logo': String.fromEnvironment('logo'),
    'currency': String.fromEnvironment('currency'),
    'taxRateBp': String.fromEnvironment('taxRateBp'),
    'accentColor': String.fromEnvironment('accentColor'),
    'features': String.fromEnvironment('features'),
  });

  /// Builds a config from raw define strings; empty values keep defaults.
  factory BrandConfig.parse(Map<String, String> raw) {
    String? read(String key) {
      final value = raw[key]?.trim();
      return value == null || value.isEmpty ? null : value;
    }

    final features = read('features');
    return BrandConfig(
      name: read('name'),
      logoAsset: read('logo'),
      currency: read('currency')?.toUpperCase() ?? defaultCurrency,
      taxRateBp: int.tryParse(read('taxRateBp') ?? '') ?? 0,
      accentColor: parseHexColor(read('accentColor')),
      features: features == null
          ? const BrandFeatures()
          : BrandFeatures.parse(features),
    );
  }

  static const defaultCurrency = 'USD';

  /// Café name; null means use the localized app title.
  final String? name;
  final String? logoAsset;

  /// ISO 4217 code used to format minor-unit prices (ADR-012).
  final String currency;

  /// Tax in basis points: 1700 = 17 %.
  final int taxRateBp;

  /// Replaces the palette accent when set.
  final Color? accentColor;
  final BrandFeatures features;

  /// Accepts `#RRGGBB` or `RRGGBB`; anything else is ignored.
  static Color? parseHexColor(String? value) {
    if (value == null) return null;
    final hex = value.replaceFirst('#', '');
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
    return Color(0xFF000000 | int.parse(hex, radix: 16));
  }
}

final brandConfigProvider = Provider<BrandConfig>(
  (ref) => BrandConfig.fromEnvironment(),
);
