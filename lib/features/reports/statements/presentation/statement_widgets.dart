import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/figures.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/summary_figures.dart';
import 'package:umo_bars_portal/features/reports/shared/data/api_money.dart';
import 'package:umo_bars_portal/features/reports/shared/data/report_labels.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/rep_styles.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_states.dart';
import 'package:umo_bars_portal/features/reports/statements/application/statement_providers.dart';
import 'package:umo_bars_portal/features/reports/statements/data/statement_data.dart';
import 'package:umo_bars_portal/features/reports/statements/data/statement_labels.dart';

/// The body of a statement or trial balance screen under its controls, for
/// what [shown] holds: the [skeleton] on a first load (and a business
/// switch); the couldn't-load card with Try again ([onRetry]); otherwise the
/// "Couldn't refresh" notice when a reload failed, then [content] or, when
/// [isEmpty], [empty], both at 70% while newer figures load. Blocks are
/// 14 pt apart.
class FiguresBody<T> extends StatelessWidget {
  const FiguresBody({
    super.key,
    required this.shown,
    required this.skeleton,
    required this.onRetry,
    required this.isEmpty,
    required this.empty,
    required this.content,
  });

  final ShownFigures<T> shown;
  final Widget skeleton;
  final VoidCallback onRetry;
  final bool Function(T data) isEmpty;
  final Widget Function() empty;
  final Widget Function(T data) content;

  @override
  Widget build(BuildContext context) {
    final error = shown.error;
    if (error != null) return ReportErrorCard(error: error, onRetry: onRetry);
    final data = shown.data;
    if (data == null) return skeleton;
    final refreshError = shown.refreshError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (refreshError != null)
          ReportRefreshNotice(
            offline: isOfflineError(refreshError),
            onRetry: onRetry,
          ),
        DimWhileLoading(
          loading: shown.dimmed,
          child: isEmpty(data) ? empty() : content(data),
        ),
      ],
    );
  }
}

/// A statement's figures (Canvas 6 Statement): the balance sheet's check
/// card, "Expand all" / "Collapse all" (balance sheet and income statement),
/// one card per category, then the income statement's results card and the
/// blue Net row (income and cash flow). Groups open and close through
/// [open] and [onToggle]; [onToggleAll] opens every group or closes them.
class StatementContent extends StatelessWidget {
  const StatementContent({
    super.key,
    required this.data,
    required this.open,
    required this.onToggle,
    required this.onToggleAll,
  });

  final StatementData data;
  final Set<String> open;
  final ValueChanged<String> onToggle;
  final ValueChanged<bool> onToggleAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = data.kind;
    final keys = data.expandableKeys.toList();
    final allOpen = keys.isNotEmpty && keys.every(open.contains);
    final results = data.results;
    final net = results.isEmpty ? null : results.last;
    final midResults = results.isEmpty
        ? const <StatementResult>[]
        : results.sublist(0, results.length - 1);

    final blocks = <Widget>[
      if (kind == StatementKind.balance)
        SummaryFigures(
          figures: [
            _figure(l10n, l10n.repTotalAssets, data.totalAssets),
            _figure(
              l10n,
              l10n.repLiabilitiesEquity,
              data.liabilitiesPlusEquity,
            ),
          ],
        ),
      for (final category in data.categories)
        _CategoryCard(category: category, open: open, onToggle: onToggle),
      if (midResults.isNotEmpty) _ResultsCard(results: midResults),
      if (net != null && kind != StatementKind.balance) _NetRow(result: net),
    ];

    final toggle = kind == StatementKind.cashflow || keys.isEmpty
        ? null
        : Align(
            alignment: AlignmentDirectional.centerEnd,
            // The board's link ends 4 pt in from the card edge, its 8 pt
            // padding hanging past it.
            child: Transform.translate(
              offset: Offset(
                4 * (Directionality.of(context) == TextDirection.rtl ? -1 : 1),
                0,
              ),
              child: RepTextLink(
                label: allOpen ? l10n.repCollapseAll : l10n.repExpandAll,
                expanded: allOpen,
                onTap: () => onToggleAll(!allOpen),
              ),
            ),
          );

