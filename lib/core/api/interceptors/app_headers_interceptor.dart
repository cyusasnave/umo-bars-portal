import 'package:dio/dio.dart';

/// The portal sends Accept-Language on every call; the POS apps never did.
class AppHeadersInterceptor extends Interceptor {
  const AppHeadersInterceptor({required this.languageCode});

  final String Function() languageCode;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.putIfAbsent('Accept-Language', languageCode);
    handler.next(options);
  }
}
