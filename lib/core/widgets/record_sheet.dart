import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

/// A record's grey sheet (Canvas 8: plan actions, application, version and
/// resource sheets): the record's name as the title (it wraps), then
/// [children] 12 pt apart (a `DetailCard` of `KeyValueRow`s, a caps
/// header, a card of [RecordActionRow]s), and [destructive] ("Delete
/// plan", a [RecordDeleteLink]) pinned under the body, 0 16 34 16.
///
/// Rows close the sheet with their value; open the next sheet or screen
/// from a `runSheetFlow` step (never a sheet on a sheet).
Future<T?> showRecordSheet<T>(
  BuildContext context, {
  required String title,
  required List<Widget> children,
  String? subtitle,
  Widget? destructive,
}) {
  return showUmoSheet<T>(
    context,
    title: title,
    subtitle: subtitle,
    grey: true,
    footer: destructive,
    footerPadding: destructive == null
        ? null
        : const EdgeInsets.fromLTRB(16, 0, 16, 34),
    child: RecordSheetLayout(children: children),
  );
}

/// The record sheet's body column: [children] 12 pt apart.
class RecordSheetLayout extends StatelessWidget {
  const RecordSheetLayout({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: children,
    );
  }
}

/// An action in a record sheet's card (".row"): min 60, padding 10 10 10
/// 16, a 22 pt #52525B [icon], the 17/22 [label] (wraps), the chevron. Put
/// them in an `UmoGroupedCard`. [onTap] defaults to closing the sheet with
/// [value].
class RecordActionRow<T> extends StatelessWidget {
  const RecordActionRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final T? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return UmoListRow(
      leading: RowIcon.plain(icon),
      title: label,
      chevron: true,
      minHeight: 60,
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      onTap: onTap ?? () => Navigator.of(context).pop(value),
    );
  }
}

/// The red "Delete …" link under a record sheet (".dlink"): 48 pt, full
/// width, delete glyph 22, 17/500 #B91C1C. [onPressed] defaults to closing
/// the sheet with [value].
class RecordDeleteLink<T> extends StatelessWidget {
  const RecordDeleteLink({
    super.key,
    required this.label,
    this.value,
    this.onPressed,
  });

  final String label;
  final T? value;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return UmoDestructiveLink(
      label: label,
      icon: Symbols.delete_rounded,
      onPressed: onPressed ?? () => Navigator.of(context).pop(value),
    );
  }
}
