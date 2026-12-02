import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/features/inventory/product_form/application/product_form_controller.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/open_bottle_counter.dart';

const _other = -1;

/// "Bottle size": 350 · 500 · 700 · 750 · 1,000 ml · Other, none chosen on
/// a new product; Other adds "Size printed on the bottle (ml)".
class BottleSizeSection extends StatelessWidget {
  const BottleSizeSection({
    super.key,
    required this.form,
    required this.errors,
    required this.problems,
  });

  final ProductFormController form;
  final FormErrors<PfField> errors;
  final Map<PfField, String> problems;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = l10n.productBottleSize;
    return Semantics(
      container: true,
      label: title,
      child: KeyedSubtree(
        key: errors.fieldKey(PfField.bottleSize),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormSectionHeader(title: title),
            const SizedBox(height: 10),
            ChipScroller<int>(
              semanticLabel: title,
              value: form.bottleOther ? _other : form.bottleChip,
              options: [
                for (final ml in bottleSizeChips)
                  (value: ml, label: l10n.pfMl(formatCount(ml)), icon: null),
                (value: _other, label: l10n.pfBottleSizeOther, icon: null),
              ],
              onChanged: (v) => form.pickBottle(v == _other ? null : v),
            ),
            FormReveal(
              visible: form.bottleOther,
              gapBefore: 10,
              child: BigInputField(
                style: FieldStyle.solid,
                label: l10n.pfBottleSizeOtherLabel,
                placeholder: l10n.pfBottleSizePlaceholder,
                controller: form.otherMl,
                keyboardType: TextInputType.number,
                inputFormatters: digitsOnlyFormatters(maxDigits: 5),
                tabularFigures: true,
                hasError: errors.tried && problems[PfField.bottleSize] != null,
              ),
            ),
            if (errors.shown(PfField.bottleSize, problems[PfField.bottleSize])
                case final line?) ...[
              const SizedBox(height: 10),
              line,
            ],
          ],
        ),
      ),
    );
  }
}

/// "Bottle weight · optional": the full and empty weights (grams) and one
/// live help line: the estimate rule, the content of a full bottle, or the
/// weight error after a failed save.
class BottleWeightSection extends StatelessWidget {
  const BottleWeightSection({
    super.key,
    required this.form,
    required this.errors,
    required this.problems,
  });

  final ProductFormController form;
  final FormErrors<PfField> errors;
  final Map<PfField, String> problems;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = errors.tried ? problems[PfField.weight] : null;
    final full = form.fullGrams;
    final empty = form.emptyGrams ?? 0;
    final estimate = form.estimatedEmptyGrams;
    final content = full == null
        ? 0
        : full - (empty > 0 ? empty : estimate ?? 0);

    var tone = InventoryHelpTone.hint;
    IconData icon = Symbols.scale_rounded;
    var help = l10n.pfEmptyWeightHelp;
    if (error != null) {
      tone = InventoryHelpTone.error;
      icon = Symbols.error_rounded;
      help = error;
    } else if (full != null && content > 0) {
      tone = InventoryHelpTone.ok;
      icon = Symbols.check_circle_rounded;
      final grams = formatCount(content);
      help = empty > 0 ? l10n.pfContent(grams) : l10n.pfContentEstimated(grams);
      if (form.portions.isNotEmpty) {
        final first = form.portions.first;
        final count = form.portionInfo(first).count;
        final portionName = first.name.text.trim();
        if (count != null && count > 0 && portionName.isNotEmpty) {
          help =
              '$help · '
              '${l10n.pfContentPortion(portionName, formatCount((content / count).round()))}';
        }
      }
    }

    final fullBad = errors.tried && form.weightFullError;
    final emptyBad = errors.tried && form.weightEmptyError;
    return Semantics(
      container: true,
      label: l10n.pfBottleWeight,
      child: KeyedSubtree(
        key: errors.fieldKey(PfField.weight),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            FormSectionHeader(
              title: l10n.pfBottleWeight,
              optional: true,
              subtitle: l10n.pfBottleWeightHint,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                BigInputField(
                  style: FieldStyle.solid,
                  label: l10n.pfFullWeight,
                  placeholder: l10n.pfFullWeightPlaceholder,
                  controller: form.fullWeight,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [GroupedDigitsFormatter(maxDigits: 6)],
                  tabularFigures: true,
                  hasError: fullBad,
                  onChanged: (_) => form.serverWeightError = false,
                ),
                BigInputField(
                  style: FieldStyle.solid,
                  label: l10n.pfEmptyWeight,
                  placeholder: estimate != null
                      ? l10n.pfEmptyWeightEstimated(formatCount(estimate))
                      : l10n.pfEmptyWeightPlaceholder,
                  controller: form.empty,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [GroupedDigitsFormatter(maxDigits: 6)],
                  tabularFigures: true,
                  hasError: emptyBad,
                  onChanged: (_) => form.serverWeightError = false,
                ),
              ],
            ),
            InventoryHelpLine(text: help, tone: tone, icon: icon, live: true),
          ],
        ),
      ),
    );
  }
}
