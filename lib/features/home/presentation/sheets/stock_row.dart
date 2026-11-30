import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/home/data/home_models.dart';

/// One out-of-stock product, straight on the sheet (min 72, padding 10 16 10
/// 20, gap 12): the 44 pt image tile, the name (600, wraps), the red
/// "Out of stock" chip and the product code, then the "Purchase" pill when
/// [onPurchase] is given (CREATE on /inventory/purchases). At the
/// accessibility text sizes the pill moves under the name.
class StockRow extends StatelessWidget {
  const StockRow({super.key, required this.alert, this.onPurchase});

  final StockAlert alert;
  final VoidCallback? onPurchase;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final texts = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(alert.product, style: UmoType.bodySemibold),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusChip(
                label: l10n.homeOutOfStockTitle,
                icon: Symbols.block_rounded,
                tone: ChipTone.danger,
                fontSize: 13,
              ),
              if (alert.productCode.isNotEmpty)
                Text(alert.productCode, style: UmoType.footnote),
            ],
          ),
        ],
      ),
    );
    final tile = _StockImage(url: alert.productImage);
    final purchase = onPurchase == null
        ? null
        : _PurchasePill(product: alert.product, onPressed: onPurchase!);

    final Widget content;
    if (purchase != null && umoLargeText(context)) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Row(
            spacing: 12,
            children: [
              tile,
              Expanded(child: texts),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 56),
            child: purchase,
          ),
        ],
      );
    } else {
      content = Row(
        spacing: 12,
        children: [
          tile,
          Expanded(child: texts),
          ?purchase,
        ],
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 72),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 16, 10),
        child: content,
      ),
    );
  }
}

/// The 40 pt tinted "Purchase" pill, read as "Purchase Primus 72 cl". The
/// 4 pt above and below it also take the tap, so the target is 48 pt.
class _PurchasePill extends StatelessWidget {
  const _PurchasePill({required this.product, required this.onPressed});

  final String product;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Its own 48 pt node, read after the product rather than taking the row.
    return Semantics(
      container: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: UmoButton(
            label: l10n.homePurchase,
            onPressed: onPressed,
            kind: UmoButtonKind.tinted,
            size: UmoButtonSize.pill,
            icon: Symbols.add_shopping_cart_rounded,
            semanticLabel: l10n.homePurchaseA11y(product),
          ),
        ),
      ),
    );
  }
}

/// 44 × 44, radius 12, #F4F4F5: the product image when the API sends a web
/// address, else `inventory_2` 24 pt #52525B. Decorative.
class _StockImage extends StatelessWidget {
  const _StockImage({required this.url});

  final String? url;

  static const _size = 44.0;

  @override
  Widget build(BuildContext context) {
    const glyph = Center(
      child: Icon(
        Symbols.inventory_2_rounded,
        size: 24,
        color: UmoColors.textSecondary,
      ),
    );
    final uri = url == null ? null : Uri.tryParse(url!);
    final web = uri != null && (uri.isScheme('http') || uri.isScheme('https'));
    final reduced = UmoMotion.reduced(context);
    return ExcludeSemantics(
      child: Container(
        width: _size,
        height: _size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: UmoColors.tile,
          borderRadius: BorderRadius.circular(UmoRadius.stockTile),
        ),
        child: !web
            ? glyph
            : Image.network(
                url!,
                fit: BoxFit.cover,
                width: _size,
                height: _size,
                cacheWidth: (_size * MediaQuery.devicePixelRatioOf(context))
                    .round(),
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => glyph,
                frameBuilder: (context, child, frame, wasSync) {
                  if (wasSync) return child;
                  return AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: reduced ? Duration.zero : UmoMotion.select,
                    curve: UmoMotion.ease,
                    child: child,
                  );
                },
              ),
      ),
    );
  }
}

/// A placeholder in the row's shape while the first page loads.
class StockRowSkeleton extends StatelessWidget {
  const StockRowSkeleton({super.key, this.withAction = true});

  final bool withAction;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 72),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 16, 10),
        child: Row(
          spacing: 12,
          children: [
            const Skeleton(width: 44, height: 44, radius: UmoRadius.stockTile),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Skeleton(width: 140, height: 16),
                  Skeleton(width: 120, height: 14),
                ],
              ),
            ),
            if (withAction)
              const Skeleton(width: 104, height: 40, radius: UmoRadius.pill),
          ],
        ),
      ),
    );
  }
}
