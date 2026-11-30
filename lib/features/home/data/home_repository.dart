import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/retry_policy.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/features/home/data/home_models.dart';
import 'package:umo_bars_portal/features/home/data/home_requests.dart';

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepository(ref.watch(apiClientProvider)),
);

/// Home's calls. Every method throws [ApiException] (or a [FormatException]
/// for an unreadable body); check offline with `isOfflineError`.
///
/// Only calls that got no answer at all (a connection error) are retried,
/// twice, quickly. A timeout is never retried: a slow "This year" report
/// must not be asked for three times. Home's providers turn Riverpod's own
/// retry off, so the two never stack.
class HomeRepository {
  const HomeRepository(this._api);

  final ApiClient<ApiException> _api;

  static const outOfStockPageSize = 10;

  Future<T> _run<T>(ApiRequest<T> Function() request) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await _api.run(request());
      } catch (error) {
        final wait = error is TimeoutException || !isOfflineError(error)
            ? null
            : apiRetryPolicy(attempt, error);
        if (wait == null) rethrow;
        await Future<void>.delayed(wait);
      }
    }
  }

  /// The report for [period]'s business dates.
  Future<DailyReport> dailyReport(Period period, {CancelToken? cancelToken}) =>
      _run(
        () => DailyReportRequest(
          startDate: period.from,
          endDate: period.to,
          cancelToken: cancelToken,
        ),
      );

  Future<Paged<StockAlert>> outOfStockAlerts({
    required int page,
    int size = outOfStockPageSize,
    CancelToken? cancelToken,
  }) => _run(
    () => OutOfStockAlertsRequest(
      page: page,
      size: size,
      cancelToken: cancelToken,
    ),
  );

  /// Open tabs (ORDER_PLACED drafts) up to business date [businessDate].
  Future<int> openTabsCount({
    required DateTime businessDate,
    CancelToken? cancelToken,
  }) => _run(
    () => OpenTabsCountRequest(
      businessDate: businessDate,
      cancelToken: cancelToken,
    ),
  );

  Future<int> productCount({CancelToken? cancelToken}) =>
      _run(() => ProductCountRequest(cancelToken: cancelToken));
}
