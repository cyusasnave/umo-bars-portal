import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/range_card.dart';
import 'package:umo_bars_portal/core/widgets/filter_sheet.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/features/reports/ledger/application/ledger_query.dart';

/// "Filter" (GeneralLedger board, LedgerFilter state), for the general
/// ledger and a ledger's transactions alike: YEAR (the Year row and its
/// single wheel: Any year, then T's year back to 2024) and CATEGORY (radio
/// chips scrolling sideways, "All categories" first, then every product and
/// other-income category from GET /core/product-category?kind=ALL, loaded
/// when the sheet opens). "Clear all" empties the draft; "Apply filters"
/// applies it; closing drops it. A business switch closes the sheet.
///
/// Resolves to the filters to apply, or null when closed.
Future<LedgerFilters?> showLedgerFilterSheet(
  BuildContext context, {
  required LedgerFilters applied,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final kept = container.listen(allCategoriesProvider, (_, _) {});
  try {
    final l10n = context.l10n;
    final result = await showWhileSameBusiness(
      context,
      () => showFilterSheet<LedgerFilters>(
        context,
        title: l10n.repFilter,
        initial: applied,
        cleared: LedgerFilters.none,
        isCleared: (draft) => draft.isEmpty,
        sections: (context, scope) => [
          _YearSection(scope: scope),
          _CategorySection(scope: scope),
        ],
      ),
    );
    return switch (result) {
      FilterApplied(:final draft) => draft,
      _ => null,
    };
  } finally {
    kept.close();
  }
}

class _YearSection extends ConsumerWidget {
  const _YearSection({required this.scope});

  final FilterSheetScope<LedgerFilters> scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(businessDateProvider) ?? DateTime.now();
    final draft = scope.draft;
    final year = draft.year;
    return YearPickerSection(
      value: year,
      onChanged: (value) => scope.update(draft.withYear(value)),
      maxYear: year != null && year > today.year ? year : today.year,
      minYear: year != null && year < 2024 ? year : 2024,
      initiallyOpen: false,
    );
  }
}

/// Placeholder pills while the categories load and an inline retry when
/// they fail; an applied category the list no longer has stays as the
/// last chip, so it can still be seen and cleared.
class _CategorySection extends ConsumerWidget {
  const _CategorySection({required this.scope});

  final FilterSheetScope<LedgerFilters> scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final categories = ref.watch(allCategoriesProvider);
    final draft = scope.draft;
    final title = l10n.repCategory;

    final Widget body;
    if (categories.isLoading || !(categories.hasValue || categories.hasError)) {
      body = Semantics(
        container: true,
        label: l10n.listLoadingA11y,
        child: const OptionChipPlaceholders(),
      );
    } else if (!categories.hasValue) {
      body = InlineRetry(
        message: l10n.filterOptionsLoadFailed,
        retryLabel: l10n.retry,
        onRetry: () => ref.invalidate(allCategoriesProvider),
      );
    } else {
      final names = <String, String>{};
      for (final category in categories.requireValue) {
        final name = category.name.trim();
        if (category.id.isNotEmpty && name.isNotEmpty) {
          names[category.id] = name;
        }
      }
      final appliedId = draft.categoryId;
      if (appliedId != null && !names.containsKey(appliedId)) {
        names[appliedId] = draft.categoryName ?? appliedId;
      }
      body = ChipScroller<String?>(
        tone: OptionChipTone.sheet,
        semanticLabel: title,
        options: [
          (value: null, label: l10n.repAllCategories, icon: null),
          for (final entry in names.entries)
            (value: entry.key, label: entry.value, icon: null),
        ],
        value: appliedId,
        onChanged: (id) =>
            scope.update(draft.withCategory(id, id == null ? null : names[id])),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        // The chips' radio group already reads the title.
        ExcludeSemantics(
          excluding: categories.hasValue && !categories.isLoading,
          child: UmoSectionHeader(
            title,
            caps: true,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
        ),
        body,
      ],
    );
  }
}
