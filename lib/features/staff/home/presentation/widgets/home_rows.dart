import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/staff/shared/presentation/staff_type.dart';

final _whole = NumberFormat('#,##0', 'en');
final _cents = NumberFormat('#,##0.00', 'en');

/// An amount in full in its own currency, cents only when it has some
/// ('RWF 30,000', 'USD 1,200.50', '−RWF 2,200'), or the figure alone when
/// the record has no known code (never a guessed one).
String staffMoney(num? amount, String? code) {
  final value = parseAmount(amount);
  final abs = value.abs();
  final figure = (abs == abs.roundToDouble() ? _whole : _cents).format(abs);
  final c = code?.trim() ?? '';
  final body = c.isEmpty ? figure : '$c $figure';
  return value < 0 ? '−$body' : body;
}

/// `.ot` 17/22 500; names and codes wrap, never cut.
final staffRowTitle = UmoType.bodyStrong;

/// `.om` 15/20 #52525B, tabular; wraps.
final staffRowMeta = UmoType.metaTabular;

/// A note under a row: 14/19 500 in [color].
TextStyle staffRowNote(Color color) =>
    UmoType.hint.copyWith(fontWeight: FontWeight.w500, color: color);

/// A section of staff Home: the `.h2` title (22/28 700, 4 pt inset) with an
/// optional [trailing] link, 12 pt over [child].
class StaffHomeSection extends StatelessWidget {
  const StaffHomeSection({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final heading = Semantics(
      header: true,
      child: Text(title, style: StaffType.sectionTitle),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: 4,
              end: trailing == null ? 4 : 0,
            ),
            child: trailing == null
                ? heading
                : Row(
                    children: [
                      Expanded(child: heading),
                      trailing!,
                    ],
                  ),
          ),
          child,
        ],
      ),
    );
  }
}

/// `.dline`: [title] taking the room left, [trailing] (an amount, a date or
/// a chip) on its baseline 12 pt after it. At the accessibility text sizes
/// the trailing part drops under the title.
class StaffDLine extends StatelessWidget {
  const StaffDLine({super.key, required this.title, required this.trailing});

  final Widget title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    if (umoLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          title,
          // A long amount shrinks to the row instead of being clipped.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: trailing,
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 12,
      children: [
        Expanded(child: title),
        trailing,
      ],
    );
  }
}

/// A list sheet row (not tappable, `.orow` top-aligned, padding 12 10 12
/// 16): title and amount, the meta line, then an optional note. One node
/// for screen readers.
class StaffRecordLines extends StatelessWidget {
  const StaffRecordLines({
    super.key,
    required this.title,
    required this.amount,
    required this.meta,
    this.note,
    this.noteColor = UmoColors.danger,
  });

  final String title;
  final String amount;
  final String meta;
  final String? note;
  final Color noteColor;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    return Semantics(
      container: true,
      label: [title, amount, if (meta.isNotEmpty) meta, ?note].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 3,
          children: [
            StaffDLine(
              title: Text(title, style: staffRowTitle),
              trailing: Text(amount, style: UmoType.amount, softWrap: false),
            ),
            if (meta.isNotEmpty) Text(meta, style: staffRowMeta),
            if (note != null) Text(note, style: staffRowNote(noteColor)),
          ],
        ),
      ),
    );
  }
}

/// A section's card when its part failed to load: "Couldn’t load this." and
/// Retry, the section title staying above it.
class StaffSectionRetry extends StatelessWidget {
  const StaffSectionRetry({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UmoCard(
      padding: const EdgeInsets.fromLTRB(16, 6, 10, 6),
      child: InlineRetry(
        message: l10n.listRefreshFailedLead,
        retryLabel: l10n.retry,
        onRetry: onRetry,
      ),
    );
  }
}

/// Rows in one white card, 1 pt #E4E4E7 between them (`border-top` on every
/// row but the first, adding to its height).
class StaffRowsCard extends StatelessWidget {
  const StaffRowsCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++)
            if (i == 0)
              children[i]
            else
              DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: UmoColors.hairline)),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: children[i],
                ),
              ),
        ],
      ),
    );
  }
}
