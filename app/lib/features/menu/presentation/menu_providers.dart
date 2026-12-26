import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/menu_repository.dart';
import '../domain/menu_item.dart';

/// Live menu for the selected branch, with sold-out flags.
final menuProvider = StreamProvider<Menu>(
  (ref) => ref.watch(menuRepositoryProvider).watchMenu(),
);
