import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/export/export_button.dart';
import 'package:umo_bars_portal/core/finance/finance_changed.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/filter_bar.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_models.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';
import 'package:umo_bars_portal/features/finance/vouchers/application/voucher_commands.dart';
import 'package:umo_bars_portal/features/finance/vouchers/application/voucher_counts.dart';
import 'package:umo_bars_portal/features/finance/vouchers/application/voucher_filters.dart';
import 'package:umo_bars_portal/features/finance/vouchers/application/voucher_lists.dart';
import 'package:umo_bars_portal/features/finance/vouchers/application/vouchers_export.dart';
import 'package:umo_bars_portal/features/finance/vouchers/presentation/voucher_filter_sheet.dart';
import 'package:umo_bars_portal/features/finance/vouchers/presentation/voucher_list_states.dart';
import 'package:umo_bars_portal/features/finance/vouchers/presentation/voucher_rows.dart';

/// Payments made, Payments received or Money transfers ([VoucherKind.route]),
/// pushed in the Finance branch with the tab bar kept (Canvas 5 Vouchers,
/// ListMade, ListTransfers).
///
/// - Bar: back to Finance; + (READ + CREATE) opens the full-screen form.
/// - The period (All by default, owner 2/12) with Export (EXPORT, rows
///   only), the search with the filter button and applied chips.
/// - The rows, newest saved first, 20 a page, and the count line. A row
///   opens the details with itself as the seed; a deleted one fades and
///   closes, a new one washes blue for 1.2 s.
/// - States: skeleton; "No payments made yet" only when the kind has none
///   at all; "No results for “x”" with Clear search; "Nothing in this
///   period" with Show all; offline and error with Try again.
///
/// Period, search, filters and scroll stay while a voucher is pushed over
/// it; the list reloads after `financeChanged(kind.topic)`.
class VoucherListScreen extends ConsumerStatefulWidget {
  const VoucherListScreen({super.key, required this.kind});

  final VoucherKind kind;

  @override
  ConsumerState<VoucherListScreen> createState() => _VoucherListScreenState();
}

class _VoucherListScreenState extends ConsumerState<VoucherListScreen> {
  static const _freshFor = Duration(milliseconds: 1400);

  final _search = TextEditingController();
  final _leaving = <String>{};
  final _gone = <String>{};
  final _fresh = <String>{};
  Timer? _freshTimer;
  bool _inFlow = false;

  /// The ids on screen when a write was announced; the rows page 1 brings
  /// back that weren't among them are new.
  Set<String>? _before;
  bool _beforeSawLoading = false;

  /// This screen's own delete bump: page 1 then brings up rows from page 2,
  /// which aren't new.
  bool _deleting = false;

  /// The query of the rows on screen: the empty card follows the rows while
  /// a new query loads.
  VoucherQuery? _shown;

  VoucherKind get kind => widget.kind;

