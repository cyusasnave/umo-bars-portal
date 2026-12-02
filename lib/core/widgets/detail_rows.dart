import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';

const _tabular = [FontFeature.tabularFigures()];

/// A row of a [DetailCard] that may sit without the hairline above it
/// (split payment continuation rows, the parts under "PAID WITH").
abstract interface class DetailCardRow {
  bool get dividerAbove;
}

/// A white detail card (r20, the card shadow; rows clip to its corners) with
/// a full-width 1 pt #E4E4E7 hairline above every row but the first, unless
/// the row is a [DetailCardRow] without [DetailCardRow.dividerAbove].
class DetailCard extends StatelessWidget {
  const DetailCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0 &&
                switch (children[i]) {
                  DetailCardRow(:final dividerAbove) => dividerAbove,
                  _ => true,
                })
              const Divider(height: 1, thickness: 1, color: UmoColors.hairline),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A titled block of a detail screen or sheet: the caps header ("ITEMS (2) ·
/// 5 UNITS", min 22 pt, padding 0 4, tabular), 8 pt, then [child] (usually a
/// [DetailCard]). Screen readers get [title] in its own case, as a header.
class DetailSection extends StatelessWidget {
  const DetailSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 22),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Semantics(
                header: true,
                label: title,
                excludeSemantics: true,
                child: Text(
                  title.toUpperCase(),
                  style: UmoType.sectionHeaderCaps.copyWith(
                    fontFeatures: _tabular,
                  ),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// A label and its value (Canvas 3 ".kv"): padding 13 16, 17/22 tabular, the
/// #52525B label at the left (it never shrinks; it may be empty for a
/// continuation row), the value right-aligned and wrapping, an optional
/// 13/18 [hint] under the value, 16 pt apart, top aligned. At the largest
/// text sizes the value stacks under the label. One node for screen readers:
/// "label, value, hint" (or [semanticLabel], e.g. for an unlabelled
/// continuation row).
///
/// Canvas 4 additions:
/// - [labelHint]: a 13/18 #52525B line under the label, 2 pt lower (product
///   prices: "Shot" over "25 ml · 40 per bottle"), read after the value;
/// - [strongValue]: the value 600 #09090B (product prices);
/// - [dense]: 11 pt above and below instead of 13 (Returns' purchase card,
///   Opening stock's product card), with [small] 15/20 text (Opening stock).
class KeyValueRow extends StatelessWidget implements DetailCardRow {
  const KeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.hint,
    this.valueColor,
    this.dividerAbove = true,
    this.semanticLabel,
    this.labelHint,
    this.strongValue = false,
    this.dense = false,
    this.small = false,
  });

  final String label;
  final String value;
  final String? hint;

  /// "Not added" draws #71717A.
  final Color? valueColor;

  @override
  final bool dividerAbove;
  final String? semanticLabel;
  final String? labelHint;
  final bool strongValue;
  final bool dense;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final stacked = umoLargeText(context);
    final align = stacked ? TextAlign.start : TextAlign.end;
    final body = small
        ? UmoType.body.copyWith(
            fontSize: 15,
            height: 20 / 15,
            fontFeatures: _tabular,
          )
        : UmoType.body.copyWith(fontFeatures: _tabular);
    final labelHint = this.labelHint;
    final Widget labelText = labelHint == null
        ? Text(label, style: body.copyWith(color: UmoColors.textSecondary))
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(label, style: body.copyWith(color: UmoColors.textSecondary)),
              Text(labelHint, style: UmoType.footnote),
            ],
          );
    final values = Column(
      crossAxisAlignment: stacked
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      spacing: 2,
      children: [
        Text(
          value,
          textAlign: align,
          style: body.copyWith(
            color: valueColor ?? UmoColors.text,
            fontWeight: strongValue ? FontWeight.w600 : null,
          ),
        ),
        if (hint case final hint?)
          Text(hint, textAlign: align, style: UmoType.footnote),
      ],
    );
    return Semantics(
      container: true,
      label:
          semanticLabel ??
          [
            label,
            value,
            ?hint,
            ?labelHint,
          ].where((t) => t.isNotEmpty).join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: dense ? 11 : 13,
        ),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [if (label.isNotEmpty) labelText, values],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  labelText,
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: values,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// An item line (Canvas 3 ".line"): padding 12 16, the name (17/22, wraps)
/// over its 13/18 [hint] ("3 × RWF 1,500") and an optional [chip] ("2
/// returned") 4 pt under it, the 17/22 600 amount at the right on the first
/// line, never wrapping. Read as one node: "name, hint, amount, chip".
class LineItemRow extends StatelessWidget implements DetailCardRow {
  const LineItemRow({
    super.key,
    required this.name,
    this.hint,
    required this.amount,
    this.chip,
    this.dividerAbove = true,
    this.semanticLabel,
  });

