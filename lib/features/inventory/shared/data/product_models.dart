import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';

// Core omits null fields (NON_NULL) and writes BigDecimals as numbers with up
// to 6 decimals: every field that can be missing is nullable, every number a
// num. `barcode` and `qrcode` are image URLs, never codes, so they are not
// read at all.

String? _text(Object? value) {
  final text = value == null ? '' : '$value'.trim();
  return text.isEmpty ? null : text;
}

String _id(Object? value) => value == null ? '' : '$value';

num? _num(Object? value) => value == null ? null : parseAmount(value);

bool? _bool(Object? value) => switch (value) {
  bool v => v,
  String v when v.toLowerCase() == 'true' => true,
  String v when v.toLowerCase() == 'false' => false,
  _ => null,
};

int _int(Object? value) => parseAmount(value).round();

List<T> _list<T>(Object? value, T Function(JsonMap json) fromJson) =>
    value is List
    ? value.map((item) => fromJson(asJsonMap(item))).toList(growable: false)
    : const [];

/// `type` of a product: STANDARD (stock item), SERVICE (made to order),
/// COMBO (promotion).
enum ProductType {
  standard('STANDARD'),
  service('SERVICE'),
  combo('COMBO'),
  unknown('');

  const ProductType(this.wire);

  final String wire;

  static ProductType parse(Object? value) {
    final wire = _text(value)?.toUpperCase();
    return ProductType.values.firstWhere(
      (t) => t != ProductType.unknown && t.wire == wire,
      orElse: () => ProductType.unknown,
    );
  }
}

/// `stockControlType` of a variant.
enum StockControlType {
  /// Its own stock (variable pricing).
  independent('INDEPENDENT'),

  /// A portion of the parent's bottle (portion pricing).
  derivedFromParent('DERIVED_FROM_PARENT');

  const StockControlType(this.wire);

  final String wire;

  static StockControlType? parse(Object? value) {
    final wire = _text(value)?.toUpperCase();
    for (final t in StockControlType.values) {
      if (t.wire == wire) return t;
    }
    return null;
  }
}

@immutable
class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.name,
    this.code,
    this.unitCost,
    this.unitPrice,
    this.stockQuantity,
    this.hasOpeningStock,
    this.stockControlType,
    this.conversionQuantity,
    this.portionSizeId,
    this.createdOn,
  });

  factory ProductVariant.fromJson(JsonMap json) => ProductVariant(
    id: _id(json['id']),
    name: _text(json['name']) ?? '',
    code: _text(json['code']),
    unitCost: _num(json['unitCost']),
    unitPrice: _num(json['unitPrice']),
    stockQuantity: _num(json['stockQuantity']),
    hasOpeningStock: _bool(json['hasOpeningStock']),
    stockControlType: StockControlType.parse(json['stockControlType']),
    conversionQuantity: _num(json['conversionQuantity']),
    portionSizeId: _text(json['portionSizeId']),
    createdOn: parseApiDateTime(json['createdOn']),
  );

  final String id;
  final String name;

  /// The scannable value.
  final String? code;

  /// Omitted for services and portion variants.
  final num? unitCost;
  final num? unitPrice;

  /// Omitted for services. For a portion variant: how many of that portion
  /// can still be sold (the server's floor of the parent's stock).
  final num? stockQuantity;

  /// Omitted for services.
  final bool? hasOpeningStock;
  final StockControlType? stockControlType;

  /// A portion's share of one bottle (0.033333 for a 25 ml shot of 750 ml,
  /// 1 for the whole bottle); omitted for independent variants.
  final num? conversionQuantity;

  /// The portion size it follows; omitted when typed by hand.
  final String? portionSizeId;
  final DateTime? createdOn;

  bool get isDerived => stockControlType == StockControlType.derivedFromParent;
}

/// `combos[]` of a promotion.
@immutable
class ProductComboItem {
  const ProductComboItem({
    required this.id,
    required this.name,
    this.code,
    this.productId,
    this.productVariantId,
    this.quantity = 0,
    this.stockQuantity,
    this.unit,
    this.unitPrice,
    this.totalPrice,
    this.type = ProductType.unknown,
    this.isForSale,
  });

  factory ProductComboItem.fromJson(JsonMap json) => ProductComboItem(
    id: _id(json['id']),
    name: _text(json['name']) ?? '',
    code: _text(json['code']),
    productId: _text(json['productId']),
    productVariantId: _text(json['productVariantId']),
    quantity: parseAmount(json['quantity']),
    stockQuantity: _num(json['stockQuantity']),
    unit: _text(json['unit']),
    unitPrice: _num(json['unitPrice']),
    totalPrice: _num(json['totalPrice']),
    type: ProductType.parse(json['type']),
    isForSale: _bool(json['isForSale']),
  );

