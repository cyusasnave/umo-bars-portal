import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/filter_sheet.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/staff/customers/application/customers_controller.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';

/// The two customer filters: an account status name and a currency code.
typedef CustomerFilters = ({String? status, String? currency});

const CustomerFilters _none = (status: null, currency: null);

/// "Filter customers" (Canvas 8 CustFilter): Account status and Currency
/// from their lookups (one choice each; tapping the chosen chip clears it),
/// Clear all in the footer, and "Show results" counted with the current
/// search: off at 0 ("No customers match"). The count is of records, not
/// owners, so the button shows no number. Resolves to the filters to apply,
/// or null when closed.
Future<CustomerFilters?> showCustomerFilterSheet(
  BuildContext context, {
  required CustomersQuery applied,
  int? appliedCount,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final kept = [
    container.listen(staffAccountStatusesProvider, (_, _) {}),
    container.listen(staffCurrenciesProvider, (_, _) {}),
    container.listen(staffCustomersListProvider, (_, _) {}),
  ];
  final l10n = context.l10n;
  try {
    final result = await showFilterSheet<CustomerFilters>(
      context,
      title: l10n.staffCustomersFilterTitle,
      initial: (status: applied.status, currency: applied.currency),
      cleared: _none,
      sections: (context, scope) => [_CustomerFilterGroups(scope: scope)],
      count: (draft, cancelToken) => container
          .read(staffCustomersListProvider.notifier)
          .count(
            applied.withFilters(status: draft.status, currency: draft.currency),
            cancelToken,
          ),
      showLabel: (_) => l10n.staffCustomersShowResults,
      noMatchLabel: l10n.staffCustomersNoMatch,
      fallbackLabel: l10n.staffCustomersShowResults,
      initialCount: appliedCount,
      clearAllLabel: l10n.clearAll,
      clearAllInFooter: true,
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

class _CustomerFilterGroups extends ConsumerWidget {
  const _CustomerFilterGroups({required this.scope});

  final FilterSheetScope<CustomerFilters> scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = scope.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: [
        _LookupGroup(
          title: l10n.staffCustomersAccountStatus,
          provider: staffAccountStatusesProvider,
          valueOf: (item) => item.name,
          labelOf: enumLabel,
          value: draft.status,
          onChanged: (v) =>
              scope.update((status: v, currency: scope.draft.currency)),
        ),
        _LookupGroup(
          title: l10n.staffCustomersCurrency,
          provider: staffCurrenciesProvider,
          valueOf: (item) => item.code ?? item.name,
          labelOf: (value) => value,
          value: draft.currency,
          onChanged: (v) =>
              scope.update((status: scope.draft.status, currency: v)),
        ),
      ],
    );
  }
}

/// A caps header, 8 pt, then the lookup's chips in one sideways row
/// reaching the sheet's edges; pulsing pills while it loads, an inline
/// retry when it failed. An applied value the lookup no longer has stays,
/// so it can be seen and cleared.
class _LookupGroup extends ConsumerWidget {
  const _LookupGroup({
    required this.title,
    required this.provider,
    required this.valueOf,
    required this.labelOf,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final FutureProvider<List<StaffLookup>> provider;
  final String Function(StaffLookup item) valueOf;
  final String Function(String value) labelOf;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final options = ref.watch(provider);
    final Widget body;
    // A retry keeps the old error while it reloads: show the placeholders.
    if (!options.hasValue && (!options.hasError || options.isLoading)) {
      body = Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Semantics(
          container: true,
          label: l10n.listLoadingA11y,
          child: const OptionChipPlaceholders(),
        ),
      );
    } else if (!options.hasValue) {
      body = Padding(
        padding: const EdgeInsets.only(top: 2),
        child: InlineRetry(
          message: l10n.filterOptionsLoadFailed,
          retryLabel: l10n.retry,
          onRetry: () => ref.invalidate(provider),
        ),
      );
    } else {
      final values = <String>[
        for (final item in options.requireValue)
          if (valueOf(item).trim().isNotEmpty) valueOf(item).trim(),
      ];
      final chosen = value;
      if (chosen != null && !values.contains(chosen)) values.add(chosen);
      body = ChipScroller<String>(
        semanticLabel: title,
        tone: OptionChipTone.sheet,
        options: [
          for (final v in values) (value: v, label: labelOf(v), icon: null),
        ],
        value: chosen,
        onChanged: onChanged,
        onCleared: () => onChanged(null),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 22),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: UmoSectionHeader(
              title,
              caps: true,
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
          ),
        ),
        body,
      ],
    );
  }
}
