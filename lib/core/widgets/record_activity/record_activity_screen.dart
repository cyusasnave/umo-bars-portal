import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/widgets/record_activity/activity_log_slivers.dart';
import 'package:umo_bars_portal/core/widgets/record_activity/activity_requests.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';

/// One record's activity (GET /audit/activity-log/table/{table}/record/{id}),
/// pushed with the tab bar kept: "Activity" over the record's name, then
/// the Canvas 7 Activity logs rows in one card, newest first, 10 a page
/// with "You’ve reached the end of the activity logs" at the bottom. A row
/// opens its details sheet. Built plainly (owner, 1/12): no search, period
/// or filter.
class RecordActivityScreen extends ConsumerStatefulWidget {
  const RecordActivityScreen({
    super.key,
    required this.table,
    required this.id,
    this.title,
  });

  /// The audited table: `product` or `voucher`.
  final String table;

  /// The record id.
  final String id;

  /// What the record is called (the product name, the purchase number).
  final String? title;

  @override
  ConsumerState<RecordActivityScreen> createState() =>
      _RecordActivityScreenState();
}

class _RecordActivityScreenState extends ConsumerState<RecordActivityScreen> {
  String? _businessId;
  bool _left = false;
  bool _popScheduled = false;

  @override
  void initState() {
    super.initState();
    _businessId = ref.read(activeBusinessIdProvider);
  }

  /// Another business: this record's history can't be shown here any more.
  void _leave() {
    if (_left) return;
    setState(() => _left = true);
    _popWhenShown();
  }

  void _popWhenShown() {
    if (_popScheduled) return;
    // An offstage pop leaves go_router's stored branch location holding
    // this screen: wait for the tab.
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
    final l10n = context.l10n;
    ref.listen(activeBusinessIdProvider, (_, next) {
      if (next != null && next != _businessId) _leave();
    });
    if (_left) {
      if (TickerMode.valuesOf(context).enabled) _popWhenShown();
      return PushedScaffold.slivers(
        title: l10n.activityTitle,
        slivers: [
          SliverToBoxAdapter(
            child: ListSkeleton(
              label: l10n.activityLoadingA11y,
              rows: 4,
              avatar: true,
            ),
          ),
        ],
      );
    }
    final ActivityRecord record = (table: widget.table, id: widget.id);
    final state = ref.watch(recordActivityProvider(record));
    final notifier = ref.read(recordActivityProvider(record).notifier);
    final name = widget.title?.trim();
    final hasName = name != null && name.isNotEmpty;
    return PushedScaffold.slivers(
      title: l10n.activityTitle,
      subtitle: hasName ? name : null,
      backLabel: hasName ? l10n.backTo(name) : null,
      spacing: 14,
      onRefresh: notifier.refresh,
      slivers: [
        ActivityLogSlivers(
          state: state,
          rowsKey: ValueKey(ref.watch(activeBusinessIdProvider)),
          onRetry: () => unawaited(notifier.refresh()),
          onLoadMore: () => unawaited(notifier.loadMore()),
          onRetryMore: () => unawaited(notifier.retryMore()),
          empty: ActivityEmptyCard(
            title: l10n.activityEmptyTitle,
            body: l10n.activityEmptyBody,
          ),
        ),
      ],
    );
  }
}
