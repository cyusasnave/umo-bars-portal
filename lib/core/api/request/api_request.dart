import 'dart:async';

import 'network_request.dart';

typedef ApiDecoder<T> = FutureOr<T> Function(Object? data);

abstract class ApiRequest<T> extends NetworkRequest {
  ApiRequest({
    required super.path,
    required super.method,
    required this.decoder,
    super.headers,
    super.queryParameters,
    super.requiresAuthentication,
    super.cancelToken,
    super.responseType,
    super.contentType,
    super.extra,
    super.onSendProgress,
    super.onReceiveProgress,
    super.body,
  });

  final ApiDecoder<T> decoder;
}
