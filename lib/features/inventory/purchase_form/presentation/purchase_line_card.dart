import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/utils/quantity.dart';
import 'package:umo_bars_portal/core/widgets/controls/remove_button.dart';
import 'package:umo_bars_portal/core/widgets/controls/segmented_control.dart';
import 'package:umo_bars_portal/core/widgets/controls/stepper.dart';
import 'package:umo_bars_portal/core/widgets/fields/inline_fields.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/features/inventory/purchase_form/application/purchase_form_controller.dart';

/// One purchase line (Canvas 4 PurchaseForm line card, padding 12 12 14
/// 16, rows 12 apart):
///
/// - the name (17/22 600, wraps) over "Current unit cost RWF 1,050" or
///   "Counted in full bottles" (13/18 #52525B), and the red remove square;
/// - "Quantity (pc)" over the stepper (whole, at least 1, typed on a tap)
///   beside "Total amount paid" over the RWF field filling the rest; at the
///   largest text sizes the quantity sits above the amount (critic 67);
/// - under a hairline the cost line (15/20 #3F3F46), and while the new unit
///   cost differs from the current one "Update unit cost" with No / Yes
///   (132 wide, No by default).
///
/// The amount keeps what was typed when the quantity changes, so the unit
/// cost follows. [error] is the blank-amount line shown under the fields.
class PurchaseLineCard extends StatefulWidget {
  const PurchaseLineCard({
    super.key,
    required this.line,
    required this.name,
    required this.currency,
    required this.enabled,
    required this.onQuantity,
    required this.onAmount,
    required this.onUpdateUnitCost,
    required this.onRemove,
    this.amountError = false,
    this.error,
  });

  final PurchaseLine line;

  /// "Heineken 33 cl · Bottle".
  final String name;
  final String currency;
  final bool enabled;
  final ValueChanged<int> onQuantity;
  final ValueChanged<int?> onAmount;
  final ValueChanged<bool> onUpdateUnitCost;
  final VoidCallback onRemove;
  final bool amountError;
  final Widget? error;

  @override
  State<PurchaseLineCard> createState() => _PurchaseLineCardState();
}

class _PurchaseLineCardState extends State<PurchaseLineCard> {
  late final _amount = TextEditingController(
    text: widget.line.amount == null ? '' : groupDigits(widget.line.amount!),
  );

  static final _fieldLabel = UmoType.caption.copyWith(
    fontWeight: FontWeight.w600,
    color: UmoColors.textSecondary,
  );
  static final _costLine = UmoType.notice.copyWith(
    color: UmoColors.tileIcon,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final line = widget.line;
    final name = widget.name;
    String money(num value) => formatMoney(value, currency: widget.currency);

    final quantity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        ExcludeSemantics(
          child: Text(l10n.quantityUnit(line.unit), style: _fieldLabel),
        ),
        UmoStepper(
          value: line.quantity,
          min: 1,
          enabled: widget.enabled,
          onChanged: widget.onQuantity,
          decreaseLabel: l10n.fewerNameA11y(name),
          increaseLabel: l10n.moreNameA11y(name),
          valueLabel: l10n.quantityUnit(line.unit),
        ),
        if (line.recordQuantity case final recorded?)
          Text(
            l10n.purchaseRecordedQuantity(
              formatQuantity(recorded, unit: line.unit, alwaysUnit: true),
            ),
            style: UmoType.hint.copyWith(color: UmoColors.textSecondary),
          ),
      ],
    );
    final amount = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        ExcludeSemantics(child: Text(l10n.totalAmountPaid, style: _fieldLabel)),
        InlinePriceField(
          controller: _amount,
          width: null,
          prefix: widget.currency,
          enabled: widget.enabled,
          hasError: widget.amountError,
          semanticLabel: l10n.totalPaidForA11y(name),
          onChanged: widget.onAmount,
        ),
      ],
    );
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.5;

    final costLine = line.costChanged
        ? l10n.unitCostNew(money(line.newUnitCost), money(line.currentUnitCost))
        : l10n.unitCostSame(
            money(
              (line.amount ?? 0) > 0 ? line.newUnitCost : line.currentUnitCost,
            ),
          );

    return UmoCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(name, style: UmoType.bodySemibold),
                    Text(
                      line.isPortion
                          ? l10n.countedInFullBottles
                          : l10n.currentUnitCost(money(line.currentUnitCost)),
                      style: UmoType.footnote,
                    ),
                  ],
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -2),
                child: RemoveButton(
                  semanticLabel: l10n.removeNameA11y(name),
                  onTap: widget.enabled ? widget.onRemove : null,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (stacked)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: quantity,
                    ),
                    amount,
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 10,
                  children: [
                    quantity,
                    Expanded(child: amount),
                  ],
                ),
              if (widget.error case final error?) ...[
                const SizedBox(height: 6),
                error,
              ],
            ],
          ),
          DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: UmoColors.hairline)),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text(costLine, style: _costLine),
                  if (line.costChanged)
                    _UpdateUnitCostRow(
                      stacked: stacked,
                      label: l10n.updateUnitCost,
                      control: UmoSegmentedControl<bool>(
                        width: stacked ? null : 132,
                        segments: [(false, l10n.no), (true, l10n.yes)],
                        value: line.updateUnitCost,
                        semanticLabel: l10n.updateUnitCostA11y(name),
                        onChanged: widget.enabled
                            ? widget.onUpdateUnitCost
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Update unit cost" with No / Yes at its right; at the largest text sizes
/// the control goes under the label at full width.
class _UpdateUnitCostRow extends StatelessWidget {
  const _UpdateUnitCostRow({
    required this.stacked,
    required this.label,
    required this.control,
  });

  final bool stacked;
  final String label;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final text = ExcludeSemantics(child: Text(label, style: UmoType.notice));
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [text, control],
      );
    }
    return Row(
      spacing: 12,
      children: [
        Expanded(child: text),
        control,
      ],
    );
  }
}
