import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';

/// The Purchases filter groups, in the sheet's order (also the chips').
enum PurchaseFilterField { supplier, paymentMode, product }

const Object _keep = Object();

/// The Purchases tab's filters, each a name the server contains-matches:
/// `supplier` (the supplier's current name), `paymentMode` (a ledger name)
/// and `product` (a variant's name for a product with variants, else the
/// product's).
@immutable
class PurchaseFilters {
  const PurchaseFilters({this.supplier, this.paymentMode, this.product});

  static const none = PurchaseFilters();

  final String? supplier;
  final String? paymentMode;
  final String? product;

  static bool _set(String? value) => value != null && value.trim().isNotEmpty;

  String? valueOf(PurchaseFilterField field) => switch (field) {
    PurchaseFilterField.supplier => supplier,
    PurchaseFilterField.paymentMode => paymentMode,
    PurchaseFilterField.product => product,
  };

  List<PurchaseFilterField> get applied => [
    for (final field in PurchaseFilterField.values)
      if (_set(valueOf(field))) field,
  ];

  int get count => applied.length;
  bool get isEmpty => count == 0;

  /// Pass a value to set it, null to clear it; leave a group out to keep it.
  PurchaseFilters copyWith({
    Object? supplier = _keep,
    Object? paymentMode = _keep,
    Object? product = _keep,
  }) => PurchaseFilters(
    supplier: identical(supplier, _keep) ? this.supplier : supplier as String?,
    paymentMode: identical(paymentMode, _keep)
        ? this.paymentMode
        : paymentMode as String?,
    product: identical(product, _keep) ? this.product : product as String?,
  );

  PurchaseFilters without(PurchaseFilterField field) => switch (field) {
    PurchaseFilterField.supplier => copyWith(supplier: null),
    PurchaseFilterField.paymentMode => copyWith(paymentMode: null),
    PurchaseFilterField.product => copyWith(product: null),
  };

  /// `ListParams.filters` for GET /core/voucher/purchase.
  Map<String, Object?> toQuery() => {
    if (_set(supplier)) 'supplier': supplier!.trim(),
    if (_set(paymentMode)) 'paymentMode': paymentMode!.trim(),
    if (_set(product)) 'product': product!.trim(),
  };

  /// The applied chips: the value itself ("Bralirwa Ltd"), in sheet order.
  List<({PurchaseFilterField field, String label})> get chips => [
    for (final field in applied) (field: field, label: valueOf(field)!.trim()),
  ];

  @override
  bool operator ==(Object other) =>
      other is PurchaseFilters &&
      other.supplier == supplier &&
      other.paymentMode == paymentMode &&
      other.product == product;

  @override
  int get hashCode => Object.hash(supplier, paymentMode, product);
}

/// The applied Purchases filters, kept while Purchases is open (also while
/// a purchase or Suppliers is pushed over it) and dropped when it closes.
/// A business switch clears them (its suppliers differ).
final purchaseFiltersProvider =
    NotifierProvider.autoDispose<PurchaseFiltersNotifier, PurchaseFilters>(
      PurchaseFiltersNotifier.new,
    );

class PurchaseFiltersNotifier extends Notifier<PurchaseFilters> {
  String? _businessId;

  @override
  PurchaseFilters build() {
    final businessId = ref.watch(activeBusinessIdProvider);
    final kept = stateOrNull ?? PurchaseFilters.none;
    if (businessId == null) return kept;
    final switched = _businessId != null && businessId != _businessId;
    _businessId = businessId;
    return switched ? PurchaseFilters.none : kept;
  }

  void apply(PurchaseFilters filters) {
    if (filters != state) state = filters;
  }

  void remove(PurchaseFilterField field) => apply(state.without(field));

  void clear() => apply(PurchaseFilters.none);
}
