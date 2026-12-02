import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/movements/data/movement_models.dart';
import 'package:umo_bars_portal/features/inventory/movements/presentation/movement_rows.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/movement_kind.dart';

/// What the details sheet closed with; null when it was dismissed.
enum MovementSheetAction { delete }

/// "0 full · 900 g (53%)", "1 full · 2 Shot (7%)": a count given as full
/// and open units, in the canvas's words (portal describeCount).
String countedText(AppLocalizations l10n, CountDetail detail) => [
  l10n.movCountedFull(detail.fullUnits),
  for (final open in detail.openBottles)
    if (open.weightG case final grams?)
      l10n.movCountedWeighed(
        formatCount(grams.round()),
        (open.fraction * 100).round(),
      )
    else
      l10n.movCountedPortions(
        (open.portionsLeft ?? 0).round(),
        open.portionName ?? '',
        (open.fraction * 100).round(),
      ),
].join(' · ');

/// The grey details sheet (Canvas 4 CountView): the API name as its title,
/// then Date, Product, Change (counts, coloured) or Quantity, Counted (only
/// when the count was given as full and open units, as on the portal),
/// Change value or Quantity value, and Reason ("None" in grey). "Delete
/// this adjustment" / "Delete this entry" at the bottom with DELETE on the
/// kind's alias. Opens from the row, with no call; closes on a business
/// switch.
Future<MovementSheetAction?> showMovementDetailsSheet(
  BuildContext context, {
  required MovementKind kind,
  required StockMovement movement,
}) {
  final container = ProviderScope.containerOf(context, listen: false);
  final canDelete = container.read(allowsProvider(kind.gates.delete)) == true;
  return showUmoSheet<MovementSheetAction>(
    context,
    title: movement.name,
    grey: true,
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
    footerPadding: canDelete ? const EdgeInsets.fromLTRB(16, 0, 16, 34) : null,
    footer: canDelete
        ? Builder(
            builder: (context) => SizedBox(
              width: double.infinity,
              child: UmoDestructiveLink(
                icon: Symbols.delete_rounded,
                label: kind.deleteLink(context.l10n),
                onPressed: () =>
                    Navigator.of(context).pop(MovementSheetAction.delete),
              ),
            ),
          )
        : null,
    child: CloseOnBusinessSwitch(
      child: MovementDetails(kind: kind, movement: movement),
    ),
  );
}

class MovementDetails extends ConsumerWidget {
  const MovementDetails({
    super.key,
    required this.kind,
    required this.movement,
  });

  final MovementKind kind;
  final StockMovement movement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final m = movement;
    final currency = ref.watch(currencyCodeProvider);
    final year = ref.watch(businessDateProvider)?.year ?? DateTime.now().year;
    final f = UmoDateFormat(l10n, currentYear: year);
    final quantity = movementQuantityText(kind, m);
    final value = movementValueText(kind, m, currency: currency);
    final count = kind.isCount;
    final detail = m.countDetail;
    final reason = m.description;

    final changeLabel = count ? l10n.movDetailChange : l10n.movDetailQuantity;
    final valueLabel = count
        ? l10n.movDetailChangeValue
        : l10n.movDetailQuantityValue;
    return DetailCard(
      children: [
        KeyValueRow(label: l10n.movDetailDate, value: movementDayText(f, m)),
        KeyValueRow(label: l10n.movDetailProduct, value: m.name),
        KeyValueRow(
          label: changeLabel,
          value: quantity,
          valueColor: count ? movementQuantityColor(kind, m) : null,
          semanticLabel: '$changeLabel, ${spokenSignedText(l10n, quantity)}',
        ),
        if (count && detail != null)
          KeyValueRow(
            label: l10n.movDetailCounted,
            value: countedText(l10n, detail),
          ),
        KeyValueRow(
          label: valueLabel,
          value: value,
          semanticLabel: '$valueLabel, ${spokenSignedText(l10n, value)}',
        ),
        KeyValueRow(
          label: l10n.movDetailReason,
          value: reason ?? l10n.valueNone,
          valueColor: reason == null ? UmoColors.textTertiary : null,
        ),
      ],
    );
  }
}
