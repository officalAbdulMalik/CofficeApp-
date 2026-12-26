import 'package:dio/dio.dart';

/// Every failure a repository can throw. Screens map these to localized
/// copy with `ApiErrorMessage`; raw server messages never reach users.
sealed class ApiException implements Exception {
  const ApiException({this.code});

  /// Maps a Dio failure using the API error envelope:
  /// `{ "error": { "code": "SLOT_FULL", "message": "…", "fields": {} } }`.
  factory ApiException.fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.cancel:
        return const RequestCancelledException();
      case DioExceptionType.badCertificate:
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        break;
    }

    final response = error.response;
    if (response == null) return const NetworkException();
    final envelope = _ErrorEnvelope.from(response.data);
    final status = response.statusCode ?? 0;
    final rule = ApiRule.fromCode(envelope.code);
    if (rule != null) return RuleException(rule);

    return switch (envelope.code) {
      ApiErrorCode.slotFull => const SlotFullException(),
      ApiErrorCode.soldOut => SoldOutException(itemIds: envelope.itemIds),
      ApiErrorCode.validationFailed => ValidationException(envelope.fields),
      ApiErrorCode.unauthenticated => const UnauthorizedException(),
      ApiErrorCode.forbidden => const ForbiddenException(),
      ApiErrorCode.notFound => const NotFoundException(),
      ApiErrorCode.rateLimited => const RateLimitedException(),
      _ => switch (status) {
        401 => UnauthorizedException(code: envelope.code),
        403 => ForbiddenException(code: envelope.code),
        404 => NotFoundException(code: envelope.code),
        422 => ValidationException(envelope.fields, code: envelope.code),
        429 => RateLimitedException(code: envelope.code),
        _ => ServerException(statusCode: status, code: envelope.code),
      },
    };
  }

  /// The API `error.code`, kept for logs and analytics.
  final String? code;
}

/// Error codes the API returns in `error.code` (section 7).
abstract final class ApiErrorCode {
  static const slotFull = 'SLOT_FULL';
  static const soldOut = 'SOLD_OUT';
  static const validationFailed = 'VALIDATION_FAILED';
  static const unauthenticated = 'UNAUTHENTICATED';
  static const forbidden = 'FORBIDDEN';
  static const notFound = 'NOT_FOUND';
  static const rateLimited = 'RATE_LIMITED';
}

/// Café rules that can refuse a request. Each has its own message, because
/// the person can do something about it.
enum ApiRule {
  branchClosed('BRANCH_CLOSED'),
  orderingPaused('ORDERING_PAUSED'),
  tooManyOpenOrders('TOO_MANY_OPEN_ORDERS'),
  rewardUnavailable('REWARD_UNAVAILABLE'),
  paymentRequired('PAYMENT_REQUIRED'),
  managerPinRequired('MANAGER_PIN_REQUIRED'),
  alreadyClocked('ALREADY_CLOCKED'),
  openOrder('OPEN_ORDER'),
  badStatus('BAD_STATUS'),
  tooLate('TOO_LATE');

  const ApiRule(this.code);

  final String code;

  static ApiRule? fromCode(String? code) {
    for (final rule in values) {
      if (rule.code == code) return rule;
    }
    return null;
  }
}

/// The request was understood but a café rule refused it.
final class RuleException extends ApiException {
  RuleException(this.rule) : super(code: rule.code);

  final ApiRule rule;
}

/// No connection, DNS failure or timeout. Safe to retry.
final class NetworkException extends ApiException {
  const NetworkException();
}

final class RequestCancelledException extends ApiException {
  const RequestCancelledException();
}

/// Token missing or expired; the session is cleared.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException({super.code});
}

final class ForbiddenException extends ApiException {
  const ForbiddenException({super.code});
}

final class NotFoundException extends ApiException {
  const NotFoundException({super.code});
}

/// Per-field problems; keys are API field names.
final class ValidationException extends ApiException {
  const ValidationException(this.fields, {super.code});

  final Map<String, List<String>> fields;
}

/// The chosen pickup slot filled up before the order was placed.
final class SlotFullException extends ApiException {
  const SlotFullException() : super(code: ApiErrorCode.slotFull);
}

/// One or more items sold out after they were added to the cart.
final class SoldOutException extends ApiException {
  const SoldOutException({this.itemIds = const []})
    : super(code: ApiErrorCode.soldOut);

  final List<int> itemIds;
}

/// Too many attempts, e.g. OTP requests (5 per hour per phone).
final class RateLimitedException extends ApiException {
  const RateLimitedException({super.code});
}

/// 5xx or any response the app does not understand.
final class ServerException extends ApiException {
  const ServerException({required this.statusCode, super.code});

  final int statusCode;
}

final class _ErrorEnvelope {
  const _ErrorEnvelope({
    this.code,
    this.fields = const {},
    this.itemIds = const [],
  });

  factory _ErrorEnvelope.from(Object? data) {
    if (data is! Map) return const _ErrorEnvelope();
    final error = data['error'];
    if (error is! Map) return const _ErrorEnvelope();
    final rawFields = error['fields'];
    final fields = <String, List<String>>{};
    if (rawFields is Map) {
      for (final MapEntry(:key, :value) in rawFields.entries) {
        fields['$key'] = value is List
            ? [for (final v in value) '$v']
            : ['$value'];
      }
    }
    final rawIds = rawFields is Map ? rawFields['item_ids'] : null;
    return _ErrorEnvelope(
      code: error['code'] is String ? error['code'] as String : null,
      fields: fields,
      itemIds: rawIds is List ? [...rawIds.whereType<int>()] : const [],
    );
  }

  final String? code;
  final Map<String, List<String>> fields;
  final List<int> itemIds;
}
