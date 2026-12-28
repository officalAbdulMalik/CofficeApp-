import 'package:brewline_app/features/orders/domain/order.dart';

/// Seed orders matching the design: Sara's history and a busy bar queue.
/// Times are relative to [now].
abstract final class SampleOrders {
  static const saraId = 1;

  static List<Order> seed(DateTime now) {
    DateTime ago(int minutes) => now.subtract(Duration(minutes: minutes));
    DateTime daysAgo(int days, int hour, int minute) {
      final d = now.subtract(Duration(days: days));
      return DateTime(d.year, d.month, d.day, hour, minute);
    }

    Order past({
      required int id,
      required String code,
      required DateTime at,
      required List<OrderLine> lines,
      String branch = 'Ember · Saddar',
      String? table,
      bool isFree = false,
      int tax = 0,
    }) => Order(
      id: id,
      code: code,
      customerName: 'Sara',
      customerId: saraId,
      channel: table == null ? OrderChannel.app : OrderChannel.table,
      tableLabel: table,
      status: OrderStatus.pickedUp,
      branchName: branch,
      placedAt: at,
      pickupAt: at.add(const Duration(minutes: 6)),
      lines: lines,
      taxMinor: tax,
      paymentMethod: isFree ? PaymentMethod.reward : PaymentMethod.card,
      hasUsedReward: isFree,
      discountMinor: isFree
          ? lines.fold(0, (sum, l) => sum + l.totalMinor) + tax
          : 0,
    );

    const oatFlatWhite = OrderLine(
      name: 'Oat Flat White',
      itemId: 2,
      choiceNames: ['Large', 'Extra shot'],
      unitPriceMinor: 560,
    );

    return [
      // Bar queue.
      Order(
        id: 216,
        code: 'A-216',
        customerName: 'Hamza',
        channel: OrderChannel.app,
        status: OrderStatus.received,
        branchName: 'Ember · Saddar',
        placedAt: now,
        pickupAt: now.add(const Duration(minutes: 9)),
        lines: const [
          OrderLine(
            name: 'Iced Caramel Cold Brew',
            itemId: 10,
            choiceNames: ['Large', 'Oat'],
            unitPriceMinor: 580,
          ),
          OrderLine(
            name: 'Americano',
            itemId: 4,
            choiceNames: ['Medium'],
            unitPriceMinor: 340,
          ),
        ],
        taxMinor: 0,
        paymentStatus: PaymentStatus.pending,
      ),
      Order(
        id: 91,
        code: 'C-091',
        customerName: 'Walk-in',
        channel: OrderChannel.counter,
        status: OrderStatus.received,
        branchName: 'Ember · Saddar',
        placedAt: ago(1),
        pickupAt: ago(1),
        lines: const [
          OrderLine(
            name: 'Cappuccino',
            itemId: 3,
            choiceNames: ['Medium'],
            qty: 2,
            unitPriceMinor: 420,
          ),
        ],
        taxMinor: 0,
        paymentMethod: PaymentMethod.cash,
      ),
      Order(
        id: 214,
        code: 'A-214',
        customerName: 'Sara',
        customerId: saraId,
        channel: OrderChannel.app,
        status: OrderStatus.making,
        branchId: 1,
        branchName: 'Ember · Saddar',
        placedAt: ago(5),
        pickupAt: now.add(const Duration(minutes: 4)),
        statusChangedAt: ago(3),
        lines: const [
          OrderLine(
            name: 'Spanish Latte',
            itemId: 1,
            choiceNames: ['Medium', 'Oat'],
            unitPriceMinor: 540,
          ),
          OrderLine(
            name: 'Pistachio Croissant',
            itemId: 15,
            choiceNames: ['Warmed'],
            unitPriceMinor: 390,
            isDrink: false,
          ),
        ],
        taxMinor: 74,
        paymentStatus: PaymentStatus.pending,
      ),
      Order(
        id: 31,
        code: 'T-031',
        customerName: 'Table 5',
        channel: OrderChannel.table,
        tableLabel: 'Table 5',
        status: OrderStatus.making,
        branchName: 'Ember · Saddar',
        placedAt: ago(9),
        pickupAt: ago(9),
        statusChangedAt: ago(6),
        lines: const [
          OrderLine(
            name: 'Flat White',
            itemId: 2,
            choiceNames: ['Small'],
            qty: 2,
            unitPriceMinor: 400,
          ),
          OrderLine(
            name: 'Matcha Latte',
            itemId: 13,
            choiceNames: ['Medium', 'Oat'],
            unitPriceMinor: 540,
          ),
        ],
        taxMinor: 0,
        paymentMethod: PaymentMethod.card,
      ),
      Order(
        id: 212,
        code: 'A-212',
        customerName: 'Bilal',
        channel: OrderChannel.app,
        status: OrderStatus.ready,
        shelfCode: 'B11',
        branchName: 'Ember · Saddar',
        placedAt: ago(12),
        pickupAt: ago(2),
        statusChangedAt: ago(2),
        lines: const [
          OrderLine(
            name: 'Mocha',
            itemId: 5,
            choiceNames: ['Large'],
            unitPriceMinor: 550,
          ),
        ],
        taxMinor: 0,
        paymentStatus: PaymentStatus.pending,
      ),
      Order(
        id: 213,
        code: 'A-213',
        customerName: 'Ayesha',
        channel: OrderChannel.app,
        status: OrderStatus.ready,
        shelfCode: 'B12',
        branchName: 'Ember · Saddar',
        placedAt: ago(10),
        pickupAt: ago(1),
        statusChangedAt: ago(1),
        lines: const [
          OrderLine(
            name: 'Cold Brew',
            itemId: 11,
            choiceNames: ['Medium'],
            unitPriceMinor: 450,
          ),
          OrderLine(
            name: 'Banana Bread',
            itemId: 16,
            unitPriceMinor: 320,
            isDrink: false,
          ),
        ],
        taxMinor: 0,
        paymentStatus: PaymentStatus.pending,
      ),
      // Sara's history.
      past(
        id: 209,
        code: 'A-209',
        at: daysAgo(1, 8, 46),
        lines: const [oatFlatWhite],
        tax: 41,
      ),
      past(
        id: 205,
        code: 'A-205',
        at: daysAgo(11, 9, 12),
        lines: const [
          OrderLine(
            name: 'Spanish Latte',
            itemId: 1,
            choiceNames: ['Medium'],
            unitPriceMinor: 480,
          ),
          OrderLine(
            name: 'Banana Bread',
            itemId: 16,
            unitPriceMinor: 320,
            isDrink: false,
          ),
        ],
      ),
      past(
        id: 198,
        code: 'A-198',
        at: daysAgo(13, 17, 30),
        branch: 'Ember · University Rd',
        table: 'Table 4',
        lines: const [
          OrderLine(
            name: 'Cappuccino',
            itemId: 3,
            choiceNames: ['Medium'],
            qty: 2,
            unitPriceMinor: 420,
          ),
          OrderLine(
            name: 'Mocha',
            itemId: 5,
            choiceNames: ['Medium'],
            unitPriceMinor: 490,
          ),
        ],
      ),
      past(
        id: 190,
        code: 'A-190',
        at: daysAgo(15, 8, 20),
        lines: const [
          OrderLine(
            name: 'Iced Caramel Cold Brew',
            itemId: 10,
            choiceNames: ['Medium'],
            unitPriceMinor: 520,
          ),
        ],
      ),
      past(
        id: 184,
        code: 'A-184',
        at: daysAgo(17, 8, 5),
        lines: const [oatFlatWhite],
        isFree: true,
      ),
    ];
  }
}
