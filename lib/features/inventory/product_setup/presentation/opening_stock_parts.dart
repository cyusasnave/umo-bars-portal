import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/money_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/application/opening_stock_controller.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/open_bottle_counter.dart';

final _total = NumberFormat('#,##0.##', 'en');

/// A decimal quantity (".", or "," on some keyboards, at most 3 decimals).
class DecimalQuantityFormatter extends TextInputFormatter {
  const DecimalQuantityFormatter();

  static final _valid = RegExp(r'^\d{0,9}([.,]\d{0,3})?$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => _valid.hasMatch(newValue.text) ? newValue : oldValue;
}

/// The typed quantity, null while blank or unreadable.
num? parseQuantity(String text) {
  final t = text.trim().replaceAll(',', '.');
  if (t.isEmpty || t == '.') return null;
  return num.tryParse(t);
}

String _grams(num g) => '${formatCount(g.round())} g';

/// The product card at the top of Opening stock (and above the done card):
/// the name 20/25 600, "{category} · Stock item · {pricing}", then the
/// read-only rows (15/20, padding 11 16): Code; for a portion product its
/// portions, bottle size and weights; Unit price or Variants. A row with no
/// value is left out.
class OpeningProductCard extends StatelessWidget {
  const OpeningProductCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = product;
    final kind = p.kind.label(l10n);
    final pricing = p.pricing.label(l10n);
    final category = p.category;
    final meta = category == null
        ? '$kind · $pricing'
        : l10n.openingMeta(category, pricing);

    final rows = <(String, String)>[
      if (p.code case final code?) (l10n.productCode, code),
      if (p.isPortion) ...[
        if (p.sellableAs.isNotEmpty)
          (l10n.openingPortions, p.sellableAs.map((v) => v.name).join(', ')),
        if (p.containerSizeMl case final ml?)
          (l10n.productBottleSize, '${formatCount(ml)} ml'),
        if (p.fullWeightG case final g?) (l10n.openingFullWeight, _grams(g)),
        if (p.emptyWeightG case final g?)
          (
            l10n.openingEmptyWeight,
            p.emptyWeightEstimated
                ? l10n.openingEstimatedGrams(formatCount(g.round()))
                : _grams(g),
          ),
      ] else if (p.isVariable) ...[
        if (p.independentVariants.isNotEmpty)
          (
            l10n.openingVariants,
            p.independentVariants.map((v) => v.name).join(', '),
          ),
      ] else if (p.unitPrice case final price?)
        (l10n.productUnitPrice, formatMoney(price)),
    ];

    // DetailCard draws the hairline above each row, as the board's kv rows.
    return DetailCard(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Semantics(
                header: true,
                child: Text(p.name, style: UmoType.cardTitle),
              ),
              Text(meta, style: UmoType.meta),
            ],
          ),
        ),
        for (final (label, value) in rows)
          KeyValueRow(label: label, value: value, dense: true, small: true),
      ],
    );
  }
}

/// The product card while it loads.
class OpeningProductSkeleton extends StatelessWidget {
  const OpeningProductSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.openingLoadingA11y,
      liveRegion: true,
      child: const ExcludeSemantics(
        child: UmoCard(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              FractionallySizedBox(
                widthFactor: 0.6,
                child: Skeleton(height: 18),
              ),
              FractionallySizedBox(
                widthFactor: 0.75,
                child: Skeleton(height: 14),
              ),
              SizedBox(height: 6),
              Skeleton(height: 14),
              Skeleton(height: 14),
            ],
          ),
        ),
      ),
    );
  }
}

/// The text controllers of one cost section (and a variant's quantity).
class OpeningCostFields {
  OpeningCostFields({bool withQuantity = false})
    : quantity = withQuantity ? TextEditingController() : null;

  final TextEditingController? quantity;
  final amount = TextEditingController();
  final purchaseQuantity = TextEditingController();

  OpeningCost get cost => OpeningCost(
    amount: parseDigits(amount.text),
    purchaseQuantity: parseDigits(purchaseQuantity.text),
  );

  num? get quantityValue =>
      quantity == null ? null : parseQuantity(quantity!.text);

  bool get typed =>
      amount.text.isNotEmpty ||
      purchaseQuantity.text.isNotEmpty ||
      (quantity?.text.isNotEmpty ?? false);

  bool get isValid =>
      cost.isValid && (quantity == null || (quantityValue ?? -1) >= 0);

  void addListener(VoidCallback listener) {
    quantity?.addListener(listener);
    amount.addListener(listener);
    purchaseQuantity.addListener(listener);
  }

  void dispose() {
    quantity?.dispose();
    amount.dispose();
    purchaseQuantity.dispose();
  }
}

/// The ".fld" opening quantity: "Opening quantity (pc)", decimal pad.
class OpeningQuantityField extends StatelessWidget {
  const OpeningQuantityField({
    super.key,
    required this.unit,
    required this.controller,
    this.hasError = false,
  });

