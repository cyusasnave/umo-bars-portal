import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/quantity.dart';
import 'package:umo_bars_portal/core/widgets/controls/stepper.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/inventory/movements/application/movement_forms.dart';
import 'package:umo_bars_portal/features/inventory/movements/presentation/movement_form_states.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/stock_text.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/open_bottle_counter.dart';

final _tabular = [const FontFeature.tabularFigures()];

/// One product on New stock adjustment (Canvas 4 StockCount):
/// - the name over "System quantity 9 pc" (a portion product "0 full + 1
///   open (18 Shot)"), and the remove square;
/// - plain and variant products: "Physical quantity" / "What you counted,
///   in pc" with the typed stepper (min 0);
/// - portion products: [OpenBottleCounter] (sealed bottles, one open bottle
///   weighed or counted in portions, the missing-open warning);
/// - "Counted 7 pc" and "Change −2 pc" (red down, green up, grey at zero);
/// - the required Reason ([reasonError] under it once Save was tried).
class CountEntryCard extends StatefulWidget {
  const CountEntryCard({
    super.key,
    required this.entry,
    required this.onChanged,
    required this.onRemove,
    required this.showErrors,
    required this.reasonKey,
    this.reasonError,
  });

  final CountEntry entry;
  final ValueChanged<CountEntry> onChanged;
  final VoidCallback onRemove;

  /// Save was tried: blank reasons and open bottles are marked.
  final bool showErrors;
  final GlobalKey reasonKey;
  final Widget? reasonError;

  @override
  State<CountEntryCard> createState() => _CountEntryCardState();
}

class _CountEntryCardState extends State<CountEntryCard> {
  late final _reason = TextEditingController(text: widget.entry.reason);

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entry = widget.entry;
    final product = entry.pick.product;
    final name = entry.pick.label(l10n);
    final system = entry.isPortion
        ? portionSystemText(l10n, product)
        : formatStockQuantity(entry.system, entry.unit);

    final change = entry.change;
    final changeText = formatQuantity(
      change,
      unit: entry.unit,
      alwaysUnit: true,
      signed: true,
    );
    final zero = formatQuantity(change.abs()) == '0';
    final changeColor = zero
        ? UmoColors.textSecondary
        : change < 0
        ? UmoColors.danger
        : UmoColors.success;
    final line = UmoType.meta.copyWith(fontFeatures: _tabular);
    final counted = Text(
      l10n.countCounted(formatStockQuantity(entry.counted, entry.unit)),
      style: line,
    );
    final changed = Semantics(
      label: l10n.countChange(spokenSignedText(l10n, changeText)),
      excludeSemantics: true,
      child: Text(
        l10n.countChange(changeText),
        style: line.copyWith(fontWeight: FontWeight.w600, color: changeColor),
      ),
    );

    return MovementEntryFrame(
      children: [
        MovementEntryHead(
          name: name,
          sub: l10n.countSystemQuantity(system),
          onRemove: widget.onRemove,
        ),
        if (entry.isPortion)
          OpenBottleCounter(
            product: product,
            sealed: entry.sealed,
            onSealedChanged: (sealed) =>
                widget.onChanged(entry.copyWith(sealed: sealed)),
            open: entry.open,
            onOpenChanged: (open) =>
                widget.onChanged(entry.copyWith(open: () => open)),
            showErrors: widget.showErrors,
          )
        else
          MovementControlRow(
            title: l10n.countPhysicalQuantity,
            note: l10n.countWhatYouCounted(entry.unit),
            control: UmoStepper(
              value: entry.physical,
              onChanged: (physical) =>
                  widget.onChanged(entry.copyWith(physical: physical)),
              decreaseLabel: l10n.fewerNameA11y(name),
              increaseLabel: l10n.moreNameA11y(name),
              valueLabel: l10n.countPhysicalQuantity,
            ),
          ),
        Container(
          padding: const EdgeInsets.only(top: 10),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: UmoColors.hairline)),
          ),
          child: umoLargeText(context)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [counted, changed],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 8,
                  children: [
                    Expanded(child: counted),
                    changed,
                  ],
                ),
        ),
        KeyedSubtree(
          key: widget.reasonKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              BigInputField(
                style: FieldStyle.solid,
                label: l10n.countReason,
                placeholder: l10n.countReasonPlaceholder,
                controller: _reason,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                maxLength: 255,
                hasError: widget.showErrors && entry.reasonMissing,
                onChanged: (text) =>
                    widget.onChanged(entry.copyWith(reason: text)),
              ),
              ?widget.reasonError,
            ],
          ),
        ),
      ],
    );
  }
}
