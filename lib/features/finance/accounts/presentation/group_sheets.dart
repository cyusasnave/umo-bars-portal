import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/filter_sheet.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/finance/accounts/application/accounts_list.dart';

/// The group sheets' body padding: 8 pt above the first block, sides 16.
const _bodyPadding = EdgeInsets.fromLTRB(16, 8, 16, 0);

/// "Search groups" under a group sheet's header: #F4F4F5, no shadow,
/// padding 0 16 4 16 (the field's 2 pt slop taken off the bottom).
class _GroupSearch extends StatelessWidget {
  const _GroupSearch({required this.query});

  final ValueNotifier<String> query;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4 - UmoSearchField.hitSlop),
      child: UmoSearchField(
        placeholder: context.l10n.finSearchGroups,
        tone: UmoSearchFieldTone.sheet,
        debounce: Duration.zero,
        onQuery: (q) => query.value = q,
      ),
    );
  }
}

/// The groups of `GET /core/ledger-group` (Stock In Hand left out) as radio
/// rows under EXPENSES, INCOME, EQUITY, LIABILITIES and ASSETS (Canvas 5
/// Accounts "Group" and "Filter by group"), filtered on the phone by
/// [query] (contains, any case); sections without a match hide. With
/// [anyLabel] an "Any group" row leads and stays visible. While the groups
/// load: placeholder rows; on failure: an inline notice with Try again.
class GroupRadioList extends ConsumerWidget {
  const GroupRadioList({
    super.key,
    required this.query,
    required this.selectedId,
    required this.onPick,
    this.anyLabel,
  });

  final ValueListenable<String> query;
  final String? selectedId;

  /// Null is "Any group".
  final ValueChanged<LedgerGroup?> onPick;
  final String? anyLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = ledgerGroupsProvider(LedgerGroupScope.all);
    final async = ref.watch(provider);
    final groups = async.value;

    final any = anyLabel == null
        ? null
        : _GroupRow(
            name: anyLabel!,
            selected: selectedId == null,
            onTap: () => onPick(null),
          );