  final String unit;
  final TextEditingController controller;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BigInputField(
      style: FieldStyle.solid,
      label: l10n.openingQuantity(unit),
      controller: controller,
      placeholder: l10n.openingEnterQuantity,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: const [DecimalQuantityFormatter()],
      tabularFigures: true,
      hasError: hasError,
    );
  }
}

/// A Cost information section: its header (a variant's name for variable
/// products, with its quantity field first), "Cost for purchase quantity"
/// in RWF and "Purchase quantity", then the live help line that works out
/// the unit cost ("Unit cost: RWF 28,000 per unit").
class OpeningCostSection extends StatelessWidget {
  const OpeningCostSection({
    super.key,
    required this.title,
    required this.fields,
    required this.unit,
    this.subtitle,
    this.showErrors = false,
    this.quantityError,
  });

  final String title;
  final String? subtitle;
  final OpeningCostFields fields;
  final String unit;
  final bool showErrors;

  /// The line under the quantity field once a save was tried.
  final Widget? quantityError;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cost = fields.cost;
    final qty = fields.quantity;
    final pqBad = showErrors && (cost.purchaseQuantity ?? 0) < 1;
    // Also red when the unit cost rounds below RWF 0.01.
    final amountBad =
        showErrors && ((cost.amount ?? 0) < 1 || (!pqBad && !cost.isValid));

    final InventoryHelpLine help;
    if (cost.isValid) {
      help = InventoryHelpLine(
        text: l10n.openingUnitCost(formatMoney(cost.unitCost)),
        tone: InventoryHelpTone.ok,
        icon: Symbols.calculate_rounded,
        live: true,
      );
    } else {
      help = InventoryHelpLine(
        text: l10n.openingCostHelp,
        tone: showErrors ? InventoryHelpTone.error : InventoryHelpTone.hint,
        icon: showErrors ? null : Symbols.info_rounded,
        live: true,
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          FormSectionHeader(title: title, subtitle: subtitle),
          if (qty != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                OpeningQuantityField(
                  unit: unit,
                  controller: qty,
                  hasError: showErrors && (fields.quantityValue ?? -1) < 0,
                ),
                ?quantityError,
              ],
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              MoneyField(
                label: l10n.openingCostForQuantity,
                semanticLabel: l10n.openingCostForQuantityA11y,
                controller: fields.amount,
                hasError: amountBad,
              ),
              BigInputField(
                style: FieldStyle.solid,
                label: l10n.openingPurchaseQuantity,
                controller: fields.purchaseQuantity,
                placeholder: '1',
                keyboardType: TextInputType.number,
                inputFormatters: const [GroupedDigitsFormatter(maxDigits: 6)],
                tabularFigures: true,
                hasError: pqBad,
              ),
            ],
          ),
          help,
        ],
      ),
    );
  }
}

/// "Counted": the bottles so far, "3.51 pc · 3 sealed + 1 open", and the
/// smallest portion in all, "105 Shot in all" (blank or refused open
/// bottles count as nothing until fixed).
class OpeningCountedCard extends StatelessWidget {
  const OpeningCountedCard({
    super.key,
    required this.product,
    required this.sealed,
    required this.open,
  });

  final Product product;
  final int sealed;
  final List<OpenBottle> open;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = countedBottles(product, sealed, open);
    final counted = l10n.openingCountedSummary(
      _total.format(total),
      product.unit,
      formatCount(sealed),
      formatCount(open.length),
    );
    final portions = product.portionVariants;
    final smallest = portions.isEmpty ? null : portions.first;
    final size = smallest?.conversionQuantity ?? 0;
    final inAll = smallest == null || size <= 0
        ? null
        : l10n.openingPortionsInAll(
            (total / size + 1e-9).floor(),
            smallest.name,
          );

    return Semantics(
      container: true,
      label: [l10n.openingCounted, counted, ?inAll].join(', '),
      excludeSemantics: true,
      child: UmoCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: UmoColors.primarySubtle,
                borderRadius: BorderRadius.circular(UmoRadius.tile),
              ),
              child: const Icon(
                Symbols.inventory_2_rounded,
                size: 20,
                color: UmoColors.primaryPressed,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    l10n.openingCounted,
                    style: UmoType.hint.copyWith(
                      fontSize: 13,
                      height: 18 / 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(counted, style: UmoType.amount),
                  if (inAll != null)
                    Text(
                      inAll,
                      style: UmoType.hint.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The card that replaces the form once opening stock is set (or when it
/// already was): the green check, the title, "Opening stock is set once. …"
/// and "Back to products", which closes the screen.
class OpeningDoneCard extends StatelessWidget {
  const OpeningDoneCard({super.key, required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StateCard(
      variant: StateCardVariant.done,
      liveRegion: true,
      icon: Symbols.check_circle_rounded,
      iconFill: true,
      iconColor: UmoColors.glyphGreen,
      title: title,
      body: l10n.openingAlreadyBody,
      actionLabel: l10n.openingBackToProducts,
      onAction: onBack,
    );
  }
}
