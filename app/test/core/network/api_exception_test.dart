import 'package:brewline_app/core/network/api_call.dart';
import 'package:brewline_app/core/network/api_error_message.dart';
import 'package:brewline_app/core/network/api_exception.dart';
import 'package:brewline_app/l10n/app_localizations_en.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

final _options = RequestOptions(path: '/orders');

DioException _response(int status, [Object? data]) => DioException.badResponse(
  statusCode: status,
  requestOptions: _options,
  response: Response(requestOptions: _options, statusCode: status, data: data),
);

Map<String, Object?> _envelope(String code, [Map<String, Object?>? fields]) => {
  'error': {'code': code, 'message': 'server text', 'fields': ?fields},
};

void main() {
  group('ApiException.fromDio', () {
    test('timeouts and connection errors are network errors', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.transformTimeout,
        DioExceptionType.connectionError,
      ]) {
        expect(
          ApiException.fromDio(
            DioException(requestOptions: _options, type: type),
          ),
          isA<NetworkException>(),
        );
      }
    });

    test('cancel maps to RequestCancelledException', () {
      expect(
        ApiException.fromDio(
          DioException.requestCancelled(requestOptions: _options, reason: null),
        ),
        isA<RequestCancelledException>(),
      );
    });

    test('envelope codes win over status codes', () {
      expect(
        ApiException.fromDio(_response(409, _envelope('SLOT_FULL'))),
        isA<SlotFullException>(),
      );
      expect(
        ApiException.fromDio(_response(400, _envelope('RATE_LIMITED'))),
        isA<RateLimitedException>(),
      );
      expect(
        ApiException.fromDio(_response(400, _envelope('UNAUTHENTICATED'))),
        isA<UnauthorizedException>(),
      );
      expect(
        ApiException.fromDio(_response(400, _envelope('FORBIDDEN'))),
        isA<ForbiddenException>(),
      );
      expect(
        ApiException.fromDio(_response(400, _envelope('NOT_FOUND'))),
        isA<NotFoundException>(),
      );
    });

    test('sold out carries the item ids', () {
      final error = ApiException.fromDio(
        _response(
          409,
          _envelope('SOLD_OUT', {
            'item_ids': [3, 9],
          }),
        ),
      );
      expect(error, isA<SoldOutException>());
      expect((error as SoldOutException).itemIds, [3, 9]);
    });

    test('validation keeps per-field messages', () {
      final error = ApiException.fromDio(
        _response(
          422,
          _envelope('VALIDATION_FAILED', {
            'phone': ['is invalid'],
            'name': 'is required',
          }),
        ),
      );
      expect(error, isA<ValidationException>());
      expect((error as ValidationException).fields, {
        'phone': ['is invalid'],
        'name': ['is required'],
      });
    });

    test('unknown codes fall back to the HTTP status', () {
      expect(
        ApiException.fromDio(_response(401)),
        isA<UnauthorizedException>(),
      );
      expect(ApiException.fromDio(_response(403)), isA<ForbiddenException>());
      expect(ApiException.fromDio(_response(404)), isA<NotFoundException>());
      expect(ApiException.fromDio(_response(422)), isA<ValidationException>());
      expect(ApiException.fromDio(_response(429)), isA<RateLimitedException>());
      final server = ApiException.fromDio(_response(500, 'oops'));
      expect(server, isA<ServerException>());
      expect((server as ServerException).statusCode, 500);
      expect(
        ApiException.fromDio(_response(418, _envelope('TEAPOT'))).code,
        'TEAPOT',
      );
    });

    test('a failure with no response is a network error', () {
      expect(
        ApiException.fromDio(DioException(requestOptions: _options)),
        isA<NetworkException>(),
      );
    });
  });

  group('apiCall', () {
    test('passes values through', () async {
      expect(await apiCall(() async => 42), 42);
    });

    test('rethrows Dio failures as ApiException', () {
      expect(
        apiCall<void>(() => throw _response(409, _envelope('SLOT_FULL'))),
        throwsA(isA<SlotFullException>()),
      );
    });

    test('unwraps an ApiException already set by an interceptor', () {
      expect(
        apiCall<void>(
          () => throw DioException(
            requestOptions: _options,
            error: const SoldOutException(),
          ),
        ),
        throwsA(isA<SoldOutException>()),
      );
    });
  });

  test('every exception has localized copy, never the server text', () {
    final l10n = AppLocalizationsEn();
    const errors = <ApiException>[
      NetworkException(),
      RequestCancelledException(),
      UnauthorizedException(),
      ForbiddenException(),
      NotFoundException(),
      ValidationException({}),
      SlotFullException(),
      SoldOutException(),
      RateLimitedException(),
      ServerException(statusCode: 500),
    ];
    for (final error in errors) {
      final text = error.message(l10n);
      expect(text, isNotEmpty);
      expect(text, isNot(contains('server text')));
    }
    expect(const SlotFullException().message(l10n), l10n.errorSlotFull);
  });
}
