import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/fields/inline_fields.dart';
import 'package:umo_bars_portal/core/widgets/fields/text_area.dart';
import 'package:umo_bars_portal/core/widgets/form/add_link.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/features/staff/plans/form/plan_form_controller.dart';
import 'package:umo_bars_portal/features/staff/plans/form/plan_row_card.dart';

/// The Tiers part (PlanForm board lines 77-95). No overlap or max ≥ min
/// check, as on the board and the portal.
class PlanTiersPart extends StatelessWidget {
  const PlanTiersPart({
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
      label: l10n.staffPlanTiers,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LineList<PlanTierRow>(
            items: form.tiers,
            keyOf: (row) => row.key,
            gap: 0,
            itemBuilder: (context, row, index) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _TierCard(
                form: form,
                row: row,
                index: index,
                errors: errors,
                problems: problems,
              ),
            ),
          ),
          if (form.tiers.isEmpty) ...[
            PlanEmptyCard(text: l10n.staffPlanNoTiers),
            const SizedBox(height: 10),
          ],
          AddLink(label: l10n.staffPlanAddTier, onPressed: onAdd),
        ],
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.form,
    required this.row,
    required this.index,
    required this.errors,
    required this.problems,
  });

  final PlanFormController form;
  final PlanTierRow row;
  final int index;
  final FormErrors<Object> errors;
  final Map<Object, String> problems;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final n = index + 1;
    final code = form.currencyCode;
    PlanRowKey key(PlanRowField f) => (row: row.key, field: f);
    bool failed(PlanRowField f) => errors.tried && problems.containsKey(key(f));
    Widget? error(PlanRowField f) => errors.shown(key(f), problems[key(f)]);

    return PlanRowCard(
      blocks: [
        (
          KeyedSubtree(
            key: errors.fieldKey(key(PlanRowField.tierMin)),
            child: PlanRemoveRow(
              removeLabel: l10n.staffPlanTierRemove(n),
              onRemove: () => form.removeTier(row),
              fields: [
                PlanFieldLabel(
                  label: l10n.staffPlanTierMin,
                  child: PlanNumberField(
                    controller: row.min,
                    focusNode: row.minFocus,
                    placeholder: '1',
                    semanticLabel: l10n.staffPlanTierMinA11y(n),
                    hasError: failed(PlanRowField.tierMin),
                  ),
                ),
                PlanFieldLabel(
                  label: l10n.staffPlanTierMaxOptional,
                  child: PlanNumberField(
                    controller: row.max,
                    focusNode: row.maxFocus,
                    placeholder: l10n.staffPlanTierNoLimit,
                    semanticLabel: l10n.staffPlanTierMaxA11y(n),
                  ),
                ),
              ],
            ),
          ),
          error(PlanRowField.tierMin),
        ),
        (
          KeyedSubtree(
            key: errors.fieldKey(key(PlanRowField.tierPrice)),
            child: PlanFieldLabel(
              label: l10n.staffPlanTierUnitPrice,
              child: InlinePriceField(
                controller: row.price,
                focusNode: row.priceFocus,
                width: null,
                prefix: code,
                textAlign: TextAlign.start,
                decimals: form.decimals,
                placeholder: l10n.staffPlanAmountPlaceholder,
                semanticLabel: l10n.staffPlanTierUnitPriceA11y(n, code),
                hasError: failed(PlanRowField.tierPrice),
              ),
            ),
          ),
          error(PlanRowField.tierPrice),
        ),
        (
          PlanFieldLabel(
            label: l10n.staffPlanDescriptionOptional,
            child: UmoTextArea.inline(
              semanticLabel: l10n.staffPlanTierDescriptionA11y(n),
              controller: row.description,
              focusNode: row.descriptionFocus,
              placeholder: l10n.staffPlanTierDescriptionPlaceholder,
            ),
          ),
          null,
        ),
      ],
    );
  }
}
