import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/fields/inline_fields.dart';
import 'package:umo_bars_portal/core/widgets/fields/text_area.dart';
import 'package:umo_bars_portal/core/widgets/form/add_link.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/features/staff/plans/form/plan_form_controller.dart';
import 'package:umo_bars_portal/features/staff/plans/form/plan_row_card.dart';

/// The Add-ons part (PlanForm board lines 97-118).
class PlanAddOnsPart extends StatelessWidget {
  const PlanAddOnsPart({
    super.key,
    required this.form,
    required this.errors,
    required this.problems,
    required this.onAdd,
  });

  final PlanFormController form;
  final FormErrors<Object> errors;
  final Map<Object, String> problems;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.staffPlanAddOns,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LineList<PlanAddOnRow>(
            items: form.addOns,
            keyOf: (row) => row.key,
            gap: 0,
            itemBuilder: (context, row, index) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AddOnCard(
                form: form,
                row: row,
                index: index,
                errors: errors,
                problems: problems,
              ),
            ),
          ),
          if (form.addOns.isEmpty) ...[
            PlanEmptyCard(text: l10n.staffPlanNoAddOns),
            const SizedBox(height: 10),
          ],
          AddLink(label: l10n.staffPlanAddAddOn, onPressed: onAdd),
        ],
      ),
    );
  }
}

class _AddOnCard extends StatelessWidget {
  const _AddOnCard({
    required this.form,
    required this.row,
    required this.index,
    required this.errors,
    required this.problems,
  });

  final PlanFormController form;
  final PlanAddOnRow row;
  final int index;
  final FormErrors<Object> errors;
  final Map<Object, String> problems;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final typed = row.name.text.trim();
    final name = typed.isEmpty ? l10n.staffPlanAddOnFallback(index + 1) : typed;
    final code = form.currencyCode;
    PlanRowKey key(PlanRowField f) => (row: row.key, field: f);
    bool failed(PlanRowField f) => errors.tried && problems.containsKey(key(f));
    Widget? error(PlanRowField f) => errors.shown(key(f), problems[key(f)]);

    return PlanRowCard(
      bottom: 8,
      blocks: [
        (
          KeyedSubtree(
            key: errors.fieldKey(key(PlanRowField.addOnName)),
            child: PlanRemoveRow(
              removeLabel: l10n.removeNameA11y(name),
              onRemove: () => form.removeAddOn(row),
              fields: [
                PlanFieldLabel(
                  label: l10n.staffPlanFeatureName,
                  child: InlineTextField(
                    controller: row.name,
                    focusNode: row.nameFocus,
                    placeholder: l10n.staffPlanAddOnNamePlaceholder,
                    semanticLabel: l10n.staffPlanAddOnNameA11y(index + 1),
                    hasError: failed(PlanRowField.addOnName),
                  ),
                ),
              ],
            ),
          ),
          error(PlanRowField.addOnName),
        ),
        (
          KeyedSubtree(
            key: errors.fieldKey(key(PlanRowField.addOnPrice)),
            child: PlanFieldLabel(
              label: l10n.staffPlanAddOnPrice,
              child: InlinePriceField(
                controller: row.price,
                focusNode: row.priceFocus,
                width: null,
                prefix: code,
                textAlign: TextAlign.start,
                decimals: form.decimals,
                placeholder: l10n.staffPlanAmountPlaceholder,
                semanticLabel: l10n.staffPlanAddOnPriceA11y(name, code),
                hasError: failed(PlanRowField.addOnPrice),
              ),
            ),
          ),
          error(PlanRowField.addOnPrice),
        ),
        (
          PlanFieldLabel(
            label: l10n.staffPlanDescriptionOptional,
            child: UmoTextArea.inline(
              semanticLabel: l10n.staffPlanAddOnDescriptionA11y(name),
              controller: row.description,
              focusNode: row.descriptionFocus,
              placeholder: l10n.staffPlanAddOnDescriptionPlaceholder,
            ),
          ),
          null,
        ),
        (
          PlanHairlineTop(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PlanSwitchLine(
                  label: l10n.staffPlanRecurring,
                  semanticLabel: l10n.staffPlanAddOnRecurringA11y(name),
                  value: row.recurring,
                  onChanged: (v) => form.setRecurring(row, v),
                  minHeight: 48,
                ),
                PlanSwitchLine(
                  label: l10n.staffPlanActive,
                  semanticLabel: l10n.staffPlanAddOnActiveA11y(name),
                  value: row.active,
                  onChanged: (v) => form.setActive(row, v),
                  minHeight: 48,
                ),
              ],
            ),
          ),
          null,
        ),
      ],
    );
  }
}