    // The 48 pt link sits in a 44 pt drawing 8 pt under the block above and
    // 6 pt over the cards (14 − 6 and 14 − 8 on the board).
    final children = <Widget>[];
    for (final (i, block) in blocks.indexed) {
      final firstCard = kind == StatementKind.balance ? i == 1 : i == 0;
      if (toggle != null && firstCard) {
        if (i > 0) children.add(const SizedBox(height: 6));
        children
          ..add(toggle)
          ..add(const SizedBox(height: 4));
      } else if (i > 0) {
        children.add(const SizedBox(height: 14));
      }
      children.add(block);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  static SummaryFigureData _figure(
    AppLocalizations l10n,
    String label,
    String? value,
  ) => (
    label: label,
    value: value ?? '',
    semanticValue: spokenApiMoney(l10n, value),
  );
}

/// A category card (".card" section): the 20/25 600 name and the 17/22 700
/// total over its groups, each below a 1 pt line.
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.open,
    required this.onToggle,
  });

  final StatementCategory category;
  final Set<String> open;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = statementLabel(l10n, category.name);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: name,
      child: UmoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              label: l10n.repFigureA11y(
                name,
                spokenApiMoney(l10n, category.total),
              ),
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: StatementNameAmount(
                  name: name,
                  amount: category.total,
                  nameStyle: UmoType.cardTitle,
                  amountStyle: RepType.statementTotal,
                  changing: true,
                ),
              ),
            ),
            for (final group in category.groups)
              DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: UmoColors.hairline)),
                ),
                child: group.headless
                    ? _GroupBody(group: group)
                    : _Group(
                        group: group,
                        open: open.contains(group.key),
                        onToggle: () => onToggle(group.key),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A group: its accordion row (".acc") and, open, its sub-categories and
/// ledger lines. The leading chevron turns 90° and the lines open in place
/// over 200 ms (at once under Reduce Motion). A group with nothing under
/// it (the income statement's zero groups) is a plain row: no chevron, no
/// tap.
class _Group extends StatelessWidget {
  const _Group({
    required this.group,
    required this.open,
    required this.onToggle,
  });

  final StatementGroup group;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reduced = UmoMotion.reduced(context);
    final duration = reduced ? Duration.zero : UmoMotion.expand;
    final name = statementGroupLabel(l10n, group.name);
    final label = l10n.repFigureA11y(name, spokenApiMoney(l10n, group.total));
    final expandable = group.expandable;

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
        child: Row(
          spacing: 8,
          children: [
            if (expandable)
              AnimatedRotation(
                turns: open ? 0.25 : 0,
                duration: duration,
                curve: UmoMotion.ease,
                child: const Icon(
                  Symbols.chevron_right_rounded,
                  size: 20,
                  color: UmoColors.textTertiary,
                ),
              )
            else
              const SizedBox(width: 20),
            Expanded(
              child: StatementNameAmount(
                name: name,
                amount: group.total,
                nameStyle: RepType.groupName,
                amountStyle: RepType.groupTotal,
                changing: true,
              ),
            ),
          ],
        ),
      ),
    );

    if (!expandable) {
      return Semantics(label: label, excludeSemantics: true, child: row);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Semantics(
            hint: l10n.repGroupHint,
            child: Pressable(
              onTap: onToggle,
              scale: 1,
              pressedColor: UmoColors.surfacePressed,
              haptic: UmoHaptic.selection,
              expanded: open,
              semanticLabel: label,
              excludeSemantics: true,
              child: row,
            ),
          ),
        ),
        AnimatedSize(
          duration: duration,
          curve: UmoMotion.ease,
          alignment: Alignment.topCenter,
          child: open
              ? _GroupBody(group: group)
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// An open group's lines (padding-bottom 10): each sub-category's caps line
/// with its total, then its ledger lines.
class _GroupBody extends StatelessWidget {
  const _GroupBody({required this.group});

  final StatementGroup group;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final sub in group.subs) ...[
            _SubHeader(sub: sub, groupRaw: group.name),
            for (final line in sub.lines)
              _LedgerLine(line: line, groupRaw: group.name),
          ],
        ],
      ),
    );
  }
}

/// ".subh": padding 10 16 4 32, the name in 13/18 600 #52525B capitals
/// (+0.04 em) and the #3F3F46 total. Read in its own case.
class _SubHeader extends StatelessWidget {
  const _SubHeader({required this.sub, required this.groupRaw});

  final StatementSubCategory sub;
  final String? groupRaw;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = statementFixedLine(l10n, sub.name, groupRaw: groupRaw);
    return Semantics(
      label: l10n.repFigureA11y(name, spokenApiMoney(l10n, sub.total)),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(32, 10, 16, 4),
        child: StatementNameAmount(
          name: name.toUpperCase(),
          amount: sub.total,
          nameStyle: RepType.statementSubhead,
          amountStyle: RepType.statementSubheadTotal,
        ),
      ),
    );
  }
}

/// ".lrow": padding 8 16 8 44, 15/20 #3F3F46, the name wrapping and the
/// amount whole.
class _LedgerLine extends StatelessWidget {
  const _LedgerLine({required this.line, required this.groupRaw});

  final StatementLine line;
  final String? groupRaw;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = statementFixedLine(l10n, line.name, groupRaw: groupRaw);
    return Semantics(
      label: l10n.repFigureA11y(name, spokenApiMoney(l10n, line.amount)),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(44, 8, 16, 8),
        child: StatementNameAmount(
          name: name,
          amount: line.amount,
          nameStyle: RepType.statementLine,
          amountStyle: RepType.statementLineAmount,
        ),
      ),
    );
  }
}

/// The income statement's results card (".kv" rows, 1 pt lines between):
/// "Gross profit" / "Gross loss", "Operating profit" / "Operating loss", as
/// the API worded them for the sign.
class _ResultsCard extends StatelessWidget {
  const _ResultsCard({required this.results});

