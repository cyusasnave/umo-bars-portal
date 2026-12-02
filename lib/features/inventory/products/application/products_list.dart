import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/inventory/products/data/products_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

/// Rows per page (M3 convention).
const kProductsPageSize = 20;

/// Products' quick chips, in the board's order.
enum ProductsChip {
  all(null),
  low(Routes.productsFilterLow),
  out(Routes.productsFilterOut),
  notForSale(Routes.productsFilterNotForSale),
  noOpening(Routes.productsFilterNoOpening);

  const ProductsChip(this.filter);

  /// The route's `?filter=` value; null for All.
  final String? filter;

  /// `?filter=`: All when missing or unknown.
  static ProductsChip parse(String? value) {
    final v = value?.trim();
    for (final chip in values) {
      if (chip.filter != null && chip.filter == v) return chip;
    }
    return all;
  }

  String label(AppLocalizations l10n) => switch (this) {
    all => l10n.productsChipAll,
    low => l10n.productsChipLow,
    out => l10n.productsChipOut,
    notForSale => l10n.productsChipNotForSale,
    noOpening => l10n.productsChipNoOpening,
  };

  /// The portal's own filters, nothing added (owner answer 3: Out of stock
  /// also lists made-to-order items, promotions and never-stocked products,
  /// as the portal does).
  Map<String, Object?> get query => switch (this) {
    all => const {},
    low => const {'stockCapacity': 'LOW_STOCK'},
    out => const {'stockCapacity': 'OUT_OF_STOCK'},
    notForSale => const {'isAvailableForSale': false},
    noOpening => const {'missingOpeningStock': true},
  };
}

/// The filter sheet's groups, in the sheet's order (also the chips').
enum ProductsFilterField { category, forSale }

const Object _keep = Object();

/// The filter sheet's values: a category NAME and Available for sale.
@immutable
class ProductsFilters {
  const ProductsFilters({this.category, this.forSale});

  static const none = ProductsFilters();

  final String? category;
  final bool? forSale;

  List<ProductsFilterField> get applied => [
    if (category != null && category!.trim().isNotEmpty)
      ProductsFilterField.category,
    if (forSale != null) ProductsFilterField.forSale,
  ];

  /// The filter button's badge (the quick chip doesn't count).
  int get count => applied.length;
  bool get isEmpty => count == 0;

  ProductsFilters copyWith({
    Object? category = _keep,
    Object? forSale = _keep,
  }) => ProductsFilters(
    category: identical(category, _keep) ? this.category : category as String?,
    forSale: identical(forSale, _keep) ? this.forSale : forSale as bool?,
  );

  ProductsFilters without(ProductsFilterField field) => switch (field) {
    ProductsFilterField.category => copyWith(category: null),
    ProductsFilterField.forSale => copyWith(forSale: null),
  };

  Map<String, Object?> get query => {
    if (applied.contains(ProductsFilterField.category))
      'category': category!.trim(),
    'isAvailableForSale': ?forSale,
  };

  String chipLabel(AppLocalizations l10n, ProductsFilterField field) =>
      switch (field) {
        ProductsFilterField.category => category!.trim(),
        ProductsFilterField.forSale =>
          forSale! ? l10n.productsForSale : l10n.productsChipNotForSale,
      };

  @override
  bool operator ==(Object other) =>
      other is ProductsFilters &&
      other.category == category &&
      other.forSale == forSale;

  @override
  int get hashCode => Object.hash(category, forSale);
}

/// What the list shows. Value equality, as [PagedController] needs.
@immutable
class ProductsQuery {
  const ProductsQuery({
    this.search = '',
    this.chip = ProductsChip.all,
    this.filters = ProductsFilters.none,
  });

  final String search;
  final ProductsChip chip;
  final ProductsFilters filters;

  ProductsQuery copyWith({
    String? search,
    ProductsChip? chip,
    ProductsFilters? filters,
  }) => ProductsQuery(
    search: search ?? this.search,
    chip: chip ?? this.chip,
    filters: filters ?? this.filters,
  );

  /// "Available for sale: Yes" with the Not for sale chip: both write
  /// `isAvailableForSale`, so nothing can match and no call is made.
  bool get impossible =>
      chip == ProductsChip.notForSale && filters.forSale == true;

