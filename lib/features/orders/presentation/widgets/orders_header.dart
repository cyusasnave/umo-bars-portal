import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/period_button.dart';
import 'package:umo_bars_portal/core/widgets/filter_bar.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/text_tabs.dart';
import 'package:umo_bars_portal/features/orders/application/orders_lists.dart';
import 'package:umo_bars_portal/features/orders/application/sales_filters.dart';

/// The block above the Orders list, scrolling with it (Canvas 3 Main): the
/// Open · Paid · Closed tabs, the period with Export at the right, the
/// search (with the filter button on Closed) and Closed's applied filter
/// chips.
///
/// Board y (status bar 54): tabs 110–154, period row 162–206, search
/// 220–264, chips from 272, the list card at 276 (372 with two chip lines).
/// The tabs, period button, search and filter button are 48 pt boxes around
/// their 44 pt drawings, so the gaps here are 4 pt shorter than the board's.
class OrdersHeader extends StatelessWidget {
  const OrdersHeader({
    super.key,
    required this.tab,
    required this.onTab,
    required this.period,
    required this.onPeriod,
    required this.onExport,
    required this.searchController,
    required this.onSearch,
    required this.filters,
    required this.onFilter,
    required this.onRemoveFilter,
    required this.onClearFilters,
  });

  final OrdersTab tab;
  final ValueChanged<OrdersTab> onTab;

  /// Null until T is known (the button shows its skeleton).
  final Period? period;
  final VoidCallback onPeriod;

  /// Null hides Export (no EXPORT scope, or the list has no rows). Gets the
  /// button's own context, so the iPad share popover points at it.
  final ValueChanged<BuildContext>? onExport;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;

  /// Closed's applied filters (chips and badge only on Closed).
  final SalesFilters filters;
  final VoidCallback onFilter;
  final ValueChanged<SalesFilterField> onRemoveFilter;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final closed = tab == OrdersTab.closed;
    final chips = closed ? filters.chips(l10n) : const <Never>[];
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.expand;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UmoTextTabs<OrdersTab>(
          tabs: [
            (OrdersTab.open, l10n.ordersTabOpen),
            (OrdersTab.paid, l10n.ordersTabPaid),
            (OrdersTab.closed, l10n.ordersTabClosed),
          ],
          selected: tab,
          onChanged: onTab,
          semanticLabel: l10n.ordersTitle,
        ),
        const SizedBox(height: 4),
        _PeriodRow(
          period: period,
          onPeriod: onPeriod,
          exportLabel: switch (tab) {
            OrdersTab.open => l10n.ordersExportOpenTitle,
            OrdersTab.paid => l10n.ordersExportPaidTitle,
            OrdersTab.closed => l10n.ordersExportClosedTitle,
          },
          onExport: onExport,
        ),
        const SizedBox(height: 10),
        _SearchRow(
          controller: searchController,
          placeholder: closed ? l10n.ordersSearchSales : l10n.ordersSearchTabs,
          onSearch: onSearch,
          filterCount: closed ? filters.count : null,
          onFilter: onFilter,
        ),
        AppliedFilterChips(
          padding: const EdgeInsets.only(top: 2),
          clearAllLabel: l10n.clearAll,
          onClearAll: onClearFilters,
          filters: [
            for (final chip in chips)
              AppliedFilter(
                label: chip.label,
                semanticLabel: l10n.removeFilterA11y(chip.label),
                onRemove: () => onRemoveFilter(chip.field),
              ),
          ],
        ),
        // 12 pt to the card under the search drawing, 8 under the chips'
        // 48 pt boxes; follows the chips as they close.
        AnimatedContainer(
          duration: duration,
          curve: UmoMotion.ease,
          height: chips.isEmpty ? 10 : 8,
        ),
      ],
    );
  }
}

/// The period at the left (blue text button), Export at the right.
class _PeriodRow extends StatelessWidget {
  const _PeriodRow({
    required this.period,
    required this.onPeriod,
    required this.exportLabel,
    required this.onExport,
  });

  final Period? period;
  final VoidCallback onPeriod;
  final String exportLabel;
  final ValueChanged<BuildContext>? onExport;

  @override
  Widget build(BuildContext context) {
    final onExport = this.onExport;
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: PeriodButton(
              period: period,
              onTap: onPeriod,
              placement: PeriodButtonPlacement.leading,
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: UmoMotion.reduced(context)
              ? Duration.zero
              : UmoMotion.select,
          switchInCurve: UmoMotion.ease,
          switchOutCurve: UmoMotion.easeIn,
          child: onExport == null
              ? const SizedBox(key: ValueKey('none'), height: 48)
              : _ExportButton(
                  key: const ValueKey('export'),
                  label: exportLabel,
                  onTap: onExport,
                ),
        ),
      ],
    );
  }
}

/// `ios_share` 24 #2563EB. The board's 44 pt box hangs 10 pt into the
/// gutter so the glyph's edge lines up with the 16 pt margin; here the
/// glyph sits at the end of a 48 pt target that stays inside the margin,
/// at the same place. Pressed 0.95.
class _ExportButton extends StatelessWidget {
  const _ExportButton({super.key, required this.label, required this.onTap});

  final String label;
  final ValueChanged<BuildContext> onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => onTap(context),
      scale: 0.95,
      haptic: UmoHaptic.light,
      semanticLabel: label,
      excludeSemantics: true,
      child: const SizedBox.square(
        dimension: 48,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Icon(
            Symbols.ios_share_rounded,
            size: 24,
            color: UmoColors.primary,
          ),
        ),
      ),
    );
  }
}

/// The search field; on Closed the filter button 8 pt after its drawing.
class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.controller,
    required this.placeholder,
    required this.onSearch,
    required this.filterCount,
    required this.onFilter,
  });

  final TextEditingController controller;
  final String placeholder;
  final ValueChanged<String> onSearch;

  /// Null hides the filter button (Open, Paid).
  final int? filterCount;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = filterCount;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // Same shape on every tab, so the field keeps its focus across tabs.
    return Row(
      spacing: count == null ? 0 : 4,
      children: [
        Expanded(
          child: UmoSearchField(
            controller: controller,
            placeholder: placeholder,
            clearLabel: l10n.clearSearch,
            onQuery: onSearch,
          ),
        ),
        if (count != null)
          // The 44 pt square sits in a 48 pt box; nudged 2 pt out so the
          // square ends on the 16 pt margin as drawn.
          Transform.translate(
            offset: Offset(rtl ? -2 : 2, 0),
            child: FilterButton(
              count: count,
              onTap: onFilter,
              semanticLabel: count > 0
                  ? l10n.filterButtonCountA11y(count)
                  : l10n.filterButtonA11y,
            ),
          ),
      ],
    );
  }
}
