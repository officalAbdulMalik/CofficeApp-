import '../../../../l10n/app_localizations.dart';
import '../../domain/order.dart';

extension PaymentMethodText on PaymentMethod {
  String label(AppLocalizations l10n) => switch (this) {
    PaymentMethod.cash => l10n.orderPaidCash,
    PaymentMethod.card => l10n.orderPaidCard,
    PaymentMethod.qr => l10n.orderPaidQr,
    PaymentMethod.reward => l10n.orderPaidReward,
  };
}

extension OrderPaymentText on Order {
  /// "Cash", "Pay at the counter", "Refunded"…
  String paymentText(AppLocalizations l10n) => switch (paymentStatus) {
    PaymentStatus.pending => l10n.orderPayAtCounter,
    PaymentStatus.paid => paymentMethod?.label(l10n) ?? l10n.queuePaid,
    PaymentStatus.refunded => l10n.orderRefunded,
    PaymentStatus.voided => l10n.orderNotCharged,
  };
}
