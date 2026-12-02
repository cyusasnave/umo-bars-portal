import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/filter_sheet.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/features/inventory/products/application/products_list.dart';

/// "Filter products" (Canvas 4 ProductsFilter): Category (Any + every
/// product category by name, server order) and Available for sale (Any ·
/// Yes · No), with the live "Show N products" counted with the current chip
/// and search. Starts from [applied]; [appliedCount] is the list's own
/// total, so the button needs no request until the draft changes. Resolves
/// to the filters to apply, or null when closed. A business switch closes
/// it.
Future<ProductsFilters?> showProductsFilterSheet(
  BuildContext context, {
  required ProductsFilters applied,
  int? appliedCount,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final kept = [
    container.listen(productCategoriesProvider, (_, _) {}),
    container.listen(productsListProvider, (_, _) {}),
  ];
  final l10n = context.l10n;
  try {
    final result = await showWhileSameBusiness(
      context,
      () => showFilterSheet<ProductsFilters>(
        context,
        title: l10n.productsFilterTitle,
        initial: applied,
        cleared: ProductsFilters.none,
        sections: (context, scope) => [_ProductsFilterGroups(scope: scope)],
        count: (draft, cancelToken) => container
            .read(productsListProvider.notifier)
            .count(draft, cancelToken),
        showLabel: l10n.productsFilterShow,
        noMatchLabel: l10n.productsFilterNoMatch,
        fallbackLabel: l10n.productsFilterShowNoCount,
        initialCount: appliedCount,
        clearAllLabel: l10n.clearAll,
      ),
    );
    return switch (result) {
      FilterApplied(:final draft) => draft,
      _ => null,
    };
  } finally {
    for (final subscription in kept) {
      subscription.close();
    }
  }
}

class _ProductsFilterGroups extends ConsumerWidget {
  const _ProductsFilterGroups({required this.scope});

  final FilterSheetScope<ProductsFilters> scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = scope.draft;
    final update = scope.update;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: [
        _categoryGroup(context, ref),
        OptionChipGroup<bool?>(
          title: l10n.productsFilterForSale,
          toggleOff: false,
          options: [
            (value: null, label: l10n.filterAny, icon: null),
            (value: true, label: l10n.yes, icon: null),
            (value: false, label: l10n.no, icon: null),
          ],
          value: draft.forSale,
          onChanged: (v) => update(draft.copyWith(forSale: v)),
        ),
      ],
    );
  }

  /// Placeholder pills while the categories load, "Couldn't load these
  /// options. · Retry" when they failed, else Any + the names (an applied
  /// name the list no longer has stays, so it can be seen and cleared).
  Widget _categoryGroup(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final title = l10n.productsFilterCategory;
    final draft = scope.draft;
    final options = ref.watch(productCategoriesProvider);
    if (options.isLoading || !(options.hasValue || options.hasError)) {
      return OptionChipSection(
        title: title,
        child: Semantics(
          container: true,
          label: l10n.listLoadingA11y,
          child: const OptionChipPlaceholders(),
        ),
      );
    }
    if (!options.hasValue) {
      return OptionChipSection(
        title: title,
        child: InlineRetry(
          message: l10n.filterOptionsLoadFailed,
          retryLabel: l10n.retry,
          onRetry: () => ref.invalidate(productCategoriesProvider),
        ),
      );
    }
    final names = <String>[
      for (final category in options.requireValue)
        if (category.name.trim().isNotEmpty) category.name.trim(),
    ];
    final value = draft.category;
    if (value != null && !names.contains(value)) names.add(value);
    return OptionChipGroup<String?>(
      title: title,
      toggleOff: false,
      options: [
        (value: null, label: l10n.filterAny, icon: null),
        for (final name in names) (value: name, label: name, icon: null),
      ],
      value: value,
      onChanged: (v) => scope.update(draft.copyWith(category: v)),
    );
  }
}
