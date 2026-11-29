import 'package:dio/dio.dart';

import 'api_request.dart';

abstract class MultipartRequest<T> extends ApiRequest<T> {
  MultipartRequest({
    required super.path,
    required super.method,
    required super.decoder,
    super.headers,
    super.queryParameters,
    super.requiresAuthentication,
    super.cancelToken,
    super.extra,
    super.onSendProgress,
    super.onReceiveProgress,
  }) : super(contentType: Headers.multipartFormDataContentType);

  @override
  Future<FormData> get body => buildFormData();

  Future<FormData> buildFormData();
}
