/// Picture shown for an item, and whether it earns stamps.
enum ItemKind {
  hot,
  iced,
  tea,
  bakery,
  beans;

  /// Drinks earn a stamp each (section 6.7); food and beans don't.
  bool get isDrink => this == hot || this == iced || this == tea;
}

/// One choice in an option group, e.g. "Oat" (+$0.60).
final class OptionChoice {
  const OptionChoice({
    required this.id,
    required this.name,
    this.detail,
    this.priceDeltaMinor = 0,
  });

  final String id;
  final String name;

  /// Extra line under the name, e.g. "12 oz". Price deltas are shown by the
  /// UI from [priceDeltaMinor].
  final String? detail;
  final int priceDeltaMinor;

  /// Same choice even after the menu loads again.
  @override
  bool operator ==(Object other) => other is OptionChoice && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

enum OptionGroupRole {
  /// Shown up front as chips (size, milk).
  primary,

  /// Behind the optional "Add" row, capped by [OptionGroup.max].
  extras,
}

/// A modifier group from the menu settings, e.g. Size (pick 1).
final class OptionGroup {
  const OptionGroup({
    required this.id,
    required this.name,
    required this.choices,
    this.role = OptionGroupRole.primary,
    this.max = 1,
    this.defaultChoiceId,
  });

  final String id;
  final String name;
  final List<OptionChoice> choices;
  final OptionGroupRole role;

  /// Most choices a customer may pick. Primary groups pick exactly one.
  final int max;

  /// Preselected choice for primary groups; the first choice when null.
  final String? defaultChoiceId;

  bool get isPrimary => role == OptionGroupRole.primary;

  OptionChoice get defaultChoice => choices.firstWhere(
    (c) => c.id == defaultChoiceId,
    orElse: () => choices.first,
  );
}

final class MenuCategory {
  const MenuCategory({required this.id, required this.name});

  final String id;
  final String name;
}

final class MenuItem {
  const MenuItem({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.priceMinor,
    required this.kind,
    this.longDescription,
    this.groups = const [],
    this.isSoldOut = false,
    this.isPopular = false,
  });

  final int id;
  final String categoryId;
  final String name;

  /// One line for lists: "Sweet, creamy · most ordered".
  final String description;

  /// Full text for the customize screen; falls back to [description].
  final String? longDescription;
  final int priceMinor;
  final ItemKind kind;
  final List<OptionGroup> groups;
  final bool isSoldOut;
  final bool isPopular;

  Iterable<OptionGroup> get primaryGroups => groups.where((g) => g.isPrimary);
  Iterable<OptionGroup> get extraGroups => groups.where((g) => !g.isPrimary);

  MenuItem copyWith({bool? isSoldOut}) => MenuItem(
    id: id,
    categoryId: categoryId,
    name: name,
    description: description,
    longDescription: longDescription,
    priceMinor: priceMinor,
    kind: kind,
    groups: groups,
    isSoldOut: isSoldOut ?? this.isSoldOut,
    isPopular: isPopular,
  );
}

final class Menu {
  const Menu({
    required this.categories,
    required this.items,
    this.taxRateBp,
    this.currency,
  });

  final List<MenuCategory> categories;
  final List<MenuItem> items;

  /// Tax the server adds, in basis points. Null falls back to brand.json.
  final int? taxRateBp;

  /// ISO code the prices are in.
  final String? currency;

  MenuItem? itemById(int id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// [id] while it is still on the menu, otherwise the first category. Only
  /// for menus that have one.
  String categoryOrFirst(String? id) => categories
      .firstWhere((c) => c.id == id, orElse: () => categories.first)
      .id;

  List<MenuItem> inCategory(String categoryId) =>
      items.where((i) => i.categoryId == categoryId).toList();

  /// Case-insensitive match on name and description, across categories.
  List<MenuItem> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items
        .where(
          (i) =>
              i.name.toLowerCase().contains(q) ||
              i.description.toLowerCase().contains(q),
        )
        .toList();
  }

  List<MenuItem> get popular =>
      items.where((i) => i.isPopular && !i.isSoldOut).toList();
}
