import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/record_row.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/stock_text.dart';

/// A row's second line: "Bar · 86 pc", "Kitchen · Made to order",
/// "Promotion · on Bar". A missing category is left out.
String productRowMeta(AppLocalizations l10n, Product p) {
  final category = p.category;
  return switch (p.kind) {
    ProductKind.promotion =>
      category == null
          ? l10n.productKindPromotion
          : l10n.productPromotionOn(category),
    ProductKind.madeToOrder => [
      ?category,
      l10n.productKindMadeToOrder,
    ].join(' · '),
    ProductKind.stockItem => [?category, ?stockText(l10n, p)].join(' · '),
  };
}

/// A product in the Products card (Canvas 4 ".orow"): the wrapping name and
/// its price on line 1, the meta and at most one chip (Not for sale > No
/// opening stock > Out of stock > Low stock) on line 2, the chevron. Read as
/// "name, meta, price, chip".
///
/// With [leaving] the row fades and its height closes in 250 ms (ease-in),
/// then [onLeft] runs; Reduce Motion skips the animation.
class ProductRow extends StatefulWidget {
  const ProductRow({
    super.key,
    required this.product,
    required this.currency,
    required this.onTap,
    this.leaving = false,
    this.onLeft,
  });

  final Product product;
  final String currency;
  final VoidCallback onTap;
  final bool leaving;
  final VoidCallback? onLeft;

  @override
  State<ProductRow> createState() => _ProductRowState();
}

class _ProductRowState extends State<ProductRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _leave = AnimationController(
    vsync: this,
    duration: UmoMotion.close,
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _leave,
    curve: UmoMotion.easeIn.flipped,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLeave();
  }

  @override
  void didUpdateWidget(ProductRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeLeave();
  }

  void _maybeLeave() {
    if (!widget.leaving || _started) return;
    _started = true;
    if (UmoMotion.reduced(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _left());
      return;
    }
    _leave.reverse().whenComplete(_left);
  }

  void _left() {
    if (mounted) widget.onLeft?.call();
  }

  @override
  void dispose() {
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = widget.product;
    final chip = p.chip;
    final chipLabel = chip?.label(l10n);
    final meta = productRowMeta(l10n, p);
    Widget row = RecordRow(
      title: p.name,
      amount: priceText(l10n, p, currency: widget.currency),
      meta: meta.isEmpty ? null : meta,
      chip: chip == null
          ? null
          : StatusChip(label: chipLabel!, tone: chip.tone),
      chipLabel: chipLabel,
      onTap: widget.onTap,
    );
    if (widget.leaving) {
      row = IgnorePointer(
        child: ExcludeSemantics(
          child: FadeTransition(
            opacity: _curve,
            child: SizeTransition(
              sizeFactor: _curve,
              alignment: Alignment.topCenter,
              child: row,
            ),
          ),
        ),
      );
    }
    return row;
  }
}
