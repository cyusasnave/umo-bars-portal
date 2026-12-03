import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/utils/text.dart';
import 'package:umo_bars_portal/core/widgets/picker_sheet.dart';

/// The charge form's Employee picker (Canvas 6 ChargeEmployee): every user
/// of the business, one row per id in server order, read once when it opens
/// and searched on the phone. Two users with the same name show their
/// username under it, so they can be told apart (critic 3). The form keeps
/// `employeesProvider` alive while it is open.
Future<Employee?> showEmployeePicker(
  BuildContext context, {
  Employee? selected,
}) {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  var shared = <String>{};
  String key(Employee e) => e.name.trim().toLowerCase();
  return showPickerSheet<Employee>(
    context,
    title: l10n.repEmployee,
    searchPlaceholder: l10n.repSearchEmployees,
    loadAll: (_) async {
      if (container.read(employeesProvider).hasError) {
        container.invalidate(employeesProvider);
      }
      final all = await container.read(employeesProvider.future);
      final seen = <String>{};
      shared = {
        for (final e in all)
          if (!seen.add(key(e))) key(e),
      };
      return all;
    },
    matches: (e, query) =>
        matchesSearch(query, [e.name, if (shared.contains(key(e))) e.username]),
    titleOf: (e) => e.name,
    subtitleOf: (e) => shared.contains(key(e)) ? e.username : null,
    isSelected: (e) => e.id == selected?.id,
    idOf: (e) => e.id,
    loadingLabel: l10n.repLoadingEmployeesA11y,
  );
}
