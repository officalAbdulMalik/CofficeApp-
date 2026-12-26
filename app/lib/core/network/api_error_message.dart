import '../../l10n/app_localizations.dart';
import 'api_exception.dart';

/// Localized copy for an [ApiException]. The only way API errors reach UI.
extension ApiErrorMessage on ApiException {
  String message(AppLocalizations l10n) => switch (this) {
    NetworkException() => l10n.errorNetwork,
    RequestCancelledException() => l10n.errorGenericMessage,
    UnauthorizedException() => l10n.errorUnauthorized,
    ForbiddenException() => l10n.errorForbidden,
    NotFoundException() => l10n.errorNotFound,
    ValidationException() => l10n.errorValidation,
    SlotFullException() => l10n.errorSlotFull,
    SoldOutException() => l10n.errorSoldOut,
    RateLimitedException() => l10n.errorRateLimited,
    RuleException(:final rule) => switch (rule) {
      ApiRule.branchClosed => l10n.errorBranchClosed,
      ApiRule.orderingPaused => l10n.cartPausedMessage,
      ApiRule.tooManyOpenOrders => l10n.errorTooManyOpenOrders,
      ApiRule.rewardUnavailable => l10n.errorRewardUnavailable,
      ApiRule.paymentRequired => l10n.errorPaymentRequired,
      ApiRule.managerPinRequired => l10n.errorManagerPin,
      ApiRule.alreadyClocked => l10n.errorAlreadyClocked,
      ApiRule.openOrder => l10n.errorOpenOrder,
      ApiRule.badStatus => l10n.errorBadStatus,
      ApiRule.tooLate => l10n.errorTooLate,
    },
    ServerException() => l10n.errorServer,
  };
}

/// Copy for anything a repository call can throw.
String errorMessage(Object error, AppLocalizations l10n) =>
    error is ApiException ? error.message(l10n) : l10n.errorGenericMessage;
