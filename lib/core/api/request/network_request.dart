import 'package:dio/dio.dart';

enum HttpMethod { get, post, put, patch, delete, head, options }

extension HttpMethodX on HttpMethod {
  String get value => name.toUpperCase();
}

abstract final class RequestMetadata {
  static const requiresAuthentication = '__requires_authentication__';
}

abstract class NetworkRequest {
  NetworkRequest({
    required this.path,
    required this.method,
    this.headers = const {},
    this.queryParameters,
    this.requiresAuthentication = true,
    this.cancelToken,
    this.responseType = ResponseType.json,
    this.contentType = Headers.jsonContentType,
    this.extra = const {},
    this.onSendProgress,
    this.onReceiveProgress,
    this._body,
  });

  final String path;
  final HttpMethod method;

  final Map<String, dynamic> headers;
  final Map<String, dynamic>? queryParameters;

  final bool requiresAuthentication;

  final CancelToken? cancelToken;

  final ResponseType responseType;

  final String? contentType;

  final Map<String, dynamic> extra;

  final ProgressCallback? onSendProgress;
  final ProgressCallback? onReceiveProgress;

  final Object? _body;

  Object? get body => _body;

  Options toDioOptions() {
    return Options(
      method: method.value,
      headers: headers,
      contentType: contentType,
      responseType: responseType,
      receiveDataWhenStatusError: true,
      extra: {
        ...extra,
        RequestMetadata.requiresAuthentication: requiresAuthentication,
      },
    );
  }
}
