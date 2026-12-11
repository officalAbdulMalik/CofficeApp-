import 'package:brewline_app/features/cart/presentation/cart_controller.dart';
import 'package:brewline_app/features/menu/presentation/customize_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/l10n.dart';
import '../../helpers/pump_screen.dart';

void main() {
  testWidgets('picking Large raises the price on the button', (tester) async {
    await pumpScreen(tester, const CustomizeScreen(itemId: 1));
    expect(find.text('Spanish Latte'), findsWidgets);
    expect(find.textContaining('4.80'), findsWidgets);

    await tester.tap(find.text('Large'));
    await tester.pump();
    expect(find.textContaining('5.40'), findsWidgets);
  });

  testWidgets('add to cart puts the drink in the cart', (tester) async {
    // Adding offers "View cart", which needs a router to reach.
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const SizedBox())],
    );
    addTearDown(router.dispose);
    final container = await pumpScreen(
      tester,
      InheritedGoRouter(
        goRouter: router,
        child: const CustomizeScreen(itemId: 1),
      ),
    );
    await tester.tap(find.text(l10n.customizeAddToCart));
    await tester.pump();
    final cart = container.read(cartControllerProvider);
    expect(cart.lines.single.itemName, 'Spanish Latte');
    expect(find.text(l10n.customizeViewCart), findsOneWidget);
  });

  testWidgets('an unknown item says it is gone', (tester) async {
    await pumpScreen(tester, const CustomizeScreen(itemId: 999));
    expect(find.text(l10n.customizeNotFound), findsOneWidget);
  });
}
