import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/filter_sheet.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/orders/application/orders_lists.dart';
import 'package:umo_bars_portal/features/orders/application/sales_filters.dart';
import 'package:umo_bars_portal/features/orders/presentation/sheets/product_picker.dart';

typedef _FlowState = ({SalesFilters draft, bool picker, bool reveal});

/// "Filter sales" for the Closed tab (Canvas 3), starting from the [applied]
/// filters. [appliedCount] is the Closed list's own total, so the button
/// needs no request until the draft changes. Resolves to the filters to
/// apply, or null when the sheet was closed. The caller applies them:
/// `ref.read(salesFiltersProvider.notifier).apply(result)`.
///
/// The Product row closes the sheet and opens the Product picker; picking
/// (or dismissing) reopens the filter with the draft kept, scrolled so the
/// Product row shows.
Future<SalesFilters?> showSalesFilterSheet(
  BuildContext context, {
  required SalesFilters applied,
  int? appliedCount,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final businessId = container.read(activeBusinessIdProvider);
  // The options load once for the whole flow (the picker hand-off doesn't
  // fetch them again), and the count keeps the Closed list's notifier.
  final kept = [
    container.listen(productCategoriesProvider, (_, _) {}),
    container.listen(sellersProvider, (_, _) {}),
    container.listen(paymentModesProvider, (_, _) {}),
    container.listen(closedSalesProvider, (_, _) {}),
  ];
  try {
    return await runSheetFlow<_FlowState, SalesFilters>(
      context,
      initial: (draft: applied, picker: false, reveal: false),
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
            reveal: true,
          ));
        }
        final l10n = context.l10n;
        final result = await showFilterSheet<SalesFilters>(
          context,
          title: l10n.ordersFilterTitle,
          initial: current,
          cleared: SalesFilters.none,
          sections: (context, scope) => [
            _SalesFilterGroups(scope: scope, revealProduct: state.reveal),
          ],
          count: (draft, cancelToken) => container
              .read(closedSalesProvider.notifier)
              .count(draft, cancelToken),
          showLabel: l10n.ordersFilterShowSales,
          noMatchLabel: l10n.ordersFilterNoMatch,
          fallbackLabel: l10n.ordersFilterShowSalesNoCount,
          initialCount: current == applied ? appliedCount : null,
          clearAllLabel: l10n.clearAll,
        );
        return switch (result) {
          null => const SheetStep.done(),
          FilterApplied(:final draft) => SheetStep.done(draft),
          FilterHandOff(:final draft) => SheetStep.next((
            draft: draft,
            picker: true,
            reveal: false,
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

/// The groups in the board's order: Category, Server, Payment mode (loaded,
/// each with its own placeholders or retry), Sold on credit, Credit payment
/// status, Product. A business switch closes the sheet.
class _SalesFilterGroups extends ConsumerWidget {
  const _SalesFilterGroups({required this.scope, this.revealProduct = false});

  final FilterSheetScope<SalesFilters> scope;

  /// Back from the Product picker: open scrolled to the Product row.
  final bool revealProduct;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      // A switch passes through null: close once, never the route below.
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
          title: l10n.ordersFilterCategory,
          provider: productCategoriesProvider,
          nameOf: (category) => category.name,
          value: draft.category,
          onChanged: (v) => update(draft.copyWith(category: v)),
        ),
        ?_lookupGroup(
          context,
          ref,
          title: l10n.ordersFilterServer,
          provider: sellersProvider,
          nameOf: (seller) => seller.name,
          value: draft.server,
          onChanged: (v) => update(draft.copyWith(server: v)),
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
        OptionChipGroup<bool>(
          title: l10n.ordersFilterSoldOnCredit,
          options: [
            (value: true, label: l10n.yes, icon: null),
            (value: false, label: l10n.no, icon: null),
          ],
          value: draft.soldOnCredit,
          onChanged: (v) => update(draft.copyWith(soldOnCredit: v)),
        ),
        OptionChipGroup<CreditPaymentStatus>(
          title: l10n.ordersFilterCreditStatus,
          options: [
            for (final status in CreditPaymentStatus.values)
              (value: status, label: status.label(l10n), icon: null),
          ],
          value: draft.creditStatus,
          onChanged: (v) => update(draft.copyWith(creditStatus: v)),
        ),
        _RevealOnOpen(
          enabled: revealProduct,
          child: OptionChipSection(
            title: l10n.ordersFilterProduct,
            child: FilterPickerRow(
              placeholder: l10n.ordersFilterAnyProduct,
              value: draft.product,
              onTap: () => scope.handOff(SalesFilterField.product),
              semanticLabel:
                  '${l10n.ordersFilterProduct}, '
                  '${draft.product ?? l10n.ordersFilterAnyProduct}',
            ),
          ),
        ),
      ],
    );
  }

  /// A group whose options come from [provider]: three placeholder pills
  /// while they load, "Couldn't load these options. · Retry" when they
  /// failed, else the chips (an applied value the list no longer has stays
  /// as a last chip, so it can still be seen and cleared). Null leaves out a
  /// group with nothing to offer.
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
    if (options.isLoading || !(options.hasValue || options.hasError)) {
      return OptionChipSection(
        title: title,
        child: Semantics(
          container: true,
          label: context.l10n.listLoadingA11y,
          child: const OptionChipPlaceholders(),
        ),
      );
    }
    if (!options.hasValue) {
      final l10n = context.l10n;
      return OptionChipSection(
        title: title,
        child: InlineRetry(
          message: l10n.filterOptionsLoadFailed,
          retryLabel: l10n.retry,
          onRetry: () => ref.invalidate(provider),
        ),
      );
    }
    final names = [for (final option in options.requireValue) nameOf(option)];
    if (value != null && !names.contains(value)) names.add(value);
    if (names.isEmpty) return null;
    return OptionChipGroup<String>(
      title: title,
      options: [
        for (final name in names) (value: name, label: name, icon: null),
      ],
      value: value,
      onChanged: onChanged,
    );
  }
}

/// Scrolls [child] into view, at the bottom of the sheet's body, on the
/// sheet's first frame (a jump, so nothing moves while the sheet rises).
/// Until the body is scrolled by hand it stays in view when the pinned
/// button grows (the count's label wraps at large text sizes).
class _RevealOnOpen extends StatefulWidget {
  const _RevealOnOpen({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<_RevealOnOpen> createState() => _RevealOnOpenState();
}

class _RevealOnOpenState extends State<_RevealOnOpen> {
  ScrollPosition? _position;
  late bool _following = widget.enabled;
  bool _jumping = false;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(_RevealOnOpen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  @override
  void dispose() {
    _position?.removeListener(_onScroll);
    super.dispose();
  }

  void _schedule() {
    if (!_following) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_following) return;
      final position = Scrollable.maybeOf(context)?.position;
      if (position != _position) {
        _position?.removeListener(_onScroll);
        _position = position?..addListener(_onScroll);
      }
      _jumping = true;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
      _jumping = false;
    });
  }

  void _onScroll() {
    if (_jumping) return;
    _following = false;
    _position?.removeListener(_onScroll);
    _position = null;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
