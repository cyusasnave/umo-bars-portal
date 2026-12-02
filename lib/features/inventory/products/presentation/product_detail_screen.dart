import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/inventory/products/application/product_commands.dart';
import 'package:umo_bars_portal/features/inventory/products/presentation/product_actions.dart';
import 'package:umo_bars_portal/features/inventory/products/presentation/product_detail_widgets.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/portion_sizes.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';

/// A product's details (`Routes.product(id)`), pushed from a Products row
/// with the row as `extra`; the tab bar stays with Inventory selected.
///
/// Draws the row at once, then GET /core/product/{id} (a skeleton without a
/// row). A failed reload keeps the product under an inline notice; a 404
/// says it is gone; a 403 or a business switch goes back to Products. The
/// bottom bar holds Edit (UPDATE) and New purchase (READ and CREATE on
/// purchases, stock items with opening stock) or Set opening stock
/// (CREATE); ⋯ holds the for-sale switch, Activity and Delete. After a
/// delete it pops with [ProductRemoved].
class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.id, this.seed});

  /// The product id.
  final String id;

  /// The list row it was opened from, shown until the record loads.
  final Object? seed;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  Product? _seed;
  bool _skeletonShown = false;
  bool _left = false;
  bool _popScheduled = false;
  bool _goneReported = false;
  bool _inFlow = false;

  @override
  void initState() {
    super.initState();
    final seed = widget.seed;
    if (seed is Product && seed.id == widget.id) _seed = seed;
  }

  AsyncNotifierProvider<ProductDetailNotifier, Product> get _provider =>
      productDetailProvider(widget.id);

  void _retry() => ref.invalidate(_provider);

  void _back() => Navigator.of(context).maybePop();

  /// A 403 or another business: this product can't be shown here any more.
  void _leave() {
    _left = true;
    _popWhenShown();
  }

  void _popWhenShown() {
    if (_popScheduled) return;
    // An offstage pop leaves go_router's stored branch location holding
    // these details: wait for the tab.
    if (!TickerMode.getValuesNotifier(context).value.enabled) return;
    _popScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route != null && route.isCurrent) {
        Navigator.of(context).pop();
      } else {
        _popScheduled = false;
      }
    });
  }

  void _reportGone() {
    if (_goneReported) return;
    _goneReported = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) refreshProductLists(ref);
    });
  }

  Future<void> _flow(Future<void> Function() run) async {
    if (_inFlow) return;
    _inFlow = true;
    try {
      await run();
    } finally {
      _inFlow = false;
    }
  }

  /// A full-screen form over the details; whatever it saved is read again
  /// when it closes. The guard only stops a double tap: a form that
  /// replaces itself (Edit, then Set now) never completes this push.
  void _open(String location, {Object? extra}) {
    if (_inFlow) return;
    _inFlow = true;
    final pushed = context.push<Object?>(location, extra: extra);
    WidgetsBinding.instance.addPostFrameCallback((_) => _inFlow = false);
    unawaited(
      pushed.then((_) {
        if (mounted) ref.invalidate(_provider);
      }),
    );
  }

  void _moreActions(Product product, ProductActionGates gates) => unawaited(
    _flow(() async {
      final removed = await runProductActions(context, ref, product, gates);
      if (removed == null || !mounted) return;
      if (context.canPop()) {
        context.pop(removed);
        return;
      }
      // Opened without Products under it: land there instead.
      final l10n = context.l10n;
      if (removed.deleted) {
        showUmoToast(context, l10n.deletedNameToast(removed.product.name));
      }
      context.go(Routes.products);
      productDeleted(ref);
    }),
  );

  @override
  Widget build(BuildContext context) {
    final provider = _provider;
    ref.listen(provider, (_, next) {
      if (next.hasError &&
          !next.isLoading &&
          productIssueOf(next.error) == RecordIssue.leave) {
        _leave();
      }
    });
    final value = ref.watch(provider);
    final issue = value.hasError && !value.isLoading
        ? productIssueOf(value.error)
        : null;
    final stale = value.hasError ? productIssueOf(value.error) : null;

    final onstage = TickerMode.valuesOf(context).enabled;
    if (_left || issue == RecordIssue.leave) {
      _left = true;
      if (onstage) _popWhenShown();
      return const ProductStateScaffold(child: ProductDetailSkeleton());
    }

    final l10n = context.l10n;
    if (issue == RecordIssue.notFound) {
      _reportGone();
      return ProductStateScaffold(
        child: StateCard(
          variant: StateCardVariant.compact,
          liveRegion: true,
          icon: Symbols.inventory_2_rounded,
          title: l10n.productNotFound,
          actionLabel: l10n.back,
          onAction: _back,
        ),
      );
    }

    final product = value.value ?? _seed;
    if (product == null) {
      if (issue == RecordIssue.offline || issue == RecordIssue.failed) {
        return ProductStateScaffold(
          child: ErrorStateView(
            error: value.error!,
            onRetry: _retry,
            offlineBody: l10n.productsOfflineBody,
          ),
        );
      }
      _skeletonShown = true;
      return const ProductStateScaffold(child: ProductDetailSkeleton());
    }
    return _content(
      context,
      product,
      error: stale == RecordIssue.offline || stale == RecordIssue.failed
          ? value.error
          : null,
    );
  }

  Widget _content(BuildContext context, Product p, {required Object? error}) {
    final l10n = context.l10n;
    final currency = ref.watch(currencyCodeProvider);
    final sizes = p.isPortion
        ? ref.watch(portionSizesProvider).value ?? const <PortionSize>[]
        : const <PortionSize>[];

    final canEdit = ref.watch(allowsProvider(InventoryGates.productUpdate));
    final canOpening = ref.watch(allowsProvider(InventoryGates.openingStock));
    final canPurchase = ref.watch(
      allowsCreateProvider(InventoryGates.newPurchase),
    );
    final gates = (
      forSale: canEdit == true,
      activity:
          ref.watch(allowsProvider(InventoryGates.productActivity)) == true,
      delete: ref.watch(allowsProvider(InventoryGates.productDelete)) == true,
    );

    final edit = canEdit == true
        ? UmoButton(
            label: l10n.edit,
            icon: Symbols.edit_rounded,
            kind: UmoButtonKind.secondary,
            onPressed: () => _open(Routes.productEdit(p.id)),
          )
        : null;
    final Widget? primary;
    if (!p.isStockItem) {
      primary = null;
    } else if (p.missingOpening) {
      primary = canOpening == true
          ? UmoButton(
              label: l10n.productSetOpening,
              icon: Symbols.playlist_add_rounded,
              onPressed: () => _open(Routes.openingStock(p.id), extra: p.name),
            )
          : null;
    } else {
      primary = canPurchase == true
          ? UmoButton(
              label: l10n.titleNewPurchase,
              icon: Symbols.add_shopping_cart_rounded,
              onPressed: () => _open(Routes.purchaseNewFor(productId: p.id)),
            )
          : null;
    }
    final bar = edit != null && primary != null
        ? ButtonPair(leading: edit, trailing: primary)
        : edit ?? primary;

    final blocks = productDetailBlocks(
      context,
      p,
      currency: currency,
      portionSizes: sizes,
    );

    return PushedScaffold(
      title: p.name,
      titleStyle: UmoType.detailTitle,
      subtitle: productDetailMeta(l10n, p),
      titleFooter: ProductHeaderChips(product: p),
      backLabel: l10n.productBackToProducts,
      actions: [
        if (gates.forSale || gates.activity || gates.delete)
          UmoCircleButton.compact(
            icon: Symbols.more_horiz_rounded,
            label: l10n.moreActionsA11y,
            onTap: () => _moreActions(p, gates),
          ),
      ],
      bottomBar: bar,
      children: [
        if (error != null)
          InlineNotice(
            lead: isOfflineError(error)
                ? l10n.listRefreshOfflineLead
                : l10n.listRefreshFailedLead,
            body: l10n.productRefreshStaleBody,
            actionLabel: l10n.tryAgain,
            onAction: _retry,
          ),
        for (final (i, block) in blocks.indexed)
          // Real content after the skeleton rises in, 30 ms apart.
          _skeletonShown ? FadeInRise(index: i, child: block) : block,
      ],
    );
  }
}
