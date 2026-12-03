import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/attachments.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/pdf_preview/pdf_download.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/record_activity/activity_requests.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

const _tabular = [FontFeature.tabularFigures()];

/// The struck "from" value's text (Canvas 7 .chg .from).
const _fromText = Color(0xFF991B1B);

/// How many changes a row shows before "and N more changes".
const _rowChanges = 3;

/// Canvas 7 operation look: label, dot glyph and chip tone.
extension ActivityOperationLook on ActivityOperation {
  String label(AppLocalizations l10n, String raw) => switch (this) {
    ActivityOperation.create => l10n.activityCreate,
    ActivityOperation.update => l10n.activityUpdate,
    ActivityOperation.delete => l10n.activityDelete,
    ActivityOperation.other => raw,
  };

  IconData get icon => switch (this) {
    ActivityOperation.create => Symbols.add_rounded,
    ActivityOperation.update => Symbols.edit_rounded,
    ActivityOperation.delete => Symbols.delete_rounded,
    ActivityOperation.other => Symbols.description_rounded,
  };

  ChipTone get tone => switch (this) {
    ActivityOperation.create => ChipTone.success,
    ActivityOperation.update => ChipTone.caution,
    ActivityOperation.delete => ChipTone.danger,
    ActivityOperation.other => ChipTone.neutral,
  };

  (Color, Color) get colours => switch (this) {
    ActivityOperation.create => (UmoColors.successSubtle, UmoColors.success),
    ActivityOperation.update => (UmoColors.warningSubtle, UmoColors.warning),
    ActivityOperation.delete => (UmoColors.dangerSubtle, UmoColors.danger),
    ActivityOperation.other => (UmoColors.tile, UmoColors.textSecondary),
  };
}

/// "12 minutes ago · Sun 29/11 10:31", "Yesterday · Sat 28/11 19:02", "2
/// days ago · Fri 27/11 21:44" (Canvas 7), against the phone's clock.
String activityWhen(BuildContext context, DateTime at, {DateTime? now}) {
  final l10n = context.l10n;
  final clock = now ?? DateTime.now();
  final format = UmoDateFormat.of(context, currentYear: clock.year);
  final days = compareDays(clock, at) == 0
      ? 0
      : DateTime.utc(
          clock.year,
          clock.month,
          clock.day,
        ).difference(DateTime.utc(at.year, at.month, at.day)).inDays;
  final String relative;
  if (days <= 0) {
    final minutes = clock.difference(at).inMinutes;
    relative = minutes < 1
        ? l10n.activityJustNow
        : minutes < 60
        ? l10n.activityMinutesAgo(minutes)
        : l10n.activityHoursAgo(minutes ~/ 60);
  } else if (days == 1) {
    relative = l10n.periodYesterday;
  } else {
    relative = l10n.activityDaysAgo(days);
  }
  return '$relative · ${format.day(at)} ${format.time(at)}';
}

String _yesNo(AppLocalizations l10n, bool value) => value ? l10n.yes : l10n.no;

/// Server descriptions start with a capital ("Updated product …"); after
/// "Eric Mugisha · " the row writes it in lower case, unless it starts with
/// a code ("PUV-43").
String _inSentence(String text) {
  if (text.length < 2) return text;
  final second = text[1];
  if (second.toUpperCase() == second && second.toLowerCase() != second) {
    return text;
  }
  return text[0].toLowerCase() + text.substring(1);
}

/// One log row (Canvas 7 Activity logs): padding 14 16, a 32 pt dot in the
/// operation's colours, "**User** · updated product …" (16/21, wraps) with
/// the operation chip at the right, the time (13/18 #71717A), up to three
/// changes as old (struck, red) → new (green), "and N more changes", then
/// "View more". The whole row opens the details sheet.
class ActivityRow extends StatelessWidget {
  const ActivityRow({super.key, required this.log, required this.onTap});

  final ActivityLog log;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (bg, fg) = log.operation.colours;
    final opLabel = log.operation.label(l10n, log.operationType);
    final when = log.at == null ? null : activityWhen(context, log.at!);
    final shown = log.changes.take(_rowChanges).toList();
    final more = log.changes.length - shown.length;
    final description = _inSentence(log.description);
    final title = log.userName.isEmpty && description.isEmpty
        ? opLabel
        : description;
    final large = umoLargeText(context);
    String yesNo(bool v) => _yesNo(l10n, v);

