import '../../orders/domain/order.dart';
import 'cart.dart';

/// Cart lines in the form an order is placed with.
extension CartOrderLines on Cart {
  List<OrderLine> toOrderLines() => [
    for (final line in lines)
      OrderLine(
        itemId: line.itemId,
        name: line.itemName,
        choiceNames: [for (final c in line.choices) c.name],
        choiceIds: [for (final c in line.choices) c.id],
        qty: line.qty,
        unitPriceMinor: line.unitPriceMinor,
        isDrink: line.isDrink,
      ),
  ];
}
