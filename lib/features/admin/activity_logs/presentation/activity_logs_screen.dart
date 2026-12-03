import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/filter_bar.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/record_activity/activity_log_slivers.dart';
import 'package:umo_bars_portal/core/widgets/record_activity/activity_requests.dart';
import 'package:umo_bars_portal/core/widgets/record_activity/activity_rows.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/features/admin/activity_logs/application/activity_logs.dart';
import 'package:umo_bars_portal/features/admin/activity_logs/presentation/activity_filter_sheet.dart';

/// Administration's Activity logs (`Routes.adminActivityLogs`, Canvas 7
/// ActivityLogs), pushed with the tab bar kept: every create, update and
/// delete by the people of the active business, newest first, 10 a page.
///
/// - The period (All time by default, kept per business for the session,
///   presets on the phone's calendar date), the search ("Search
///   activities", 300 ms) and the filter button (Operation type) with its
///   one removable chip.
/// - M4's rows and details sheet; the global empty card (the title alone
///   when nothing narrows the list, else "Try another word, filter or
///   period." + "Clear search and filters").
/// - A business switch reloads the list for the new business and stays;
///   nothing polls. A 200 with no rows may hide an audit failure (critic
///   26): it can only read as empty.
class ActivityLogsScreen extends ConsumerStatefulWidget {
  const ActivityLogsScreen({super.key});

  @override
  ConsumerState<ActivityLogsScreen> createState() => _ActivityLogsScreenState();
}

class _ActivityLogsScreenState extends ConsumerState<ActivityLogsScreen> {
  final _search = TextEditingController();
  bool _inFlow = false;

  /// The query of the rows on screen: the empty card follows the rows while
  /// a newer query loads.
  ActivityLogsQuery? _shown;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(activityLogsPeriodProvider.notifier).syncDay();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  ActivityLogsController get _list => ref.read(activityLogsProvider.notifier);

  Future<void> _refresh() {
    ref.read(activityLogsPeriodProvider.notifier).syncDay();
    return _list.refresh();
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

  /// The one date picker in range mode with Canvas 7's tiles (All time
  /// first). Closes on a business switch; a pick made for the old business
  /// is dropped.
  Future<void> _pickPeriod() => _flow(() async {
    final today = activityLogsToday();
    final businessId = ref.read(activeBusinessIdProvider);
    final current = ref.read(activityLogsPeriodProvider);
    final picked = await showWhileSameBusiness<Period>(
      context,
      () => showDatePickerSheet(
        context,
        current: current,
        today: today,
        presets: PeriodPreset.allFirst,
      ),
    );
    if (!mounted || picked == null || picked == current) return;
    if (ref.read(activeBusinessIdProvider) != businessId) return;
    ref.read(activityLogsPeriodProvider.notifier).select(picked);
    _scrollToTop();
  });

  Future<void> _openFilter() => _flow(() async {
    final applied = ref.read(activityLogsProvider).query.operation;
    final result = await showActivityFilterSheet(context, applied: applied);
    if (!mounted || result == null || result.operation == applied) return;
    _list.setOperation(result.operation);
    _scrollToTop();
  });

  void _clearAll() {
    _search.clear();
    FocusScope.of(context).unfocus();
    _list.clearAll();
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(activityLogsProvider);
    final period = ref.watch(activityLogsPeriodProvider);
    if (!state.dimmed) _shown = state.query;
    final shown = _shown ?? state.query;
    final narrowed = shown.narrowed;

    return PushedScaffold.slivers(
      title: l10n.admActivityLogs,
      backLabel: l10n.backTo(l10n.titleAdministration),
      // The board's blocks are 14 apart with the period row's −6 margins;
      // the period, search and filter are 48 pt boxes around 44 pt
      // drawings and the chip 48 around 40 (see _Header).
      spacing: 6,
      onRefresh: _refresh,
      slivers: [
        SliverToBoxAdapter(
          child: _Header(
            period: period,
            operation: state.query.operation,
            searchController: _search,
            onPeriod: () => unawaited(_pickPeriod()),
            onSearch: _list.setSearch,
            onFilter: () => unawaited(_openFilter()),
            onRemoveOperation: () => _list.setOperation(null),
          ),
        ),
        ActivityLogSlivers(
          state: state,
          rowsKey: ValueKey(ref.watch(activeBusinessIdProvider)),
          onRetry: () => unawaited(_list.refresh()),
          onLoadMore: () => unawaited(_list.loadMore()),
          onRetryMore: () => unawaited(_list.retryMore()),
          empty: ActivityEmptyCard(
            key: ValueKey(('empty', narrowed)),
            title: l10n.activityEmptyTitle,
            body: narrowed ? l10n.actEmptyBody : null,
            actionLabel: narrowed ? l10n.actClearAll : null,
            onAction: narrowed ? _clearAll : null,
          ),
        ),
      ],
    );
  }
}

/// The block above the rows (board: period row, search row, chip row):
/// the title to the period's drawing 8 pt, period to search 8, search to
/// the chip 14 and the last to the card 14. With the scaffold's 6 above
/// and below, the gaps here are short by the boxes' slop.
class _Header extends StatelessWidget {
  const _Header({
    required this.period,
    required this.operation,
    required this.searchController,
    required this.onPeriod,
    required this.onSearch,
    required this.onFilter,
    required this.onRemoveOperation,
  });

  final Period period;
  final ActivityOperation? operation;
  final TextEditingController searchController;
  final VoidCallback onPeriod;
  final ValueChanged<String> onSearch;
  final VoidCallback onFilter;
  final VoidCallback onRemoveOperation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final op = operation;
    final reduced = UmoMotion.reduced(context);
    final duration = reduced ? Duration.zero : UmoMotion.expand;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: PeriodButton(
            period: period,
            onTap: onPeriod,
            placement: PeriodButtonPlacement.leading,
            currentYear: activityLogsToday().year,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          spacing: 4,
          children: [
            Expanded(
              child: UmoSearchField(
                controller: searchController,
                placeholder: l10n.actSearch,
                clearLabel: l10n.clearSearch,
                onQuery: onSearch,
              ),
            ),
            Transform.translate(
              offset: Offset(rtl ? -2 : 2, 0),
              child: FilterButton(count: op == null ? 0 : 1, onTap: onFilter),
            ),
          ],
        ),
        AnimatedSize(
          duration: duration,
          curve: UmoMotion.ease,
          alignment: Alignment.topCenter,
          child: op == null
              ? const SizedBox(width: double.infinity, height: 6)
              : Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _OperationChip(
                      label: op.label(l10n, ''),
                      onRemove: onRemoveOperation,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// The applied operation (".gchip"): 40 pt in a 48 pt target, radius 10,
/// #EFF6FF with a 1 pt #BFDBFE ring, 15/20 600 #1D4ED8, padding 0 8 0 12,
/// close 18 after the label. Tapping it sets Any. One chip only, so no
/// "Clear all" (the board).
class _OperationChip extends StatelessWidget {
  const _OperationChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  static const _ring = Color(0xFFBFDBFE);

  @override
  Widget build(BuildContext context) {
    final style = UmoType.compactButton.copyWith(
      color: UmoColors.primaryPressed,
    );
    return Pressable(
      onTap: onRemove,
      haptic: UmoHaptic.selection,
      semanticLabel: context.l10n.removeFilterA11y(label),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 8, 4),
          decoration: BoxDecoration(
            color: UmoColors.primarySubtle,
            borderRadius: BorderRadius.circular(10),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _ring),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Flexible(child: Text(label, style: style)),
              const Icon(
                Symbols.close_rounded,
                size: 18,
                color: UmoColors.primaryPressed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
