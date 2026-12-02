import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/inventory/movements/application/movement_forms.dart';
import 'package:umo_bars_portal/features/inventory/movements/presentation/movement_form_states.dart';
import 'package:umo_bars_portal/features/inventory/movements/presentation/removal_entry_card.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_selection.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/movement_kind.dart';

/// Record a damage, a theft or loss, or a sample or gift (Canvas 4 Removal),
/// full screen over the tab bar: the date, one card per product (each once;
/// the picker dims what has no stock), "Add entry" with "Total entries",
/// and "Record damage · 3 entries". POSTs …/{kind}/bulk?autoApprove=true;
/// "Insufficient stock for X" rings X's card under the refusal card.
class RemovalFormScreen extends ConsumerStatefulWidget {
  const RemovalFormScreen({super.key, required this.kind});

  /// [MovementRoute.damages], [MovementRoute.losses] or
  /// [MovementRoute.samples].
  final MovementRoute kind;

  @override
  ConsumerState<RemovalFormScreen> createState() => _RemovalFormScreenState();
}

class _RemovalFormScreenState
    extends MovementFormState<RemovalFormScreen, RemovalEntry> {
  @override
  late final MovementKind kind = MovementKind.of(widget.kind);

  @override
  ProductPickerPurpose get purpose => ProductPickerPurpose.removal;

  @override
  String idOf(RemovalEntry entry) => entry.id;

  @override
  String keyOf(RemovalEntry entry) => entry.key;

  @override
  RemovalEntry startEntry(SelectedProduct pick) => RemovalEntry.start(pick);

  @override
  Map<String, Object?> payload(RemovalEntry entry, DateTime date) =>
      entry.toJson(date);

  @override
  Set<String> flaggedFor(String? insufficientFor) {
    final name = insufficientFor?.toLowerCase();
    if (name == null) return const {};
    return {
      for (final e in entries)
        if (e.apiName.trim().toLowerCase() == name) e.id,
    };
  }

  @override
  String cta(int count) => kind.cta(context.l10n, count);

  @override
  Widget buildCard(BuildContext context, RemovalEntry entry, int index) =>
      RemovalEntryCard(
        key: ValueKey(entry.id),
        kind: kind,
        entry: entry,
        onChanged: updateEntry,
        onRemove: () => removeEntry(entry),
        flagged: flagged.contains(entry.id),
      );

  @override
  Widget buildFooter(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Builder(
      builder: (context) {
        final add = AddEntryLink(
          onPressed: saving ? null : () => unawaited(addEntry()),
        );
        final total = TotalEntries(count: entries.length);
        // At the accessibility sizes the count goes under the link.
        if (umoLargeText(context)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [add, total],
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 12,
          children: [add, total],
        );
      },
    ),
  );
}
