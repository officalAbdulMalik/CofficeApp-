import '../domain/menu_item.dart';

/// Seed menu matching the design (Ember Coffee Co.). Replaced by `GET /menu`
/// when the API lands; names and descriptions are API data, not UI strings.
abstract final class SampleMenu {
  static const _size = OptionGroup(
    id: 'size',
    name: 'Size',
    defaultChoiceId: 'm',
    choices: [
      OptionChoice(
        id: 's',
        name: 'Small',
        detail: '8 oz',
        priceDeltaMinor: -40,
      ),
      OptionChoice(id: 'm', name: 'Medium', detail: '12 oz'),
      OptionChoice(
        id: 'l',
        name: 'Large',
        detail: '16 oz',
        priceDeltaMinor: 60,
      ),
    ],
  );

  static const _milk = OptionGroup(
    id: 'milk',
    name: 'Milk',
    choices: [
      OptionChoice(id: 'whole', name: 'Whole'),
      OptionChoice(id: 'oat', name: 'Oat', priceDeltaMinor: 60),
      OptionChoice(id: 'skim', name: 'Skim'),
    ],
  );

  static const _extras = OptionGroup(
    id: 'extras',
    name: 'Extras',
    role: OptionGroupRole.extras,
    max: 2,
    choices: [
      OptionChoice(id: 'shot', name: 'Extra shot', priceDeltaMinor: 80),
      OptionChoice(id: 'vanilla', name: 'Vanilla syrup', priceDeltaMinor: 50),
      OptionChoice(id: 'caramel', name: 'Caramel syrup', priceDeltaMinor: 50),
      OptionChoice(id: 'less-sweet', name: 'Less sweet'),
    ],
  );

  static const _serve = OptionGroup(
    id: 'serve',
    name: 'Serve',
    choices: [
      OptionChoice(id: 'as-is', name: 'As is'),
      OptionChoice(id: 'warm', name: 'Warmed'),
    ],
  );

  static const _milkDrink = [_size, _milk, _extras];
  static const _blackDrink = [_size, _extras];

  static const categories = [
    MenuCategory(id: 'coffee', name: 'Coffee'),
    MenuCategory(id: 'iced', name: 'Iced'),
    MenuCategory(id: 'tea', name: 'Tea'),
    MenuCategory(id: 'bakery', name: 'Bakery'),
  ];

  static const items = [
    MenuItem(
      id: 1,
      categoryId: 'coffee',
      name: 'Spanish Latte',
      description: 'Sweet, creamy · most ordered',
      longDescription: 'Double espresso with condensed milk. Sweet and creamy.',
      priceMinor: 480,
      kind: ItemKind.hot,
      groups: _milkDrink,
      isPopular: true,
    ),
    MenuItem(
      id: 2,
      categoryId: 'coffee',
      name: 'Flat White',
      description: 'Strong and smooth',
      longDescription: 'Double ristretto with a thin layer of silky milk.',
      priceMinor: 440,
      kind: ItemKind.hot,
      groups: _milkDrink,
    ),
    MenuItem(
      id: 3,
      categoryId: 'coffee',
      name: 'Cappuccino',
      description: 'Classic, foamy',
      priceMinor: 420,
      kind: ItemKind.hot,
      groups: _milkDrink,
    ),
    MenuItem(
      id: 4,
      categoryId: 'coffee',
      name: 'Americano',
      description: 'Espresso and hot water',
      priceMinor: 340,
      kind: ItemKind.hot,
      groups: _blackDrink,
    ),
    MenuItem(
      id: 5,
      categoryId: 'coffee',
      name: 'Mocha',
      description: 'Chocolate and espresso',
      priceMinor: 490,
      kind: ItemKind.hot,
      groups: _milkDrink,
    ),
    MenuItem(
      id: 6,
      categoryId: 'coffee',
      name: 'Almond Latte',
      description: 'Toasted almond, light and nutty',
      priceMinor: 500,
      kind: ItemKind.hot,
      groups: _milkDrink,
      isSoldOut: true,
    ),
    MenuItem(
      id: 7,
      categoryId: 'coffee',
      name: 'Espresso',
      description: 'A short, strong double',
      priceMinor: 280,
      kind: ItemKind.hot,
    ),
    MenuItem(
      id: 8,
      categoryId: 'coffee',
      name: 'Cortado',
      description: 'Equal parts espresso and milk',
      priceMinor: 390,
      kind: ItemKind.hot,
      groups: [_milk],
    ),
    MenuItem(
      id: 9,
      categoryId: 'coffee',
      name: 'Hazelnut Latte',
      description: 'Roasted hazelnut, smooth',
      priceMinor: 490,
      kind: ItemKind.hot,
      groups: _milkDrink,
    ),
    MenuItem(
      id: 10,
      categoryId: 'iced',
      name: 'Iced Caramel Cold Brew',
      description: 'Slow-steeped, caramel cream',
      priceMinor: 520,
      kind: ItemKind.iced,
      groups: _milkDrink,
      isPopular: true,
    ),
    MenuItem(
      id: 11,
      categoryId: 'iced',
      name: 'Cold Brew',
      description: '18-hour steep, no bitterness',
      priceMinor: 450,
      kind: ItemKind.iced,
      groups: _blackDrink,
    ),
    MenuItem(
      id: 12,
      categoryId: 'iced',
      name: 'Iced Latte',
      description: 'Espresso over ice and milk',
      priceMinor: 460,
      kind: ItemKind.iced,
      groups: _milkDrink,
    ),
    MenuItem(
      id: 13,
      categoryId: 'tea',
      name: 'Matcha Latte',
      description: 'Ceremonial matcha, lightly sweet',
      priceMinor: 480,
      kind: ItemKind.tea,
      groups: _milkDrink,
    ),
    MenuItem(
      id: 14,
      categoryId: 'tea',
      name: 'Chai Latte',
      description: 'Spiced black tea and milk',
      priceMinor: 440,
      kind: ItemKind.tea,
      groups: _milkDrink,
    ),
    MenuItem(
      id: 15,
      categoryId: 'bakery',
      name: 'Pistachio Croissant',
      description: 'Flaky, pistachio cream',
      priceMinor: 390,
      kind: ItemKind.bakery,
      groups: [_serve],
    ),
    MenuItem(
      id: 16,
      categoryId: 'bakery',
      name: 'Banana Bread',
      description: 'Moist, walnut top',
      priceMinor: 320,
      kind: ItemKind.bakery,
      groups: [_serve],
    ),
  ];

  static const menu = Menu(categories: categories, items: items);
}
