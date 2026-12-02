import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/filter_bar.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/features/inventory/products/application/product_commands.dart';
import 'package:umo_bars_portal/features/inventory/products/application/product_counts.dart';
import 'package:umo_bars_portal/features/inventory/products/application/products_list.dart';
import 'package:umo_bars_portal/features/inventory/products/presentation/product_actions.dart';
import 'package:umo_bars_portal/features/inventory/products/presentation/product_rows.dart';
import 'package:umo_bars_portal/features/inventory/products/presentation/product_setup_sheet.dart';
import 'package:umo_bars_portal/features/inventory/products/presentation/products_filter_sheet.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

/// Products (`Routes.products`, Canvas 4), a drill-down of the Inventory tab:
/// back to Inventory, ⋯ Product setup and + New product (CREATE), the
/// search (name or code), the quick chips with live counts, the filter
/// sheet and its applied chips, and the paged list with every state. A row
/// opens the details; a product deleted there leaves the list with a toast.
/// Search, chip, filters and scroll stay while details are pushed over it.
class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key, this.filter, this.category});

  /// The quick chip from `?filter=` ([Routes.productsFilterLow] …); null for
  /// All. Read again on every route update.
  final String? filter;

  /// `?category=` (Categories' "See products"): applied as the category
  /// filter, keeping Available for sale, then removed from the URL.
  final String? category;

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(productsSearchProvider),
  );
  late ProductsChip _chip = ProductsChip.parse(widget.filter);

  /// The query of the rows on screen: while a new one loads the old rows
  /// stay dimmed, and their empty card follows them.
  ProductsQuery? _shown;

  /// Rows fading out after a delete, then hidden until page 1 is read again.
  final _leaving = <String>{};
  final _gone = <String>{};
  bool _inFlow = false;

  @override
  void initState() {
    super.initState();
    _syncChip();
    _applyCategory();
  }

  @override
  void didUpdateWidget(ProductsScreen old) {
    super.didUpdateWidget(old);
    if (old.filter != widget.filter) {
      _chip = ProductsChip.parse(widget.filter);
      _syncChip();
    }
    if (old.category != widget.category) _applyCategory();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // Providers can't change while widgets build.
  void _syncChip() {
    final chip = _chip;
    scheduleMicrotask(() {
      if (mounted) ref.read(productsChipProvider.notifier).select(chip);
    });
  }

  void _applyCategory() {
    final category = widget.category?.trim();
    if (category == null || category.isEmpty) return;
    scheduleMicrotask(() {
      if (!mounted) return;
      final filters = ref.read(productsFiltersProvider.notifier);
      filters.apply(
        ref.read(productsFiltersProvider).copyWith(category: category),
      );
      // A one-shot signal: drop it from the URL so "See products" on the
      // same category later changes the query again.
      if (ModalRoute.of(context)?.isCurrent != true) return;
      context.replace(_location(widget.filter));
    });
  }

  static String _location(String? filter) =>
      filter == null ? Routes.products : Routes.productsOn(filter);

  Future<void> _flow(Future<void> Function() run) async {
    if (_inFlow) return;
    _inFlow = true;
    try {
      await run();
    } finally {
      _inFlow = false;
    }
  }

  void _selectChip(ProductsChip chip) {
    if (chip == _chip) return;
    setState(() => _chip = chip);
    ref.read(productsChipProvider.notifier).select(chip);
    // Replace keeps this page (and its state) whether it was pushed or
    // reached with go.
    context.replace(_location(chip.filter));
  }

  Future<void> _refresh() {
    ref.read(productCountsProvider.notifier).refresh();
    return ref.read(productsListProvider.notifier).refresh();
  }

  void _newProduct() => unawaited(context.push(Routes.productNew));

  void _openSetup() => unawaited(_flow(() => showProductSetupSheet(context)));

  void _openFilters() => unawaited(
    _flow(() async {
      final list = ref.read(productsListProvider);
      final result = await showProductsFilterSheet(
        context,
        applied: ref.read(productsFiltersProvider),
        appliedCount: list.dimmed || list.page == null ? null : list.total,
      );
      if (!mounted || result == null) return;
      ref.read(productsFiltersProvider.notifier).apply(result);
    }),
  );

  void _clearSearch() {
    _search.clear();
    ref.read(productsSearchProvider.notifier).set('');
    FocusScope.of(context).unfocus();
  }

  void _showAll() {
    _search.clear();
    ref.read(productsSearchProvider.notifier).set('');
    ref.read(productsFiltersProvider.notifier).clear();
    _selectChip(ProductsChip.all);
  }

  void _openProduct(Product product) => unawaited(
    _flow(() async {
      final result = await context.push<Object?>(
        Routes.product(product.id),
        extra: product,
      );
      if (result is! ProductRemoved || !mounted) return;
      final id = result.product.id;
      final visible = ref
          .read(productsListProvider)
          .items
          .any((p) => p.id == id && !_gone.contains(id));
      if (result.deleted) {
        showUmoToast(
          context,
          context.l10n.deletedNameToast(result.product.name),
        );
      }
      if (visible) {
        setState(() => _leaving.add(id));
      } else {
        _left(id, deleted: result.deleted);
      }
    }),
  );

  void _left(String id, {bool deleted = true}) {
    if (!mounted) return;
    setState(() {
      _leaving.remove(id);
      _gone.add(id);
    });
    if (deleted) productDeleted(ref);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous != next && (_leaving.isNotEmpty || _gone.isNotEmpty)) {
        setState(() {
          _leaving.clear();
          _gone.clear();
        });
      }
    });
    // The filter options load while Products shows, so the sheet opens at
    // its full height.
    ref.listen(productCategoriesProvider, (_, _) {});
    final l10n = context.l10n;
    final state = ref.watch(productsListProvider);
    final filters = ref.watch(productsFiltersProvider);
    final counts = productChipCounts(ref.watch(productCountsProvider), filters);
    final canCreate =
        ref.watch(allowsProvider(InventoryGates.productCreate)) == true;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return PushedScaffold.slivers(
      title: l10n.productsTitle,
      backLabel: l10n.ordersBackToInventory,
      spacing: 0,
      onRefresh: _refresh,
      actions: [
        UmoCircleButton.compact(
          icon: Symbols.more_horiz_rounded,
          label: l10n.productsSetupTitle,
          onTap: _openSetup,
        ),
        if (canCreate)
          UmoCircleButton.compact(
            icon: Symbols.add_rounded,
            label: l10n.productFormNewTitle,
            onTap: _newProduct,
          ),
      ],
      slivers: [
        // The board's gaps are 14 between drawn blocks; the search field's
        // and the applied chips' boxes reach past their drawing for 48 pt
        // targets.
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        SliverToBoxAdapter(
          child: Row(
            spacing: 4,
            children: [
              Expanded(
                child: UmoSearchField(
                  controller: _search,
                  placeholder: l10n.searchNameOrCode,
                  clearLabel: l10n.clearSearch,
                  onQuery: (q) =>
                      ref.read(productsSearchProvider.notifier).set(q),
                ),
              ),
              // The 44 pt square sits in a 48 pt box; nudged 2 pt out so it
              // ends on the 16 pt margin as drawn.
              Transform.translate(
                offset: Offset(rtl ? -2 : 2, 0),
                child: FilterButton(
                  count: filters.count,
                  onTap: _openFilters,
                  semanticLabel: filters.count > 0
                      ? l10n.filterButtonCountA11y(filters.count)
                      : l10n.filterButtonA11y,
                ),
              ),
            ],
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        SliverToBoxAdapter(
          child: ChipScroller<ProductsChip>(
            semanticLabel: l10n.productsChipGroupA11y,
            options: [
              for (final chip in ProductsChip.values)
                (value: chip, label: chip.label(l10n), icon: null),
            ],
            value: _chip,
            onChanged: _selectChip,
            counts: counts,
            semanticLabelOf: (option, count) => count == null
                ? option.label
                : l10n.productsChipCountA11y(option.label, count),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        SliverToBoxAdapter(
          child: AppliedFilterChips(
            padding: const EdgeInsets.only(bottom: 6),
            clearAllLabel: l10n.clearAll,
            onClearAll: () =>
                ref.read(productsFiltersProvider.notifier).clear(),
            filters: [
              for (final field in filters.applied)
                AppliedFilter(
                  label: filters.chipLabel(l10n, field),
                  semanticLabel: l10n.removeFilterA11y(
                    filters.chipLabel(l10n, field),
                  ),
                  onRemove: () =>
                      ref.read(productsFiltersProvider.notifier).remove(field),
                ),
            ],
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 4)),
        SliverMainAxisGroup(slivers: _body(state, canCreate: canCreate)),
      ],
    );
  }

  List<Widget> _body(
    PagedState<Product, ProductsQuery> state, {
    required bool canCreate,
  }) {
    if (!state.allowed) return const [];
    final l10n = context.l10n;
    final notifier = ref.read(productsListProvider.notifier);
    void retry() => unawaited(_refresh());

    if (state.showSkeleton) {
      return [
        SliverToBoxAdapter(
          child: ListSkeleton(label: l10n.productsLoadingA11y, rows: 6),
        ),
      ];
    }
    if (state.showError) {
      return [
        SliverToBoxAdapter(
          child: _FadeIn(
            key: ValueKey(('error', state.offline)),
            child: ErrorStateView(
              error: state.error!,
              onRetry: retry,
              offlineBody: l10n.productsOfflineBody,
              errorTitle: l10n.productsErrorTitle,
            ),
          ),
        ),
      ];
    }

    if (!state.dimmed) _shown = state.query;
    final shown = _shown ?? state.query;
    final currency = ref.watch(currencyCodeProvider);
    final businessId = ref.watch(activeBusinessIdProvider);
    final page = state.page!;
    final items = [
      for (final p in page.items)
        if (!_gone.contains(p.id)) p,
    ];

    final slivers = <Widget>[
      if (state.refreshError != null)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _FadeIn(
              child: InlineNotice(
                lead: isOfflineError(state.refreshError)
                    ? l10n.listRefreshOfflineLead
                    : l10n.listRefreshFailedLead,
                body: l10n.listRefreshStaleBody,
                actionLabel: l10n.tryAgain,
                onAction: retry,
              ),
            ),
          ),
        ),
    ];

    if (items.isEmpty && !page.hasMore) {
      slivers.add(
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: _emptyCard(shown, canCreate: canCreate),
          ),
        ),
      );
      return slivers;
    }

    slivers.add(
      PagedCardSliver<Product>(
        key: ValueKey(('rows', businessId)),
        page: PagedItems(
          items: items,
          nextPage: page.nextPage,
          hasMore: page.hasMore,
          total: page.total,
          loadingMore: page.loadingMore,
          loadMoreError: page.loadMoreError,
        ),
        dimmed: state.dimmed,
        onLoadMore: () => unawaited(notifier.loadMore()),
        onRetry: () => unawaited(notifier.retryMore()),
        itemBuilder: (context, product, _) => ProductRow(
          key: ValueKey(product.id),
          product: product,
          currency: currency,
          onTap: () => _openProduct(product),
          leaving: _leaving.contains(product.id),
          onLeft: () => _left(product.id),
        ),
      ),
    );
    return slivers;
  }

  /// Empty precedence: the search, then the chip or filters, then the
  /// business has no products at all.
  Widget _emptyCard(ProductsQuery shown, {required bool canCreate}) {
    final l10n = context.l10n;
    if (shown.search.isNotEmpty) {
      return _FadeIn(
        key: ValueKey(('search', shown.search)),
        child: StateCard(
          variant: StateCardVariant.list,
          liveRegion: true,
          icon: Symbols.search_off_rounded,
          title: l10n.productsNoMatchTitle(shown.search),
          body: l10n.productsSearchHint,
          actionLabel: l10n.clearSearch,
          onAction: _clearSearch,
        ),
      );
    }
    if (!shown.isPlain) {
      return _FadeIn(
        key: const ValueKey('view'),
        child: StateCard(
          variant: StateCardVariant.list,
          liveRegion: true,
          icon: Symbols.search_off_rounded,
          title: l10n.productsViewEmptyTitle,
          body: l10n.productsViewEmptyBody,
          actionLabel: l10n.productsShowAll,
          onAction: _showAll,
        ),
      );
    }
    return _FadeIn(
      key: const ValueKey('empty'),
      child: StateCard(
        variant: StateCardVariant.list,
        liveRegion: true,
        icon: Symbols.inventory_2_rounded,
        title: l10n.productsEmptyTitle,
        body: l10n.productsEmptyBody,
        actionKind: StateCardAction.primary,
        actionIcon: Symbols.add_rounded,
        actionLabel: canCreate ? l10n.productsAddProduct : null,
        onAction: canCreate ? _newProduct : null,
      ),
    );
  }
}

/// State cards fade in over 150 ms; at once under Reduce Motion. Key it by
/// what it shows so a new card fades in again.
class _FadeIn extends StatelessWidget {
  const _FadeIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (UmoMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: UmoMotion.select,
      curve: UmoMotion.ease,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: child,
    );
  }
}
