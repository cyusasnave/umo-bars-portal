import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/figures.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/orders/application/sale_detail.dart';
import 'package:umo_bars_portal/features/orders/application/sales_filters.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';
import 'package:umo_bars_portal/features/orders/domain/order_labels.dart';
import 'package:umo_bars_portal/features/orders/presentation/receipt/receipt_sheet.dart';
import 'package:umo_bars_portal/features/orders/presentation/sale/sale_widgets.dart';

/// A closed sale (`/inventory/orders/sales/:id`, `Routes.orderSale(id)`),
/// pushed from a Closed row with the row as `extra`:
/// `context.push(Routes.orderSale(sale.id), extra: sale)`. The tab bar stays
/// (owner decision 4) and the Receipt bar sits just above it. Read-only: no
/// edit, no delete, no Receive payment (owner decision 1).
///
/// Draws the row at once and replaces it with GET /core/voucher/{id}, or
/// shows a skeleton without one. A failed reload keeps the sale under an
/// inline notice; a 404 says the sale is gone; a 403 or a business switch
/// goes back to Orders.
class SaleScreen extends ConsumerStatefulWidget {
  const SaleScreen({super.key, required this.id, this.seed});

  /// The voucher id (`GET /core/voucher/{id}`).
  final String id;

  /// The route's `extra`: the Closed row to draw at once, or null (no row,
  /// or a category filter trimmed it). Untyped, since the router passes
  /// `extra` through as is.
  final Object? seed;

  @override
  ConsumerState<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends ConsumerState<SaleScreen> {
  Sale? _seed;
  bool _skeletonShown = false;
  bool _left = false;
  bool _popScheduled = false;

  @override
  void initState() {
    super.initState();
    final seed = widget.seed;
    // Under a category filter the row carries only that category's items
    // and amounts (critic 13): wait for the whole sale instead.
    final trimmed = ref.read(salesFiltersProvider).category != null;
    if (seed is Sale && seed.id == widget.id && !trimmed) _seed = seed;
  }

  void _retry() => ref.invalidate(saleDetailProvider(widget.id));

  void _back() => Navigator.of(context).maybePop();

  /// A 403 or another business: this sale can't be shown here any more.
  void _leave() {
    _left = true;
    _popWhenShown();
  }

  void _popWhenShown() {
    if (_popScheduled) return;
    // An offstage pop leaves go_router's stored branch location holding this
    // sale, so it would come back on the next push: wait for the tab.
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

  @override
  Widget build(BuildContext context) {
    final provider = saleDetailProvider(widget.id);
    ref.listen(provider, (_, next) {
      if (next.hasError &&
          !next.isLoading &&
          saleIssueOf(next.error) == SaleIssue.leave) {
        _leave();
      }
    });
    final value = ref.watch(provider);
    final issue = value.hasError && !value.isLoading
        ? saleIssueOf(value.error)
        : null;
    // Kept while Try again runs, so the notice stays over the dimmed sale.
    final stale = value.hasError ? saleIssueOf(value.error) : null;

    // Rebuilds when the Inventory tab comes back, even with `watch` paused.
    final onstage = TickerMode.valuesOf(context).enabled;
    if (_left || issue == SaleIssue.leave) {
      _left = true;
      if (onstage) _popWhenShown();
      return const SaleStateScaffold(child: SaleSkeleton());
    }

    final sale = value.value ?? _seed;

    if (issue == SaleIssue.notFound) {
      return SaleStateScaffold(
        child: StateCard(
          variant: StateCardVariant.compact,
          liveRegion: true,
          icon: Symbols.receipt_long_rounded,
          title: context.l10n.saleNotFound,
          actionLabel: context.l10n.back,
          onAction: _back,
        ),
      );
    }
    if (sale == null) {
      if (issue == SaleIssue.offline || issue == SaleIssue.failed) {
        return SaleStateScaffold(
          child: ErrorStateView(
            error: value.error!,
            onRetry: _retry,
            offlineBody: context.l10n.ordersOfflineBody,
          ),
        );
      }
      _skeletonShown = true;
      return const SaleStateScaffold(child: SaleSkeleton());
    }
    return _content(
      context,
      sale,
      error: stale == SaleIssue.offline || stale == SaleIssue.failed
          ? value.error
          : null,
      reloading: value.isLoading && (value.hasValue || value.hasError),
    );
  }

  Widget _content(
    BuildContext context,
    Sale sale, {
    required Object? error,
    required bool reloading,
  }) {
    final l10n = context.l10n;
    final currency = ref.watch(currencyCodeProvider);
    final today = ref.watch(businessDateProvider);
    final format = UmoDateFormat.of(context, currentYear: today?.year);
    final day = sale.date ?? sale.createdOn;
    final unpaid = unpaidOf(sale);
    final details = saleDetailRows(l10n, sale, currency: currency);

    final blocks = <Widget>[
      TotalCard(
        label: l10n.saleTotal,
        amount: sale.amount,
        currency: currency,
        chips: [
          for (final chip in saleChips(sale)) orderStatusChip(l10n, chip),
        ],
        alert: unpaid > 0
            ? l10n.saleStillToPay(formatMoney(unpaid, currency: currency))
            : null,
      ),
      if (details.isNotEmpty)
        DetailSection(
          title: l10n.saleDetails,
          child: DetailCard(children: details),
        ),
      SaleItemsSection(sale: sale, currency: currency),
    ];

    return PushedScaffold(
      title: l10n.saleTitle(sale.no),
      subtitle: day == null
          ? null
          : format.dayLabelWithTime(
              day,
              at: sale.createdOn,
              // Until T is known, no day is called Today or Yesterday.
              today: today ?? DateTime(0),
            ),
      subtitleGap: 4,
      backLabel: l10n.saleBackToOrders,
      bottomBar: UmoButton(
        label: l10n.saleReceipt,
        icon: Symbols.receipt_long_rounded,
        kind: UmoButtonKind.secondary,
        onPressed: () => showReceiptSheet(context, sale: sale),
      ),
      children: [
        if (error != null)
          InlineNotice(
            lead: isOfflineError(error)
                ? l10n.listRefreshOfflineLead
                : l10n.listRefreshFailedLead,
            body: l10n.saleRefreshStaleBody,
            actionLabel: l10n.tryAgain,
            onAction: _retry,
          ),
        DimWhileLoading(
          loading: reloading,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UmoSpace.pushedBlock,
            children: [
              for (final (i, block) in blocks.indexed)
                // Real content after the skeleton rises in, 30 ms apart.
                _skeletonShown ? FadeInRise(index: i, child: block) : block,
            ],
          ),
        ),
      ],
    );
  }
}