  final List<StatementResult> results;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UmoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, r) in results.indexed)
            DecoratedBox(
              decoration: BoxDecoration(
                border: i == 0
                    ? null
                    : const Border(top: BorderSide(color: UmoColors.hairline)),
              ),
              child: Semantics(
                label: l10n.repFigureA11y(
                  statementLabel(l10n, r.label),
                  spokenApiMoney(l10n, r.total),
                ),
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  child: StatementNameAmount(
                    name: statementLabel(l10n, r.label),
                    amount: r.total,
                    nameStyle: UmoType.body.copyWith(
                      color: UmoColors.textSecondary,
                    ),
                    amountStyle: UmoType.amount,
                    gap: 16,
                    changing: true,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The blue Net row (".hlrow"): "Net profit" / "Net loss", "Net increase in
/// cash" / "Net decrease in cash".
class _NetRow extends StatelessWidget {
  const _NetRow({required this.result});

  final StatementResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = statementLabel(l10n, result.label);
    return Semantics(
      label: l10n.repFigureA11y(label, spokenApiMoney(l10n, result.total)),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: UmoColors.primary,
          borderRadius: BorderRadius.circular(UmoRadius.card),
          boxShadow: RepShadow.highlight,
        ),
        child: StatementNameAmount(
          name: label,
          amount: result.total,
          nameStyle: RepType.highlight,
          amountStyle: RepType.highlightValue,
          changing: true,
        ),
      ),
    );
  }
}

/// A name and its amount on one baseline, [gap] apart: the name takes the
/// room and wraps (never shortened), the amount stays whole at the end. At
/// the accessibility sizes, when the two no longer fit on one line, the
/// amount moves under the name, right-aligned (critic 50). [changing]
/// cross-fades the amount when it changes (Canvas 9 "Figures change").
class StatementNameAmount extends StatelessWidget {
  const StatementNameAmount({
    super.key,
    required this.name,
    required this.amount,
    required this.nameStyle,
    required this.amountStyle,
    this.gap = 12,
    this.changing = false,
  });

  final String name;
  final String amount;
  final TextStyle nameStyle;
  final TextStyle amountStyle;
  final double gap;
  final bool changing;

  @override
  Widget build(BuildContext context) {
    final amountText = changing
        ? ChangingText(amount, style: amountStyle, maxLines: 1, softWrap: false)
        : Text(amount, style: amountStyle, maxLines: 1, softWrap: false);
    if (!umoLargeText(context)) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: gap,
        children: [
          Expanded(child: Text(name, style: nameStyle)),
          amountText,
        ],
      );
    }
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final fits =
            _width(name, nameStyle, scaler, direction) +
                gap +
                _width(amount, amountStyle, scaler, direction) <=
            constraints.maxWidth;
        if (fits) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: gap,
            children: [
              Expanded(child: Text(name, style: nameStyle)),
              amountText,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 2,
          children: [
            Text(name, style: nameStyle),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FittedBox(fit: BoxFit.scaleDown, child: amountText),
            ),
          ],
        );
      },
    );
  }

  static double _width(
    String text,
    TextStyle style,
    TextScaler scaler,
    TextDirection direction,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textScaler: scaler,
      textDirection: direction,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}

/// A statement's first-load skeleton under one "Loading …" status node: the
/// balance sheet's check card ([check]), then three cards of a 16 pt header
/// bar and three 13 pt lines.
class StatementSkeleton extends StatelessWidget {
  const StatementSkeleton({super.key, required this.label, this.check = false});

  final String label;
  final bool check;

  static const _lines = [
    [0.52, 0.44, 0.60],
    [0.46, 0.58, 0.38],
    [0.56, 0.40, 0.50],
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            if (check)
              UmoCard(
                padding: const EdgeInsets.all(8),
                child: Row(
                  spacing: 4,
                  children: [
                    for (var i = 0; i < 2; i++)
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 10,
                            children: [
                              Skeleton(width: 96, height: 13),
                              Skeleton(width: 120, height: 18),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            for (final widths in _lines)
              UmoCard(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    const Row(
                      spacing: 24,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: FractionallySizedBox(
                              widthFactor: 0.45,
                              child: Skeleton(height: 16),
                            ),
                          ),
                        ),
                        Skeleton(width: 96, height: 16),
                      ],
                    ),
                    for (final w in widths)
                      Row(
                        spacing: 24,
                        children: [
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: FractionallySizedBox(
                                widthFactor: w,
                                child: const Skeleton(height: 13),
                              ),
                            ),
                          ),
                          const Skeleton(width: 72, height: 13),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The icon of a statement's empty card (the hub row's glyph).
IconData statementIcon(StatementKind kind) => switch (kind) {
  StatementKind.balance => Symbols.account_balance_rounded,
  StatementKind.income => Symbols.show_chart_rounded,
  StatementKind.cashflow => Symbols.swap_vert_rounded,
};
