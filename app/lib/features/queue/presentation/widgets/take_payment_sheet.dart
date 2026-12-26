import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/sheet_body.dart';
import '../../../orders/domain/order.dart';
import '../../../orders/presentation/widgets/payment_text.dart';

/// Asks how an app or website order was paid as it is handed over.
class TakePaymentSheet extends ConsumerWidget {
  const TakePaymentSheet({super.key, required this.order});

  final Order order;

  static const _methods = [
    PaymentMethod.cash,
    PaymentMethod.card,
    PaymentMethod.qr,
  ];

  /// Resolves to null when staff close it without taking payment.
  static Future<PaymentMethod?> show(BuildContext context, Order order) =>
      SheetBody.show(context, (_) => TakePaymentSheet(order: order));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final amount = ref.watch(moneyFormatProvider)(order.totalMinor);
    return SheetBody(
      title: l10n.queueTakePayment(amount),
      children: [
        Text(
          l10n.queueTakePaymentBody(order.code),
          style: context.text.bodyMedium,
        ),
        for (final method in _methods) ...[
          SizedBox(height: AppSpacing.smd.h),
          PrimaryButton(
            label: method.label(l10n),
            onPressed: () => Navigator.pop(context, method),
          ),
        ],
      ],
    );
  }
}