  final String id;

  /// The variant's name for a variant item, else the product's.
  final String name;
  final String? code;
  final String? productId;
  final String? productVariantId;

  /// Two decimals at most.
  final num quantity;

  /// The item's stock; 0 for a service item.
  final num? stockQuantity;

  /// Short name ("pc"); omitted for services.
  final String? unit;
  final num? unitPrice;
  final num? totalPrice;
  final ProductType type;
  final bool? isForSale;
}

/// A product as GET /core/product, /{id}, /selection and
/// /selection/combo-items return it. Create, update and the for-sale PATCH
/// answer with an incomplete one: read the record again after them.
@immutable
class Product {
  const Product({
    required this.id,
    required this.name,
    this.code,
    this.image,
    this.category,
    this.categoryId,
    this.description,
    this.taxType,
    this.type = ProductType.unknown,
    this.unitCost,
    this.unitPrice,
    this.stockQuantity,
    this.productUnit,
    this.containerSizeMl,
    this.fullWeightG,
    this.emptyWeightG,
    this.emptyWeightEstimated = false,
    this.liquidWeightG,
    this.lastTransactionDate,
    this.isForSale = true,
    this.isFavorite = false,
    this.hasOpeningStock,
    this.hasVariants,
    this.canBeSold,
    this.createdOn,
    this.variants = const [],
    this.combos = const [],
  });

  factory Product.fromJson(JsonMap json) => Product(
    id: _id(json['id']),
    name: _text(json['name']) ?? '',
    code: _text(json['code']),
    image: _text(json['image']),
    category: _text(json['category']),
    categoryId: _text(json['categoryId']),
    description: _text(json['description']),
    taxType: _text(json['taxType']),
    type: ProductType.parse(json['type']),
    unitCost: _num(json['unitCost']),
    unitPrice: _num(json['unitPrice']),
    stockQuantity: _num(json['stockQuantity']),
    productUnit: _text(json['productUnit']),
    containerSizeMl: _num(json['containerSizeMl']),
    fullWeightG: _num(json['fullWeightG']),
    emptyWeightG: _num(json['emptyWeightG']),
    emptyWeightEstimated: _bool(json['emptyWeightEstimated']) ?? false,
    liquidWeightG: _num(json['liquidWeightG']),
    lastTransactionDate: _text(json['lastTransactionDate']),
    isForSale: _bool(json['isForSale']) ?? true,
    isFavorite: _bool(json['isFavorite']) ?? false,
    hasOpeningStock: _bool(json['hasOpeningStock']),
    hasVariants: _bool(json['hasVariants']),
    canBeSold: _bool(json['canBeSold']),
    createdOn: parseApiDateTime(json['createdOn']),
    variants: _list(json['variants'], ProductVariant.fromJson),
    combos: _list(json['combos'], ProductComboItem.fromJson),
  );

  final String id;
  final String name;

  /// The scannable value (13 random digits when left blank).
  final String? code;
  final String? image;

  /// The category's NAME (the products filter sends names).
  final String? category;
  final String? categoryId;
  final String? description;
  final String? taxType;
  final ProductType type;

  /// Omitted for services, promotions and variable products.
  final num? unitCost;

  /// Omitted for stock items with variants.
  final num? unitPrice;

  /// Omitted for services and promotions. Variable: the sum of the variants.
  /// Portion: bottles, fractional for the open one.
  final num? stockQuantity;

  /// The unit's short name ("pc"); omitted for services and promotions.
  final String? productUnit;
  final num? containerSizeMl;
  final num? fullWeightG;

  /// As entered, or estimated when [emptyWeightEstimated].
  final num? emptyWeightG;
  final bool emptyWeightEstimated;

  /// Full minus empty, only when above 0: open bottles can be weighed.
  final num? liquidWeightG;

  /// ISO-8601 UTC; not shown.
  final String? lastTransactionDate;
  final bool isForSale;
  final bool isFavorite;

  /// Only for stock items WITHOUT variants; read the variants otherwise.
  final bool? hasOpeningStock;
  final bool? hasVariants;

  /// Promotions only.
  final bool? canBeSold;
  final DateTime? createdOn;

  /// In no fixed order.
  final List<ProductVariant> variants;
  final List<ProductComboItem> combos;

