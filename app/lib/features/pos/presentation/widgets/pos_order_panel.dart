import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/option_chip_group.dart';
import '../../../cart/presentation/widgets/cart_totals.dart';
import '../../domain/pos_ticket.dart';
import '../pos_controller.dart';
import 'loyalty_lookup.dart';

/// The counter ticket: loyalty, lines, tip, totals and Card / Cash / QR.
class PosOrderPanel extends ConsumerWidget {
  const PosOrderPanel({super.key});

  Future<void> _pay(BuildContext context, WidgetRef ref, PosPayment p) async {
    final l10n = context.l10n;
    final label = switch (p) {
      PosPayment.card => l10n.posPayCard,
      PosPayment.cash => l10n.posPayCash,
      PosPayment.qr => l10n.posPayQr,
    };
    final order = await ref
        .read(posControllerProvider.notifier)
        .pay(paymentLabel: label, walkInName: l10n.posWalkIn);
    if (order == null || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.posSent(order.code))));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final ticket = ref.watch(posControllerProvider);
    final money = ref.watch(moneyFormatProvider);
    final controller = ref.read(posControllerProvider.notifier);
    final cart = ticket.cart;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(left: BorderSide(color: c.border)),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.posNewOrder, style: context.text.headlineSmall),
            ),
            SizedBox(height: AppSpacing.sm.h),
            const LoyaltyLookup(),
            SizedBox(height: AppSpacing.sm.h),
            Expanded(
              child: cart.isEmpty
                  ? EmptyState(
                      icon: Icons.touch_app_outlined,
                      title: l10n.posEmptyTitle,
                    )
                  : ListView.separated(
                      itemCount: cart.lines.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (context, i) {
                        final line = cart.lines[i];
                        final names = [for (final ch in line.choices) ch.name];
                        return Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${line.qty}× ${line.itemName}',
                                    style: context.text.labelLarge,
                                  ),
                                  if (names.isNotEmpty)
                                    Text(
                                      names.join(' · '),
                                      style: context.text.bodySmall,
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              money(line.totalMinor),
                              style: AppTypography.numeric(
                                14,
                              ).copyWith(color: c.ink),
                            ),
                            IconButton(
                              tooltip: l10n.commonDecreaseQuantity,
                              iconSize: AppSizes.iconSm.r,
                              onPressed: () =>
                                  controller.setQty(i, line.qty - 1),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                          ],
                        );
                      },
                    ),
            ),
            Text(l10n.posTipTitle, style: context.text.labelLarge),
            SizedBox(height: AppSpacing.xs.h),
            OptionChipGroup<int>(
              columns: PosTicket.tipOptions.length,
              selected: ticket.tipPercent,
              onChanged: controller.setTip,
              options: [
                for (final pct in PosTicket.tipOptions)
                  OptionChip(
                    value: pct,
                    label: pct == 0 ? l10n.posTipNone : l10n.posTipPercent(pct),
                  ),
              ],
            ),
            SizedBox(height: AppSpacing.smd.h),
            TotalRow(
              label: l10n.cartSubtotal,
              value: money(cart.subtotalMinor),
            ),
            TotalRow(label: l10n.cartTax, value: money(cart.taxMinor)),
            if (ticket.tipMinor > 0)
              TotalRow(label: l10n.posTip, value: money(ticket.tipMinor)),
            TotalRow(
              label: l10n.cartTotal,
              value: money(ticket.totalMinor),
              isStrong: true,
            ),
            SizedBox(height: AppSpacing.smd.h),
            Row(
              children: [
                for (final (i, p) in PosPayment.values.indexed) ...[
                  if (i > 0) SizedBox(width: AppSpacing.sm.w),
                  Expanded(
                    child: FilledButton(
                      onPressed: cart.isEmpty
                          ? null
                          : () => _pay(context, ref, p),
                      child: Text(switch (p) {
                        PosPayment.card => l10n.posPayCard,
                        PosPayment.cash => l10n.posPayCash,
                        PosPayment.qr => l10n.posPayQr,
                      }),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: AppSpacing.xs.h),
            Text(
              l10n.posPayHint,
              textAlign: TextAlign.center,
              style: context.text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
