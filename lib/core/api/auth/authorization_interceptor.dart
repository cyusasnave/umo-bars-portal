import 'package:dio/dio.dart';

import 'access_token_provider.dart';
import '../request/network_request.dart';

class AuthorizationInterceptor extends Interceptor {
  const AuthorizationInterceptor({required this.accessTokenProvider});

  static const authorizationHeader = 'Authorization';

  final AccessTokenProvider accessTokenProvider;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final requiresAuthentication =
        options.extra[RequestMetadata.requiresAuthentication] == true;

    if (!requiresAuthentication) {
      handler.next(options);
      return;
    }

    if (options.headers.containsKey(authorizationHeader)) {
      handler.next(options);
      return;
    }

    try {
      final token = await accessTokenProvider.getAccessToken();

      if (token != null && token.isNotEmpty) {
        options.headers[authorizationHeader] = 'Bearer $token';
      }

      handler.next(options);
    } catch (error, stackTrace) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }
}
