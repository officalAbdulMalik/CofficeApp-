import 'package:brewline_app/core/theme/app_palettes.dart';
import 'package:brewline_app/features/design_gallery/presentation/design_gallery_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_brew.dart';

/// Every screen must render without overflow on these devices and text
/// scales (INSTRUCTIONS.md 14.5). Add each new screen to [screens].
const devices = <String, Size>{
  'iPhone SE 1st gen': Size(320, 568),
  'iPhone SE': Size(375, 667),
  'Pixel 7': Size(412, 915),
  'iPhone 15': Size(390, 844),
  'iPhone 15 Pro Max': Size(430, 932),
  'iPad Air': Size(820, 1180),
};

const textScales = [1.0, 1.3, 2.0];

final screens = <String, Widget Function()>{
  'DesignGallery': () => const DesignGalleryScreen(),
};

/// Lazy lists only build what is visible, so scroll through every main
/// scrollable and check each page for layout errors.
Future<void> _scrollToEnd(WidgetTester tester) async {
  final scrollables = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  if (scrollables.evaluate().isEmpty) return;
  final scrollable = scrollables.first;
  for (var page = 0; page < 60; page++) {
    final position = tester.state<ScrollableState>(scrollable).position;
    if (position.pixels >= position.maxScrollExtent) break;
    position.jumpTo(position.pixels + position.viewportDimension * 0.8);
    await tester.pump();
    expect(tester.takeException(), isNull);
  }
}

void main() {
  for (final MapEntry(key: name, value: build) in screens.entries) {
    for (final MapEntry(key: device, value: size) in devices.entries) {
      for (final scale in textScales) {
        for (final theme in AppThemeId.values) {
          testWidgets('$name · $device · ${scale}x · ${theme.name}', (
            tester,
          ) async {
            await pumpBrew(
              tester,
              build(),
              size: size,
              textScale: scale,
              theme: theme,
              wrapInScaffold: false,
            );
            await tester.pump(const Duration(milliseconds: 100));
            expect(tester.takeException(), isNull);
            await _scrollToEnd(tester);
          });
        }
      }
    }
  }
}
