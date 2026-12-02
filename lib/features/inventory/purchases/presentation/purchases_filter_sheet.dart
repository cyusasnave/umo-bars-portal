import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/filter_sheet.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/purchases/application/purchase_filters.dart';
import 'package:umo_bars_portal/features/inventory/purchases/application/purchases_lists.dart';
import 'package:umo_bars_portal/features/orders/presentation/sheets/product_picker.dart';

typedef _FlowState = ({PurchaseFilters draft, bool picker});

/// "Filter purchases" (Canvas 4), starting from [applied]. [appliedCount] is
/// the list's own total, so the button needs no request until the draft
/// changes. Resolves to the filters to apply, or null when closed.
///
/// Supplier chips come from GET /core/supplier (names, de-duplicated),
/// Payment mode chips from the sales accounts (as the portal), and the
/// Product row hands off to M3's search-only product picker, then reopens
/// the filter with the draft kept.
Future<PurchaseFilters?> showPurchasesFilterSheet(
  BuildContext context, {
  required PurchaseFilters applied,
  int? appliedCount,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final businessId = container.read(activeBusinessIdProvider);
  final kept = [
    container.listen(suppliersProvider, (_, _) {}),
    container.listen(paymentModesProvider, (_, _) {}),
    container.listen(purchasesListProvider, (_, _) {}),
  ];
  try {
    return await runSheetFlow<_FlowState, PurchaseFilters>(
      context,
      initial: (draft: applied, picker: false),
      step: (state) async {
        if (container.read(activeBusinessIdProvider) != businessId) {
          return const SheetStep.done();
        }
        final current = state.draft;
        if (state.picker) {
          final pick = await showProductPicker(
            context,
            selected: current.product,
          );
          return SheetStep.next((
            draft: pick == null
                ? current
                : current.copyWith(product: pick.name),
            picker: false,
          ));
        }
        final l10n = context.l10n;
        final result = await showFilterSheet<PurchaseFilters>(
          context,
          title: l10n.purchasesFilterTitle,
          initial: current,
          cleared: PurchaseFilters.none,
          isCleared: (draft) => draft.isEmpty,
          sections: (context, scope) => [_Groups(scope: scope)],
          count: (draft, cancelToken) => container
              .read(purchasesListProvider.notifier)
              .count(draft, cancelToken),
          showLabel: l10n.purchasesFilterShow,
          noMatchLabel: l10n.purchasesFilterNoMatch,
          fallbackLabel: l10n.purchasesFilterShowNoCount,
          initialCount: current == applied ? appliedCount : null,
          clearAllLabel: l10n.clearAll,
        );
        return switch (result) {
          null => const SheetStep.done(),
          FilterApplied(:final draft) => SheetStep.done(draft),
          FilterHandOff(:final draft) => SheetStep.next((
            draft: draft,
            picker: true,
          )),
        };
      },
    );
  } finally {
    for (final subscription in kept) {
      subscription.close();
    }
  }
}

/// SUPPLIER, PAYMENT MODE (option chips, Any first) and PRODUCT (the row
/// card). A business switch closes the sheet.
class _Groups extends ConsumerWidget {
  const _Groups({required this.scope});

  final FilterSheetScope<PurchaseFilters> scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      final route = ModalRoute.of(context);
      if (previous != next && route != null && route.isCurrent) {
        Navigator.of(context).pop();
      }
    });
    final l10n = context.l10n;
    final draft = scope.draft;
    final update = scope.update;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: [
        ?_lookupGroup(
          context,
          ref,
          title: l10n.purchasesFilterSupplier,
          provider: suppliersProvider,
          nameOf: (supplier) => supplier.name,
          value: draft.supplier,
          onChanged: (v) => update(draft.copyWith(supplier: v)),
        ),
        ?_lookupGroup(
          context,
          ref,
          title: l10n.ordersFilterPaymentMode,
          provider: paymentModesProvider,
          nameOf: (mode) => mode.ledgerName,
          value: draft.paymentMode,
          onChanged: (v) => update(draft.copyWith(paymentMode: v)),
        ),
        OptionChipSection(
          title: l10n.ordersFilterProduct,
          child: FilterPickerRow(
            placeholder: l10n.ordersFilterAnyProduct,
            value: draft.product,
            onTap: () => scope.handOff(PurchaseFilterField.product),
            semanticLabel:
                '${l10n.ordersFilterProduct}, '
                '${draft.product ?? l10n.ordersFilterAnyProduct}',
          ),
        ),
      ],
    );
  }

  /// Placeholder pills while loading, an inline retry on failure, else the
  /// chips ("Any" first; names de-duplicated; an applied name the list no
  /// longer has stays as the last chip). Null leaves out an empty group.
  Widget? _lookupGroup<T>(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required FutureProvider<List<T>> provider,
    required String Function(T option) nameOf,
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    final options = ref.watch(provider);
    final l10n = context.l10n;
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
          onRetry: () => ref.invalidate(provider),
        ),
      );
    }
    final names = <String>[];
    for (final option in options.requireValue) {
      final name = nameOf(option).trim();
      if (name.isNotEmpty && !names.contains(name)) names.add(name);
    }
    if (value != null && !names.contains(value)) names.add(value);
    if (names.isEmpty) return null;
    return OptionChipGroup<String?>(
      title: title,
      options: [
        (value: null, label: l10n.filterAny, icon: null),
        for (final name in names) (value: name, label: name, icon: null),
      ],
      value: value,
      onChanged: onChanged,
    );
  }
}
