import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';

/// GET /core/voucher/{id}: one voucher of ANY type (check
/// [Purchase.isPurchase]). 404 once deleted, 403 for another business's.
class PurchaseRequest extends ApiRequest<Purchase> {
  PurchaseRequest(String id, {super.cancelToken})
    : super(
        path: '/core/voucher/${Uri.encodeComponent(id)}',
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, Purchase.fromJson),
      );
}

/// GET /core/purchase-draft/{id}: one pending purchase, completed ones too
/// (with voucherId / voucherNo). 404 once discarded, deleted with its
/// purchase, or another business's.
class PurchaseDraftRequest extends ApiRequest<PurchaseDraft> {
  PurchaseDraftRequest(String id, {super.cancelToken})
    : super(
        path: '/core/purchase-draft/${Uri.encodeComponent(id)}',
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, PurchaseDraft.fromJson),
      );
}
