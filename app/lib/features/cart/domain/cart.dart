import '../../menu/domain/menu_item.dart';

/// One customized item in the cart.
final class CartLine {
  const CartLine({
    required this.itemId,
    required this.itemName,
    required this.kind,
    required this.basePriceMinor,
    required this.choices,
    this.qty = 1,
  });

  /// Builds a line from the customize screen's picks.
  factory CartLine.fromItem(
    MenuItem item, {
    required List<OptionChoice> choices,
    int qty = 1,
  }) => CartLine(
    itemId: item.id,
    itemName: item.name,
    kind: item.kind,
    basePriceMinor: item.priceMinor,
    choices: choices,
    qty: qty,
  );

  final int itemId;
  final String itemName;
  final ItemKind kind;
  final int basePriceMinor;

  /// Primary choices first (size, milk), then extras.
  final List<OptionChoice> choices;
  final int qty;

  int get unitPriceMinor =>
      basePriceMinor + choices.fold(0, (sum, c) => sum + c.priceDeltaMinor);

  int get totalMinor => unitPriceMinor * qty;

  /// Drinks earn a stamp each (section 6.7); food does not.
  bool get isDrink => kind != ItemKind.bakery;

  /// Same item with the same choices merges into one line.
  String get mergeKey => '$itemId:${choices.map((c) => c.id).join(',')}';

  CartLine copyWith({int? qty}) => CartLine(
    itemId: itemId,
    itemName: itemName,
    kind: kind,
    basePriceMinor: basePriceMinor,
    choices: choices,
    qty: qty ?? this.qty,
  );
}

/// Cart totals. The server recalculates prices on checkout (section 12);
/// these are for display.
final class Cart {
  const Cart({this.lines = const [], this.taxRateBp = 0});

  final List<CartLine> lines;

  /// Tax in basis points: 800 = 8 %.
  final int taxRateBp;

  bool get isEmpty => lines.isEmpty;

  int get itemCount => lines.fold(0, (sum, l) => sum + l.qty);

  int get subtotalMinor => lines.fold(0, (sum, l) => sum + l.totalMinor);

  /// Rounded half up to the nearest minor unit.
  int get taxMinor => (subtotalMinor * taxRateBp + 5000) ~/ 10000;

  int get totalMinor => subtotalMinor + taxMinor;

  int get stampsToEarn =>
      lines.where((l) => l.isDrink).fold(0, (sum, l) => sum + l.qty);

  Cart add(CartLine line) {
    final index = lines.indexWhere((l) => l.mergeKey == line.mergeKey);
    if (index < 0) return _with([...lines, line]);
    final merged = lines[index].copyWith(qty: lines[index].qty + line.qty);
    return _with([...lines]..[index] = merged);
  }

  Cart removeAt(int index) => _with([...lines]..removeAt(index));

  Cart setQty(int index, int qty) => qty <= 0
      ? removeAt(index)
      : _with([...lines]..[index] = lines[index].copyWith(qty: qty));

  Cart withTaxRate(int bp) => Cart(lines: lines, taxRateBp: bp);

  Cart clear() => Cart(taxRateBp: taxRateBp);

  Cart _with(List<CartLine> next) => Cart(lines: next, taxRateBp: taxRateBp);
}