  final String name;
  final String? hint;
  final String amount;
  final StatusChip? chip;
  @override
  final bool dividerAbove;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final chip = this.chip;
    return _Line(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      semanticLabel:
          semanticLabel ?? [name, ?hint, amount, ?chip?.label].join(', '),
      lead: [
        Text(name, style: UmoType.body.copyWith(fontFeatures: _tabular)),
        if (hint case final hint?) Text(hint, style: UmoType.footnote),
        if (chip != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: chip,
            ),
          ),
      ],
      amount: Text(amount, softWrap: false, style: UmoType.amount),
    );
  }
}

/// A figure line under items or in a payment breakdown (Canvas 3 ".line"):
/// Discount ([muted] label, amber amount), Bill / Total / Handed over
/// ([emphasis] 600 label), Tip and loan payments (green), On credit (red),
/// with an optional 13/18 [hint] under a wrapping label. A leading + or − in
/// [amount] is read as "plus" / "minus".
class SummaryLine extends StatelessWidget implements DetailCardRow {
  const SummaryLine({
    super.key,
    required this.label,
    required this.amount,
    this.hint,
    this.emphasis = false,
    this.muted = false,
    this.amountColor,
    this.dividerAbove = true,
    this.semanticLabel,
  }) : _part = false;

  /// A part under a [DetailSubheader] ("PAID WITH"): padding 8 16 10 16 and
  /// no hairline above.
  const SummaryLine.part({
    super.key,
    required this.label,
    required this.amount,
    this.hint,
    this.amountColor,
    this.semanticLabel,
  }) : emphasis = false,
       muted = false,
       dividerAbove = false,
       _part = true;

  final String label;
  final String amount;
  final String? hint;
  final bool emphasis;
  final bool muted;
  final Color? amountColor;
  @override
  final bool dividerAbove;
  final String? semanticLabel;
  final bool _part;

  @override
  Widget build(BuildContext context) {
    final spokenAmount = spokenSignedText(context.l10n, amount);
    return _Line(
      padding: _part
          ? const EdgeInsets.fromLTRB(16, 8, 16, 10)
          : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      semanticLabel: semanticLabel ?? [label, ?hint, spokenAmount].join(', '),
      lead: [
        Text(
          label,
          style: UmoType.body.copyWith(
            fontFeatures: _tabular,
            fontWeight: emphasis ? FontWeight.w600 : null,
            color: muted ? UmoColors.textSecondary : null,
          ),
        ),
        if (hint case final hint?) Text(hint, style: UmoType.footnote),
      ],
      amount: Text(
        amount,
        softWrap: false,
        style: UmoType.amount.copyWith(color: amountColor),
      ),
    );
  }
}

/// The in-card caps sub-header ("PAID WITH"): padding 12 16 2 16 under a
/// hairline, 12/16 600, 0.06 em, #52525B. Screen readers get [text] in its
/// own case, as a header.
class DetailSubheader extends StatelessWidget implements DetailCardRow {
  const DetailSubheader(this.text, {super.key});

  final String text;

  @override
  bool get dividerAbove => true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
      child: Semantics(
        header: true,
        label: text,
        excludeSemantics: true,
        child: Text(
          text.toUpperCase(),
          style: UmoType.sectionHeaderCaps.copyWith(height: 16 / 12),
        ),
      ),
    );
  }
}

/// The shared ".line" layout: the left column flexes and wraps, 12 pt from
/// the amount on its first line. At the largest text sizes the amount drops
/// under the left column so names keep room to wrap by words, and shrinks
/// if it is still wider than the line (amounts never wrap or clip).
class _Line extends StatelessWidget {
  const _Line({
    required this.padding,
    required this.semanticLabel,
    required this.lead,
    required this.amount,
  });

  final EdgeInsets padding;
  final String semanticLabel;
  final List<Widget> lead;
  final Widget amount;

  @override
  Widget build(BuildContext context) {
    final stacked = umoLargeText(context);
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Padding(
        padding: padding,
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  ...lead,
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: amount,
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: lead,
                    ),
                  ),
                  amount,
                ],
              ),
      ),
    );
  }
}
