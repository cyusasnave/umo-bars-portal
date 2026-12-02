import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/controls/stepper.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/features/inventory/movements/application/movement_forms.dart';
import 'package:umo_bars_portal/features/inventory/movements/presentation/movement_form_states.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/movement_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/stock_text.dart';

/// One product on Record a damage / theft or loss / sample or gift (Canvas
/// 4 Removal): the name over "In stock 86 pc" (a portion product "In stock
/// 0 full + 1 open"), the remove square, "Quantity" / "In pc" ("Whole
/// bottles only" for a portion product) with the typed stepper (whole, at
/// least 1, no upper bound: the server checks the stock), and "Reason ·
/// optional" with the kind's placeholder. [flagged] (the card an
/// "Insufficient stock for …" refusal names) draws the red ring and a red
/// stock line.
class RemovalEntryCard extends StatefulWidget {
  const RemovalEntryCard({
    super.key,
    required this.kind,
    required this.entry,
    required this.onChanged,
    required this.onRemove,
    this.flagged = false,
  });

  final MovementKind kind;
  final RemovalEntry entry;
  final ValueChanged<RemovalEntry> onChanged;
  final VoidCallback onRemove;
  final bool flagged;

  @override
  State<RemovalEntryCard> createState() => _RemovalEntryCardState();
}

class _RemovalEntryCardState extends State<RemovalEntryCard> {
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
    final pick = entry.pick;
    final name = pick.label(l10n);
    return MovementEntryFrame(
      flagged: widget.flagged,
      children: [
        MovementEntryHead(
          name: name,
          sub: l10n.inStockValue(
            pickerStockText(l10n, pick.product, pick.variant),
          ),
          subColor: widget.flagged ? UmoColors.danger : null,
          onRemove: widget.onRemove,
        ),
        MovementControlRow(
          title: l10n.removalQuantity,
          note: pick.isPortion
              ? l10n.removalWholeBottles
              : l10n.removalInUnit(pick.unit),
          control: UmoStepper(
            value: entry.quantity,
            min: 1,
            onChanged: (quantity) =>
                widget.onChanged(entry.copyWith(quantity: quantity)),
            decreaseLabel: l10n.fewerNameA11y(name),
            increaseLabel: l10n.moreNameA11y(name),
            valueLabel: l10n.removalQuantity,
          ),
        ),
        BigInputField(
          style: FieldStyle.solid,
          label: l10n.removalReasonOptional,
          placeholder: widget.kind.reasonPlaceholder(l10n),
          controller: _reason,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLength: 255,
          onChanged: (text) => widget.onChanged(entry.copyWith(reason: text)),
        ),
      ],
    );
  }
}
