import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';

/// The Canvas 6 text link (".tlink"): 15/20 600 #2563EB, drawn 44 pt tall
/// with padding 0 8, inside a 48 pt target; never wraps unless the text is
/// large. [expanded] marks a show-more toggle ("+2 more" / "Show less",
/// "Expand all") for screen readers; [semanticLabel] replaces the text
/// ("Show 2 more loans"). A selection haptic.
class RepTextLink extends StatelessWidget {
  const RepTextLink({
    super.key,
    required this.label,
    required this.onTap,
    this.expanded,
    this.semanticLabel,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final bool? expanded;
  final String? semanticLabel;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? UmoColors.disabledText : UmoColors.primary;
    return Pressable(
      onTap: onTap,
      haptic: UmoHaptic.selection,
      expanded: expanded,
      semanticLabel: semanticLabel ?? label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              if (icon != null) Icon(icon, size: 20, color: color),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: UmoType.link.copyWith(
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A Canvas 6 state card (".card" padding 32 24, centred, gap 10): the 44 pt
/// #A1A1AA [icon], the 20/25 600 tabular [title], the 15/20 #52525B [body],
/// and a [RepTextLink] ([linkLabel], "Clear search", "Show all time"). Its
/// own node for screen readers, announced when it appears; fades in over
/// 150 ms (at once under Reduce Motion).
class ReportStateCard extends StatelessWidget {
  const ReportStateCard({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.linkLabel,
    this.onLink,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? linkLabel;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    final body = this.body;
    final link = linkLabel;
    return RepFadeIn(
      key: ValueKey(title),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: UmoCard(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                ExcludeSemantics(
                  child: Icon(icon, size: 44, color: UmoColors.chevron),
                ),
                MergeSemantics(
                  child: Semantics(
                    liveRegion: true,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 10,
                      children: [
                        Semantics(
                          header: true,
                          child: WholeWordsText(
                            title,
                            textAlign: TextAlign.center,
                            style: UmoType.cardTitle.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        if (body != null)
                          Text(
                            body,
                            textAlign: TextAlign.center,
                            style: UmoType.meta,
                          ),
                      ],
                    ),
                  ),
                ),
                if (link != null && onLink != null)
                  // The 48 pt target around the 44 pt drawing: 2 pt of the
                  // 10 pt gap sit inside it.
                  Transform.translate(
                    offset: const Offset(0, -2),
                    child: RepTextLink(label: link, onTap: onLink),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The empty card of a report list, by precedence (critic 39):
///
/// 1. a [search]: "No results for “…”", "Try another word, or a longer
///    period.", Clear search ([onClearSearch]);
/// 2. a filter ([filtered]): [filteredTitle] (default "Nothing in this
///    period", or [emptyTitle] at All time), [filteredBody], and
///    [clearFiltersLabel] ("Remove filter", "Clear filters") with
///    [onClearFilters];
/// 3. a period other than All time ([allTime] false): "Nothing in this
///    period", "Try a longer period.", [showAllLabel] ("Show all time";
///    the balance sheet's "Show as of today") with [onShowAll];
/// 4. otherwise [emptyTitle] ("No business loans") with [icon], no link.
///
/// Pass the query of the rows on screen (while a new one loads, the dimmed
/// card follows the old one). [noResultsTitle] / [noResultsBody] /
/// [clearSearchLabel] reword step 1 (Client loans: "No client loans match",
/// "Clear search and filter").
class ReportEmptyCard extends StatelessWidget {
  const ReportEmptyCard({
    super.key,
    required this.icon,
    required this.emptyTitle,
    required this.search,
    required this.filtered,
    required this.allTime,
    this.onClearSearch,
    this.onClearFilters,
    this.onShowAll,
    this.noResultsTitle,
    this.noResultsBody,
    this.clearSearchLabel,
    this.filteredTitle,
    this.filteredBody,
    this.clearFiltersLabel,
    this.showAllLabel,
    this.emptyBody,
  });

  final IconData icon;
  final String emptyTitle;
  final String? emptyBody;
  final String search;
  final bool filtered;
  final bool allTime;
  final VoidCallback? onClearSearch;
  final VoidCallback? onClearFilters;
  final VoidCallback? onShowAll;
  final String? noResultsTitle;
  final String? noResultsBody;
  final String? clearSearchLabel;
  final String? filteredTitle;
  final String? filteredBody;
  final String? clearFiltersLabel;
  final String? showAllLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = search.trim();
    if (query.isNotEmpty) {
      return ReportStateCard(
        icon: Symbols.search_off_rounded,
        title: noResultsTitle ?? l10n.listNoResults(query),
        body: noResultsBody ?? l10n.repTryAnotherWord,
        linkLabel: clearSearchLabel ?? l10n.clearSearch,
        onLink: onClearSearch,
      );
    }
    if (filtered) {
      return ReportStateCard(
        icon: icon,
        title:
            filteredTitle ?? (allTime ? emptyTitle : l10n.repNothingInPeriod),
        body: filteredBody,
        linkLabel: clearFiltersLabel ?? l10n.repRemoveFilter,
        onLink: onClearFilters,
      );
    }
    if (!allTime) {
      return ReportStateCard(
        icon: icon,
        title: l10n.repNothingInPeriod,
        body: l10n.repTryLongerPeriod,
        linkLabel: showAllLabel ?? l10n.repShowAllTime,
        onLink: onShowAll,
      );
    }
    return ReportStateCard(icon: icon, title: emptyTitle, body: emptyBody);
  }
}

/// The offline or couldn't-load card in place of a report's rows, with Try
/// again; the period, search and filter above stay usable.
class ReportErrorCard extends StatelessWidget {
  const ReportErrorCard({
    super.key,
    required this.error,
    required this.onRetry,
    this.errorTitle,
  });

  final Object error;
  final VoidCallback onRetry;
  final String? errorTitle;

  @override
  Widget build(BuildContext context) {
    return RepFadeIn(
      key: ValueKey(('error', error.runtimeType)),
      child: ErrorStateView(
        error: error,
        onRetry: onRetry,
        errorTitle: errorTitle,
      ),
    );
  }
}

/// "Couldn't refresh" above rows that stay on screen after a failed reload.
class ReportRefreshNotice extends StatelessWidget {
  const ReportRefreshNotice({
    super.key,
    required this.offline,
    required this.onRetry,
  });

  final bool offline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RepFadeIn(
      child: InlineNotice(
        lead: offline
            ? l10n.listRefreshOfflineLead
            : l10n.listRefreshFailedLead,
        body: l10n.listRefreshStaleBody,
        actionLabel: l10n.tryAgain,
        onAction: onRetry,
      ),
    );
  }
}

/// Fades a state card in over 150 ms; at once under Reduce Motion. Key it
/// to replay the fade when the card changes.
class RepFadeIn extends StatelessWidget {
  const RepFadeIn({super.key, required this.child});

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

/// The board's list skeleton (ListLoading): one white card under a single
/// "Loading …" status node ([label]), [rows] rows padded 14 16 with
/// hairlines between: a 16 pt bar and an 80 pt one at the right (24 apart),
/// then a 13 pt bar 8 pt lower, at varying widths; bars pulse.
class ReportSkeleton extends StatelessWidget {
  const ReportSkeleton({super.key, required this.label, this.rows = 5});

  final String label;
  final int rows;

  static const _widths = [
    (0.62, 0.48),
    (0.54, 0.40),
    (0.70, 0.52),
    (0.48, 0.44),
    (0.58, 0.36),
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: UmoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: UmoColors.hairline,
                  ),
                _row(_widths[i % _widths.length]),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _row((double, double) w) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            spacing: 24,
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: w.$1 / 0.8,
                    child: const Skeleton(height: 16),
                  ),
                ),
              ),
              const Skeleton(width: 80, height: 16),
            ],
          ),
          FractionallySizedBox(
            widthFactor: w.$2,
            child: const Skeleton(height: 13),
          ),
        ],
      ),
    );
  }
}
