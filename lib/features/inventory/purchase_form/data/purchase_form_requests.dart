import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';

/// One `voucherProductItems[]` entry: the line's quantity (whole, unless a
/// portal fraction is kept on Edit) and the
/// total paid for it (not a unit price).
@immutable
class PurchaseLineInput {
  const PurchaseLineInput({
    required this.productId,
    required this.quantity,
    required this.amount,
    this.productVariantId,
    this.updateProductUnitCost = false,
  });

  final String productId;

  /// Independent variants only; portion products are bought on the product.
  final String? productVariantId;
  final num quantity;
  final int amount;
  final bool updateProductUnitCost;

  Map<String, Object?> toJson() => {
    'productId': productId,
    'productVariantId': ?productVariantId,
    'totalQuantityPurchased': quantity,
    'totalAmountPaid': amount,
    'updateProductUnitCost': updateProductUnitCost,
  };
}

/// The whole purchase, as POST and PUT both take it. PUT replaces every
/// field, so it is always built from the full form: every kept attachment
/// URL is resent (an omitted list deletes them all) and a blank narration
/// is left out (cleared on edit, kept from the draft on completion).
@immutable
class PurchaseInput {
  const PurchaseInput({
    required this.voucherDate,
    required this.supplierId,
    required this.accountId,
    required this.lines,
    this.description,
    this.attachmentUrls = const [],
    this.purchaseDraftId,
  });

  final DateTime voucherDate;
  final String supplierId;
  final String accountId;
  final List<PurchaseLineInput> lines;
  final String? description;
  final List<String> attachmentUrls;

  /// Completing a pending purchase; never sent on edit.
  final String? purchaseDraftId;

  Map<String, Object?> toJson() => {
    'voucherDate': isoDate(voucherDate),
    'supplierId': supplierId,
    'accountId': accountId,
    'description': ?description,
    'voucherProductItems': [for (final line in lines) line.toJson()],
    'attachments': [
      for (final url in attachmentUrls) {'attachmentUrl': url},
    ],
    'purchaseDraftId': ?purchaseDraftId,
  };
}

/// The saved voucher's id; the answer carries no items or attachments.
String? _decodeSavedId(Object? body) {
  final id = asJsonMap(envelopeData(body))['id'];
  final text = id == null ? '' : '$id'.trim();
  return text.isEmpty ? null : text;
}

/// POST /core/voucher/purchase. Not idempotent for a plain purchase (no
/// client id): never retried. With [PurchaseInput.purchaseDraftId] it
/// completes that draft, and a draft already completed answers with its
/// voucher.
class CreatePurchaseRequest extends ApiRequest<String?> {
  CreatePurchaseRequest(PurchaseInput input)
    : super(
        path: '/core/voucher/purchase',
        method: HttpMethod.post,
        body: input.toJson(),
        decoder: _decodeSavedId,
      );
}

/// PUT /core/voucher/{id}/purchase: replaces the whole purchase.
class UpdatePurchaseRequest extends ApiRequest<String?> {
  UpdatePurchaseRequest(String id, PurchaseInput input)
    : super(
        path: '/core/voucher/${Uri.encodeComponent(id)}/purchase',
        method: HttpMethod.put,
        body: {...input.toJson()}..remove('purchaseDraftId'),
        decoder: _decodeSavedId,
      );
}
