import 'dart:math' as math;

import 'package:brewline_app/core/theme/app_palette.dart';
import 'package:brewline_app/core/theme/app_palettes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _luminance(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Text / background pairs the widgets actually draw.
List<(String, Color, Color)> _textPairs(AppPalette p) => [
  ('ink on bg', p.ink, p.bg),
  ('ink on surface', p.ink, p.surface),
  ('inkMuted on bg', p.inkMuted, p.bg),
  ('inkMuted on surface', p.inkMuted, p.surface),
  ('inkSubtle on surface (nav)', p.inkSubtle, p.surface),
  ('onPrimary on primary', p.onPrimary, p.primary),
  ('onDanger on danger', p.onDanger, p.danger),
  ('accentText on surface', p.accentText, p.surface),
  ('ink on accentSoft', p.ink, p.accentSoft),
  ('onAccentSoft on accentSoft', p.onAccentSoft, p.accentSoft),
  ('onSuccessSoft on successSoft', p.onSuccessSoft, p.successSoft),
  ('success on surface', p.success, p.surface),
  ('danger on surface', p.danger, p.surface),
  ('onInverse on inverse', p.onInverse, p.inverse),
  ('onInverseMuted on inverse', p.onInverseMuted, p.inverse),
  ('inverse on onInverse (button)', p.inverse, p.onInverse),
];

void main() {
  for (final id in AppThemeId.values) {
    group('$id palette meets WCAG AA (4.5:1) for text', () {
      for (final (name, fg, bg) in _textPairs(AppPalettes.of(id))) {
        test(name, () {
          expect(contrast(fg, bg), greaterThanOrEqualTo(4.5));
        });
      }
    });
  }

  test('copyWith overrides only the given token (brand override)', () {
    const brand = Color(0xFF225588);
    final p = AppPalettes.light.copyWith(accent: brand);
    expect(p.accent, brand);
    expect(p.ink, AppPalettes.light.ink);
  });

  test('lerp at the ends returns each palette', () {
    final a = AppPalettes.light;
    final b = AppPalettes.barDark;
    expect(a.lerp(b, 0).bg, a.bg);
    expect(a.lerp(b, 1).bg, b.bg);
    expect(a.lerp(null, 0.5), same(a));
  });
}
