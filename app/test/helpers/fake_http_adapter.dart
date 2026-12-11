import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// One scripted reply: a status + JSON body, or a connection failure.
final class FakeReply {
  const FakeReply(this.status, [this.body = const <String, Object?>{}])
    : isConnectionError = false;

  const FakeReply.offline()
    : status = 0,
      body = null,
      isConnectionError = true;

  final int status;
  final Object? body;
  final bool isConnectionError;
}

/// Serves [replies] in order and records each request; never touches the
/// network.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(List<FakeReply> replies) : _replies = [...replies];

  final List<FakeReply> _replies;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = _replies.removeAt(0);
    if (reply.isConnectionError) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
