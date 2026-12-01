import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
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

  Future<T> _run<T>(ApiRequest<T> Function() request) =>
      _api.runRetrying(request);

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

  Future<int> productCount({CancelToken? cancelToken}) =>
      _run(() => ProductCountRequest(cancelToken: cancelToken));
}
