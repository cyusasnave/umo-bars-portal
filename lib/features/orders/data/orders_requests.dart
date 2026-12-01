import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';

/// Page and size below 1 are a 500 on core.
ListParams _safe(ListParams params) => params.copyWith(
  page: params.page < 1 ? 1 : params.page,
  size: params.size < 1 ? 1 : params.size,
);

/// GET /core/voucher/sales/draft?status=&page=&size=[&search=]
/// [&businessDateFrom=&businessDateTo=]: open tabs ([DraftStatus.open]) or
/// paid bills ([DraftStatus.billed]). Order: business date (legacy tabs
/// last), then the number as text.
class SaleDraftsRequest extends ApiRequest<Paged<SaleDraft>> {
  SaleDraftsRequest({
    required DraftStatus status,
    required ListParams params,
    super.cancelToken,
  }) : super(
         path: '/core/voucher/sales/draft',
         method: HttpMethod.get,
         queryParameters: {..._safe(params).toQuery(), 'status': status.wire},
         decoder: (body) => Paged.fromJson(body, SaleDraft.fromJson),
       );
}

/// GET /core/voucher/sales/draft/{id}: one tab or bill. 404 once it was
/// closed into a sale or deleted on the POS.
class SaleDraftRequest extends ApiRequest<SaleDraft> {
  SaleDraftRequest(String id, {super.cancelToken})
    : super(
        path: '/core/voucher/sales/draft/${Uri.encodeComponent(id)}',
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, SaleDraft.fromJson),
      );
}

/// GET /core/voucher/sales?page=&size=[&search=][&businessDateFrom=
/// &businessDateTo=][&category=][&seller=][&paymentMode=][&isCreditSale=]
/// [&creditPaymentStatus=][&product=]: closed sales, newest business date
/// first. Each filter takes a single value.
class SalesRequest extends ApiRequest<Paged<Sale>> {
  SalesRequest({required ListParams params, super.cancelToken})
    : super(
        path: '/core/voucher/sales',
        method: HttpMethod.get,
        queryParameters: _safe(params).toQuery(),
        decoder: (body) => Paged.fromJson(body, Sale.fromJson),
      );
}

/// GET /core/voucher/{id}: the whole sale (never category-trimmed). 404 for
/// an unknown or deleted sale, 403 for another business's.
class SaleRequest extends ApiRequest<Sale> {
  SaleRequest(String id, {super.cancelToken})
    : super(
        path: '/core/voucher/${Uri.encodeComponent(id)}',
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, Sale.fromJson),
      );
}