    if (groups == null) {
      final Widget state = async.hasError
          ? InlineNotice(
              lead: isOfflineError(async.error)
                  ? l10n.noConnectionTitle
                  : l10n.errorTitle,
              actionLabel: l10n.tryAgain,
              onAction: () => ref.invalidate(provider),
            )
          : const _GroupPlaceholders();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [?any, state],
      );
    }

    return ValueListenableBuilder<String>(
      valueListenable: query,
      builder: (context, q, _) {
        final needle = q.trim().toLowerCase();
        final sections = <Widget>[];
        for (final type in LedgerGroupType.sections) {
          final rows = [
            for (final g in groups)
              if ((g.type ?? LedgerGroupType.other) == type &&
                  (needle.isEmpty || g.name.toLowerCase().contains(needle)))
                g,
          ];
          if (rows.isEmpty) continue;
          sections.add(
            _GroupSection(
              title: type.sectionTitle(l10n),
              children: [
                for (final g in rows)
                  _GroupRow(
                    key: ValueKey(g.id),
                    name: g.name,
                    selected: g.id == selectedId,
                    onTap: () => onPick(g),
                  ),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            ?any,
            ...sections,
            if (sections.isEmpty && needle.isNotEmpty)
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: Text(
                    l10n.finNoGroupsMatch(q.trim()),
                    style: UmoType.meta,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A type section: the caps header 4 pt above its rows, 1 pt #E4E4E7 lines
/// between rows. Named by its type for screen readers.
class _GroupSection extends StatelessWidget {
  const _GroupSection({required this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final rows = DividedRows(children: children);
    if (title == null) return rows;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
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
          rows,
        ],
      ),
    );
  }
}

/// A group radio row (.row in the group sheets): min 52, padding 10 10 10 4,
/// gap 12, the name 17/22 500 (wrapping), a 22 pt blue check when selected
/// (fades in 150 ms). Pressed #F4F4F5; selection haptic.
class _GroupRow extends StatelessWidget {
  const _GroupRow({
    super.key,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      haptic: UmoHaptic.selection,
      button: false,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      semanticLabel: name,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 10, 10, 10),
          child: Row(
            spacing: 12,
            children: [
              Expanded(child: Text(name, style: UmoType.bodyStrong)),
              AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: reduced ? Duration.zero : UmoMotion.select,
                curve: UmoMotion.ease,
                child: const Icon(
                  Symbols.check_rounded,
                  size: 22,
                  color: UmoColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupPlaceholders extends StatelessWidget {
  const _GroupPlaceholders();

  static const _widths = [0.62, 0.48, 0.55, 0.4, 0.58];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.listLoadingA11y,
      liveRegion: true,
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final w in _widths)
                SizedBox(
                  height: 52,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Skeleton(
                        width: constraints.maxWidth * w,
                        height: 14,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Group" (Canvas 5 AccGroups), one step from the account sheet: a back
/// chevron "Back to the account form" and no Close, "Search groups", then
/// the type sections with the current group checked. No "Any group", no
/// footer. Resolves to the picked group, or null for Back, a swipe or the
/// scrim (the form comes back unchanged).
Future<LedgerGroup?> showGroupPickerSheet(
  BuildContext context, {
  LedgerGroup? selected,
}) {
  final l10n = context.l10n;
  final query = ValueNotifier('');
  return showUmoSheet<LedgerGroup>(
    context,
    semanticLabel: l10n.finGroup,
    builder: (context, controller) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UmoSheetHeader(
          title: l10n.finGroup,
          onBack: () => Navigator.of(context).maybePop(),
          backLabel: l10n.finBackToAccountForm,
        ),
        _GroupSearch(query: query),
        Flexible(
          child: UmoSheetBody(
            controller: controller,
            padding: _bodyPadding,
            child: GroupRadioList(
              query: query,
              selectedId: selected?.id,
              onPick: (group) {
                if (group == null) return;
                if (ModalRoute.of(context)?.isCurrent ?? false) {
                  Navigator.of(context).pop(group);
                }
              },
            ),
          ),
        ),
      ],
    ),
  );
}

final class _FilterStep {
  const _FilterStep(this.draft, {this.pickDate = false});

  final AccountsFilters draft;
  final bool pickDate;
}

/// Why the filter sheet handed off: the "Date created" row.
const _pickDate = #pickDate;

/// The accounts filter (Canvas 5 AccFilter, plus the portal's created-date
/// range: owner, 2/12): "Filter accounts" with Close and no Clear all; a
/// DATE CREATED row on the shared date picker and the GROUP block ("Search
/// groups", "Any group", the type sections), both pinned above the scrolling
/// rows; the live "Show 6 accounts" button ("No accounts in this group" at
/// 0). The date row hands off to the date picker ("Date created", Today …
/// All plus a custom range), which brings the filter back with the picked
/// range. Resolves to the filters to apply, or null when closed.
Future<AccountsFilters?> showAccountsFilterSheet(
  BuildContext context, {
  required AccountsFilters applied,
  required String search,
  int? appliedCount,
  required Future<int> Function(AccountsFilters draft, CancelToken cancel)
  count,
}) {
  final l10n = context.l10n;
  final today = dateOnly(DateTime.now());
  return runSheetFlow<_FilterStep, AccountsFilters>(
    context,
    initial: _FilterStep(applied),
    step: (step) async {
      if (!context.mounted) return const SheetStep.done();
      final draft = step.draft;
      if (step.pickDate) {
        final picked = await showDatePickerSheet(
          context,
          current: draft.created ?? Period.preset(PeriodPreset.all, today),
          today: today,
          presets: FinancePeriods.presets,
          title: l10n.finDateCreated,
        );
        if (picked == null) return SheetStep.next(_FilterStep(draft));
        return SheetStep.next(
          _FilterStep(
            draft.copyWith(created: picked.isOpenEnded ? null : picked),
          ),
        );
      }
      if (!context.mounted) return const SheetStep.done();
      final query = ValueNotifier('');
      final narrowed = draft.hasDates || search.isNotEmpty;
      final result = await showFilterSheet<AccountsFilters>(
        context,
        title: l10n.finFilterAccounts,
        initial: draft,
        cleared: AccountsFilters.none,
        showClearAll: false,
        top: (context, scope) => _FilterTop(scope: scope, query: query),
        bodyPadding: _bodyPadding,
        body: (context, scope) => GroupRadioList(
          query: query,
          selectedId: scope.draft.group?.id,
          anyLabel: l10n.finAnyGroup,
          onPick: (group) => scope.update(scope.draft.copyWith(group: group)),
        ),
        count: count,
        showLabel: l10n.finShowAccounts,
        noMatchLabel: narrowed
            ? l10n.finAccountsNoMatch
            : l10n.finNoAccountsInGroup,
        fallbackLabel: l10n.finShowAccountsNoCount,
        initialCount: draft == applied ? appliedCount : null,
      );
      return switch (result) {
        FilterApplied(:final draft) => SheetStep.done(draft),
        FilterHandOff(:final draft) => SheetStep.next(
          _FilterStep(draft, pickDate: true),
        ),
        null => const SheetStep.done(),
      };
    },
  );
}

/// The pinned part of the filter: DATE CREATED with its picker row, then
/// GROUP with "Search groups". Sections 14 pt apart, headers 4 pt above.
class _FilterTop extends StatelessWidget {
  const _FilterTop({required this.scope, required this.query});

  final FilterSheetScope<AccountsFilters> scope;
  final ValueNotifier<String> query;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = scope.draft;
    final span = draft.hasDates
        ? draft.created!.label(UmoDateFormat.of(context))
        : null;
    Widget header(String text) => ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 22),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: UmoSectionHeader(
          text,
          caps: true,
          padding: const EdgeInsets.symmetric(horizontal: 4),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              header(l10n.finDateCreated),
              FilterPickerRow(
                icon: Symbols.calendar_today_rounded,
                placeholder: l10n.periodAnyDay,
                value: span,
                semanticLabel: l10n.finDateCreatedA11y(
                  span ?? l10n.periodAnyDay,
                ),
                onTap: () => scope.handOff(_pickDate),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 2),
          child: header(l10n.finGroup),
        ),
        _GroupSearch(query: query),
      ],
    );
  }
}
