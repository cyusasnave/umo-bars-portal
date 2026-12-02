import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/core/utils/text.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/features/inventory/suppliers/presentation/supplier_form_sheet.dart';

/// The one-date picker titled "Voucher date": Today, Yesterday and the day
/// before as tiles, then the wheel up to T (no future days). Returns the
/// day picked, or null when nothing changed.
Future<DateTime?> showVoucherDateSheet(
  BuildContext context, {
  required DateTime date,
  required DateTime today,
}) async {
  final picked = await showDatePickerSheet(
    context,
    current: voucherPeriodOf(date, today),
    today: today,
    mode: UmoDatePickerMode.single,
    title: context.l10n.voucherDate,
  );
  return picked?.from;
}

/// [date] as the one-date picker's applied value: its tile for T, T−1 and
/// T−2, otherwise the picked day.
Period voucherPeriodOf(DateTime date, DateTime today) {
  for (final preset in PeriodPreset.oneDate) {
    final range = preset.rangeFor(today);
    if (range != null && isSameDay(range.from, date)) {
      return Period.preset(preset, today);
    }
  }
  return Period.day(date);
}

/// The field's value: "Today · Sat 28/11", "Yesterday · Fri 27/11", else
/// "Thu 26/11" (POS wording); [receivedTime] adds " · received 17:40".
String voucherDateText(
  UmoDateFormat f,
  DateTime date,
  DateTime today, {
  String? receivedTime,
}) {
  final name = voucherDateName(f, date, today);
  final day = f.day(date);
  final text = name == null ? day : f.l10n.periodLabel(name, day);
  return receivedTime == null
      ? text
      : f.l10n.periodLabel(text, f.l10n.purchaseReceivedAt(receivedTime));
}

/// "Today" / "Yesterday", or null for an earlier day.
String? voucherDateName(UmoDateFormat f, DateTime date, DateTime today) {
  if (isSameDay(date, today)) return f.l10n.periodToday;
  if (isSameDay(date, addDays(today, -1))) return f.l10n.periodYesterday;
  return null;
}

/// The Supplier picker: every supplier (loaded with the form), searched on
/// the phone by name, phone and TIN; rows "Bralirwa Ltd" over "0788 300
/// 100". With [canCreate] the pinned "New supplier" button closes it and
/// opens the supplier form; the supplier saved there comes back as the
/// pick.
Future<Supplier?> showSupplierPicker(
  BuildContext context, {
  Supplier? selected,
  bool canCreate = false,
}) {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  return showPickerSheet<Supplier>(
    context,
    title: l10n.supplierField,
    searchPlaceholder: l10n.searchSuppliers,
    loadAll: (_) async {
      if (container.read(suppliersProvider).hasError) {
        container.invalidate(suppliersProvider);
      }
      return container.read(suppliersProvider.future);
    },
    matches: (s, query) => matchesSearch(query, [s.name, s.phone, s.tin]),
    titleOf: (s) => s.name,
    subtitleOf: (s) => s.phone.isEmpty ? null : displayContactPhone(s.phone),
    isSelected: (s) => s.id == selected?.id,
    idOf: (s) => s.id,
    noResults: l10n.suppliersNoMatch,
    emptyTitle: l10n.suppliersEmptyTitle,
    loadingLabel: l10n.suppliersLoadingA11y,
    rowSize: PickerRowSize.tall,
    footerAction: canCreate
        ? (
            label: l10n.newSupplier,
            icon: Symbols.add_rounded,
            onTap: () => showWhileSameBusiness(
              context,
              () => showSupplierFormSheet(context),
            ),
          )
        : null,
  );
}

/// The Paid from picker: the accounts with their balance now, loaded with
/// the form; rows "1001 - Cash" over "Cash and bank · balance RWF 420,000".
/// "New account" stays hidden until Finance (M5).
Future<LedgerAccount?> showAccountPicker(
  BuildContext context, {
  LedgerAccount? selected,
}) {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  final currency = container.read(currencyCodeProvider);
  return showPickerSheet<LedgerAccount>(
    context,
    title: l10n.purchasePaidFrom,
    searchPlaceholder: l10n.searchAccounts,
    loadAll: (_) async {
      if (container.read(ledgerAccountsProvider).hasError) {
        container.invalidate(ledgerAccountsProvider);
      }
      return container.read(ledgerAccountsProvider.future);
    },
    matches: (a, query) => matchesSearch(query, [a.code, a.name]),
    titleOf: (a) => a.label,
    subtitleOf: (a) {
      final money = formatMoney(a.balance, currency: currency);
      final group = a.groupName;
      return group == null
          ? l10n.currentBalance(money)
          : l10n.accountRowSub(group, money);
    },
    isSelected: (a) => a.id == selected?.id,
    idOf: (a) => a.id,
    rowSize: PickerRowSize.tall,
  );
}
