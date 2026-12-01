import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/orders/domain/order_labels.dart';

/// The Closed filter groups, in the sheet's order (also the chips' order).
enum SalesFilterField {
  category,
  server,
  paymentMode,
  soldOnCredit,
  creditStatus,
  product,
}

/// The credit payment status options, as the portal offers them (owner
/// decision 2). The API matches by "contains", so Paid also returns the
/// other two; accepted for portal parity.
enum CreditPaymentStatus {
  paid('Paid'),
  partiallyPaid('Partially Paid'),
  unpaid('Unpaid');

  const CreditPaymentStatus(this.wire);

  /// The `creditPaymentStatus` value sent.
  final String wire;

  String label(AppLocalizations l10n) => switch (this) {
    paid => l10n.salePaid,
    partiallyPaid => l10n.salePartiallyPaid,
    unpaid => l10n.saleUnpaid,
  };
}

const Object _keep = Object();

/// The Closed tab's filters: one value per group, sent as single query
/// values (`category`, `seller`, `paymentMode`, `isCreditSale`,
/// `creditPaymentStatus`, `product`).
@immutable
class SalesFilters {
  const SalesFilters({
    this.category,
    this.server,
    this.paymentMode,
    this.soldOnCredit,
    this.creditStatus,
    this.product,
  });

  static const none = SalesFilters();

  /// A product category name.
  final String? category;

  /// A server's full name ("First Last", else the username).
  final String? server;

  /// A sales account's ledger name.
  final String? paymentMode;

  /// Sold on credit: Yes (true) or No (false).
  final bool? soldOnCredit;
  final CreditPaymentStatus? creditStatus;

  /// A variant's name for a product with variants, else the product's.
  final String? product;

  /// The applied groups, in the sheet's order.
  List<SalesFilterField> get applied => [
    if (_set(category)) SalesFilterField.category,
    if (_set(server)) SalesFilterField.server,
    if (_set(paymentMode)) SalesFilterField.paymentMode,
    if (soldOnCredit != null) SalesFilterField.soldOnCredit,
    if (creditStatus != null) SalesFilterField.creditStatus,
    if (_set(product)) SalesFilterField.product,
  ];

  /// The filter button's badge.
  int get count => applied.length;
  bool get isEmpty => count == 0;

  static bool _set(String? value) => value != null && value.trim().isNotEmpty;

  /// Pass a value to set it, null to clear it; leave a group out to keep it.
  SalesFilters copyWith({
    Object? category = _keep,
    Object? server = _keep,
    Object? paymentMode = _keep,
    Object? soldOnCredit = _keep,
    Object? creditStatus = _keep,
    Object? product = _keep,
  }) => SalesFilters(
    category: identical(category, _keep) ? this.category : category as String?,
    server: identical(server, _keep) ? this.server : server as String?,
    paymentMode: identical(paymentMode, _keep)
        ? this.paymentMode
        : paymentMode as String?,
    soldOnCredit: identical(soldOnCredit, _keep)
        ? this.soldOnCredit
        : soldOnCredit as bool?,
    creditStatus: identical(creditStatus, _keep)
        ? this.creditStatus
        : creditStatus as CreditPaymentStatus?,
    product: identical(product, _keep) ? this.product : product as String?,
  );

  /// These filters with [field] cleared (a chip's x).
  SalesFilters without(SalesFilterField field) => switch (field) {
    SalesFilterField.category => copyWith(category: null),
    SalesFilterField.server => copyWith(server: null),
    SalesFilterField.paymentMode => copyWith(paymentMode: null),
    SalesFilterField.soldOnCredit => copyWith(soldOnCredit: null),
    SalesFilterField.creditStatus => copyWith(creditStatus: null),
    SalesFilterField.product => copyWith(product: null),
  };

  /// `ListParams.filters` for GET /core/voucher/sales.
  Map<String, Object?> toQuery() => {
    if (_set(category)) 'category': category!.trim(),
    if (_set(server)) 'seller': server!.trim(),
    if (_set(paymentMode)) 'paymentMode': paymentMode!.trim(),
    'isCreditSale': ?soldOnCredit,
    'creditPaymentStatus': ?creditStatus?.wire,
    if (_set(product)) 'product': product!.trim(),
  };

  /// An applied chip's text: the category and status alone, "Server: Jean"
  /// (first name), "Payment mode: MoMo", "Sold on credit: Yes",
  /// "Product: Primus 72 cl". Null when [field] isn't set.
  String? chipLabel(AppLocalizations l10n, SalesFilterField field) {
    if (!applied.contains(field)) return null;
    return switch (field) {
      SalesFilterField.category => category!.trim(),
      SalesFilterField.server => l10n.ordersChipServer(
        firstName(server) ?? server!.trim(),
      ),
      SalesFilterField.paymentMode => l10n.ordersChipPaymentMode(
        paymentMode!.trim(),
      ),
      SalesFilterField.soldOnCredit =>
        soldOnCredit!
            ? l10n.ordersChipSoldOnCreditYes
            : l10n.ordersChipSoldOnCreditNo,
      SalesFilterField.creditStatus => creditStatus!.label(l10n),
      SalesFilterField.product => l10n.ordersChipProduct(product!.trim()),
    };
  }

  /// The applied chips, in the sheet's order.
  List<({SalesFilterField field, String label})> chips(
    AppLocalizations l10n,
  ) => [
    for (final field in applied) (field: field, label: chipLabel(l10n, field)!),
  ];

  @override
  bool operator ==(Object other) =>
      other is SalesFilters &&
      other.category == category &&
      other.server == server &&
      other.paymentMode == paymentMode &&
      other.soldOnCredit == soldOnCredit &&
      other.creditStatus == creditStatus &&
      other.product == product;

  @override
  int get hashCode => Object.hash(
    category,
    server,
    paymentMode,
    soldOnCredit,
    creditStatus,
    product,
  );
}

/// The Closed tab's applied filters, kept while Orders is open (also while
/// you visit Open or Paid) and dropped when it closes. A switch to another
/// business clears them (its servers and categories differ).
///
/// ```dart
/// ref.read(salesFiltersProvider.notifier).apply(filters); // Show N sales
/// ref.read(salesFiltersProvider.notifier).remove(field);  // a chip's x
/// ref.read(salesFiltersProvider.notifier).clear();        // Clear all
/// ```
final salesFiltersProvider =
    NotifierProvider.autoDispose<SalesFiltersNotifier, SalesFilters>(
      SalesFiltersNotifier.new,
    );

class SalesFiltersNotifier extends Notifier<SalesFilters> {
  String? _businessId;

  @override
  SalesFilters build() {
    final businessId = ref.watch(activeBusinessIdProvider);
    final kept = stateOrNull ?? SalesFilters.none;
    if (businessId == null) return kept;
    final switched = _businessId != null && businessId != _businessId;
    _businessId = businessId;
    return switched ? SalesFilters.none : kept;
  }

  void apply(SalesFilters filters) {
    if (filters != state) state = filters;
  }

  void remove(SalesFilterField field) => apply(state.without(field));

  void clear() => apply(SalesFilters.none);
}
