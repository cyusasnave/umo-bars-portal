import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/controls/option_cards.dart';
import 'package:umo_bars_portal/core/widgets/fields/money_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/features/inventory/product_form/application/product_form_controller.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';

/// "Pricing structure": the sideways cards Fixed price · Variable pricing
/// (· Portion pricing for a stock item), each read with the portal's hint.
/// Nothing is chosen on a new product (owner answer 7); on Edit the cards
/// stay active and a change is allowed silently (owner answer 5).
class PricingSection extends StatelessWidget {
  const PricingSection({super.key, required this.form, required this.errors});

  final ProductFormController form;
  final FormErrors<PfField> errors;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stock = form.kind == ProductKind.stockItem;
    final items = [
      OptionCardItem(
        value: ProductPricing.fixed,
        icon: Symbols.sell_rounded,
        title: l10n.productPricingFixed,
        semanticHint: stock ? l10n.pfFixedHint : l10n.pfFixedHintService,
      ),
      OptionCardItem(
        value: ProductPricing.variable,
        icon: Symbols.stacks_rounded,
        title: l10n.productPricingVariable,
        semanticHint: stock ? l10n.pfVariableHint : l10n.pfVariableHintService,
      ),
      if (stock)
        OptionCardItem(
          value: ProductPricing.portion,
          icon: Symbols.local_bar_rounded,
          title: l10n.productPricingPortion,
          semanticHint: l10n.pfPortionHint,
        ),
    ];
    return KeyedSubtree(
      key: errors.fieldKey(PfField.pricing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          FormSectionHeader(title: l10n.pfPricing),
          OptionCardScroller<ProductPricing>(
            items: items,
            value: form.pricing,
            semanticLabel: l10n.pfPricing,
            onChanged: form.setPricing,
          ),
          ?errors.shown(
            PfField.pricing,
            form.pricing == null ? l10n.pfPricingRequired : null,
          ),
        ],
      ),
    );
  }
}

/// The fixed price ("Unit price" for a stock item, "Price" made to order)
/// or a promotion's "Promotion price", with its error line.
class PriceField extends StatelessWidget {
  const PriceField({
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
    final label = switch (form.kind) {
      ProductKind.promotion => l10n.productPromotionPrice,
      ProductKind.madeToOrder => l10n.pfPrice,
      _ => l10n.productUnitPrice,
    };
    final error = problems[PfField.price];
    return KeyedSubtree(
      key: errors.fieldKey(PfField.price),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          MoneyField(
            label: label,
            controller: form.price,
            hasError: errors.tried && error != null,
          ),
          ?errors.shown(PfField.price, error),
        ],
      ),
    );
  }
}
