import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/home/application/home_controller.dart';
import 'package:umo_bars_portal/features/home/application/out_of_stock.dart';
import 'package:umo_bars_portal/features/home/data/home_models.dart';
import 'package:umo_bars_portal/features/home/presentation/sheets/stock_row.dart';

/// The Out of stock sheet, opened from Home's out-of-stock button. It reads
/// `outOfStockProvider`: "{n} products have run out.", then the rows, paged
/// near the end. Purchase closes the sheet and pushes a new purchase for that
/// product.
Future<void> showOutOfStockSheet(BuildContext context) async {
  final router = GoRouter.of(context);
  final alert = await showUmoSheet<StockAlert>(
    context,
    title: context.l10n.homeOutOfStockTitle,
    builder: (context, controller) => _OutOfStockBody(controller: controller),
  );
  if (alert == null) return;
  router.push(
    Routes.purchaseNewFor(
      productId: alert.productId,
      productVariantId: alert.productVariantId,
    ),
  );
}

class _OutOfStockBody extends ConsumerStatefulWidget {
  const _OutOfStockBody({required this.controller});

  final ScrollController controller;

  @override
  ConsumerState<_OutOfStockBody> createState() => _OutOfStockBodyState();
}

class _OutOfStockBodyState extends ConsumerState<_OutOfStockBody> {
  /// Rows already drawn. The first page fades in with the list itself; rows
  /// of later pages fade in once, when they first appear.
  Set<String>? _shown;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(outOfStockProvider);
    final notifier = ref.read(outOfStockProvider.notifier);
    final canPurchase =
        ref.watch(allowsCreateProvider(HomeGates.purchase)) == true;
    final bottom = umoSheetBottomMargin(context);

    // A failed refresh keeps what loaded (dimmed while it reloads) and says
    // so above it; the notice hides while Try again runs.
    final refreshError = state.loading ? null : state.error;
    final notice = refreshError == null
        ? null
        : _RefreshNotice(error: refreshError, onRetry: notifier.refresh);

    if (state.showError || state.showSkeleton || state.isEmpty) {
      _shown = null;
      final Widget child;
      if (state.showError) {
        child = Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, bottom),
          child: ErrorStateView(
            error: state.error!,
            onRetry: () => notifier.refresh(),
            errorTitle: l10n.homeOutOfStockLoadFailed,
          ),
        );
      } else if (state.showSkeleton) {
        child = _Loading(withAction: canPurchase, bottom: bottom);
      } else {
        child = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (notice != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: notice,
              ),
            DimWhileLoading(
              loading: state.loading,
              child: _Empty(bottom: bottom),
            ),
          ],
        );
      }
      return SingleChildScrollView(controller: widget.controller, child: child);
    }

    final shown = _shown ??= {for (final item in state.items) item.key};
    // The count line and the notice scroll with the rows, so a tall notice
    // at large text sizes never squeezes the list. The notice is hidden
    // while loading, so only the count and rows ever dim.
    return DimWhileLoading(
      loading: state.loading,
      child: PagedList<StockAlert>(
        items: state.items,
        hasMore: state.hasMore,
        loadingMore: state.loadingMore,
        loadMoreError: state.loadMoreError,
        onLoadMore: () => notifier.loadMore(),
        controller: widget.controller,
        shrinkWrap: true,
        padding: EdgeInsets.only(bottom: bottom),
        // Kept alive so scrolling back doesn't replay the notice's fade or
        // re-create its live region.
        header: _KeepAlive(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  l10n.homeOutOfStockCount(state.total ?? state.items.length),
                  style: UmoType.metaTabular,
                ),
              ),
              if (notice != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: notice,
                ),
            ],
          ),
        ),
        itemBuilder: (context, alert, index) => _FadeInOnce(
          animate: shown.add(alert.key),
          child: StockRow(
            alert: alert,
            onPurchase: canPurchase
                ? () => Navigator.pop(context, alert)
                : null,
          ),
        ),
      ),
    );
  }
}

/// "Couldn't refresh out-of-stock products. This list may be out of date.
/// Try again", or "No internet connection." in its place when offline.
class _RefreshNotice extends StatelessWidget {
  const _RefreshNotice({required this.error, required this.onRetry});

  final Object error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FadeInRise(
      child: InlineNotice(
        lead: isOfflineError(error)
            ? l10n.homeRefreshOfflineLead
            : l10n.homeOutOfStockRefreshFailedLead,
        body: l10n.homeOutOfStockStaleBody,
        actionLabel: l10n.tryAgain,
        onAction: () => onRetry(),
      ),
    );
  }
}

class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// Wraps a row in [FadeInRise] only when it first appears; scrolling it back
/// into view later shows it at once.
class _FadeInOnce extends StatefulWidget {
  const _FadeInOnce({required this.animate, required this.child});

  final bool animate;
  final Widget child;

  @override
  State<_FadeInOnce> createState() => _FadeInOnceState();
}

class _FadeInOnceState extends State<_FadeInOnce> {
  late final bool _animate = widget.animate;

  @override
  Widget build(BuildContext context) =>
      _animate ? FadeInRise(child: widget.child) : widget.child;
}

/// The count line and four skeleton rows while page 1 loads.
class _Loading extends StatelessWidget {
  const _Loading({required this.withAction, required this.bottom});

  final bool withAction;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.homeOutOfStockLoadingA11y,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 3, 20, 11),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Skeleton(width: 180, height: 14),
                ),
              ),
              DividedRows(
                children: [
                  for (var i = 0; i < 4; i++)
                    StockRowSkeleton(withAction: withAction),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Everything was restocked between the count and the tap.
class _Empty extends StatelessWidget {
  const _Empty({required this.bottom});

  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 12),
      child: Column(
        spacing: 8,
        children: [
          const ExcludeSemantics(
            child: Icon(
              Symbols.inventory_2_rounded,
              size: 36,
              color: UmoColors.textSecondary,
            ),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              context.l10n.homeOutOfStockEmpty,
              style: UmoType.bodySemibold,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