  /// True when nothing narrows the list (the "No products yet" card).
  bool get isPlain =>
      search.isEmpty && chip == ProductsChip.all && filters.isEmpty;

  ListParams params({int page = 1, int size = kProductsPageSize}) => ListParams(
    page: page,
    size: size,
    search: search,
    filters: {...filters.query, ...chip.query},
  );

  @override
  bool operator ==(Object other) =>
      other is ProductsQuery &&
      other.search == search &&
      other.chip == chip &&
      other.filters == filters;

  @override
  int get hashCode => Object.hash(search, chip, filters);
}

/// The trimmed search, set 300 ms after typing stops. Dropped when Products
/// closes.
final productsSearchProvider =
    NotifierProvider.autoDispose<ProductsSearch, String>(ProductsSearch.new);

class ProductsSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String text) {
    final trimmed = text.trim();
    if (trimmed != state) state = trimmed;
  }
}

/// The selected quick chip. The screen sets it from `?filter=` on every
/// route update.
final productsChipProvider =
    NotifierProvider.autoDispose<ProductsChipNotifier, ProductsChip>(
      ProductsChipNotifier.new,
    );

class ProductsChipNotifier extends Notifier<ProductsChip> {
  @override
  ProductsChip build() => ProductsChip.all;

  void select(ProductsChip chip) {
    if (chip != state) state = chip;
  }
}

/// The applied filter sheet values; a business switch clears them (its
/// categories differ).
final productsFiltersProvider =
    NotifierProvider.autoDispose<ProductsFiltersNotifier, ProductsFilters>(
      ProductsFiltersNotifier.new,
    );

class ProductsFiltersNotifier extends Notifier<ProductsFilters> {
  String? _businessId;

  @override
  ProductsFilters build() {
    final businessId = ref.watch(activeBusinessIdProvider);
    final kept = stateOrNull ?? ProductsFilters.none;
    if (businessId == null) return kept;
    final switched = _businessId != null && businessId != _businessId;
    _businessId = businessId;
    return switched ? ProductsFilters.none : kept;
  }

  void apply(ProductsFilters filters) {
    if (filters != state) state = filters;
  }

  void remove(ProductsFilterField field) => apply(state.without(field));

  void clear() => apply(ProductsFilters.none);
}

/// Products' rows, 20 a page, newest first, for the active business and
/// READ on /inventory/products. A search, chip or filter change keeps the
/// rows dimmed until page 1 lands. Any `inventoryChanged(products)` bump
/// (a for-sale change, a delete, a save elsewhere) reads page 1 again
/// quietly, rows at full strength.
final productsListProvider =
    NotifierProvider.autoDispose<
      ProductsListController,
      PagedState<Product, ProductsQuery>
    >(ProductsListController.new);

class ProductsListController extends PagedController<Product, ProductsQuery> {
  @override
  ProductsQuery get initialQuery => const ProductsQuery();

  @override
  Gate? get gate => InventoryGates.products;

  @override
  ProductsQuery watchQuery(ProductsQuery query) {
    ref.listen(
      inventoryChangedProvider(InventoryTopic.products),
      (_, _) => refresh(),
    );
    return ProductsQuery(
      search: ref.watch(productsSearchProvider),
      chip: ref.watch(productsChipProvider),
      filters: ref.watch(productsFiltersProvider),
    );
  }

  @override
  Future<Paged<Product>> fetch(
    ProductsQuery query,
    int page,
    CancelToken cancelToken,
  ) async {
    if (query.impossible) {
      return const Paged(
        items: [],
        pagination: Pagination(
          pageNumber: 1,
          pageSize: kProductsPageSize,
          totalPages: 0,
          totalElements: 0,
          last: true,
        ),
      );
    }
    return ref
        .read(productsRepositoryProvider)
        .page(query.params(page: page), cancelToken: cancelToken);
  }

  @override
  Object? idOf(Product item) => item.id.isEmpty ? null : item.id;

  /// The filter sheet's live "Show N products": [draft] with the current
  /// chip and search (size=1).
  Future<int> count(ProductsFilters draft, CancelToken cancelToken) async {
    final q = query.copyWith(filters: draft);
    if (q.impossible) return 0;
    return ref
        .read(productsRepositoryProvider)
        .count(q.params(size: 1), cancelToken: cancelToken);
  }
}
