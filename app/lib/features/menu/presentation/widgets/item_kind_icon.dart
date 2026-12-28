import 'package:flutter/material.dart';

import '../../domain/menu_item.dart';

extension ItemKindIcon on ItemKind {
  IconData get icon => switch (this) {
    ItemKind.hot => Icons.coffee_outlined,
    ItemKind.iced => Icons.local_drink_outlined,
    ItemKind.tea => Icons.emoji_food_beverage_outlined,
    ItemKind.bakery => Icons.bakery_dining_outlined,
    ItemKind.beans => Icons.shopping_bag_outlined,
  };
}
