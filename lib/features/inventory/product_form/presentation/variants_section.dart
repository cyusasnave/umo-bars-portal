import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/controls/remove_button.dart';
import 'package:umo_bars_portal/core/widgets/fields/inline_fields.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/inventory/product_form/application/product_form_controller.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';

/// At this text size a row's name goes above its amount (critic 67).
bool stackRowFields(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(17) > 17 * 1.6;

/// A section title with its right-hand link ("Manage", "Portion sizes").
/// At the largest text sizes the link goes under the title, so the title
/// never breaks inside a word.
Widget sectionHeaderWithLink(
  BuildContext context, {
  required String title,
  required String linkLabel,
  required VoidCallback onPressed,
}) {
  final link = FormSectionHeader.link(label: linkLabel, onPressed: onPressed);
  if (!stackRowFields(context)) {
    return FormSectionHeader(title: title, action: link);
  }
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FormSectionHeader(title: title),
      Align(alignment: AlignmentDirectional.centerStart, child: link),
    ],
  );
}

/// The board's left-aligned "+ Add …" text link (.tlink, padding-left 4).
class AddLink extends StatelessWidget {
  const AddLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.inline = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Inside a wrapping row: no inset, no alignment of its own.
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final button = UmoTextButton(
      label: label,
      onPressed: onPressed,
      icon: Symbols.add_rounded,
      fontSize: 15,
      padding: EdgeInsetsDirectional.only(start: inline ? 0 : 4, end: 8),
    );
    if (inline) return button;
    return Align(alignment: AlignmentDirectional.centerStart, child: button);
  }
}

/// Variable pricing's "Variants": a card of rows (name, price, remove),
/// the error line, then "+ Add variant".
class VariantsSection extends StatelessWidget {
  const VariantsSection({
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
    final stock = form.kind == ProductKind.stockItem;
    final flag = errors.tried && problems[PfField.variants] != null;
    final stacked = stackRowFields(context);
    return Semantics(
      container: true,
      label: l10n.pfVariants,
      child: KeyedSubtree(
        key: errors.fieldKey(PfField.variants),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            FormSectionHeader(
              title: l10n.pfVariants,
              subtitle: stock
                  ? l10n.pfVariantsHintStock
                  : l10n.pfVariantsHintService,
            ),
            LineList<VariantLine>(
              items: form.variants,
              keyOf: (line) => line.key,
              inCard: true,
              itemBuilder: (context, line, _) {
                final named = line.name.text.trim();
                final nameField = InlineTextField(
                  controller: line.name,
                  placeholder: l10n.pfVariantName,
                  autofocus: form.justAdded == line.key,
                  textCapitalization: TextCapitalization.words,
                  hasError: flag && form.variantNameBad(line),
                );
                final priceField = InlinePriceField(
                  controller: line.price,
                  width: stacked ? null : 128,
                  semanticLabel: named.isEmpty
                      ? l10n.pfPriceOfVariant
                      : l10n.pfPriceOf(named),
                  hasError: flag && form.variantPriceBad(line),
                );
                final remove = RemoveButton(
                  semanticLabel: named.isEmpty
                      ? l10n.pfRemoveVariant
                      : l10n.removeNameA11y(named),
                  onTap: () => form.removeVariant(line),
                );
                return Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: stacked
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 8,
                            children: [
                              nameField,
                              Row(
                                spacing: 12,
                                children: [
                                  Expanded(child: priceField),
                                  remove,
                                ],
                              ),
                            ],
                          )
                        : Row(
                            spacing: 12,
                            children: [
                              Expanded(child: nameField),
                              priceField,
                              remove,
                            ],
                          ),
                  ),
                );
              },
            ),
            ?errors.shown(PfField.variants, problems[PfField.variants]),
            AddLink(label: l10n.pfAddVariant, onPressed: form.addVariant),
          ],
        ),
      ),
    );
  }
}
