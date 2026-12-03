import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/fields/inline_fields.dart';
import 'package:umo_bars_portal/core/widgets/form/add_link.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/features/staff/plans/form/plan_form_controller.dart';
import 'package:umo_bars_portal/features/staff/plans/form/plan_row_card.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';

/// The Features part (PlanForm board lines 53-75): a card per feature, "No
/// features yet." when there is none, then "+ Add feature".
class PlanFeaturesPart extends StatelessWidget {
  const PlanFeaturesPart({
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
      label: l10n.staffPlanFeatures,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LineList<PlanFeatureRow>(
            items: form.features,
            keyOf: (row) => row.key,
            gap: 0,
            itemBuilder: (context, row, index) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _FeatureCard(
                form: form,
                row: row,
                index: index,
                errors: errors,
                problems: problems,
              ),
            ),
          ),
          if (form.features.isEmpty) ...[
            PlanEmptyCard(text: l10n.staffPlanNoFeatures),
            const SizedBox(height: 10),
          ],
          AddLink(label: l10n.staffPlanAddFeature, onPressed: onAdd),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.form,
    required this.row,
    required this.index,
    required this.errors,
    required this.problems,
  });

  final PlanFormController form;
  final PlanFeatureRow row;
  final int index;
  final FormErrors<Object> errors;
  final Map<Object, String> problems;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final typed = row.name.text.trim();
    final name = typed.isEmpty
        ? l10n.staffPlanFeatureFallback(index + 1)
        : typed;
    PlanRowKey key(PlanRowField f) => (row: row.key, field: f);
    bool failed(PlanRowField f) => errors.tried && problems.containsKey(key(f));
    Widget? error(PlanRowField f) => errors.shown(key(f), problems[key(f)]);
    Widget keyed(PlanRowField f, Widget child) =>
        KeyedSubtree(key: errors.fieldKey(key(f)), child: child);

    return PlanRowCard(
      blocks: [
        (
          keyed(
            PlanRowField.featureName,
            PlanRemoveRow(
              removeLabel: l10n.removeNameA11y(name),
              onRemove: () => form.removeFeature(row),
              fields: [
                PlanFieldLabel(
                  label: l10n.staffPlanFeatureName,
                  child: InlineTextField(
                    controller: row.name,
                    focusNode: row.nameFocus,
                    placeholder: l10n.staffPlanFeatureNamePlaceholder,
                    semanticLabel: l10n.staffPlanFeatureNameA11y(index + 1),
                    hasError: failed(PlanRowField.featureName),
                  ),
                ),
              ],
            ),
          ),
          error(PlanRowField.featureName),
        ),
        (
          keyed(
            PlanRowField.featureType,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                ExcludeSemantics(
                  child: Text(
                    l10n.staffPlanFeatureType,
                    style: UmoType.sectionHeader,
                  ),
                ),
                ChipScroller<String>(
                  bleed: ChipScroller.cardBleed,
                  semanticLabel: l10n.staffPlanFeatureTypeOf(name),
                  value: row.typeId,
                  options: [
                    for (final t in form.source!.featureTypes)
                      (value: t.id, label: enumLabel(t.name), icon: null),
                  ],
                  onChanged: (id) => form.setFeatureType(row, id),
                ),
              ],
            ),
          ),
          error(PlanRowField.featureType),
        ),
        (
          keyed(
            PlanRowField.featureValue,
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 8,
              children: [
                Expanded(
                  child: PlanFieldLabel(
                    label: l10n.staffPlanFeatureValue,
                    child: InlineTextField(
                      controller: row.value,
                      focusNode: row.valueFocus,
                      placeholder: l10n.staffPlanFeatureValuePlaceholder,
                      semanticLabel: l10n.staffPlanFeatureValueOf(name),
                      hasError: failed(PlanRowField.featureValue),
                    ),
                  ),
                ),
                SizedBox(
                  width: 88,
                  child: PlanFieldLabel(
                    label: l10n.staffPlanFeatureOrder,
                    child: PlanNumberField(
                      controller: row.order,
                      focusNode: row.orderFocus,
                      placeholder: '0',
                      semanticLabel: l10n.staffPlanFeatureOrderOf(name),
                    ),
                  ),
                ),
              ],
            ),
          ),
          error(PlanRowField.featureValue),
        ),
        (
          PlanHairlineTop(
            gap: 6,
            child: PlanSwitchLine(
              label: l10n.staffPlanHighlighted,
              semanticLabel: l10n.staffPlanHighlightName(name),
              value: row.highlighted,
              onChanged: (v) => form.setHighlighted(row, v),
              minHeight: 44,
            ),
          ),
          null,
        ),
      ],
    );
  }
}