  @override
  void dispose() {
    _search.dispose();
    _freshTimer?.cancel();
    super.dispose();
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

  /// Pull to refresh: page 1 and the count again; a failure keeps the rows
  /// and says so in a toast.
  Future<void> _refresh() async {
    ref.invalidate(voucherTotalProvider(kind));
    final notifier = ref.read(voucherListProvider(kind).notifier);
    await notifier.refresh();
    if (!mounted) return;
    final state = ref.read(voucherListProvider(kind));
    if (state.page != null && state.error != null && !state.dimmed) {
      final l10n = context.l10n;
      showUmoToast(
        context,
        state.offline
            ? l10n.listRefreshOfflineLead
            : l10n.listRefreshFailedLead,
        error: true,
      );
    }
  }

  /// The period sheet: Today, Yesterday, This week, This month, All and a
  /// custom range. Closes on a business switch; a pick made for the old
  /// business is dropped.
  Future<void> _pickPeriod() async {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    final provider = screenPeriodProvider(kind.period);
    final businessId = ref.read(activeBusinessIdProvider);
    final navigator = Navigator.of(context, rootNavigator: true);
    final current = ref.read(provider);
    var open = true;
    final switched = ref.listenManual(activeBusinessIdProvider, (prev, next) {
      if (open && prev != next) {
        open = false;
        unawaited(navigator.maybePop());
      }
    });
    final Period? picked;
    try {
      picked = await showDatePickerSheet(
        context,
        current: current,
        today: today,
        presets: FinancePeriods.presets,
      );
    } finally {
      open = false;
      switched.close();
    }
    if (!mounted || picked == null || picked == current) return;
    if (ref.read(activeBusinessIdProvider) != businessId) return;
    ref.read(provider.notifier).select(picked);
    _scrollToTop();
  }

  /// "Show all": period All and no filters.
  void _showAll() {
    final today = ref.read(businessDateProvider);
    if (today != null) {
      ref
          .read(screenPeriodProvider(kind.period).notifier)
          .select(Period.preset(PeriodPreset.all, today));
    }
    ref.read(voucherFiltersProvider(kind).notifier).clear();
    _scrollToTop();
  }

  void _scrollToTop() {
    final controller = PrimaryScrollController.maybeOf(context);
    if (controller == null) return;
    final reduced = UmoMotion.reduced(context);
    for (final position in controller.positions.toList()) {
      if (!position.hasPixels || position.pixels <= position.minScrollExtent) {
        continue;
      }
      if (reduced) {
        position.jumpTo(position.minScrollExtent);
      } else {
        unawaited(
          position.animateTo(
            position.minScrollExtent,
            duration: UmoMotion.push,
            curve: UmoMotion.ease,
          ),
        );
      }
    }
  }

  void _onSearch(String query) =>
      ref.read(voucherSearchProvider(kind).notifier).set(query);

  void _clearSearch() {
    _search.clear();
    _onSearch('');
    FocusScope.of(context).unfocus();
  }

  Future<void> _openFilters() => _flow(() async {
    final list = ref.read(voucherListProvider(kind));
    final result = await showVoucherFilterSheet(
      context,
      kind: kind,
      applied: ref.read(voucherFiltersProvider(kind)),
      appliedCount: list.dimmed || list.page == null ? null : list.total,
    );
    if (!mounted || result == null) return;
    ref.read(voucherFiltersProvider(kind).notifier).apply(result);
  });

  void _openVoucher(Voucher voucher) => unawaited(
    _flow(() async {
      final result = await context.push<Object?>(
        Routes.voucher(kind, voucher.id),
        extra: voucher,
      );
      if (result is! VoucherRemoved || !mounted) return;
      result.claimed = true;
      unawaited(_voucherRemoved(result));
    }),
  );

  /// A deleted voucher's row fades and closes in 250 ms; the list, count
  /// and balances reload once it has closed and the details are gone.
  Future<void> _voucherRemoved(VoucherRemoved result) async {
    final id = result.id;
    final container = ProviderScope.containerOf(context, listen: false);
    final visible =
        !_gone.contains(id) &&
        ref.read(voucherListProvider(kind)).items.any((v) => v.id == id);
    if (visible) setState(() => _leaving.add(id));
    await Future.wait([
      result.gone,
      if (visible && !UmoMotion.reduced(context))
        Future<void>.delayed(UmoMotion.close),
    ]);
    if (mounted) {
      setState(() {
        _leaving.remove(id);
        _gone.add(id);
      });
    }
    _deleting = true;
    try {
      voucherDeletedIn(container, result.kind);
    } finally {
      _deleting = false;
    }
    _before = null;
  }

  /// A write was announced: remember what is on screen, so the rows the
  /// reload brings that weren't there wash blue.
  void _armFresh() {
    _before = {for (final v in ref.read(voucherListProvider(kind)).items) v.id};
    _beforeSawLoading = false;
  }

  void _onList(
    PagedState<Voucher, VoucherQuery>? previous,
    PagedState<Voucher, VoucherQuery> next,
  ) {
    final before = _before;
    if (before == null) return;
    if (next.loading) {
      _beforeSawLoading = true;
      return;
    }
    if (!_beforeSawLoading) return;
    _before = null;
    final page = next.page;
    if (page == null || next.dimmed || next.error != null) return;
    final added = {
      for (final v in page.items)
        if (v.id.isNotEmpty && !before.contains(v.id)) v.id,
    };
    if (added.isEmpty) return;
    setState(() => _fresh.addAll(added));
    _freshTimer?.cancel();
    _freshTimer = Timer(_freshFor, () {
      if (mounted) setState(_fresh.clear);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous == next) return;
      _before = null;
      if (_leaving.isEmpty && _gone.isEmpty && _fresh.isEmpty) return;
      setState(() {
        _leaving.clear();
        _gone.clear();
        _fresh.clear();
      });
    });
    ref.listen(financeChangedProvider(kind.topic), (previous, next) {
      if (previous != next && !_deleting) _armFresh();
    });
    ref.listen(voucherListProvider(kind), _onList);
    // The filter's chips load while the list shows, so the sheet opens at
    // its full height.
    ref.listen(ledgerAccountsProvider, (_, _) {});

    final l10n = context.l10n;
    final canCreate = ref.watch(allowsCreateProvider(kind.createGates)) == true;
    final canExport = ref.watch(allowsProvider(kind.gates.export)) == true;
    final body = _body(canCreate: canCreate);

    return PushedScaffold.slivers(
      title: kind.listTitle(l10n),
      backLabel: l10n.backTo(l10n.tabFinance),
      // Blocks are 14 apart on the board, the period row with −6 margins;
      // the period's, search's and chips' boxes reach past their drawings
      // (see _Header).
      spacing: 6,
      onRefresh: _refresh,
      actions: [
        if (canCreate)
          UmoCircleButton.compact(
            icon: Symbols.add_rounded,
            label: kind.newA11y(l10n),
            onTap: () => unawaited(context.push(Routes.voucherNew(kind))),
          ),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: _Header(
            kind: kind,
            onPeriod: () => unawaited(_pickPeriod()),
            onExport: canExport && body.hasRows
                ? (button) => unawaited(exportVouchers(button, ref, kind))
                : null,
            searchController: _search,
            onSearch: _onSearch,
            onFilter: () => unawaited(_openFilters()),
          ),
        ),
        SliverMainAxisGroup(slivers: body.slivers),
      ],
    );
  }

  ({List<Widget> slivers, bool hasRows}) _body({required bool canCreate}) {
    final state = ref.watch(voucherListProvider(kind));
    final notifier = ref.read(voucherListProvider(kind).notifier);
    if (!state.allowed) return (slivers: const [], hasRows: false);
    if (state.showSkeleton) {
      return (
        slivers: const [SliverToBoxAdapter(child: VoucherListSkeleton())],
        hasRows: false,
      );
    }
    if (state.showError) {
      return (
        slivers: [
          SliverToBoxAdapter(
            child: VoucherFadeIn(
              key: ValueKey(('error', state.offline)),
              child: VoucherErrorCard(
                kind: kind,
                error: state.error!,
                onRetry: () => unawaited(notifier.refresh()),
              ),
            ),
          ),
        ],
        hasRows: false,
      );
    }
    if (!state.dimmed) _shown = state.query;
    final shown = _shown ?? state.query;
    final today = ref.watch(businessDateProvider);
    final currency = ref.watch(currencyCodeProvider);
    final businessId = ref.watch(activeBusinessIdProvider);

    final slivers = <Widget>[
      // A query change failed: the older rows stay, dimmed.
      if (state.refreshError != null && state.dimmed)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: VoucherFadeIn(
              child: VoucherStaleNotice(
                offline: state.offline,
                onRetry: () => unawaited(notifier.refresh()),
              ),
            ),
          ),
        ),
    ];
    final rows = state.page!;
    final items = [
      for (final v in rows.items)
        if (!_gone.contains(v.id)) v,
    ];
    if (items.isEmpty && !(rows.items.isNotEmpty && rows.hasMore)) {
      final empty = _emptyCard(shown, canCreate: canCreate);
      slivers.add(
        SliverToBoxAdapter(
          child: empty == null
              ? const VoucherListSkeleton()
              : DimWhileLoading(loading: state.dimmed, child: empty),
        ),
      );
      return (slivers: slivers, hasRows: false);
    }
    final total = rows.total;
    slivers
      ..add(
        PagedCardSliver<Voucher>(
          key: ValueKey(('vouchers', kind, businessId)),
          page: items.length == rows.items.length
              ? rows
              : PagedItems(
                  items: items,
                  nextPage: rows.nextPage,
                  hasMore: rows.hasMore,
                  total: rows.total,
                  loadingMore: rows.loadingMore,
                  loadMoreError: rows.loadMoreError,
                ),
          dimmed: state.dimmed,
          onLoadMore: () => unawaited(notifier.loadMore()),
          onRetry: () => unawaited(notifier.retryMore()),
          itemBuilder: (context, voucher, _) => VoucherRow(
            key: ValueKey(voucher.id),
            voucher: voucher,
            kind: kind,
            today: today,
            currency: currency,
            leaving: _leaving.contains(voucher.id),
            fresh: _fresh.contains(voucher.id),
            onTap: voucher.id.isEmpty ? null : () => _openVoucher(voucher),
          ),
        ),
      )
      ..add(
        SliverToBoxAdapter(
          child: state.dimmed || total == null
              ? const SizedBox.shrink()
              : Padding(
                  // 14 under the card on the board.
                  padding: const EdgeInsets.only(top: 14),
                  child: VoucherCountLine(
                    kind: kind,
                    // Rows deleted here leave before the count re-reads.
                    count: (total - (rows.items.length - items.length)).clamp(
                      0,
                      total,
                    ),
                  ),
                ),
        ),
      );
    return (slivers: slivers, hasRows: !state.dimmed);
  }

  /// The card for an empty page of [shown]; null while the kind's total is
  /// still being read (the skeleton stays).
  Widget? _emptyCard(VoucherQuery shown, {required bool canCreate}) {
    final VoucherTotal total = shown.isUnfiltered
        ? VoucherTotal.none
        : ref.watch(voucherTotalValueProvider(kind));
    if (total == VoucherTotal.unknown) return null;
    if (total == VoucherTotal.none) {
      return VoucherFadeIn(
        key: const ValueKey('first-use'),
        child: VoucherFirstUseCard(
          kind: kind,
          onAdd: canCreate
              ? () => unawaited(context.push(Routes.voucherNew(kind)))
              : null,
        ),
      );
    }
    return VoucherFadeIn(
      key: ValueKey(('no-rows', shown.search)),
      child: VoucherNoRowsCard(
        search: shown.search,
        onClearSearch: _clearSearch,
        onShowAll: _showAll,
      ),
    );
  }
}

