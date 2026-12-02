import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/controls/stepper.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/features/inventory/product_form/application/product_form_controller.dart';
import 'package:umo_bars_portal/features/inventory/product_form/presentation/promotion_picker.dart';
import 'package:umo_bars_portal/features/inventory/product_form/presentation/variants_section.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

/// "Promotion items · Pick products from any category.": a card of items
/// (name over its stock line, a stepper whose − removes at 1 and whose + stops
/// at a stock item's stock), the error line and "+ Add product".
class PromotionItemsSection extends StatelessWidget {
  const PromotionItemsSection({
    super.key,
    required this.form,
    required this.errors,
    required this.problems,
    required this.comboItems,
    required this.onAdd,
    required this.onRetry,
  });

  final ProductFormController form;
  final FormErrors<PfField> errors;
  final Map<PfField, String> problems;
  final AsyncValue<List<Product>> comboItems;
  final VoidCallback onAdd;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = comboItems.value;
    final byId = list == null ? null : {for (final p in list) p.id: p};
    return Semantics(
      container: true,
      label: l10n.pfPromotionItems,
      child: KeyedSubtree(
        key: errors.fieldKey(PfField.items),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            FormSectionHeader(
              title: l10n.pfPromotionItems,
              subtitle: l10n.pfPromotionItemsHint,
            ),
            LineList<PromotionLine>(
              items: form.items,
              keyOf: (line) => line.key,
              inCard: true,
              itemBuilder: (context, line, _) {
                final view = PromotionItemView.of(l10n, line, byId);
                return _ItemRow(form: form, line: line, view: view);
              },
            ),
            if (comboItems.hasError && !comboItems.isLoading)
              InlineRetry(
                message: l10n.errorTitle,
                retryLabel: l10n.tryAgain,
                onRetry: onRetry,
              ),
            ?errors.shown(PfField.items, problems[PfField.items]),
            AddLink(label: l10n.addProduct, onPressed: onAdd),
          ],
        ),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.form, required this.line, required this.view});

  final ProductFormController form;
  final PromotionLine line;
  final PromotionItemView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final quantity = line.quantity.round() < 1 ? 1 : line.quantity.round();
    final sub = view.sub;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(view.name, style: UmoType.body),
                  if (sub != null)
                    Text(
                      sub,
                      style: UmoType.hint.copyWith(
                        fontSize: 13,
                        height: 18 / 13,
                        color: UmoColors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
            UmoStepper(
              value: quantity,
              min: 1,
              max: view.max == null
                  ? null
                  : (view.max! < quantity ? quantity : view.max),
              onChanged: (v) => form.setItemQuantity(line, v),
              onDecreaseAtMin: () => form.removeItem(line),
              decreaseLabel: l10n.fewerNameA11y(view.name),
              increaseLabel: l10n.moreNameA11y(view.name),
              decreaseAtMinLabel: l10n.removeNameA11y(view.name),
            ),
          ],
        ),
      ),
    );
  }
}
