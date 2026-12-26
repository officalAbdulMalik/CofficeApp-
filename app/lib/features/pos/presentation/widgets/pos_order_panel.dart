import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/network/api_error_message.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/messages.dart';
import '../../../../core/widgets/option_chip_group.dart';
import '../../../cart/presentation/widgets/cart_totals.dart';
import '../../../menu/presentation/menu_providers.dart';
import '../../../orders/domain/order.dart';
import '../../../orders/presentation/widgets/payment_text.dart';
import '../../domain/pos_ticket.dart';
import '../pos_controller.dart';
import 'loyalty_lookup.dart';
import 'pos_details_sheet.dart';
import 'pos_line_tile.dart';

/// The counter ticket: loyalty, name and table, lines, tip, totals and
/// Card / Cash / QR.
class PosOrderPanel extends ConsumerWidget {
  const PosOrderPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final ticket = ref.watch(posControllerProvider);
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
            const _PanelHeader(),
            const LoyaltyLookup(),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => PosDetailsSheet.show(context),
                icon: const Icon(Icons.edit_outlined),
                label: Text(
                  l10n.posDetails(
                    ticket.customerName.isEmpty
                        ? ticket.member?.name ?? l10n.posWalkIn
                        : ticket.customerName,
                    ticket.tableLabel.isEmpty
                        ? l10n.posTakeaway
                        : ticket.tableLabel,
                  ),
                ),
              ),
            ),
            Expanded(
              child: cart.isEmpty
                  ? EmptyState(
                      icon: Icons.touch_app_outlined,
                      title: l10n.posEmptyTitle,
                    )
                  : ListView.separated(
                      itemCount: cart.lines.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (_, i) =>
                          PosLineTile(index: i, line: cart.lines[i]),
                    ),
            ),
            _Tip(ticket: ticket),
            SizedBox(height: AppSpacing.smd.h),
            _Totals(ticket: ticket),
            SizedBox(height: AppSpacing.smd.h),
            _PayButtons(isEnabled: !cart.isEmpty),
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

class _PanelHeader extends ConsumerWidget {
  const _PanelHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isEmpty = ref.watch(
      posControllerProvider.select((t) => t.cart.isEmpty),
    );
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(l10n.posNewOrder, style: context.text.headlineSmall),
          ),
        ),
        IconButton(
          tooltip: l10n.posClearOrder,
          onPressed: isEmpty
              ? null
              : ref.read(posControllerProvider.notifier).clear,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
      ],
    );
  }
}

class _Tip extends ConsumerWidget {
  const _Tip({required this.ticket});

  final PosTicket ticket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.posTipTitle, style: context.text.labelLarge),
        SizedBox(height: AppSpacing.xs.h),
        OptionChipGroup<int>(
          columns: PosTicket.tipOptions.length,
          selected: ticket.tipPercent,
          onChanged: ref.read(posControllerProvider.notifier).setTip,
          options: [
            for (final pct in PosTicket.tipOptions)
              OptionChip(
                value: pct,
                label: pct == 0 ? l10n.posTipNone : l10n.posTipPercent(pct),
              ),
          ],
        ),
      ],
    );
  }
}

class _Totals extends ConsumerWidget {
  const _Totals({required this.ticket});

  final PosTicket ticket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final money = ref.watch(moneyFormatProvider);
    final cart = ticket.cart;
    return Column(
      children: [
        TotalRow(label: l10n.cartSubtotal, value: money(cart.subtotalMinor)),
        if (cart.discountMinor > 0)
          TotalRow(
            label: l10n.cartRewardDiscount,
            value: money(-cart.discountMinor),
          ),
        if (cart.taxRateBp > 0)
          TotalRow(label: l10n.cartTax, value: money(cart.taxMinor)),
        if (ticket.tipMinor > 0)
          TotalRow(label: l10n.posTip, value: money(ticket.tipMinor)),
        TotalRow(
          label: l10n.cartTotal,
          value: money(ticket.totalMinor),
          isStrong: true,
        ),
      ],
    );
  }
}

class _PayButtons extends ConsumerStatefulWidget {
  const _PayButtons({required this.isEnabled});

  final bool isEnabled;

  @override
  ConsumerState<_PayButtons> createState() => _PayButtonsState();
}

class _PayButtonsState extends ConsumerState<_PayButtons> {
  static const _methods = [
    PaymentMethod.card,
    PaymentMethod.cash,
    PaymentMethod.qr,
  ];

  bool _isPaying = false;

  Future<void> _pay(PaymentMethod method) async {
    final l10n = context.l10n;
    setState(() => _isPaying = true);
    try {
      final order = await ref
          .read(posControllerProvider.notifier)
          .pay(method, walkInName: l10n.posWalkIn);
      if (order != null && mounted) {
        showMessage(context, l10n.posSent(order.code));
      }
    } on ApiException catch (error) {
      if (error is SoldOutException) reloadMenu(ref);
      if (mounted) {
        showMessage(context, l10n.posFailed(error.message(l10n)));
      }
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (i, method) in _methods.indexed) ...[
          if (i > 0) SizedBox(width: AppSpacing.sm.w),
          Expanded(
            child: FilledButton(
              onPressed: widget.isEnabled && !_isPaying
                  ? () => _pay(method)
                  : null,
              child: Text(method.label(context.l10n)),
            ),
          ),
        ],
      ],
    );
  }
}
