import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/figures.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';

/// One figure of a [SummaryFigures] card: a [label] and the [value] as it is
/// shown ("RWF 1,284,500"); a null value draws a skeleton while page 1
/// loads. [semanticValue] replaces the value for screen readers ("minus RWF
/// 50,000").
typedef SummaryFigureData = ({
  String label,
  String? value,
  String? semanticValue,
});

final _value = UmoType.figureValue.copyWith(fontWeight: FontWeight.w600);

/// A Canvas 6 summary card (".card.sum"): white card, padding 8, figures in
/// two columns 4 pt apart (one column for a single figure, and at the
/// accessibility sizes). Each figure (".fig", padding 8, gap 4): the 15/20
/// #71717A label over the 20/26 600 tabular value, which never wraps or
/// shortens: it scales down inside its cell instead, and cross-fades when
/// it changes. No pressed state, no tap. Each figure is one node for
/// screen readers: "Total loan balance, RWF 1,284,500".
///
/// [dimmed] keeps it at 70% with the rows while a new query loads.
class SummaryFigures extends StatelessWidget {
  const SummaryFigures({
    super.key,
    required this.figures,
    this.dimmed = false,
    this.semanticLabel,
  });

  final List<SummaryFigureData> figures;
  final bool dimmed;

  /// Names the card as a group ("Totals").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final cells = [for (final f in figures) _FigureCell(figure: f)];
    final Widget grid;
    if (cells.length == 1 || umoLargeText(context)) {
      grid = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: cells,
      );
    } else {
      grid = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          for (var i = 0; i < cells.length; i += 2)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 4,
                children: [
                  Expanded(child: cells[i]),
                  Expanded(
                    child: i + 1 < cells.length
                        ? cells[i + 1]
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
        ],
      );
    }
    return DimWhileLoading(
      loading: dimmed,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: semanticLabel,
        child: UmoCard(padding: const EdgeInsets.all(8), child: grid),
      ),
    );
  }
}

/// A lone summary figure at the top of a card that holds more (Client loans'
/// "Total loan balance" over its "Charged loans" row; Charged loans' "Total
/// charged"): [padding] 16 16 14 16 by default, label over value 4 pt apart.
/// Wrap it in a [UmoCard] yourself.
class SummaryFigure extends StatelessWidget {
  const SummaryFigure.single({
    super.key,
    required this.label,
    required this.value,
    this.semanticValue,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 14),
  });

  final String label;

  /// Null draws a skeleton.
  final String? value;
  final String? semanticValue;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return _FigureCell(
      figure: (label: label, value: value, semanticValue: semanticValue),
      padding: padding,
    );
  }
}

class _FigureCell extends StatelessWidget {
  const _FigureCell({
    required this.figure,
    this.padding = const EdgeInsets.all(8),
  });

  final SummaryFigureData figure;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final value = figure.value;
    final spoken = figure.semanticValue ?? value;
    return Semantics(
      container: true,
      label: spoken == null
          ? figure.label
          : context.l10n.repFigureA11y(figure.label, spoken),
      excludeSemantics: true,
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Text(figure.label, style: UmoType.figureLabel),
            if (value == null)
              const SizedBox(
                height: 26,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Skeleton(width: 120, height: 18),
                ),
              )
            else
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: ChangingText(
                  value,
                  style: _value.copyWith(color: UmoColors.text),
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
