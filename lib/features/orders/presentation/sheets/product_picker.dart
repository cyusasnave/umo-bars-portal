import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/widgets/picker_sheet.dart';
import 'package:umo_bars_portal/features/orders/domain/order_labels.dart';

/// The Closed filter's Product picker: a tall sheet titled "Product" with the
/// search focused, paging GET /core/product?search= (name and code only).
/// A product with variants is one row per variant, its product's name under
/// it; [selected] (the draft's product name) carries the check. Search only:
/// scanning waits for M4's scanner.
///
/// Resolves to the tapped row, or null when dismissed or when the business
/// changes. Open it from a `runSheetFlow` step, never over another sheet.
Future<ProductPick?> showProductPicker(
  BuildContext context, {
  String? selected,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context, rootNavigator: true);
  final l10n = context.l10n;
  // Nothing opens over the picker, so the root navigator's top route is it.
  var open = true;
  final switched = container.listen(activeBusinessIdProvider, (prev, next) {
    if (open && prev != next) {
      open = false;
      navigator.maybePop();
    }
  });
  try {
    return await showPickerSheet<ProductPick>(
      context,
      title: l10n.ordersFilterProduct,
      searchPlaceholder: l10n.ordersProductSearch,
      fetch: (query, page, cancelToken) => container
          .read(lookupRepositoryProvider)
          .productPicks(query, page, cancelToken),
      titleOf: (pick) => pick.name,
      subtitleOf: (pick) {
        final product = pick.productName;
        return product == null || sameName(product, pick.name) ? null : product;
      },
      isSelected: selected == null
          ? null
          : (pick) => sameName(pick.name, selected),
      idOf: (pick) => pick.id.isEmpty ? null : pick.id,
      noResults: l10n.ordersProductNoMatch,
      loadingLabel: l10n.ordersProductsLoadingA11y,
    );
  } finally {
    open = false;
    switched.close();
  }
}
