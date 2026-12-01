import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/count.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/features/home/data/home_models.dart';

/// `{data: {daily_report: {...}}}`. A body without the report is a decoding
/// failure ("Couldn't load"), never an empty night.
DailyReport _decodeReport(Object? body) {
  final data = envelopeData(body);
  final report = data is Map ? data['daily_report'] : null;
  if (report is! Map) {
    throw const FormatException('daily-report: no data.daily_report');
  }
  return DailyReport.fromJson(asJsonMap(report));
}

/// GET /core/report/daily-report?startDate=&endDate= (inclusive business
/// dates, zero padded). No dates: the server's current business date.
class DailyReportRequest extends ApiRequest<DailyReport> {
  DailyReportRequest({
    DateTime? startDate,
    DateTime? endDate,
    super.cancelToken,
  }) : super(
         path: '/core/report/daily-report',
         method: HttpMethod.get,
         queryParameters: {
           if (startDate != null) 'startDate': isoDate(startDate),
           if (endDate != null) 'endDate': isoDate(endDate),
         },
         decoder: _decodeReport,
       );

  /// This year and Last year are one unpaged query that can outlast the
  /// client's 30 s default.
  static const receiveTimeout = Duration(seconds: 60);

  @override
  Options toDioOptions() =>
      super.toDioOptions().copyWith(receiveTimeout: receiveTimeout);
}

/// GET /core/report/out-of-stock-alerts?page=&size= (1-based). Page or size
/// below 1 is a 500 on core, so both are kept at 1 or more.
class OutOfStockAlertsRequest extends ApiRequest<Paged<StockAlert>> {
  OutOfStockAlertsRequest({
    required int page,
    required int size,
    super.cancelToken,
  }) : super(
         path: '/core/report/out-of-stock-alerts',
         method: HttpMethod.get,
         queryParameters: {
           'page': math.max(1, page),
           'size': math.max(1, size),
         },
         decoder: (body) => Paged.fromJson(body, StockAlert.fromJson),
       );
}

/// GET /core/product?page=1&size=1 → totalElements: 0 means the business
/// has no products yet ("Add your products" on the empty card).
class ProductCountRequest extends ApiRequest<int> {
  ProductCountRequest({super.cancelToken})
    : super(
        path: '/core/product',
        method: HttpMethod.get,
        queryParameters: const ListParams().countOnly().toQuery(),
        decoder: decodeTotal,
      );
}
