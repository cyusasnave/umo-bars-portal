import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/business_day/business_day.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';

/// GET /core/business-day → `{data: {cutoffTime, timezone,
/// currentBusinessDate, windowStart, windowEnd}}`.
class BusinessDayRequest extends ApiRequest<BusinessDay> {
  BusinessDayRequest({super.cancelToken})
    : super(
        path: '/core/business-day',
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, BusinessDay.fromJson),
      );
}

/// The fallback for T: daily-report with no dates answers for the server's
/// current business date and echoes it as `data.daily_report.start_date`.
/// Null when the report has no date (no active business).
class ReportBusinessDateRequest extends ApiRequest<DateTime?> {
  ReportBusinessDateRequest({super.cancelToken})
    : super(
        path: '/core/report/daily-report',
        method: HttpMethod.get,
        decoder: (body) {
          final data = asJsonMap(envelopeData(body));
          return parseIsoDate(asJsonMap(data['daily_report'])['start_date']);
        },
      );
}
