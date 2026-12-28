import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../cart/domain/cart.dart';
import '../../../menu/presentation/menu_providers.dart';
import '../pos_controller.dart';
import 'pos_line_sheet.dart';

/// One line on the counter ticket: tap it to change size, milk and extras,
/// − and + change how many.
class PosLineTile extends ConsumerWidget {
  const PosLineTile({super.key, required this.index, required this.line});

  final int index;
  final CartLine line;

  static const _maxQty = 50;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final item = ref.read(menuProvider).value?.itemById(line.itemId);
    if (item == null || item.groups.isEmpty) return;
    final edited = await PosLineSheet.show(context, item: item, line: line);
    if (edited != null) {
      ref.read(posControllerProvider.notifier).replaceLine(index, edited);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final money = ref.watch(moneyFormatProvider);
    final controller = ref.read(posControllerProvider.notifier);
    final names = [for (final choice in line.choices) choice.name];
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            hint: l10n.posEditLine(line.itemName),
            child: InkWell(
              onTap: () => _edit(context, ref),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.touchTarget,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${line.qty}× ${line.itemName}',
                      style: context.text.labelLarge,
                    ),
                    if (names.isNotEmpty)
                      Text(names.join(' · '), style: context.text.bodySmall),
                  ],
                ),
              ),
            ),
          ),
        ),
        Text(
          money(line.totalMinor),
          style: AppTypography.numeric(14).copyWith(color: context.colors.ink),
        ),
        IconButton(
          tooltip: line.qty == 1
              ? l10n.posRemoveLine
              : l10n.commonDecreaseQuantity,
          onPressed: () => controller.setQty(index, line.qty - 1),
          icon: const Icon(Icons.remove_circle_outline),
        ),
        IconButton(
          tooltip: l10n.commonIncreaseQuantity,
          onPressed: line.qty >= _maxQty
              ? null
              : () => controller.setQty(index, line.qty + 1),
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
