import 'package:brewline_app/core/widgets/primary_button.dart';
import 'package:brewline_app/features/cart/presentation/cart_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n.dart';
import '../../helpers/pump_screen.dart';

void main() {
  testWidgets('shows lines, totals and one pay button', (tester) async {
    await pumpScreen(tester, const CartScreen(), withCart: true);
    expect(find.text(l10n.cartTitle), findsOneWidget);
    expect(find.textContaining('Spanish Latte'), findsOneWidget);
    expect(find.textContaining('Pistachio Croissant'), findsOneWidget);
    expect(find.text(l10n.cartTotal), findsOneWidget);
    expect(find.byType(PrimaryButton), findsOneWidget);
  });

  testWidgets('an empty cart says so', (tester) async {
    await pumpScreen(tester, const CartScreen());
    expect(find.text(l10n.cartEmptyTitle), findsOneWidget);
  });

  testWidgets('guests are asked to sign in to pay', (tester) async {
    await pumpScreen(tester, const CartScreen(), session: null, withCart: true);
    expect(find.text(l10n.cartSignInToPay), findsOneWidget);
  });
}