/// The block above the list, scrolling with it (Canvas 5 Vouchers): the
/// period row (Export at the right), the search with the filter button, and
/// the applied chips.
///
/// The board puts blocks 14 apart and the period row at −6 margins. The
/// period button and search are 48 pt boxes around 44 pt drawings (2 pt
/// slop each side), the chips 48 around 40 (4 pt), so the gaps here are
/// shorter by those slops; the scaffold adds 6 above and below.
class _Header extends ConsumerWidget {
  const _Header({
    required this.kind,
    required this.onPeriod,
    required this.onExport,
    required this.searchController,
    required this.onSearch,
    required this.onFilter,
  });

  final VoucherKind kind;
  final VoidCallback onPeriod;
  final ValueChanged<BuildContext>? onExport;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filters = ref.watch(voucherFiltersProvider(kind));
    final chips = filters.chips(kind);
    final period = ref.watch(screenPeriodProvider(kind.period));
    final today = ref.watch(businessDateProvider);
    final f = UmoDateFormat.of(context, currentYear: today?.year);

    final periodButton = period == null
        ? PeriodButton(
            period: null,
            onTap: onPeriod,
            placement: PeriodButtonPlacement.leading,
          )
        : PeriodButton.label(
            label: period.label(f),
            semanticLabel: l10n.finPeriodA11y(period.name(f) ?? period.span(f)),
            onTap: onPeriod,
            placement: PeriodButtonPlacement.leading,
          );

