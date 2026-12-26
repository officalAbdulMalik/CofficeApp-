import 'package:brewline_app/features/cart/domain/cart.dart';
import 'package:brewline_app/features/menu/data/sample_menu.dart';
import 'package:brewline_app/features/menu/domain/menu_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final latte = SampleMenu.menu.itemById(1)!;
  final croissant = SampleMenu.menu.itemById(15)!;
  OptionChoice choice(MenuItem item, String group, String id) => item.groups
      .firstWhere((g) => g.id == group)
      .choices
      .firstWhere((c) => c.id == id);

  CartLine latteLine({String milk = 'oat', int qty = 1}) => CartLine.fromItem(
    latte,
    choices: [choice(latte, 'size', 'm'), choice(latte, 'milk', milk)],
    qty: qty,
  );

  test('unit price adds every choice delta', () {
    expect(latteLine().unitPriceMinor, 480 + 60);
    final small = CartLine.fromItem(
      latte,
      choices: [choice(latte, 'size', 's')],
    );
    expect(small.unitPriceMinor, 440);
  });

  test('same item and choices merge into one line', () {
    final cart = const Cart().add(latteLine()).add(latteLine(qty: 2));
    expect(cart.lines, hasLength(1));
    expect(cart.lines.single.qty, 3);
  });

  test('different choices stay separate', () {
    final cart = const Cart().add(latteLine()).add(latteLine(milk: 'whole'));
    expect(cart.lines, hasLength(2));
    expect(cart.itemCount, 2);
  });

  test('totals with tax rounded half up', () {
    final cart = const Cart(
      taxRateBp: 800,
    ).add(latteLine()).add(CartLine.fromItem(croissant, choices: const []));
    expect(cart.subtotalMinor, 540 + 390);
    // 930 × 8 % = 74.4 → 74
    expect(cart.taxMinor, 74);
    expect(cart.totalMinor, 1004);
  });

  test('only drinks earn stamps', () {
    final cart = const Cart()
        .add(latteLine(qty: 2))
        .add(CartLine.fromItem(croissant, choices: const []));
    expect(cart.stampsToEarn, 2);
  });

  test('setting qty to zero removes the line', () {
    final cart = const Cart().add(latteLine()).setQty(0, 0);
    expect(cart.isEmpty, isTrue);
  });

  test('clear keeps the tax rate', () {
    final cart = const Cart(taxRateBp: 800).add(latteLine()).clear();
    expect(cart.isEmpty, isTrue);
    expect(cart.taxRateBp, 800);
  });
}
