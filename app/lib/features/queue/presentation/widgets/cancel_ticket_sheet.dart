import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/auth/permission.dart';
import '../../../../core/auth/session_controller.dart';
import '../../../../core/models/money_format.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../core/widgets/sheet_body.dart';
import '../../../orders/domain/order.dart';

typedef TicketCancel = ({String reason, String? managerPin});

/// Reason for cancelling, plus a manager's PIN when money goes back
/// (section 9).
class CancelTicketSheet extends ConsumerStatefulWidget {
  const CancelTicketSheet({super.key, required this.order});

  final Order order;

  static Future<TicketCancel?> show(BuildContext context, Order order) =>
      SheetBody.show(context, (_) => CancelTicketSheet(order: order));

  @override
  ConsumerState<CancelTicketSheet> createState() => _CancelTicketSheetState();
}

class _CancelTicketSheetState extends ConsumerState<CancelTicketSheet> {
  static const _pinLength = 4;

  final _reason = TextEditingController();
  final _pin = TextEditingController();

  @override
  void initState() {
    super.initState();
    for (final field in [_reason, _pin]) {
      field.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _reason.dispose();
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final order = widget.order;
    final isRefund =
        order.paymentStatus == PaymentStatus.paid && order.totalMinor > 0;
    final needsPin =
        isRefund &&
        !(ref
                .watch(sessionControllerProvider)
                ?.can(Permission.approveRefunds) ??
            false);
    final isReady =
        _reason.text.trim().isNotEmpty &&
        (!needsPin || _pin.text.length == _pinLength);
    return SheetBody(
      title: l10n.queueCancelTitle(order.code),
      children: [
        if (isRefund) ...[
          Text(
            l10n.queueCancelRefund(
              ref.watch(moneyFormatProvider)(order.totalMinor),
            ),
            style: context.text.bodyMedium,
          ),
          SizedBox(height: AppSpacing.md.h),
        ],
        FieldLabel(
          text: l10n.queueCancelReason,
          hint: l10n.queueCancelReasonHint,
        ),
        TextField(
          controller: _reason,
          autofocus: true,
          maxLength: 160,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(counterText: ''),
        ),
        if (needsPin) ...[
          SizedBox(height: AppSpacing.md.h),
          FieldLabel(
            text: l10n.queueManagerPin,
            hint: l10n.queueManagerPinHint,
          ),
          TextField(
            controller: _pin,
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(_pinLength),
            ],
          ),
        ],
        SizedBox(height: AppSpacing.mdl.h),
        PrimaryButton(
          label: l10n.queueCancelConfirm,
          tone: PrimaryButtonTone.danger,
          onPressed: isReady
              ? () => Navigator.pop(context, (
                  reason: _reason.text.trim(),
                  managerPin: needsPin ? _pin.text : null,
                ))
              : null,
        ),
        SizedBox(height: AppSpacing.smd.h),
        SecondaryButton(
          label: l10n.queueCancelKeep,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
