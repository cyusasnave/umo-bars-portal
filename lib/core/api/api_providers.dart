import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/interceptors/app_headers_interceptor.dart';
import 'package:umo_bars_portal/core/api/interceptors/refresh_token_interceptor.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/api_exception_mapper.dart';
import 'package:umo_bars_portal/core/l10n/locale_controller.dart';
import 'package:umo_bars_portal/core/session/session_events.dart';
import 'package:umo_bars_portal/core/session/token_store.dart';

part 'api_providers.g.dart';

@Riverpod(keepAlive: true)
ApiConfig apiConfig(Ref ref) => ApiConfig.fromEnvironment();

@Riverpod(keepAlive: true)
SessionTokenStore tokenStore(Ref ref) => SessionTokenStore();

@Riverpod(keepAlive: true)
SessionEvents sessionEvents(Ref ref) {
  final events = SessionEvents();
  ref.onDispose(events.dispose);
  return events;
}

@Riverpod(keepAlive: true)
TokenRefresher tokenRefresher(Ref ref) {
  final config = ref.watch(apiConfigProvider);
  final plain = Dio(
    BaseOptions(
      baseUrl: config.normalizedBaseUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      sendTimeout: config.sendTimeout,
      headers: {Headers.acceptHeader: Headers.jsonContentType},
    ),
  );
  return TokenRefresher(store: ref.watch(tokenStoreProvider), dio: plain);
}

@Riverpod(keepAlive: true)
ApiClient<ApiException> apiClient(Ref ref) {
  final config = ref.watch(apiConfigProvider);
  final store = ref.watch(tokenStoreProvider);
  final events = ref.watch(sessionEventsProvider);

  return ApiClient<ApiException>(
    config: config,
    exceptionMapper: const ApiExceptionMapper(),
    accessTokenProvider: StoreAccessTokenProvider(store: store),
    interceptors: [
      AppHeadersInterceptor(
        languageCode: () =>
            ref.read(localeControllerProvider).languageCode,
      ),
      RefreshTokenInterceptor(
        refresher: ref.watch(tokenRefresherProvider),
        onSessionExpired: events.expired,
      ),
      if (kDebugMode && config.enableNetworkLogs)
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (line) => debugPrint('$line'),
        ),
    ],
  );
}
