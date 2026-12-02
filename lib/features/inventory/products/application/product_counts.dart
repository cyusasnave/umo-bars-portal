import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/live_counts.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/features/inventory/products/application/products_list.dart';
import 'package:umo_bars_portal/features/inventory/products/data/products_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';

/// The five quick chips' counts (size=1 each, in parallel) with the current
/// search and the APPLIED sheet filters plus each chip's own params. They
/// re-read after the debounced search, a filter change, pull to refresh
/// ([LiveCountsNotifier.refresh]), any `inventoryChanged(products)` bump and
/// a business switch. Read them through [productChipCounts].
final productCountsProvider =
    NotifierProvider.autoDispose<ProductCounts, LiveCounts<ProductsChip>?>(
      ProductCounts.new,
    );

class ProductCounts extends LiveCountsNotifier<ProductsChip> {
  @override
  LiveCountsQuery<ProductsChip>? query() {
    ref.watch(inventoryChangedProvider(InventoryTopic.products));
    if (ref.watch(allowsProvider(InventoryGates.products)) != true) return null;
    final search = ref.watch(productsSearchProvider);
    final filters = ref.watch(productsFiltersProvider);
    return LiveCountsQuery(
      path: productsPath,
      params: {
        for (final chip in ProductsChip.values)
          if (!ProductsQuery(chip: chip, filters: filters).impossible)
            chip: ProductsQuery(
              search: search,
              chip: chip,
              filters: filters,
            ).params(size: 1),
      },
    );
  }
}

/// What the chips show: a count per chip, missing while unknown or failed
/// (label alone, never 0). A chip that can't match the applied filters
/// (Not for sale with "Available for sale: Yes") reads 0 without a call.
Map<ProductsChip, int> productChipCounts(
  LiveCounts<ProductsChip>? counts,
  ProductsFilters filters,
) => {
  ...?counts?.counts,
  for (final chip in ProductsChip.values)
    if (ProductsQuery(chip: chip, filters: filters).impossible) chip: 0,
};
