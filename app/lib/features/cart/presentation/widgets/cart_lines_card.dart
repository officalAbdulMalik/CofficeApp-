import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../../core/widgets/qty_stepper.dart';
import '../../domain/cart.dart';
import '../cart_controller.dart';

/// Cart lines with − and +; going below 1 or swiping a line away removes it
/// (screen readers get a "Remove" action too).
class CartLinesCard extends ConsumerWidget {
  const CartLinesCard({
    super.key,
    required this.cart,
    this.soldOutIds = const {},
  });

  final Cart cart;

  /// Items that sold out, or left the menu, since they were added.
  final Set<int> soldOutIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(cartControllerProvider.notifier);
    return BrewCard(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
      child: Column(
        children: [
          for (var i = 0; i < cart.lines.length; i++)
            Dismissible(
              key: ValueKey(cart.lines[i].mergeKey),
              direction: DismissDirection.endToStart,
              onDismissed: (_) => controller.removeAt(i),
              background: _RemoveBackground(),
              child: _LineTile(
                line: cart.lines[i],
                isLast: i == cart.lines.length - 1,
                isSoldOut: soldOutIds.contains(cart.lines[i].itemId),
                onQty: (qty) => controller.setQty(i, qty),
                onRemove: () => controller.removeAt(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _RemoveBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ColoredBox(
      color: c.dangerSoft,
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline_rounded, color: c.danger),
              SizedBox(width: AppSpacing.xs.w),
              Text(
                context.l10n.cartRemove,
                style: context.text.labelLarge?.copyWith(color: c.danger),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LineTile extends ConsumerWidget {
  const _LineTile({
    required this.line,
    required this.isLast,
    required this.isSoldOut,
    required this.onQty,
    required this.onRemove,
  });

  final CartLine line;
  final bool isLast;
  final bool isSoldOut;
  final ValueChanged<int> onQty;
  final VoidCallback onRemove;

  static const _maxQty = 20;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final money = ref.watch(moneyFormatProvider);
    final names = [for (final choice in line.choices) choice.name];
    final title = names.isEmpty
        ? line.itemName
        : '${line.itemName} · ${names.first}';
    final detail = names.skip(1).join(', ');
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: context.l10n.cartRemove): onRemove,
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.smd.h),
        decoration: BoxDecoration(
          border: isLast ? null : Border(bottom: BorderSide(color: c.divider)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(title, style: context.text.titleSmall)),
                SizedBox(width: AppSpacing.smd.w),
                Text(
                  money(line.totalMinor),
                  style: AppTypography.numeric(15).copyWith(color: c.ink),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    isSoldOut ? context.l10n.cartSoldOut : detail,
                    style: context.text.bodySmall?.copyWith(
                      color: isSoldOut ? c.danger : null,
                    ),
                  ),
                ),
                QtyStepper(
                  value: line.qty,
                  min: 0,
                  max: _maxQty,
                  onChanged: onQty,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
