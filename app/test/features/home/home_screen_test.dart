import 'package:brewline_app/features/home/presentation/home_screen.dart';
import 'package:brewline_app/core/theme/app_palettes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n.dart';
import '../../helpers/pump_screen.dart';

void main() {
  testWidgets('signed in: usual, stamps and popular items', (tester) async {
    await pumpScreen(tester, const HomeScreen());
    expect(find.text(l10n.homeTitle), findsOneWidget);
    expect(find.text(l10n.homeYourUsual.toUpperCase()), findsOneWidget);
    expect(find.text(l10n.homeSeeRewards), findsOneWidget);
    await tester.scrollUntilVisible(find.text(l10n.homePopular), 200);
    expect(find.text(l10n.homePopular), findsOneWidget);
  });

  testWidgets('guests are invited to collect stamps', (tester) async {
    await pumpScreen(tester, const HomeScreen(), session: null);
    expect(find.text(l10n.homeYourUsual.toUpperCase()), findsNothing);
    await tester.scrollUntilVisible(find.text(l10n.homeGuestStamps), 200);
    expect(find.text(l10n.homeGuestStamps), findsOneWidget);
  });

  testWidgets('the usual is readable on its dark card', (tester) async {
    await pumpScreen(tester, const HomeScreen());
    final title = find.textContaining('Flat White').first;
    expect(
      tester.widget<Text>(title).style?.color,
      AppPalettes.of(AppThemeId.light).onInverse,
    );
  });
}
