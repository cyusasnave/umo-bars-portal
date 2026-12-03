import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/list_query.dart';
import 'package:umo_bars_portal/core/api/paged.dart';

/// A count read for one business. Compare [businessId] with the active one
/// before showing it: a count for the previous business must not flash.
typedef BusinessCount = ({String businessId, int count});

/// `pagination.totalElements` of a `size=1` list. Without pagination the
/// page's own rows tell at least whether there are any.
int decodeTotal(Object? body) {
  final json = asJsonMap(body);
  final pagination = json['pagination'];
  if (pagination is Map && pagination['totalElements'] != null) {
    return Pagination.fromJson(asJsonMap(pagination)).totalElements;
  }
  final data = envelopeData(body);
  if (data is List) return data.length;
  throw const FormatException('count: no pagination.totalElements');
}

/// GET [path] with [params] cut to page 1, size 1 → `totalElements`: the
/// "Show N sales" button, hub notes ("5 open") and other figures that only
/// need a count.
///
/// ```dart
/// final n = await ref.read(apiClientProvider).runRetrying(
///   () => CountRequest('/core/voucher/sales', params, cancelToken: cancel),
/// );
/// ```
class CountRequest extends ApiRequest<int> {
  CountRequest(String path, ListParams params, {super.cancelToken})
    : super(
        path: path,
        method: HttpMethod.get,
        queryParameters: params.countOnly().toQuery(),
        decoder: decodeTotal,
      );
}

/// [CountRequest] for the lists that take the JSON `query` header
/// (/subscription/*, /device/*): [query] cut to page 1, size 1 →
/// `totalElements`.
class QueryCountRequest extends ApiRequest<int> {
  QueryCountRequest(String path, ListQuery query, {super.cancelToken})
    : super(
        path: path,
        method: HttpMethod.get,
        headers: query.countOnly().toHeaders(),
        decoder: decodeTotal,
      );
}
