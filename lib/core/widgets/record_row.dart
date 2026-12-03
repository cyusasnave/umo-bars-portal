import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';

/// A record in a list card (Canvas 3 ".orow"): padding 12 10 12 16, gap 10.
///
/// - Line 1: [title] 17/22 500, which wraps (names are never truncated), and
///   [amount] 17/22 600 tabular on its first baseline, never wrapping.
/// - Line 2, 3 pt lower: [meta] 15/20 #52525B tabular, wrapping, with
///   [chip] (a StatusChip) centred beside it.
/// - [metaTrailing] (Canvas 4 movement rows' value, "RWF 4,500"): 15/20
///   #52525B tabular at the right of the meta line, on its baseline 12 pt
///   from it, never wrapping.
/// - [detail], [lineGap] lower (Canvas 4 items line, "48 pc × Primus 72 cl,
///   …"): 14/19 #71717A tabular, wrapping.
/// - [earlier]: the amber "Earlier day · Fri 27/11" mark ('history' 14,
///   #92400E on #FFFBEB) 6 pt under the meta (gap 3 + margin 3).
/// - The chevron (only when the row opens something), centred on the row.
///
/// [amountColor] colours the amount (stock counts: #166534 up, #B91C1C
/// down). Pressed fill #F4F4F5, no scale. The row is one button whose label
/// reads "title, meta, value, amount, chip, detail, earlier" unless
/// [semanticLabel] says better (signed figures should be spoken as words).
/// At the accessibility sizes the amount drops under the title (scaled down
/// to fit, never cut), and the chip and the value under the meta.
///
/// [leading] (Clients' 40 pt initials) sits before the texts and top-aligns
/// at the accessibility sizes; Clients' rows pass [lineGap] 2 and
/// [minHeight] 64 so rows without a phone line up.
///
/// [chips] (Canvas 7 employee rows: status, Locked) is a line of its own,
/// [lineGap] + 2 pt under the meta, wrapping with 6 pt gaps; the default
/// label doesn't read it, so pass [semanticLabel] with it.
/// [gap] spaces [leading], the texts and the chevron (Canvas 7 rows: 12).
class RecordRow extends StatelessWidget {
  const RecordRow({
    super.key,
    required this.title,
    this.amount,
    this.meta,
    this.chip,
    this.chipLabel,
    this.earlier,
    this.leading,
    this.onTap,
    this.semanticLabel,
    this.lineGap = 3,
    this.minHeight,
    this.amountColor,
    this.metaTrailing,
    this.detail,
    this.chips,
    this.gap = 10,
  });

  final String title;
  final String? amount;
  final String? meta;
  final Widget? chip;

  /// The chip's words for the default label.
  final String? chipLabel;

  /// The earlier-day mark's text ("Earlier day · Fri 27/11"); null hides it.
  final String? earlier;
  final Widget? leading;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final double lineGap;
  final double? minHeight;
  final Color? amountColor;
  final String? metaTrailing;
  final String? detail;
  final List<Widget>? chips;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final large = umoLargeText(context);
    final label =
        semanticLabel ??
        [
          title,
          ?meta,
          ?metaTrailing,
          ?amount,
          ?chipLabel,
          ?detail,
          ?earlier,
        ].join(', ');

    final titleText = Text(title, style: UmoType.bodyStrong);
    final amountText = amount == null
        ? null
        : Text(
            amount!,
            style: amountColor == null
                ? UmoType.amount
                : UmoType.amount.copyWith(color: amountColor),
            softWrap: false,
          );
    final Widget line1 = amountText == null
        ? titleText
        : large
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              titleText,
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: amountText,
              ),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 12,
            children: [
              Expanded(child: titleText),
              amountText,
            ],
          );

    final metaText = meta == null
        ? null
        : Text(meta!, style: UmoType.metaTabular);
    final valueText = metaTrailing == null
        ? null
        : Text(metaTrailing!, style: UmoType.metaTabular, softWrap: false);
    final Widget? line2;
    if (valueText == null) {
      line2 = metaText == null && chip == null
          ? null
          : large || metaText == null || chip == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [?metaText, ?chip],
            )
          : Row(
              spacing: 12,
              children: [
                Expanded(child: metaText),
                chip!,
              ],
            );
    } else if (large || metaText == null) {
      line2 = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          ?metaText,
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: valueText,
          ),
          ?chip,
        ],
      );
    } else {
      final value = Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: 12,
        children: [
          Expanded(child: metaText),
          valueText,
        ],
      );
      line2 = chip == null
          ? value
          : Row(
              spacing: 12,
              children: [
                Expanded(child: value),
                chip!,
              ],
            );
    }

    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: lineGap,
      children: [
        line1,
        ?line2,
        if (chips case final chips? when chips.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Wrap(spacing: 6, runSpacing: 6, children: chips),
          ),
        if (detail != null) Text(detail!, style: _detailStyle),
        if (earlier != null)
          Padding(
            padding: EdgeInsets.only(top: 6 - lineGap),
            child: EarlierDayMark(earlier!),
          ),
      ],
    );

    final chevron = onTap == null ? null : const UmoChevron();
    final lead = leading;
    Widget row;
    if (lead != null && large) {
      row = IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            Align(alignment: Alignment.topCenter, child: lead),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: texts,
              ),
            ),
            if (chevron != null) Center(child: chevron),
          ],
        ),
      );
    } else {
      row = Row(
        spacing: gap,
        children: [
          ?lead,
          Expanded(child: texts),
          ?chevron,
        ],
      );
    }

    row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight ?? 0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
        child: row,
      ),
    );

    if (onTap == null) {
      return Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: row,
      );
    }
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: label,
      excludeSemantics: true,
      child: row,
    );
  }
}

final _detailStyle = UmoType.hint.copyWith(
  color: UmoColors.textTertiary,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// The amber earlier-day mark: chip shape (22 pt, radius 11, padding
/// 0 8 0 6, gap 4), 'history' 14 and 12/16 600 tabular, #92400E on #FFFBEB.
/// Decorative for screen readers when inside a row (the row's label reads it).
class EarlierDayMark extends StatelessWidget {
  const EarlierDayMark(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final large = umoLargeText(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 22),
      padding: const EdgeInsetsDirectional.fromSTEB(6, 2, 8, 2),
      decoration: BoxDecoration(
        color: UmoColors.warningSubtle,
        borderRadius: BorderRadius.circular(UmoRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          const ExcludeSemantics(
            child: Icon(
              Symbols.history_rounded,
              size: 14,
              color: UmoColors.warning,
            ),
          ),
          Flexible(
            child: Text(
              text,
              softWrap: large,
              style: UmoType.chip.copyWith(
                color: UmoColors.warning,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
