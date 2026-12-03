import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/record_activity/activity_requests.dart';
import 'package:umo_bars_portal/core/widgets/record_activity/activity_rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';

/// The body of both Activity screens (one record's, and Administration's
/// Activity logs), as one sliver under the screen's own header:
///
/// - first load: four skeleton rows with dots ("Loading activity");
/// - page 1 failed with nothing shown: the Canvas 7 ActError card
///   ("Couldn’t load activity logs" + Try again), or "No internet
///   connection" for a real connection failure; a live region;
/// - a failed refresh with rows shown: the inline notice above them;
/// - no rows: [empty], faded in (key it by what it says), at 70% while a
///   newer query loads;
/// - otherwise the rows in one card, 10 a page, each opening the details
///   sheet, then "You’ve reached the end of the activity logs".
///
/// [onRetry] asks page 1 again; [onLoadMore] and [onRetryMore] drive the
/// next page. [rowsKey] resets the card (the active business).
class ActivityLogSlivers extends StatelessWidget {
  const ActivityLogSlivers({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onLoadMore,
    required this.onRetryMore,
    required this.empty,
    this.rowsKey,
  });

  final PagedState<ActivityLog, Object?> state;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;
  final VoidCallback onRetryMore;
  final Widget empty;
  final Key? rowsKey;

  @override
  Widget build(BuildContext context) =>
      SliverMainAxisGroup(slivers: _slivers(context));

  List<Widget> _slivers(BuildContext context) {
    final l10n = context.l10n;
    if (!state.allowed) return const [SliverToBoxAdapter()];
    if (state.showError) {
      return [
        SliverToBoxAdapter(
          child: FadeInRise(
            key: ValueKey(('error', state.offline)),
            rise: 0,
            child: _ErrorCard(offline: state.offline, onRetry: onRetry),
          ),
        ),
      ];
    }
    final page = state.page;
    if (page == null) {
      return [
        SliverToBoxAdapter(
          child: ListSkeleton(
            label: l10n.activityLoadingA11y,
            rows: 4,
            avatar: true,
          ),
        ),
      ];
    }

    final notice = state.refreshError;
    final slivers = <Widget>[
      if (notice != null)
        SliverPadding(
          padding: const EdgeInsets.only(bottom: 14),
          sliver: SliverToBoxAdapter(
            child: InlineNotice(
              lead: isOfflineError(notice)
                  ? l10n.listRefreshOfflineLead
                  : l10n.listRefreshFailedLead,
              body: l10n.listRefreshStaleBody,
              actionLabel: l10n.tryAgain,
              onAction: onRetry,
            ),
          ),
        ),
    ];

    if (state.isEmpty) {
      return [
        ...slivers,
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: FadeInRise(
              key: empty.key ?? const ValueKey('empty'),
              rise: 0,
              child: empty,
            ),
          ),
        ),
      ];
    }

    return [
      ...slivers,
      PagedCardSliver<ActivityLog>(
        key: rowsKey,
        page: page,
        dimmed: state.dimmed,
        onLoadMore: onLoadMore,
        onRetry: onRetryMore,
        itemBuilder: (context, log, _) => ActivityRow(
          key: ValueKey(log.id),
          log: log,
          onTap: () => showActivityDetailSheet(context, log),
        ),
      ),
      if (!page.hasMore && !page.loadingMore)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
          sliver: SliverToBoxAdapter(
            child: Text(
              l10n.activityEnd,
              textAlign: TextAlign.center,
              style: UmoType.footnote.copyWith(color: UmoColors.textTertiary),
            ),
          ),
        ),
    ];
  }
}

/// Canvas 7 ActEmpty: card padding 32 24, centred, 10 apart: history 44
/// #A1A1AA, [title] 20/25 600, [body] 15/20 #52525B, then the ".tlink"
/// [actionLabel] (15/20 600 #2563EB, drawn 44 pt in a 48 pt target).
class ActivityEmptyCard extends StatelessWidget {
  const ActivityEmptyCard({
    super.key,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return UmoCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StateCard(
              variant: StateCardVariant.list,
              bare: true,
              liveRegion: true,
              icon: Symbols.history_rounded,
              title: title,
              body: body,
            ),
            if (label != null && onAction != null) ...[
              // 10 pt to the link's 44 pt drawing.
              const SizedBox(height: 8),
              UmoTextButton(
                label: label,
                onPressed: onAction,
                fontSize: 15,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Canvas 7 ActError: card padding 28 24, centred, 10 apart: cloud_off 44
/// #B91C1C, the title and body, then the 48 pt secondary "Try again" with
/// refresh, 6 pt lower. Offline: wifi_off #52525B and "No internet
/// connection".
class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.offline, required this.onRetry});

  final bool offline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UmoCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StateCard(
              variant: StateCardVariant.list,
              bare: true,
              liveRegion: true,
              icon: offline
                  ? Symbols.wifi_off_rounded
                  : Symbols.cloud_off_rounded,
              iconColor: offline ? UmoColors.textSecondary : UmoColors.danger,
              title: offline ? l10n.noConnectionTitle : l10n.activityErrorTitle,
              body: offline ? l10n.activityOfflineBody : l10n.activityErrorBody,
            ),
            const SizedBox(height: 16),
            UmoButton.compactSecondary(
              label: l10n.tryAgain,
              onPressed: onRetry,
              icon: Symbols.refresh_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
