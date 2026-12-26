import 'package:brewline_app/features/rewards/presentation/rewards_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n.dart';
import '../../helpers/pump_screen.dart';

void main() {
  testWidgets('shows stamps and ready rewards', (tester) async {
    await pumpScreen(tester, const RewardsScreen());
    expect(find.text(l10n.rewardsTitle), findsOneWidget);
    expect(find.text(l10n.rewardsNextFree(3)), findsOneWidget);
    expect(find.text(l10n.rewardsReady), findsWidgets);
  });

  testWidgets('the Coffee Pass stays hidden unless the brand has it', (
    tester,
  ) async {
    await pumpScreen(tester, const RewardsScreen());
    expect(find.text(l10n.rewardsCoffeePass), findsNothing);
  });
}
