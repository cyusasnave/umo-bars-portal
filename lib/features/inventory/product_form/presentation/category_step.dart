import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/inventory/product_form/application/product_form_controller.dart';
import 'package:umo_bars_portal/features/inventory/product_form/presentation/variants_section.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';

const _promotions = '\u0000promotions';

/// New product's first step (aria "Category"): "Category" with "Manage" at
/// the right, then one sideways radio row of every product category in
/// server order and "Promotions". The type follows the pick. With no
/// category yet only Promotions is offered (critic 45).
class CategorySection extends StatelessWidget {
  const CategorySection({
    super.key,
    required this.form,
    required this.categories,
    required this.errors,
    required this.onManage,
    required this.onRetry,
  });

  final ProductFormController form;
  final AsyncValue<List<InventoryCategory>> categories;
  final FormErrors<PfField> errors;
  final VoidCallback onManage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = categories.value;
    final Widget body;
    if (list != null) {
      final selected = form.kind == ProductKind.promotion
          ? _promotions
          : form.categoryId;
      body = ChipScroller<String>(
        semanticLabel: l10n.pfCategory,
        value: selected,
        options: [
          for (final c in list) (value: c.id, label: c.name, icon: null),
          (value: _promotions, label: l10n.pfPromotions, icon: null),
        ],
        onChanged: (id) {
          if (id == _promotions) {
            form.pickPromotions();
          } else {
            form.pickCategory(list.firstWhere((c) => c.id == id));
          }
        },
      );
    } else if (categories.hasError && !categories.isLoading) {
      body = ErrorStateView(error: categories.error!, onRetry: onRetry);
    } else {
      body = Semantics(
        label: l10n.pfLoadingA11y,
        child: const OptionChipPlaceholders(widths: [96, 96, 96]),
      );
    }
    return Semantics(
      container: true,
      label: l10n.pfCategory,
      child: KeyedSubtree(
        key: errors.fieldKey(PfField.category),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            sectionHeaderWithLink(
              context,
              title: l10n.pfCategory,
              linkLabel: l10n.pfManage,
              onPressed: onManage,
            ),
            body,
            ?errors.shown(PfField.category, _error(l10n)),
          ],
        ),
      ),
    );
  }

  String? _error(AppLocalizations l10n) =>
      form.categoryId == null && form.kind != ProductKind.promotion
      ? l10n.pfChooseCategory
      : null;
}

/// Edit's type card: the type's icon in a 36 pt tile, "Stock item ·
/// Portion pricing" (a promotion says "Promotion") over "The type can't
/// change once a product is saved."
class ProductTypeCard extends StatelessWidget {
  const ProductTypeCard({super.key, required this.form});

  final ProductFormController form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = form.kind ?? ProductKind.stockItem;
    final pricing = form.pricing;
    final label = kind == ProductKind.promotion || pricing == null
        ? kind.label(l10n)
        : l10n.pfTypePricing(kind.label(l10n), pricing.label(l10n));
    final icon = switch (kind) {
      ProductKind.stockItem => Symbols.inventory_2_rounded,
      ProductKind.madeToOrder => Symbols.restaurant_rounded,
      ProductKind.promotion => Symbols.loyalty_rounded,
    };
    return MergeSemantics(
      child: UmoCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: UmoColors.tile,
                borderRadius: BorderRadius.circular(UmoRadius.tile),
              ),
              child: Icon(icon, size: 20, color: UmoColors.tileIcon),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(label, style: UmoType.bodySemibold),
                  Text(l10n.pfTypeLocked, style: UmoType.hint),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Shows on POS under" (a promotion: every product category) or, on Edit,
/// "Category" (the categories of the product's own type, plus its current
/// one). Nothing is preselected on a new promotion.
class CategoryChipsSection extends StatelessWidget {
  const CategoryChipsSection({
    super.key,
    required this.form,
    required this.categories,
    required this.errors,
    required this.onRetry,
  });

  final ProductFormController form;
  final AsyncValue<List<InventoryCategory>> categories;
  final FormErrors<PfField> errors;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final promotion = form.kind == ProductKind.promotion;
    final title = promotion ? l10n.productShowsOnPosUnder : l10n.pfCategory;
    final all = categories.value;
    final Widget body;
    if (all != null) {
      final service = form.kind == ProductKind.madeToOrder;
      final options = [
        for (final c in all)
          if (promotion || c.isService == service || c.id == form.categoryId) c,
      ];
      body = options.isEmpty
          ? InlineNotice.compact(text: l10n.categoriesEmptyBody)
          : ChipScroller<String>(
              semanticLabel: title,
              value: form.categoryId,
              options: [
                for (final c in options)
                  (value: c.id, label: c.name, icon: null),
              ],
              onChanged: form.pickShowsUnder,
            );
    } else if (categories.hasError && !categories.isLoading) {
      body = InlineRetry(
        message: l10n.errorTitle,
        retryLabel: l10n.tryAgain,
        onRetry: onRetry,
      );
    } else {
      body = const OptionChipPlaceholders(widths: [96, 96, 96]);
    }
    return Semantics(
      container: true,
      label: title,
      child: KeyedSubtree(
        key: errors.fieldKey(PfField.showsUnder),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            FormSectionHeader(title: title),
            body,
            ?errors.shown(
              PfField.showsUnder,
              form.categoryId == null ? l10n.pfChooseShowsUnder : null,
            ),
          ],
        ),
      ),
    );
  }
}
