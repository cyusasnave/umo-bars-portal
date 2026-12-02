import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';

// Core omits null fields (NON_NULL); quantities are numbers with up to 6
// decimals.

String? _text(Object? value) {
  final text = value == null ? '' : '$value'.trim();
  return text.isEmpty ? null : text;
}

num? _num(Object? value) => value == null ? null : parseAmount(value);

bool? _bool(Object? value) => switch (value) {
  bool v => v,
  String v when v.toLowerCase() == 'true' => true,
  String v when v.toLowerCase() == 'false' => false,
  _ => null,
};

/// `status` of a movement. The lists show every status alike (owner, 1/12:
/// as the portal does); it is kept so a later Pending chip is a small add.
enum MovementStatus {
  pending('PENDING'),
  approved('APPROVED'),
  rejected('REJECTED'),
  unknown('');

  const MovementStatus(this.wire);

  final String wire;

  static MovementStatus parse(Object? value) {
    final wire = _text(value)?.toUpperCase();
    return MovementStatus.values.firstWhere(
      (s) => s != MovementStatus.unknown && s.wire == wire,
      orElse: () => MovementStatus.unknown,
    );
  }
}

/// One open bottle of a count given as full and open units: weighed
/// ([weightG]) or counted in portions ([portionsLeft] of [portionName]).
@immutable
class CountedOpenBottle {
  const CountedOpenBottle({
    this.weightG,
    this.portionName,
    this.portionsLeft,
    this.fraction = 0,
  });

  factory CountedOpenBottle.fromJson(JsonMap json) => CountedOpenBottle(
    weightG: _num(json['weightG']),
    portionName: _text(json['portionName']),
    portionsLeft: _num(json['portionsLeft']),
    fraction: parseAmount(json['fraction']),
  );

  final num? weightG;
  final String? portionName;
  final num? portionsLeft;

  /// Its share of a full bottle.
  final num fraction;
}

/// `countDetail` of a stock count given as full and open units; null when a
/// figure was typed.
@immutable
class CountDetail {
  const CountDetail({required this.fullUnits, this.openBottles = const []});

  /// The column is JSON: an object, or that object written as a string.
  static CountDetail? parse(Object? value) {
    Object? json = value;
    if (json is String) {
      if (json.trim().isEmpty) return null;
      try {
        json = jsonDecode(json);
      } on FormatException {
        return null;
      }
    }
    if (json is! Map) return null;
    final map = asJsonMap(json);
    final open = map['openContainers'];
    return CountDetail(
      fullUnits: parseAmount(map['fullUnits']).round(),
      openBottles: open is List
          ? [for (final o in open) CountedOpenBottle.fromJson(asJsonMap(o))]
          : const [],
    );
  }

  final int fullUnits;
  final List<CountedOpenBottle> openBottles;
}

/// A stock adjustment, damage, theft or loss, or sample or gift as GET
/// /core/stock-adjustment/{kind} lists it (StockAdjustmentResponse). The
/// details sheet opens from the row, with no call.
@immutable
class StockMovement {
  const StockMovement({
    required this.id,
    required this.name,
    this.date,
    this.quantity = 0,
    this.unitCost,
    this.totalCost,
    this.category,
    this.status = MovementStatus.unknown,
    this.productId,
    this.productVariantId,
    this.productUnit,
    this.physicalCount,
    this.countDetail,
    this.isAddition,
    this.description,
    this.requestedByFullName,
  });

  factory StockMovement.fromJson(JsonMap json) => StockMovement(
    id: json['id'] == null ? '' : '${json['id']}',
    name: _text(json['name']) ?? '',
    date: parseIsoDate(json['date']),
    quantity: parseAmount(json['quantity']),
    unitCost: _num(json['unitCost']),
    totalCost: _num(json['totalCost']),
    category: _text(json['category']),
    status: MovementStatus.parse(json['status']),
    productId: _text(json['productId']),
    productVariantId: _text(json['productVariantId']),
    productUnit: _text(json['productUnit']),
    physicalCount: _num(json['physicalCount']),
    countDetail: CountDetail.parse(json['countDetail']),
    isAddition: _bool(json['isAddition']),
    description: _text(json['description']),
    requestedByFullName: _text(json['requestedByFullName']),
  );

  final String id;

  /// The variant's name for a variant row ("Six-pack"), else the product's.
  final String name;

  /// The day picked on the form (`yyyy-MM-dd`); there is no time.
  final DateTime? date;

  /// Always ≥ 0. Counts: the absolute difference; [isAddition] signs it.
  final num quantity;
  final num? unitCost;

  /// Missing from create responses.
  final num? totalCost;
  final String? category;
  final MovementStatus status;
  final String? productId;
  final String? productVariantId;
  final String? productUnit;
  final num? physicalCount;
  final CountDetail? countDetail;

  /// Counts only: true at or above the system stock, false below.
  final bool? isAddition;

  /// The reason.
  final String? description;
  final String? requestedByFullName;

  /// The unit's short name, "pc" when missing.
  String get unit {
    final u = productUnit?.trim() ?? '';
    return u.isEmpty ? 'pc' : u;
  }

  /// A count below the system stock: its change and value read negative.
  bool get isReduction => isAddition == false;

  /// The portal's value: totalCost, else |quantity| × unitCost; never
  /// signed.
  num get value => totalCost ?? quantity.abs() * (unitCost ?? 0);
}
