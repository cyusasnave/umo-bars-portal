import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/features/reports/shared/data/client_loans_data.dart';

String? _text(Object? value) {
  final text = value == null ? '' : '$value'.trim();
  return text.isEmpty ? null : text;
}

final _zone = RegExp(r'(Z|[+-]\d{2}:?\d{2})$', caseSensitive: false);

/// `date` is an ISO-8601 UTC instant ("2026-11-28T15:40:12.345Z"); one sent
/// without a zone is read as UTC too. Returned in the phone's local time.
DateTime? _instant(Object? value) {
  final text = _text(value);
  if (text == null) return null;
  final parsed = DateTime.tryParse(_zone.hasMatch(text) ? text : '${text}Z');
  return parsed?.toLocal();
}

/// One stock movement of the inventory report (GET /core/report/inventory).
/// [quantity] is always positive: [type] ("IN" / "OUT") gives the sign.
/// [remaining] is the product's stock right after it (the product's total,
/// even on a variant row).
@immutable
class InventoryMovement {
  const InventoryMovement({
    required this.id,
    required this.name,
    this.date,
    this.code,
    this.type,
    this.operation,
    this.quantity = 0,
    this.unit,
    this.remaining = 0,
  });

  factory InventoryMovement.fromJson(JsonMap json) => InventoryMovement(
    id: _text(json['id']) ?? '',
    name: _text(json['name']) ?? '',
    date: _instant(json['date']),
    code: _text(json['code']),
    type: _text(json['type']),
    operation: _text(json['operation']),
    quantity: parseAmount(json['quantity']),
    unit: _text(json['unit']),
    remaining: parseAmount(json['remainingStockQuantity']),
  );

  final String id;

  /// The variant's name, else the product's.
  final String name;

  /// When it was recorded, local time.
  final DateTime? date;
  final String? code;
  final String? type;

  /// Free English text ("Sold", "Stock Count (In)").
  final String? operation;
  final num quantity;

  /// The unit's short name ("pc").
  final String? unit;
  final num remaining;
}

/// GET /core/report/inventory?page=&size=[&search=][&startDate=&endDate=]
/// [&productName=]: every stock movement, newest business day first. No
/// metadata (no totals). [productName] is compared with the PRODUCT's name
/// exactly (never a variant's).
class InventoryReportRequest extends ApiRequest<Paged<InventoryMovement>> {
  InventoryReportRequest({
    required ListParams params,
    String? productName,
    super.cancelToken,
  }) : super(
         path: inventoryReportPath,
         method: HttpMethod.get,
         queryParameters: {
           ...safeListParams(params).toQuery(),
           ...productNameFilter(productName),
         },
         decoder: (body) => Paged.fromJson(body, InventoryMovement.fromJson),
       );

  static const inventoryReportPath = '/core/report/inventory';
}

/// The `productName` filter, left out when blank.
Map<String, Object?> productNameFilter(String? productName) {
  final name = productName?.trim() ?? '';
  return name.isEmpty ? const {} : {'productName': name};
}
