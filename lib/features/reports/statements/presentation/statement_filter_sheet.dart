import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/range_card.dart';
import 'package:umo_bars_portal/core/widgets/filter_bar.dart';
import 'package:umo_bars_portal/core/widgets/filter_sheet.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/features/reports/statements/application/statement_providers.dart';

/// The statements' and the trial balance's filter sheet (Canvas 6
/// StatementFilter): [title] ("Filter income statement"), Clear all, YEAR
/// (the Year row and its wheel: "Any year", then [maxYear] back to 2024,
/// opened by a tap) and CATEGORY (sideways option chips, "All categories"
/// first, from `GET /core/product-category?kind=ALL`, loaded when the sheet
/// opens). The button reads "Apply filters", or [clearedApplyLabel] ("Show
/// everything", statements only) while the draft is empty.
///
/// The sheet edits a copy of [applied]; returns the new filters, or null
/// when closed (or the business switched).
Future<StatementFilters?> showStatementFilterSheet(
  BuildContext context, {
  required String title,
  required StatementFilters applied,
  required int maxYear,
  String? clearedApplyLabel,
}) async {
  final l10n = context.l10n;
  final result = await showWhileSameBusiness(
    context,
    () => showFilterSheet<StatementFilters>(
      context,
      title: title,
      initial: applied,
      cleared: StatementFilters.none,
      isCleared: (draft) => draft.isEmpty,
      applyLabel: l10n.periodApplyFilters,
      clearedApplyLabel: clearedApplyLabel,
      sections: (context, scope) => [
        YearPickerSection(
          value: scope.draft.year,
          maxYear: maxYear,
          initiallyOpen: false,
          onChanged: (year) => scope.update(scope.draft.withYear(year)),
        ),
        _CategorySection(
          value: scope.draft.categoryId,
          valueName: scope.draft.categoryName,
          onChanged: (id, name) =>
              scope.update(scope.draft.withCategory(id, name)),
        ),
      ],
    ),
  );
  return result is FilterApplied<StatementFilters> ? result.draft : null;
}

/// The applied filters as chips: "Year: 2026", "Category: Bar"; each tap
/// drops that one.
List<AppliedFilter> statementFilterChips(
  AppLocalizations l10n,
  StatementFilters filters, {
  required ValueChanged<StatementFilters> onChanged,
}) {
  final year = filters.year;
  final category = filters.categoryId;
  return [
    if (year != null)
      AppliedFilter(
        label: l10n.repChipYear('$year'),
        onRemove: () => onChanged(filters.withYear(null)),
      ),
    if (category != null)
      AppliedFilter(
        label: l10n.repChipCategory(filters.categoryName ?? ''),
        onRemove: () => onChanged(filters.withCategory(null, null)),
      ),
  ];
}

/// CATEGORY: one row of sideways option chips (".qchips", edge to edge),
/// "All categories" first, then the business's categories in server order;
/// an applied category the list no longer has stays as the last chip.
/// Placeholder pills while loading, an inline retry on failure.
class _CategorySection extends ConsumerWidget {
  const _CategorySection({
    required this.value,
    required this.valueName,
    required this.onChanged,
  });

  final String? value;
  final String? valueName;
  final void Function(String? id, String? name) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final title = l10n.repCategory;
    final options = ref.watch(allCategoriesProvider);
    final Widget body;
    if (options.hasValue) {
      final names = <String, String>{
        for (final c in options.requireValue)
          if (c.id.isNotEmpty) c.id: c.name,
      };
      final current = value;
      if (current != null && !names.containsKey(current)) {
        names[current] = valueName ?? '';
      }
      body = ChipScroller<String?>(
        semanticLabel: title,
        value: current,
        options: [
          (value: null, label: l10n.repAllCategories, icon: null),
          for (final e in names.entries)
            (value: e.key, label: e.value, icon: null),
        ],
        onChanged: (id) => onChanged(id, id == null ? null : names[id]),
      );
    } else if (options.hasError && !options.isLoading) {
      body = InlineRetry(
        message: l10n.filterOptionsLoadFailed,
        retryLabel: l10n.retry,
        onRetry: () => ref.invalidate(allCategoriesProvider),
      );
    } else {
      body = Semantics(
        container: true,
        label: l10n.listLoadingA11y,
        child: const OptionChipPlaceholders(widths: [124, 72, 96]),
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
          UmoSectionHeader(
            title,
            caps: true,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          body,
        ],
      ),
    );
  }
}
