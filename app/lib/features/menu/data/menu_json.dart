import '../domain/menu_item.dart';

/// Reads the `GET /menu` answer.
Menu menuFromJson(Map<String, Object?> json) => Menu(
  currency: json['currency'] as String?,
  taxRateBp: json['tax_rate_bp'] as int?,
  categories: [
    for (final category in _objects(json['categories']))
      MenuCategory(id: '${category['id']}', name: category['name']! as String),
  ],
  items: [for (final item in _objects(json['items'])) _item(item)],
);

MenuItem _item(Map<String, Object?> json) => MenuItem(
  id: json['id']! as int,
  categoryId: '${json['category_id']}',
  name: json['name']! as String,
  description: json['description'] as String? ?? '',
  longDescription: switch (json['long_description']) {
    // Blank in the owner panel means "use the short one".
    final String text when text.trim().isNotEmpty => text,
    _ => null,
  },
  priceMinor: json['price']! as int,
  kind: ItemKind.values.firstWhere(
    (kind) => kind.name == json['kind'],
    orElse: () => ItemKind.hot,
  ),
  isSoldOut: json['sold_out']! as bool,
  isPopular: json['is_popular']! as bool,
  groups: [
    for (final group in _objects(json['groups']))
      // A group without choices would leave nothing to pick.
      if (_objects(group['choices']).isNotEmpty) _group(group),
  ],
);

OptionGroup _group(Map<String, Object?> json) {
  final choices = _objects(json['choices']).toList();
  final preset = choices.where((c) => c['is_default'] == true).firstOrNull;
  return OptionGroup(
    id: '${json['id']}',
    name: json['name']! as String,
    role: json['role'] == 'extras'
        ? OptionGroupRole.extras
        : OptionGroupRole.primary,
    max: json['max'] as int? ?? 1,
    defaultChoiceId: preset == null ? null : '${preset['id']}',
    choices: [
      for (final choice in choices)
        OptionChoice(
          id: '${choice['id']}',
          name: choice['name']! as String,
          detail: switch (choice['detail']) {
            final String detail when detail.isNotEmpty => detail,
            _ => null,
          },
          priceDeltaMinor: choice['price_delta'] as int? ?? 0,
        ),
    ],
  );
}

Iterable<Map<String, Object?>> _objects(Object? list) =>
    (list as List<Object?>? ?? const []).cast<Map<String, Object?>>();
