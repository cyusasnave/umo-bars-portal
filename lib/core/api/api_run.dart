import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/retry_policy.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';

extension ApiRun on ApiClient<ApiException> {
  /// Turns the Either back into a throw so AsyncValue and the retry policy see it.
  Future<T> run<T>(ApiRequest<T> request) async {
    final result = await execute(request);
    return result.match(
      (error) => throw error,
      (response) => response.data as T,
    );
  }

  /// [run], retrying only calls that got no answer at all (a connection
  /// error), twice, quickly. A timeout is never retried (a slow report must
  /// not be asked for three times), nor is any server answer. [request]
  /// builds a fresh request for each attempt.
  ///
  /// Providers that use it turn Riverpod's own retry off with
  /// [noProviderRetry], so the two never stack.
  Future<T> runRetrying<T>(ApiRequest<T> Function() request) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await run(request());
      } catch (error) {
        final wait = error is TimeoutException || !isOfflineError(error)
            ? null
            : apiRetryPolicy(attempt, error);
        if (wait == null) rethrow;
        await Future<void>.delayed(wait);
      }
    }
  }
}

/// `retry:` for providers whose calls go through [ApiRun.runRetrying].
Duration? noProviderRetry(int retryCount, Object error) => null;