  /// The for-sale switch patches the product shown while it refetches.
  Product copyWith({bool? isForSale}) => Product(
    id: id,
    name: name,
    code: code,
    image: image,
    category: category,
    categoryId: categoryId,
    description: description,
    taxType: taxType,
    type: type,
    unitCost: unitCost,
    unitPrice: unitPrice,
    stockQuantity: stockQuantity,
    productUnit: productUnit,
    containerSizeMl: containerSizeMl,
    fullWeightG: fullWeightG,
    emptyWeightG: emptyWeightG,
    emptyWeightEstimated: emptyWeightEstimated,
    liquidWeightG: liquidWeightG,
    lastTransactionDate: lastTransactionDate,
    isForSale: isForSale ?? this.isForSale,
    isFavorite: isFavorite,
    hasOpeningStock: hasOpeningStock,
    hasVariants: hasVariants,
    canBeSold: canBeSold,
    createdOn: createdOn,
    variants: variants,
    combos: combos,
  );
}

/// `measureType` of a portion size.
enum PortionMeasure {
  /// The same ml for every bottle ([PortionSize.sizeMl]).
  fixed('FIXED'),

  /// 1/n of the bottle ([PortionSize.shareParts]).
  share('SHARE'),

  /// The bottle itself (Full bottle, always last).
  whole('WHOLE'),
  unknown('');

  const PortionMeasure(this.wire);

  final String wire;

  static PortionMeasure parse(Object? value) {
    final wire = _text(value)?.toUpperCase();
    return PortionMeasure.values.firstWhere(
      (m) => m != PortionMeasure.unknown && m.wire == wire,
      orElse: () => PortionMeasure.unknown,
    );
  }
}

/// GET /core/configuration/portion-sizes row, in the server's order
/// (sortOrder, then createdOn: Full bottle last).
@immutable
class PortionSize {
  const PortionSize({
    required this.id,
    required this.name,
    this.measureType = PortionMeasure.unknown,
    this.sizeMl,
    this.shareParts,
    this.addToNewProducts = false,
    this.sortOrder = 0,
    this.linkedProductsCount = 0,
    this.createdOn,
  });

  factory PortionSize.fromJson(JsonMap json) => PortionSize(
    id: _id(json['id']),
    name: _text(json['name']) ?? '',
    measureType: PortionMeasure.parse(json['measureType']),
    sizeMl: _num(json['sizeMl']),
    shareParts: json['shareParts'] == null ? null : _int(json['shareParts']),
    addToNewProducts: _bool(json['addToNewProducts']) ?? false,
    sortOrder: _int(json['sortOrder']),
    linkedProductsCount: _int(json['linkedProductsCount']),
    createdOn: parseApiDateTime(json['createdOn']),
  );

  final String id;
  final String name;
  final PortionMeasure measureType;

  /// FIXED only; omitted while a FIXED size has none yet (the default Shot).
  final num? sizeMl;

  /// SHARE only, 2–100.
  final int? shareParts;
  final bool addToNewProducts;
  final int sortOrder;

  /// Products with a portion following this size.
  final int linkedProductsCount;
  final DateTime? createdOn;
}

/// GET /core/product-unit/base row (Piece "pc", Meter, Kilogram, Liter).
@immutable
class ProductUnit {
  const ProductUnit({
    required this.id,
    required this.name,
    required this.shortName,
    this.systemGenerated = false,
  });

  factory ProductUnit.fromJson(JsonMap json) => ProductUnit(
    id: _id(json['id']),
    name: _text(json['name']) ?? '',
    shortName: _text(json['shortName']) ?? '',
    systemGenerated: _bool(json['systemGenerated']) ?? false,
  );

  final String id;
  final String name;
  final String shortName;
  final bool systemGenerated;
}

/// GET /core/product-category row. [productType] is omitted for other-income
/// and legacy categories (a legacy one reads as a stock item).
@immutable
class InventoryCategory {
  const InventoryCategory({
    required this.id,
    required this.name,
    this.otherIncome = false,
    this.productType,
    this.ledger,
    this.createdOn,
  });

  factory InventoryCategory.fromJson(JsonMap json) {
    final type = ProductType.parse(json['productType']);
    return InventoryCategory(
      id: _id(json['id']),
      name: _text(json['name']) ?? '',
      otherIncome: _bool(json['otherIncome']) ?? false,
      productType: type == ProductType.unknown ? null : type,
      ledger: _text(json['ledger']),
      createdOn: parseApiDateTime(json['createdOn']),
    );
  }

  final String id;
  final String name;
  final bool otherIncome;
  final ProductType? productType;

  /// The ledger's NAME; not shown.
  final String? ledger;
  final DateTime? createdOn;

  /// Made to order; a missing type is a stock item (the portal's rule).
  bool get isService => !otherIncome && productType == ProductType.service;
}
