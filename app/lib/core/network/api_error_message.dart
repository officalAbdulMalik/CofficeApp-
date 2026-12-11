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
    ServerException() => l10n.errorServer,
  };
}
