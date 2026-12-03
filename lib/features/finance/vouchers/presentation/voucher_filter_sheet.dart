import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/filter_sheet.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';
import 'package:umo_bars_portal/features/finance/shared/presentation/ledger_pickers.dart';
import 'package:umo_bars_portal/features/finance/vouchers/application/voucher_filters.dart';
import 'package:umo_bars_portal/features/finance/vouchers/application/voucher_lists.dart';

typedef _FlowState = ({VoucherFilters draft, bool picker});

/// "Filter payments made" (Canvas 5 ListFilter), starting from [applied].
/// [appliedCount] is the list's own total, so the button needs no request
/// until the draft changes. Resolves to the filters to apply, or null when
/// closed.
///
/// Payments made and received: PAYMENT MODE chips (the money accounts'
/// names, Any first) and the PAYMENT FOR / FROM row, which hands off to the
/// ledger list and reopens the filter with the draft kept. Transfers: FROM
/// ACCOUNT and TO ACCOUNT chips. Names are sent as the portal sends them.
Future<VoucherFilters?> showVoucherFilterSheet(
  BuildContext context, {
  required VoucherKind kind,
  required VoucherFilters applied,
  int? appliedCount,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final businessId = container.read(activeBusinessIdProvider);
  final kept = [
    container.listen(ledgerAccountsProvider, (_, _) {}),
    container.listen(voucherListProvider(kind), (_, _) {}),
  ];
  try {
    return await runSheetFlow<_FlowState, VoucherFilters>(
      context,
      initial: (draft: applied, picker: false),
      step: (state) async {
        if (container.read(activeBusinessIdProvider) != businessId) {
          return const SheetStep.done();
        }
        final current = state.draft;
        if (state.picker) {
          final pick = await showLedgerFilterPicker(
            context,
            kind: kind,
            selectedName: current.ledger,
          );
          return SheetStep.next((
            draft: pick == null ? current : current.copyWith(ledger: pick.name),
            picker: false,
          ));
        }
        final l10n = context.l10n;
        final result = await showFilterSheet<VoucherFilters>(
          context,
          title: kind.filterTitle(l10n),
          initial: current,
          cleared: VoucherFilters.none,
          isCleared: (draft) => draft.isEmpty,
          sections: (context, scope) => [_Groups(kind: kind, scope: scope)],
          count: (draft, cancelToken) => container
              .read(voucherListProvider(kind).notifier)
              .count(draft, cancelToken),
          showLabel: (n) => kind.showCount(l10n, n),
          noMatchLabel: l10n.finNothingMatches,
          fallbackLabel: kind.showNoCount(l10n),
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

/// The kind's two groups in the sheet's order. A business switch closes
/// the sheet.
class _Groups extends ConsumerWidget {
  const _Groups({required this.kind, required this.scope});

  final VoucherKind kind;
  final FilterSheetScope<VoucherFilters> scope;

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: [
        for (final field in voucherFilterOrder(kind))
          if (field == VoucherFilterField.ledger && !kind.isTransfer)
            _pickGroup(l10n, draft)
          else
            ?_accountChips(
              context,
              ref,
              title: field == VoucherFilterField.ledger
                  ? kind.ledgerLabel(l10n)
                  : kind.accountLabel(l10n),
              value: draft.valueOf(field),
              onChanged: (value) => scope.update(
                field == VoucherFilterField.ledger
                    ? draft.copyWith(ledger: value)
                    : draft.copyWith(account: value),
              ),
            ),
      ],
    );
  }

  /// PAYMENT FOR / PAYMENT FROM: "Any ledger" or the picked ledger; opens
  /// the ledger list in the sheet's place.
  Widget _pickGroup(AppLocalizations l10n, VoucherFilters draft) {
    final title = kind.ledgerLabel(l10n);
    final value = draft.ledger?.trim();
    final picked = value != null && value.isNotEmpty;
    return OptionChipSection(
      title: title,
      child: FilterPickerRow(
        placeholder: l10n.finAnyLedger,
        value: picked ? value : null,
        onTap: () => scope.handOff(VoucherFilterField.ledger),
        semanticLabel: picked
            ? l10n.finFilterPickA11y(title, value)
            : l10n.finFilterPickAnyA11y(title),
      ),
    );
  }

  /// Money-account chips (GET /core/ledger/accounts names, server order,
  /// "Any" first). Placeholder pills while loading, an inline retry on
  /// failure; an applied name the lookup no longer has stays as the last
  /// chip. Null leaves out an empty group.
  Widget? _accountChips(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    final options = ref.watch(ledgerAccountsProvider);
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
          onRetry: () => ref.invalidate(ledgerAccountsProvider),
        ),
      );
    }
    final names = <String>[];
    for (final account in options.requireValue) {
      final name = account.name.trim();
      if (name.isNotEmpty && !names.contains(name)) names.add(name);
    }
    final applied = value?.trim();
    if (applied != null && applied.isNotEmpty && !names.contains(applied)) {
      names.add(applied);
    }
    if (names.isEmpty) return null;
    return OptionChipGroup<String?>(
      title: title,
      options: [
        (value: null, label: l10n.filterAny, icon: null),
        for (final name in names) (value: name, label: name, icon: null),
      ],
      value: applied == null || applied.isEmpty ? null : applied,
      onChanged: onChanged,
    );
  }
}
