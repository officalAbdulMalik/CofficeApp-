import 'dart:ui';

import 'package:brewline_app/core/brand/brand_config.dart';
import 'package:brewline_app/core/brand/brand_features.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no defines gives neutral defaults', () {
    final config = BrandConfig.fromEnvironment();
    expect(config.name, isNull);
    expect(config.currency, BrandConfig.defaultCurrency);
    expect(config.taxRateBp, 0);
    expect(config.accentColor, isNull);
    expect(config.features.hasRewards, isTrue);
  });

  test('reads brand.example.json as --dart-define-from-file passes it', () {
    final config = BrandConfig.parse(const {
      'name': 'Ember Coffee Co.',
      'logo': 'assets/brand/logo.png',
      'currency': 'pkr',
      'taxRateBp': '1700',
      'accentColor': '#2B6CC8',
      'features': '{rewards: true, coffeePass: false, onlinePayments: true}',
    });

    expect(config.name, 'Ember Coffee Co.');
    expect(config.logoAsset, 'assets/brand/logo.png');
    expect(config.currency, 'PKR');
    expect(config.taxRateBp, 1700);
    expect(config.accentColor, const Color(0xFF2B6CC8));
    expect(config.features.hasRewards, isTrue);
    expect(config.features.hasCoffeePass, isFalse);
    expect(config.features.hasOnlinePayments, isTrue);
  });

  test('bad values fall back instead of crashing', () {
    final config = BrandConfig.parse(const {
      'name': '  ',
      'taxRateBp': 'lots',
      'accentColor': 'orange',
    });
    expect(config.name, isNull);
    expect(config.taxRateBp, 0);
    expect(config.accentColor, isNull);
  });

  test('features accept JSON text and ignore junk', () {
    final features = BrandFeatures.parse(
      '{"rewards": false, "coffeePass": true, "oops"}',
    );
    expect(features.hasRewards, isFalse);
    expect(features.hasCoffeePass, isTrue);
    expect(features.hasOnlinePayments, isFalse);
  });

  test('hex colors with or without #', () {
    expect(BrandConfig.parseHexColor('C8742B'), const Color(0xFFC8742B));
    expect(BrandConfig.parseHexColor('#c8742b'), const Color(0xFFC8742B));
    expect(BrandConfig.parseHexColor('#FFF'), isNull);
    expect(BrandConfig.parseHexColor(null), isNull);
  });
}