    final semantics = [
      [log.userName, title].where((t) => t.isNotEmpty).join(', '),
      if (opLabel.isNotEmpty && title != opLabel) opLabel,
      ?when,
      for (final change in shown) _changeA11y(l10n, change, yesNo),
      if (more > 0) l10n.activityMoreChanges(more),
      l10n.activityViewMore,
    ].where((t) => t.isNotEmpty).join('. ');

    final headline = Text.rich(
      TextSpan(
        children: [
          if (log.userName.isNotEmpty) ...[
            TextSpan(
              text: log.userName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (title.isNotEmpty) const TextSpan(text: ' · '),
          ],
          TextSpan(text: title),
        ],
      ),
      style: UmoType.quickActionTitle.copyWith(fontWeight: FontWeight.w400),
    );
    final chip = opLabel.isEmpty
        ? null
        : StatusChip(label: opLabel, tone: log.operation.tone);

    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: semantics,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(log.operation.icon, size: 18, color: fg),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  // At accessibility sizes the chip would leave the
                  // headline too narrow, so it moves under it.
                  if (large && chip != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [headline, chip],
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Expanded(child: headline),
                        ?chip,
                      ],
                    ),
                  if (when != null)
                    Text(
                      when,
                      style: UmoType.footnote.copyWith(
                        color: UmoColors.textTertiary,
                      ),
                    ),
                  for (final change in shown)
                    ActivityChangeLine(change: change),
                  if (more > 0)
                    Text(
                      l10n.activityMoreChanges(more),
                      style: UmoType.footnote,
                    ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 32),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      heightFactor: 1,
                      child: Text(l10n.activityViewMore, style: UmoType.link),
                    ),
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

String _changeA11y(
  AppLocalizations l10n,
  ActivityChange change,
  String Function(bool) yesNo,
) {
  final field = activityFieldLabel(change.field);
  String text(Object? v) =>
      activityLink(v) != null ? l10n.actPreview : activityValueText(v, yesNo);
  final to = change.hasTo ? text(change.to) : '';
  if (!change.hasFrom) return [field, to].where((t) => t.isNotEmpty).join(', ');
  return l10n.activityChangeA11y(field, text(change.from), to);
}

/// A change value that is a whole http(s) address (a new logo, an
/// attachment): the pill offers "Preview" instead of the address.
Uri? activityLink(Object? value) =>
    value is String ? absoluteHttpUri(value) : null;

/// A change on one wrapping line (14/19 tabular): the field in #52525B, the
/// old value struck on #FEF2F2, an arrow, the new value on #ECFDF3.
class ActivityChangeLine extends StatelessWidget {
  const ActivityChangeLine({super.key, required this.change});

  final ActivityChange change;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String text(Object? v) => activityValueText(v, (b) => _yesNo(l10n, b));
    final field = activityFieldLabel(change.field);
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(field, style: _changeStyle),
        if (change.hasFrom) ...[
          ActivityValuePill(text: text(change.from), from: true, field: field),
          const Icon(
            Symbols.arrow_forward_rounded,
            size: 16,
            color: UmoColors.chevron,
          ),
        ],
        if (change.hasTo)
          ActivityValuePill(text: text(change.to), field: field),
      ],
    );
  }
}

final _changeStyle = UmoType.hint.copyWith(fontFeatures: _tabular);

/// An old (struck, #991B1B on #FEF2F2) or new (#166534 on #ECFDF3) value:
/// radius 6, padding 1 6. Long values wrap anywhere.
///
/// An http(s) address shows "Preview" (600, not struck) in a 48 pt target
/// that opens it in the in-app browser (the portal's "Preview" link);
/// screen readers hear "Preview {field}".
class ActivityValuePill extends StatelessWidget {
  const ActivityValuePill({
    super.key,
    required this.text,
    this.from = false,
    this.field,
  });

  final String text;
  final bool from;

  /// The changed field's label, naming the Preview button.
  final String? field;

