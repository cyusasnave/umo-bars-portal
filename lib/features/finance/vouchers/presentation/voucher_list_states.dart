import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';

/// State cards fade in over 150 ms when they appear; at once under Reduce
/// Motion. Key it by what it shows so a new card fades in again.
class VoucherFadeIn extends StatelessWidget {
  const VoucherFadeIn({super.key, required this.child});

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

/// Page 1 loading (Canvas 5 ListLoading): one card of 5 rows, padding
/// 14 16, gap 8; two 16 pt bars (the title at 62/54/70/48/58%, the amount
/// 88 pt) 24 apart, then one 13 pt bar (48/40/52/44/36%). One status node,
/// "Loading".
class VoucherListSkeleton extends StatelessWidget {
  const VoucherListSkeleton({super.key});

  static const _rows = [
    (0.62, 0.48),
    (0.54, 0.40),
    (0.70, 0.52),
    (0.48, 0.44),
    (0.58, 0.36),
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.listLoadingA11y,
      liveRegion: true,
      child: ExcludeSemantics(
        child: UmoCard(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // The bars' percentages are of the row's content box.
              final inner = constraints.maxWidth - 32;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, (title, meta)) in _rows.indexed) ...[
                    if (i > 0)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: UmoColors.hairline,
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            spacing: 24,
                            children: [
                              Flexible(
                                child: Skeleton(
                                  width: inner * title,
                                  height: 16,
                                ),
                              ),
                              const Skeleton(width: 88, height: 16),
                            ],
                          ),
                          Skeleton(width: inner * meta, height: 13),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The count under the card: "5 payments", "1 transfer" (13/18 #71717A
/// tabular, centred, padding 2 0 8).
class VoucherCountLine extends StatelessWidget {
  const VoucherCountLine({super.key, required this.kind, required this.count});

  final VoucherKind kind;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 8),
      child: Text(
        kind.count(context.l10n, count),
        textAlign: TextAlign.center,
        style: UmoType.footnote.copyWith(color: UmoColors.textTertiary),
      ),
    );
  }
}

/// A kind with no voucher at all (Canvas 5 ListEmpty): the kind's icon, "No
/// payments made yet", "They show here once you add one." and, with CREATE,
/// "Add payment" / "Add transfer" ([onAdd]).
class VoucherFirstUseCard extends StatelessWidget {
  const VoucherFirstUseCard({super.key, required this.kind, this.onAdd});

  final VoucherKind kind;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StateCard(
      variant: StateCardVariant.list,
      liveRegion: true,
      icon: kind.icon,
      title: kind.emptyTitle(l10n),
      body: l10n.finEmptyBody,
      actionKind: StateCardAction.primary,
      actionIcon: Symbols.add_rounded,
      actionLabel: onAdd == null ? null : kind.addLabel(l10n),
      onAction: onAdd,
    );
  }
}

/// No row for the query (Canvas 5 ListNoResults): with a [search], "No
/// results for “x”" · "Try another word, or a longer period." · Clear
/// search; otherwise "Nothing in this period" · "Try a longer period or
/// fewer filters." · Show all (period All, filters cleared). search_off 44
/// #A1A1AA; the action is a 15/20 600 blue text link.
class VoucherNoRowsCard extends StatelessWidget {
  const VoucherNoRowsCard({
    super.key,
    required this.search,
    required this.onClearSearch,
    required this.onShowAll,
  });

  final String search;
  final VoidCallback onClearSearch;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final searching = search.isNotEmpty;
    final title = searching
        ? l10n.listNoResults(search)
        : l10n.finNothingInPeriod;
    return Semantics(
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
              const ExcludeSemantics(
                child: Icon(
                  Symbols.search_off_rounded,
                  size: 44,
                  color: UmoColors.chevron,
                ),
              ),
              // Announced when it replaces the rows (a new title, a new node).
              MergeSemantics(
                key: ValueKey(title),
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
                          style: UmoType.cardTitle.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Text(
                        searching
                            ? l10n.finNoResultsBody
                            : l10n.finNothingInPeriodBody,
                        style: UmoType.meta,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              UmoTextButton(
                label: searching ? l10n.clearSearch : l10n.finShowAll,
                onPressed: searching ? onClearSearch : onShowAll,
                fontSize: 15,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Page 1 failed with nothing on screen: "No internet connection" with the
/// kind's body for a real connection failure, else "Couldn’t load
/// payments" / "Couldn’t load transfers". Try again asks page 1 again.
class VoucherErrorCard extends StatelessWidget {
  const VoucherErrorCard({
    super.key,
    required this.kind,
    required this.error,
    required this.onRetry,
  });

  final VoucherKind kind;
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final transfers = kind == VoucherKind.contra;
    return ErrorStateView(
      error: error,
      onRetry: onRetry,
      variant: StateCardVariant.list,
      offlineBody: transfers
          ? l10n.finTransfersOfflineBody
          : l10n.finPaymentsOfflineBody,
      errorTitle: transfers
          ? l10n.finTransfersErrorTitle
          : l10n.finPaymentsErrorTitle,
    );
  }
}

/// A query change failed with the older rows still on screen (dimmed).
class VoucherStaleNotice extends StatelessWidget {
  const VoucherStaleNotice({
    super.key,
    required this.offline,
    required this.onRetry,
  });

  final bool offline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InlineNotice(
      lead: offline ? l10n.listRefreshOfflineLead : l10n.listRefreshFailedLead,
      body: l10n.listRefreshStaleBody,
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
    );
  }
}
