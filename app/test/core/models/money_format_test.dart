import 'package:brewline_app/core/models/money_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats minor units in the currency', () {
    expect(MoneyFormat('USD')(1004), r'$10.04');
    expect(MoneyFormat('USD')(0), r'$0.00');
  });

  test('respects currencies without decimals', () {
    expect(MoneyFormat('JPY')(500), contains('500'));
  });

  test('rupees match the server: whole rupees, spaced symbol', () {
    final money = MoneyFormat('PKR');
    expect(money(480), 'Rs\u00A0480');
    expect(money(12500), 'Rs\u00A012,500');
    expect(money.parse('1,250'), 1250);
  });
}
