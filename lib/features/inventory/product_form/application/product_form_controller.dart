import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/features/inventory/product_form/data/product_form_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/portion_sizes.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_selection.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';

/// Every product category of the active business, oldest first (the
/// server's unpaged order): New product's toggles, Edit's Category chips and
/// a promotion's "Shows on POS under". Invalidate it on return from
/// Categories.
final productFormCategoriesProvider =
    FutureProvider.autoDispose<List<InventoryCategory>>((ref) {
      final businessId = ref.watch(activeBusinessIdProvider);
      if (businessId == null) {
        return Completer<List<InventoryCategory>>().future;
      }
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      return ref
          .read(productFormRepositoryProvider)
          .categories(cancelToken: cancel)
          .then(
            (all) => [
              for (final c in all)
                if (!c.otherIncome) c,
            ],
          );
    }, retry: noProviderRetry);

/// The form's fields from top to bottom: a failed save points to the first.
enum PfField {
  category,
  name,
  showsUnder,
  pricing,
  price,
  variants,
  bottleSize,
  portions,
  weight,
  items,
}

/// The bottle size chips (ml).
const bottleSizeChips = [350, 500, 700, 750, 1000];

class VariantLine {
  VariantLine({required this.key, this.id, String name = '', int? price})
    : name = TextEditingController(text: name),
      price = TextEditingController(
        text: price == null || price <= 0 ? '' : groupDigits(price),
      );

  final int key;

  /// The saved variant's id (kept on PUT); null for a new one.
  final String? id;
  final TextEditingController name;
  final TextEditingController price;

  int get priceValue => parseDigits(price.text) ?? 0;
}

/// What a portion row's second line says.
enum PortionHint {
  /// "1 per bottle · the whole bottle" (not removable).
  whole,

  /// "4 per bottle · from your portion sizes".
  share,

  /// "30 per bottle · 25 ml, from your portion sizes".
  fixedMl,

  /// A FIXED size without a bottle size: "Pick the bottle size above".
  pickBottle,

  /// A FIXED size bigger than the bottle.
  bigger,

  /// A FIXED size with no ml yet (the default Shot).
  unsized,

  /// Typed by hand: the stepper.
  free,

  /// Following a portion size that hasn't loaded yet.
  loading,
}

class PortionLine {
  PortionLine({
    required this.key,
    this.id,
    this.sizeId,
    String name = '',
    int? price,
    this.count = 2,
    this.originalConversion,
    this.wholeByHand = false,
  }) : name = TextEditingController(text: name),
       price = TextEditingController(
         text: price == null || price <= 0 ? '' : groupDigits(price),
       ),
       originalCount = originalConversion == null ? null : count;

  final int key;
  final String? id;

  /// The portion size it follows; null when typed by hand.
  final String? sizeId;
  final TextEditingController name;
  final TextEditingController price;

  /// Portions per bottle, for a row typed by hand.
  int count;

  /// The saved share, sent back unchanged while [count] is untouched.
  final num? originalConversion;
  final int? originalCount;

  /// A hand-typed row with conversion 1 (older products): the Full bottle.
  final bool wholeByHand;

  int get priceValue => parseDigits(price.text) ?? 0;
}

/// A portion row worked out against the portion sizes and the bottle.
class PortionRowInfo {
  const PortionRowInfo(this.hint, {this.count, this.size});

  final PortionHint hint;

  /// Per bottle, when known.
  final int? count;
  final PortionSize? size;

  bool get isWhole => hint == PortionHint.whole;
  bool get isFree => hint == PortionHint.free;
  bool get blocks =>
      hint == PortionHint.pickBottle ||
      hint == PortionHint.bigger ||
      hint == PortionHint.unsized;
}