    final rtl = Directionality.of(context) == TextDirection.rtl;
    final exportTap = onExport;
    final notifier = ref.read(voucherFiltersProvider(kind).notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: periodButton,
              ),
            ),
            AnimatedSwitcher(
              duration: UmoMotion.reduced(context)
                  ? Duration.zero
                  : UmoMotion.select,
              child: exportTap == null
                  ? const SizedBox(key: ValueKey('none'), height: 48)
                  : ExportIconButton(
                      key: const ValueKey('export'),
                      label: kind.exportTitle(l10n),
                      onTap: exportTap,
                    ),
            ),
          ],
        ),
        // 14 − 6 between the drawings, less both boxes' slop.
        const SizedBox(height: 4),
        Row(
          spacing: 4,
          children: [
            Expanded(
              child: UmoSearchField(
                controller: searchController,
                placeholder: kind.searchPlaceholder(l10n),
                clearLabel: l10n.clearSearch,
                onQuery: onSearch,
              ),
            ),
            Transform.translate(
              offset: Offset(rtl ? -2 : 2, 0),
              child: FilterButton(
                count: filters.count,
                onTap: onFilter,
                semanticLabel: filters.count > 0
                    ? l10n.filterButtonCountA11y(filters.count)
                    : l10n.filterButtonA11y,
              ),
            ),
          ],
        ),
        AppliedFilterChips(
          padding: const EdgeInsets.only(top: 8),
          clearAllLabel: l10n.clearAll,
          onClearAll: notifier.clear,
          filters: [
            for (final chip in chips)
              AppliedFilter(
                label: _chipLabel(l10n, chip.field, chip.value),
                semanticLabel: l10n.removeFilterA11y(chip.value),
                onRemove: () => notifier.remove(chip.field),
              ),
          ],
        ),
        // 14 pt to the card under the search drawing, 14 under the chips'.
        AnimatedContainer(
          duration: UmoMotion.reduced(context)
              ? Duration.zero
              : UmoMotion.expand,
          curve: UmoMotion.ease,
          height: chips.isEmpty ? 6 : 4,
        ),
      ],
    );
  }

  /// Transfers name the side ("From Cash", "To Bank of Kigali"); payments
  /// show the value alone.
  String _chipLabel(
    AppLocalizations l10n,
    VoucherFilterField field,
    String value,
  ) {
    if (!kind.isTransfer) return value;
    return field == VoucherFilterField.ledger
        ? l10n.finFilterChipFrom(value)
        : l10n.finFilterChipTo(value);
  }
}
