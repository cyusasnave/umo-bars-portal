import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/controls/remove_button.dart';
import 'package:umo_bars_portal/core/widgets/fields/inline_fields.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/finance/voucher_form/application/voucher_form_controller.dart';
import 'package:umo_bars_portal/features/finance/voucher_form/domain/voucher_validation.dart';

/// A payment made's particulars (Canvas 5 VoucherForm, made): the
/// "Particulars" header, one card per particular 10 pt apart, "Add
/// particular", then the "Total amount" card. The last card has no remove
/// button. Cards come and go with the Canvas 9 list motion.
///
/// [errorOf] gives a field's inline error line (null when none), [hasError]
/// its red ring and [keyOf] the key a failed save scrolls to.
class ParticularsSection extends StatelessWidget {
  const ParticularsSection({
    super.key,
    required this.particulars,
    required this.total,
    required this.currency,
    required this.enabled,
    required this.errorOf,
    required this.hasError,
    required this.keyOf,
    required this.onAdd,
    required this.onRemove,
    required this.onName,
    required this.onAmount,
    required this.onDescription,
    this.focusId,
  });

  final List<ParticularDraft> particulars;
  final num total;
  final String currency;
  final bool enabled;
  final Widget? Function(ParticularField field) errorOf;
  final bool Function(ParticularField field) hasError;
  final GlobalKey Function(ParticularField field) keyOf;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final void Function(int id, String name) onName;
  final void Function(int id, int? amount) onAmount;
  final void Function(int id, String text) onDescription;

  /// The card just added: its Name takes the keyboard.
  final int? focusId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canRemove = particulars.length > 1;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.finParticulars,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormSectionHeader(title: l10n.finParticulars),
          const SizedBox(height: 10),
          LineList<ParticularDraft>(
            items: particulars,
            keyOf: (p) => p.id,
            gap: 0,
            itemBuilder: (context, p, index) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ParticularCard(
                key: ValueKey(p.id),
                particular: p,
                index: index + 1,
                currency: currency,
                enabled: enabled,
                canRemove: canRemove,
                autofocus: p.id == focusId,
                nameError: errorOf((part: p.id, amount: false)),
                amountError: errorOf((part: p.id, amount: true)),
                nameHasError: hasError((part: p.id, amount: false)),
                amountHasError: hasError((part: p.id, amount: true)),
                nameKey: keyOf((part: p.id, amount: false)),
                amountKey: keyOf((part: p.id, amount: true)),
                onName: (text) => onName(p.id, text),
                onAmount: (amount) => onAmount(p.id, amount),
                onDescription: (text) => onDescription(p.id, text),
                onRemove: () => onRemove(p.id),
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: UmoTextButton(
              label: l10n.finAddParticular,
              icon: Symbols.add_rounded,
              fontSize: 15,
              padding: const EdgeInsets.only(left: 4, right: 8),
              onPressed: enabled ? onAdd : null,
            ),
          ),
          const SizedBox(height: 10),
          MergeSemantics(
            child: UmoCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(l10n.finTotalAmount, style: UmoType.bodySemibold),
                  Text(
                    formatMoney(total, currency: currency),
                    style: UmoType.cardTitle.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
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

/// One particular (.card, padding 12 12 14 16, rows 10 apart): "Name" over
/// its field with the remove square at the right (while 2+ cards), then
/// "Amount" over the full-width RWF field (text left-aligned), then
/// "Description · optional" over the 2-line text area. Each error line sits
/// 6 pt under its field. The fields keep what was typed; a saved decimal
/// amount shows as whole RWF until it is edited.
class ParticularCard extends StatefulWidget {
  const ParticularCard({
    super.key,
    required this.particular,
    required this.index,
    required this.currency,
    required this.enabled,
    required this.canRemove,
    required this.onName,
    required this.onAmount,
    required this.onDescription,
    required this.onRemove,
    this.autofocus = false,
    this.nameError,
    this.amountError,
    this.nameHasError = false,
    this.amountHasError = false,
    this.nameKey,
    this.amountKey,
  });

  final ParticularDraft particular;

  /// 1-based, for the screen-reader labels.
  final int index;
  final String currency;
  final bool enabled;
  final bool canRemove;
  final bool autofocus;
  final Widget? nameError;
  final Widget? amountError;
  final bool nameHasError;
  final bool amountHasError;
  final Key? nameKey;
  final Key? amountKey;
  final ValueChanged<String> onName;
  final ValueChanged<int?> onAmount;
  final ValueChanged<String> onDescription;
  final VoidCallback onRemove;

  @override
  State<ParticularCard> createState() => _ParticularCardState();
}

class _ParticularCardState extends State<ParticularCard> {
  late final _name = TextEditingController(text: widget.particular.name);
  late final _amount = TextEditingController(
    text: widget.particular.amount == null
        ? ''
        : groupDigits(widget.particular.amount!),
  );
  late final _description = TextEditingController(
    text: widget.particular.description,
  );

  static final _label = UmoType.caption.copyWith(
    fontWeight: FontWeight.w600,
    color: UmoColors.textSecondary,
  );

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Widget _labelled(String label, Widget field) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      ExcludeSemantics(child: Text(label, style: _label)),
      field,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final n = widget.index;
    final name = widget.particular.name.trim();

    final nameRow = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        Expanded(
          child: _labelled(
            l10n.finParticularName,
            InlineTextField(
              controller: _name,
              placeholder: l10n.finParticularNamePlaceholder,
              semanticLabel: l10n.finParticularNameA11y(n),
              hasError: widget.nameHasError,
              enabled: widget.enabled,
              autofocus: widget.autofocus,
              onChanged: widget.onName,
            ),
          ),
        ),
        if (widget.canRemove)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: RemoveButton(
              semanticLabel: name.isEmpty
                  ? l10n.finRemoveParticularA11y(n)
                  : l10n.finRemoveNamedA11y(name),
              onTap: widget.enabled ? widget.onRemove : null,
            ),
          ),
      ],
    );

    return UmoCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KeyedSubtree(key: widget.nameKey, child: nameRow),
          if (widget.nameError case final error?) ...[
            const SizedBox(height: 6),
            error,
          ],
          const SizedBox(height: 10),
          KeyedSubtree(
            key: widget.amountKey,
            child: _labelled(
              l10n.finAmount,
              InlinePriceField(
                controller: _amount,
                width: null,
                prefix: widget.currency,
                textAlign: TextAlign.left,
                hasError: widget.amountHasError,
                enabled: widget.enabled,
                semanticLabel: l10n.finParticularAmountA11y(n, widget.currency),
                onChanged: widget.onAmount,
              ),
            ),
          ),
          if (widget.amountError case final error?) ...[
            const SizedBox(height: 6),
            error,
          ],
          const SizedBox(height: 10),
          _labelled(
            l10n.finParticularDescription,
            InlineTextArea(
              controller: _description,
              placeholder: l10n.finAddDetails,
              semanticLabel: l10n.finParticularDescriptionA11y(n),
              enabled: widget.enabled,
              onChanged: widget.onDescription,
            ),
          ),
        ],
      ),
    );
  }
}