class PromotionLine {
  PromotionLine({
    required this.productId,
    this.variantId,
    required this.fallbackName,
    this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  final String productId;
  final String? variantId;

  /// The API's name (the variant's alone for a variant), shown until the
  /// combo items have loaded or when the product is gone from them.
  final String fallbackName;

  /// The product's own name, known for an item picked in this form.
  final String? productName;
  num quantity;

  /// Hidden: what the item is worth in the promotion (unit cost, else
  /// price); kept as loaded on Edit.
  final num unitPrice;

  String get key => selectionKey(productId, variantId);
}

/// The opening-stock sheet after a save.
enum OpeningPromptKind {
  /// "Set opening stock for this product?".
  product,

  /// "Set opening stock for the new variants?".
  variants,
}

/// The New / Edit product form's state, with its checks and the request
/// body. Owned by the screen, which disposes it.
class ProductFormController extends ChangeNotifier {
  ProductFormController({this.productId}) {
    for (final c in [name, description, price, otherMl, fullWeight, empty]) {
      c.addListener(notifyListeners);
    }
    _baseline = _snapshot();
  }

  final String? productId;
  bool get isEdit => productId != null;

  /// The product as loaded for Edit.
  Product? loaded;

  ProductKind? kind;

  /// The category (stock item, made to order) or where a promotion shows on
  /// the POS.
  String? categoryId;

  final name = TextEditingController();
  final description = TextEditingController();
  bool forSale = true;

  ProductPricing? pricing;

  /// Fixed price, or the promotion price.
  final price = TextEditingController();

  final List<VariantLine> variants = [];
  bool _variantsStarted = false;

  final List<PortionLine> portions = [];
  bool portionsReady = false;
  bool _portionsFallback = false;
  int? bottleChip;
  bool bottleOther = false;
  final otherMl = TextEditingController();
  final fullWeight = TextEditingController();
  final empty = TextEditingController();

  /// The server refused the weights ("An empty … must weigh less …").
  bool serverWeightError = false;

  final List<PromotionLine> items = [];

  /// The server refused an item ("Unit price must be greater than 0"),
  /// shown under the items until they change.
  String? serverItemsError;

  List<PortionSize>? sizes;
  bool sizesFailed = false;

  int _nextKey = 0;
  late String _baseline;
  final List<TextEditingController> _retired = [];

  /// The line keys just added, so their name field takes the keyboard.
  int? justAdded;

  bool get showRest => isEdit || kind != null;

  // ---- Choices ----

  void pickCategory(InventoryCategory category) {
    final next = category.isService
        ? ProductKind.madeToOrder
        : ProductKind.stockItem;
    if (kind != next) _resetForType(next);
    categoryId = category.id;
    notifyListeners();
  }

  void pickPromotions() {
    if (kind != ProductKind.promotion) _resetForType(ProductKind.promotion);
    notifyListeners();
  }

  void pickShowsUnder(String id) {
    categoryId = id;
    notifyListeners();
  }

  /// Critic 19: name, description and Available for sale stay; the rest
  /// starts again (portions sent for a made-to-order product are refused).
  void _resetForType(ProductKind next) {
    kind = next;
    categoryId = null;
    pricing = null;
    price.clear();
    _retireAll(variants.expand((l) => [l.name, l.price]));
    variants.clear();
    _variantsStarted = false;
    _retireAll(portions.expand((l) => [l.name, l.price]));
    portions.clear();
    portionsReady = false;
    _portionsFallback = false;
    bottleChip = null;
    bottleOther = false;
    otherMl.clear();
    fullWeight.clear();
    empty.clear();
    serverWeightError = false;
    items.clear();
    serverItemsError = null;
  }

  void setPricing(ProductPricing value) {
    pricing = value;
    if (value == ProductPricing.variable && !_variantsStarted) {
      _variantsStarted = true;
      if (variants.isEmpty) variants.add(_variant());
    }
    if (value == ProductPricing.portion && !portionsReady) _startPortions();
    notifyListeners();
  }

  void setForSale(bool value) {
    forSale = value;
    notifyListeners();
  }

  // ---- Variants ----

  VariantLine _variant({String? id, String name = '', int? price}) {
    final line = VariantLine(key: _nextKey++, id: id, name: name, price: price);
    line.name.addListener(notifyListeners);
    line.price.addListener(notifyListeners);
    return line;
  }

  void addVariant() {
    final line = _variant();
    variants.add(line);
    justAdded = line.key;
    notifyListeners();
  }

  void removeVariant(VariantLine line) {
    variants.remove(line);
    _retireAll([line.name, line.price]);
    notifyListeners();
  }

  // ---- Portions ----

  PortionLine _portion({
    String? id,
    String? sizeId,
    String name = '',
    int? price,
    int count = 2,
    num? originalConversion,
    bool wholeByHand = false,
  }) {
    final line = PortionLine(
      key: _nextKey++,
      id: id,
      sizeId: sizeId,
      name: name,
      price: price,
      count: count,
      originalConversion: originalConversion,
      wholeByHand: wholeByHand,
    );
    line.name.addListener(notifyListeners);
    line.price.addListener(notifyListeners);
    return line;
  }

  /// The portion sizes arrived (or failed): the starting rows can be made.
  void sizesChanged(List<PortionSize>? value, {required bool failed}) {
    sizes = value;
    sizesFailed = failed && value == null;
    if (pricing == ProductPricing.portion) {
      if (!portionsReady) {
        _startPortions();
      } else if (_portionsFallback && value != null && _fallbackUntouched) {
        _retireAll(portions.expand((l) => [l.name, l.price]));
        portions.clear();
        portionsReady = false;
        _startPortions();
      }
    }
    notifyListeners();
  }

  bool get _fallbackUntouched =>
      portions.length == 1 &&
      portions.first.name.text.trim().isEmpty &&
      portions.first.price.text.isEmpty;

  /// New rows: every size added to new bottles (an unsized FIXED one left
  /// out), then Full bottle last. Without sizes, one whole row by hand.
  void _startPortions() {
    final list = sizes;
    if (list == null) {
      if (!sizesFailed) return;
      portions.add(_portion(count: 1, wholeByHand: true));
      portionsReady = true;
      _portionsFallback = true;
      return;
    }
    _portionsFallback = false;
    final whole = list.where((s) => s.measureType == PortionMeasure.whole);
    for (final s in list) {
      if (s.measureType == PortionMeasure.whole || !s.addToNewProducts) {
        continue;
      }
      if (s.measureType == PortionMeasure.fixed && (s.sizeMl ?? 0) <= 0) {
        continue;
      }
      portions.add(_portion(sizeId: s.id, name: s.name));
    }
    if (whole.isNotEmpty) {
      portions.add(_portion(sizeId: whole.first.id, name: whole.first.name));
    } else {
      portions.add(_portion(count: 1, wholeByHand: true));
    }
    portionsReady = true;
  }

  int get _wholeIndex {
    for (var i = 0; i < portions.length; i++) {
      if (portionInfo(portions[i]).isWhole) return i;
    }
    return -1;
  }

  void _insertBeforeWhole(PortionLine line) {
    final at = _wholeIndex;
    if (at < 0) {
      portions.add(line);
    } else {
      portions.insert(at, line);
    }
  }

  void addPortionFromSize(PortionSize size) {
    _insertBeforeWhole(_portion(sizeId: size.id, name: size.name));
    notifyListeners();
  }

  void addFreePortion() {
    final line = _portion();
    _insertBeforeWhole(line);
    justAdded = line.key;
    notifyListeners();
  }

  void removePortion(PortionLine line) {
    portions.remove(line);
    _retireAll([line.name, line.price]);
    notifyListeners();
  }

  void setPortionCount(PortionLine line, int count) {
    line.count = count < 1 ? 1 : count;
    notifyListeners();
  }

  /// Portion sizes not on a row yet ("Add from your portion sizes").
  List<PortionSize> get addableSizes {
    final list = sizes;
    if (list == null) return const [];
    final used = {for (final p in portions) ?p.sizeId};
    return [
      for (final s in list)
        if (!used.contains(s.id) && s.measureType != PortionMeasure.unknown) s,
    ];
  }

  PortionRowInfo portionInfo(PortionLine line) {
    final sizeId = line.sizeId;
    final size = sizeId == null ? null : portionSizeOf(sizeId, sizes ?? []);
    if (size == null) {
      // Sizes not loaded (or failed): a linked row stays linked.
      if (sizeId != null && sizes == null) {
        return const PortionRowInfo(PortionHint.loading);
      }
      if (line.wholeByHand) {
        return const PortionRowInfo(PortionHint.whole, count: 1);
      }
      return PortionRowInfo(PortionHint.free, count: line.count);
    }
    switch (size.measureType) {
      case PortionMeasure.whole:
        return PortionRowInfo(PortionHint.whole, count: 1, size: size);
      case PortionMeasure.share:
        return PortionRowInfo(
          PortionHint.share,
          count: size.shareParts,
          size: size,
        );
      case PortionMeasure.fixed || PortionMeasure.unknown:
        final ml = size.sizeMl ?? 0;
        if (ml <= 0) return PortionRowInfo(PortionHint.unsized, size: size);
        final bottle = bottleMl;
        if (bottle == null) {
          return PortionRowInfo(PortionHint.pickBottle, size: size);
        }
        if (ml > bottle) return PortionRowInfo(PortionHint.bigger, size: size);
        return PortionRowInfo(
          PortionHint.fixedMl,
          count: (bottle / ml + 1e-9).floor(),
          size: size,
        );
    }
  }

  // ---- Bottle ----

  void pickBottle(int? ml) {
    bottleChip = ml;
    bottleOther = ml == null;
    notifyListeners();
  }

  /// The bottle size in ml, or null when none is chosen or typed.
  int? get bottleMl {
    if (bottleOther) {
      final typed = parseDigits(otherMl.text) ?? 0;
      return typed > 0 ? typed : null;
    }
    return bottleChip;
  }

  int? get fullGrams => _positive(parseDigits(fullWeight.text));
  int? get emptyGrams => parseDigits(empty.text);

  /// The empty bottle worked out from the full weight and the bottle size
  /// (full − ml × 0.95), whole grams; null when it can't be.
  int? get estimatedEmptyGrams {
    final full = fullGrams, ml = bottleMl;
    if (full == null || ml == null) return null;
    final est = (full - ml * 0.95).round();
    return est < 0 ? 0 : est;
  }

  // ---- Promotion items ----

  Set<String> get itemKeys => {for (final i in items) i.key};

  void addItem(SelectedProduct pick) {
    if (itemKeys.contains(pick.key)) return;
    final source = pick.variant;
    final cost = source != null ? source.unitCost : pick.product.unitCost;
    final unitPrice = source != null
        ? source.unitPrice
        : pick.product.unitPrice;
    items.add(
      PromotionLine(
        productId: pick.product.id,
        variantId: source?.id,
        fallbackName: source?.name ?? pick.product.name,
        productName: pick.product.name,
        quantity: 1,
        unitPrice: (cost ?? 0) > 0 ? cost! : (unitPrice ?? 0),
      ),
    );
    serverItemsError = null;
    notifyListeners();
  }

  void removeItem(PromotionLine line) {
    items.remove(line);
    serverItemsError = null;
    notifyListeners();
  }

  void setItemQuantity(PromotionLine line, int quantity) {
    line.quantity = quantity;
    notifyListeners();
  }

  /// "Primus 72 cl", "Chips · Large" when the product's name is known.
  String itemName(AppLocalizations l10n, PromotionLine line) {
    final product = line.productName;
    if (product == null || line.variantId == null) return line.fallbackName;
    return l10n.variantLineName(product, line.fallbackName);
  }

  // ---- Edit ----

  void prefill(Product p) {
    loaded = p;
    kind = p.kind;
    categoryId = p.categoryId;
    name.text = p.name;
    description.text = p.description ?? '';
    forSale = p.isForSale;
    switch (p.kind) {
      case ProductKind.promotion:
        price.text = _money(p.unitPrice);
        for (final c in p.combos) {
          final productId = c.productId;
          if (productId == null) continue;
          items.add(
            PromotionLine(
              productId: productId,
              variantId: c.productVariantId,
              fallbackName: c.name,
              quantity: c.quantity,
              unitPrice: c.unitPrice ?? 0,
            ),
          );
        }
      case ProductKind.stockItem || ProductKind.madeToOrder:
        pricing = p.kind == ProductKind.madeToOrder && p.isPortion
            ? ProductPricing.variable
            : p.pricing;
        switch (pricing!) {
          case ProductPricing.fixed:
            price.text = _money(p.unitPrice);
          case ProductPricing.variable:
            _variantsStarted = true;
            final list = [...p.variants]
              ..sort((a, b) {
                final at = a.createdOn, bt = b.createdOn;
                if (at != null && bt != null && at != bt) {
                  return at.compareTo(bt);
                }
                return 0;
              });
            for (final v in list) {
              variants.add(
                _variant(id: v.id, name: v.name, price: _int(v.unitPrice)),
              );
            }
          case ProductPricing.portion:
            _prefillPortions(p);
        }
    }
    _baseline = _snapshot();
    notifyListeners();
  }

  void _prefillPortions(Product p) {
    final size = p.containerSizeMl?.round();
    if (size != null && size > 0) {
      if (bottleSizeChips.contains(size)) {
        bottleChip = size;
      } else {
        bottleOther = true;
        otherMl.text = '$size';
      }
    }
    final full = p.fullWeightG?.round();
    if (full != null && full > 0) fullWeight.text = groupDigits(full);
    final emptyG = p.emptyWeightG?.round();
    if (!p.emptyWeightEstimated && emptyG != null && emptyG > 0) {
      empty.text = groupDigits(emptyG);
    }
    final rows = p.sellableAs;
    final lines = <PortionLine>[];
    PortionLine? whole;
    for (final v in rows) {
      final conversion = v.conversionQuantity ?? 1;
      final count = conversion > 0 ? (1 / conversion).round() : 1;
      final line = _portion(
        id: v.id,
        sizeId: v.portionSizeId,
        name: v.name,
        price: _int(v.unitPrice),
        count: count < 1 ? 1 : count,
        originalConversion: conversion,
        wholeByHand: (conversion - 1).abs() < 1e-6,
      );
      if (whole == null && line.wholeByHand) {
        whole = line;
      } else {
        lines.add(line);
      }
    }
    portions
      ..addAll(lines)
      ..addAll([?whole]);
    portionsReady = true;
  }

  // ---- Checks ----

  bool variantNameBad(VariantLine l) => l.name.text.trim().isEmpty;
  bool variantPriceBad(VariantLine l) => l.priceValue < 1;
  bool portionNameBad(PortionLine l) => l.name.text.trim().isEmpty;
  bool portionPriceBad(PortionLine l) => l.priceValue < 1;

  bool get weightFullError =>
      (emptyGrams ?? 0) > 0 && fullGrams == null && !serverWeightError;
  bool get weightEmptyError {
    final e = emptyGrams ?? 0, f = fullGrams;
    return serverWeightError || (e > 0 && f != null && e >= f);
  }

  bool get isPortionPricing =>
      kind == ProductKind.stockItem && pricing == ProductPricing.portion;

  /// Every problem, by field; empty when the form can be sent.
  Map<PfField, String> errors(AppLocalizations l10n) {
    final out = <PfField, String>{};
    if (name.text.trim().isEmpty) out[PfField.name] = l10n.pfNameRequired;
    final k = kind;
    if (categoryId == null) {
      if (!isEdit && k != ProductKind.promotion) {
        out[PfField.category] = l10n.pfChooseCategory;
      } else {
        out[PfField.showsUnder] = l10n.pfChooseShowsUnder;
      }
    }
    if (k == ProductKind.promotion) {
      if ((parseDigits(price.text) ?? 0) < 1) {
        out[PfField.price] = l10n.pfPromotionPriceMin;
      }
      if (items.isEmpty) {
        out[PfField.items] = l10n.pfAddOneProduct;
      } else {
        final unpriced = items.where((i) => i.unitPrice <= 0);
        final serverError = serverItemsError;
        if (unpriced.isNotEmpty) {
          out[PfField.items] = l10n.pfItemNoPrice(
            itemName(l10n, unpriced.first),
          );
        } else if (serverError != null) {
          out[PfField.items] = serverError;
        }
      }
      return out;
    }
    switch (pricing) {
      case null:
        out[PfField.pricing] = l10n.pfPricingRequired;
      case ProductPricing.fixed:
        if ((parseDigits(price.text) ?? 0) < 1) {
          out[PfField.price] = l10n.pfPriceAboveZero;
        }
      case ProductPricing.variable:
        if (variants.isEmpty) {
          out[PfField.variants] = l10n.pfAddOneVariant;
        } else if (variants.any(
          (v) => variantNameBad(v) || variantPriceBad(v),
        )) {
          out[PfField.variants] = l10n.pfVariantsIncomplete;
        }
      case ProductPricing.portion:
        if (k != ProductKind.stockItem) break;
        if (!portionsReady || portions.isEmpty) {
          out[PfField.portions] = l10n.pfPortionsIncomplete;
          break;
        }
        final infos = [for (final p in portions) portionInfo(p)];
        if (infos.any((i) => i.hint == PortionHint.pickBottle)) {
          out[PfField.bottleSize] = l10n.pfPickBottleSize;
        }
        if (portions.any((p) => portionNameBad(p) || portionPriceBad(p))) {
          out[PfField.portions] = l10n.pfPortionsIncomplete;
        } else {
          for (var i = 0; i < portions.length; i++) {
            final info = infos[i];
            final sizeName = info.size?.name ?? portions[i].name.text.trim();
            if (info.hint == PortionHint.unsized) {
              out[PfField.portions] = l10n.pfSetSizeBeforeUse(sizeName);
              break;
            }
            if (info.hint == PortionHint.bigger) {
              out[PfField.portions] = l10n.pfSizeBiggerThanBottle(
                sizeName,
                formatCount(info.size?.sizeMl ?? 0),
                formatCount(bottleMl ?? 0),
              );
              break;
            }
          }
        }
        if (weightFullError) {
          out[PfField.weight] = l10n.pfAddFullWeight;
        } else if (weightEmptyError) {
          out[PfField.weight] = l10n.pfEmptyHeavier;
        }
    }
    return out;
  }

  // ---- Saving ----

  /// The whole record (critic 15): isForSale and description always, every
  /// kept variant with its id, the bottle and weights (null clears them).
  Map<String, Object?> body({String? productUnitId}) {
    final k = kind!;
    final text = description.text.trim();
    final base = <String, Object?>{
      'name': name.text.trim(),
      'categoryId': categoryId,
      'description': text.isEmpty ? null : text,
      'isForSale': forSale,
    };
    if (k == ProductKind.promotion) {
      return {
        ...base,
        'unitPrice': parseDigits(price.text) ?? 0,
        'combos': [
          for (final i in items)
            {
              'productId': i.productId,
              'productVariantId': ?i.variantId,
              'quantity': i.quantity,
              'unitPrice': i.unitPrice,
            },
        ],
      };
    }
    final stock = k == ProductKind.stockItem;
    final body = <String, Object?>{...base, 'productUnitId': ?productUnitId};
    final portion = stock && pricing == ProductPricing.portion;
    if (stock) {
      body['containerSizeMl'] = portion ? bottleMl : null;
      body['fullWeightG'] = portion ? fullGrams : null;
      body['emptyWeightG'] = portion && (emptyGrams ?? 0) > 0
          ? emptyGrams
          : null;
    }
    switch (pricing!) {
      case ProductPricing.fixed:
        body['unitPrice'] = parseDigits(price.text) ?? 0;
      case ProductPricing.variable:
        body['variants'] = [
          for (final v in variants)
            {
              'id': ?v.id,
              'name': v.name.text.trim(),
              'unitPrice': v.priceValue,
            },
        ];
      case ProductPricing.portion:
        body['variants'] = [for (final p in portions) _portionJson(p)];
    }
    return body;
  }

  Map<String, Object?> _portionJson(PortionLine p) {
    final info = portionInfo(p);
    final follows = p.sizeId != null && (info.size != null || sizes == null);
    num? conversion;
    if (!follows) {
      final count = info.isWhole ? 1 : p.count;
      conversion = p.originalConversion != null && count == p.originalCount
          ? p.originalConversion
          : ((1 / count) * 1e6).round() / 1e6;
    }
    return {
      'id': ?p.id,
      'name': p.name.text.trim(),
      'unitPrice': p.priceValue,
      'stockControlType': StockControlType.derivedFromParent.wire,
      'portionSizeId': follows ? p.sizeId : null,
      'conversionQuantity': ?conversion,
    };
  }

  /// Which opening-stock sheet follows a save (critic 22): every new stock
  /// item; on Edit, new variants, variable → fixed, or a move into or out
  /// of portion pricing.
  OpeningPromptKind? openingPrompt() {
    if (kind != ProductKind.stockItem) return null;
    final before = loaded;
    if (before == null) return OpeningPromptKind.product;
    final from = before.pricing, to = pricing;
    if (from != to &&
        (from == ProductPricing.portion ||
            to == ProductPricing.portion ||
            (from == ProductPricing.variable && to == ProductPricing.fixed))) {
      return OpeningPromptKind.product;
    }
    if (to == ProductPricing.variable && variants.any((v) => v.id == null)) {
      return OpeningPromptKind.variants;
    }
    return null;
  }

  /// The edit changed how the product is priced (its stock is reset).
  bool get pricingChanged =>
      loaded != null &&
      kind == ProductKind.stockItem &&
      loaded!.pricing != pricing;

  // ---- Unsaved changes ----

  /// New: anything typed or chosen below the category; Edit: anything that
  /// differs from what was loaded.
  bool get dirty => _snapshot() != _baseline;

  String _snapshot() => jsonEncode({
    // A category pick alone is no change on a new product.
    'category': isEdit || kind == ProductKind.promotion ? categoryId : null,
    'name': name.text,
    'description': description.text,
    'forSale': forSale,
    'pricing': pricing?.name,
    'price': price.text,
    'variants': [
      for (final v in variants) [v.id, v.name.text, v.price.text],
    ],
    'bottle': [bottleChip, bottleOther, otherMl.text],
    'portions': [
      for (final p in portions)
        [p.id, p.sizeId, p.name.text, p.price.text, p.count],
    ],
    'weights': [fullWeight.text, empty.text],
    'items': [
      for (final i in items) [i.key, i.quantity],
    ],
  });

  // ---- Helpers ----

  void _retireAll(Iterable<TextEditingController> controllers) {
    for (final c in controllers) {
      c.removeListener(notifyListeners);
      _retired.add(c);
    }
  }

  static int? _positive(int? v) => v == null || v <= 0 ? null : v;

  static int? _int(num? v) => v?.round();

  static String _money(num? v) {
    final n = v?.round() ?? 0;
    return n > 0 ? groupDigits(n) : '';
  }

  @override
  void dispose() {
    for (final c in [
      name,
      description,
      price,
      otherMl,
      fullWeight,
      empty,
      ..._retired,
      for (final v in variants) ...[v.name, v.price],
      for (final p in portions) ...[p.name, p.price],
    ]) {
      c.dispose();
    }
    super.dispose();
  }
}