  @override
  Widget build(BuildContext context) {
    if (activityLink(text) != null) return _preview(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: from ? UmoColors.dangerSubtle : UmoColors.successSubtle,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: _changeStyle.copyWith(
          color: from ? _fromText : UmoColors.success,
          decoration: from ? TextDecoration.lineThrough : null,
          decorationColor: _fromText,
        ),
      ),
    );
  }

  Widget _preview(BuildContext context) {
    final l10n = context.l10n;
    final name = field;
    return Pressable(
      onTap: () => openAttachment(context, text),
      haptic: UmoHaptic.light,
      semanticLabel: name == null ? l10n.actPreview : l10n.actPreviewA11y(name),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Center(
          widthFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: from ? UmoColors.dangerSubtle : UmoColors.successSubtle,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              l10n.actPreview,
              style: _changeStyle.copyWith(
                color: from ? _fromText : UmoColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The grey details sheet (Canvas 7 ActDetail): titled with the
/// description, then USER (name, email), ALL CHANGES (N) (each field over
/// "Previous (old) New (new)"), SYSTEM (request time, IP address, user
/// agent) and RELATED ACTIVITIES (N), 16 pt apart. Sections without
/// anything to show are left out. Closes if the business changes.
Future<void> showActivityDetailSheet(BuildContext context, ActivityLog log) {
  final l10n = context.l10n;
  final title = log.description.isNotEmpty
      ? log.description
      : log.operation.label(l10n, log.operationType);
  return showUmoSheet<void>(
    context,
    title: title,
    grey: true,
    child: CloseOnBusinessSwitch(child: _ActivityDetail(log: log)),
  );
}

class _ActivityDetail extends StatelessWidget {
  const _ActivityDetail({required this.log});

  final ActivityLog log;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = [
      if (log.userName.isNotEmpty)
        KeyValueRow(label: l10n.activityUserName, value: log.userName),
      if (log.userEmail case final email?)
        KeyValueRow(label: l10n.activityUserEmail, value: email),
    ];
    final system = [
      if (log.requestTime case final took?)
        KeyValueRow(label: l10n.activityRequestTime, value: took),
      if (log.ipAddress case final ip?)
        KeyValueRow(label: l10n.activityIpAddress, value: ip),
      if (log.userAgent case final agent?)
        KeyValueRow(label: l10n.activityUserAgent, value: agent),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (user.isNotEmpty)
          DetailSection(
            title: l10n.activityUser,
            child: DetailCard(children: user),
          ),
        if (log.changes.isNotEmpty)
          DetailSection(
            title: l10n.activityAllChanges(log.changes.length),
            child: DetailCard(
              children: [
                for (final change in log.changes) _ChangeRow(change: change),
              ],
            ),
          ),
        if (system.isNotEmpty)
          DetailSection(
            title: l10n.activitySystem,
            child: DetailCard(children: system),
          ),
        if (log.related.isNotEmpty)
          DetailSection(
            title: l10n.activityRelated(log.related.length),
            child: DetailCard(
              children: [
                for (final related in log.related)
                  _RelatedRow(related: related),
              ],
            ),
          ),
      ],
    );
  }
}

/// A field (15/20 600) over "Previous (old) New (new)".
class _ChangeRow extends StatelessWidget {
  const _ChangeRow({required this.change});

  final ActivityChange change;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String text(Object? v) => activityValueText(v, (b) => _yesNo(l10n, b));
    final field = activityFieldLabel(change.field);
    final from = change.hasFrom ? text(change.from) : null;
    final to = change.hasTo ? text(change.to) : null;
    String spoken(String value) =>
        activityLink(value) != null ? l10n.actPreview : value;
    // One node "Field. Previous, x. New, y."; a Preview button stays its own
    // node after it.
    final links = activityLink(from) != null || activityLink(to) != null;
    Widget pill(String value, {bool from = false}) {
      final widget = ActivityValuePill(text: value, from: from, field: field);
      return activityLink(value) != null
          ? widget
          : ExcludeSemantics(child: widget);
    }

    return Semantics(
      container: true,
      label: [
        field,
        if (from != null) '${l10n.activityPrevious}, ${spoken(from)}',
        if (to != null) '${l10n.activityNew}, ${spoken(to)}',
      ].join('. '),
      excludeSemantics: !links,
      explicitChildNodes: links,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            ExcludeSemantics(
              child: Text(
                field,
                style: UmoType.notice.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (from != null) ...[
                  ExcludeSemantics(
                    child: Text(l10n.activityPrevious, style: _changeStyle),
                  ),
                  pill(from, from: true),
                ],
                if (to != null) ...[
                  ExcludeSemantics(
                    child: Text(l10n.activityNew, style: _changeStyle),
                  ),
                  pill(to),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A related activity: its description (15/20) over its time (13/18
/// #71717A).
class _RelatedRow extends StatelessWidget {
  const _RelatedRow({required this.related});

  final RelatedActivity related;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = related.at;
    final text = related.description.isNotEmpty
        ? related.description
        : related.operation.label(l10n, '');
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(text, style: UmoType.notice),
            if (at != null)
              Text(
                activityWhen(context, at),
                style: UmoType.footnote.copyWith(color: UmoColors.textTertiary),
              ),
          ],
        ),
      ),
    );
  }
}
