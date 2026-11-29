import 'package:dio/dio.dart';
import 'package:umo_bars_portal/core/api/request/network_request.dart';
import 'package:umo_bars_portal/core/session/token_store.dart';

/// One refresh at a time: every caller waiting on an expired token shares it.
class TokenRefresher {
  TokenRefresher({required this.store, required this.dio});

  final SessionTokenStore store;

  /// A plain Dio without the refresh interceptor, so a refresh never loops.
  final Dio dio;

  Future<String?>? _inFlight;

  Future<String?> refresh() =>
      _inFlight ??= _refresh().whenComplete(() => _inFlight = null);

  Future<String?> _refresh() async {
    final refreshToken = await store.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;

    try {
      final response = await dio.post<Object?>(
        '/auth/user/refresh-token',
        options: Options(headers: {'Authorization': 'Bearer $refreshToken'}),
      );
      final body = response.data;
      final data = body is Map ? body['data'] : null;
      final access = data is Map ? data['accessToken'] : null;
      final refresh = data is Map ? data['refreshToken'] : null;
      if (access is! String || refresh is! String) return null;

      await store.saveTokens(accessToken: access, refreshToken: refresh);
      return access;
    } on DioException {
      return null;
    }
  }
}

class RefreshTokenInterceptor extends QueuedInterceptor {
  RefreshTokenInterceptor({
    required this.refresher,
    required this.onSessionExpired,
  });

  static const _retriedKey = '__retried_after_refresh__';

  final TokenRefresher refresher;
  final void Function() onSessionExpired;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;
    final needsAuth =
        options.extra[RequestMetadata.requiresAuthentication] == true;

    if (!isUnauthorized || !needsAuth || options.extra[_retriedKey] == true) {
      handler.next(err);
      return;
    }

    final token = await refresher.refresh();
    if (token == null) {
      onSessionExpired();
      handler.next(err);
      return;
    }

    options.headers['Authorization'] = 'Bearer $token';
    options.extra[_retriedKey] = true;

    // Replaying through the same Dio would wait on this queued interceptor.
    try {
      handler.resolve(await refresher.dio.fetch<Object?>(options));
    } on DioException catch (error) {
      handler.next(error);
    }
  }
}
