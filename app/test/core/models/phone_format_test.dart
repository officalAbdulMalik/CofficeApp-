import 'package:brewline_app/core/models/phone_format.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n.dart';

void main() {
  test('a full number is spaced the way people write it', () {
    expect(displayFullPhone('+92', '+923001234567'), '+92 300 1234567');
    expect(displayFullPhone('+92', '+92 300 1234567'), '+92 300 1234567');
    expect(displayFullPhone('+92', '+14155550100'), '+14155550100');
  });

  test('one stamp is not called stamps', () {
    expect(l10n.accountRewardsSummary(1, 0), startsWith('1 stamp ·'));
    expect(l10n.accountRewardsSummary(2, 0), startsWith('2 stamps ·'));
  });
}
