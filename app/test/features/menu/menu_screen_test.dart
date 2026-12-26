import 'package:brewline_app/features/menu/presentation/menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n.dart';
import '../../helpers/pump_screen.dart';

void main() {
  testWidgets('lists the first category', (tester) async {
    await pumpScreen(tester, const MenuScreen());
    expect(find.text('Spanish Latte'), findsOneWidget);
  });

  testWidgets('search finds food across categories', (tester) async {
    await pumpScreen(tester, const MenuScreen());
    await tester.enterText(find.byType(TextField), 'croissant');
    await tester.pumpAndSettle();
    expect(find.text('Pistachio Croissant'), findsOneWidget);
    expect(find.text('Spanish Latte'), findsNothing);
  });

  testWidgets('search with no match shows the empty state', (tester) async {
    await pumpScreen(tester, const MenuScreen());
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text(l10n.menuNoResults), findsOneWidget);
  });

  testWidgets('a cart shows the view cart bar', (tester) async {
    await pumpScreen(tester, const MenuScreen(), withCart: true);
    expect(find.text(l10n.menuViewCart(3)), findsOneWidget);
  });
}
