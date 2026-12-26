import '../../domain/order.dart';

/// Short text forms of an order for lists and cards.
extension OrderText on Order {
  /// "Spanish Latte, Banana Bread" or "2× Cappuccino, Mocha".
  String get itemsSummary =>
      lines.map((l) => l.qty > 1 ? '${l.qty}× ${l.name}' : l.name).join(', ');
}

extension OrderLineText on OrderLine {
  /// "Oat Flat White · Large".
  String get titleWithSize =>
      choiceNames.isEmpty ? name : '$name · ${choiceNames.first}';

  /// Everything after the size: "Oat, Extra shot".
  String get detail => choiceNames.skip(1).join(', ');
}
