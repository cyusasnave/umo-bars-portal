import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/features/inventory/movements/application/movement_forms.dart';
import 'package:umo_bars_portal/features/inventory/movements/presentation/count_entry_card.dart';
import 'package:umo_bars_portal/features/inventory/movements/presentation/movement_form_states.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_selection.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/movement_kind.dart';

/// New stock adjustment (Canvas 4 StockCount), full screen over the tab
/// bar: the date, one card per counted product (each once; no Scan), "Add
/// entry" and "Total entries", and "Adjust stock · 2 products". Save marks
/// every blank reason, then stops on an open bottle that is blank or out of
/// bounds ("Finish counting the full and open units before saving."), then
/// POSTs …/stock-count/bulk?autoApprove=true.
class StockCountFormScreen extends ConsumerStatefulWidget {
  const StockCountFormScreen({super.key});

  @override
  ConsumerState<StockCountFormScreen> createState() =>
      _StockCountFormScreenState();
}

class _StockCountFormScreenState
    extends MovementFormState<StockCountFormScreen, CountEntry> {
  @override
  MovementKind get kind => MovementKind.count;

  @override
  ProductPickerPurpose get purpose => ProductPickerPurpose.count;

  @override
  String idOf(CountEntry entry) => entry.id;

  @override
  String keyOf(CountEntry entry) => entry.key;

  @override
  CountEntry startEntry(SelectedProduct pick) => CountEntry.start(pick);

  @override
  Map<String, Object?> payload(CountEntry entry, DateTime date) =>
      entry.toJson(date);

  static String _reasonField(CountEntry entry) => '${entry.id}:reason';

  @override
  Map<String, String> entryErrors() {
    final required = context.l10n.countReasonRequired;
    return {
      for (final e in entries)
        if (e.reasonMissing) _reasonField(e): required,
    };
  }

  @override
  bool checkBeforeSave() {
    if (entries.every((e) => e.bottlesValid)) return true;
    unawaited(UmoHaptic.error.play());
    showUmoToast(context, context.l10n.countFinishCounting, error: true);
    return false;
  }

  @override
  String cta(int count) => kind.cta(context.l10n, count);

  @override
  Widget buildCard(BuildContext context, CountEntry entry, int index) {
    final field = _reasonField(entry);
    return CountEntryCard(
      key: ValueKey(entry.id),
      entry: entry,
      onChanged: updateEntry,
      onRemove: () => removeEntry(entry),
      showErrors: errors.tried,
      reasonKey: errors.fieldKey(field),
      reasonError: errors.shown(
        field,
        entry.reasonMissing ? context.l10n.countReasonRequired : null,
      ),
    );
  }

  @override
  Widget buildFooter(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      // The tlink's 48 pt box ends 2 pt under its drawing.
      spacing: 16,
      children: [
        AddEntryLink(onPressed: saving ? null : () => unawaited(addEntry())),
        TotalEntries(count: entries.length),
      ],
    ),
  );
}
