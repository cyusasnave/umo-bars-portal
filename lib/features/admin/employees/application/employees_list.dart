import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_providers.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';

export 'package:umo_bars_portal/features/admin/shared/application/admin_providers.dart'
    show EmployeesQuery, PagedState;

/// The phone's calendar date. Employees filter on when the account was
/// created, a calendar date on the server, so the period is anchored here
/// rather than on the business date T (critic 4).
DateTime employeesToday() => dateOnly(DateTime.now());

/// The Employees period: All time for a business opened the first time,
/// then kept for the session per (user, business) (critic 5). Presets are
/// stored as picked and rebased on [employeesToday] wherever they are read.
final employeesPeriodProvider = NotifierProvider<EmployeesPeriod, Period>(
  EmployeesPeriod.new,
);

class EmployeesPeriod extends Notifier<Period> {
  final _byBusiness = <String, Period>{};
  String? _userId;

  @override
  Period build() {
    final userId = ref.watch(
      sessionControllerProvider.select((s) => s.user?.id),
    );
    if (userId != _userId) {
      _byBusiness.clear();
      _userId = userId;
    }
    final businessId = ref.watch(activeBusinessIdProvider);
    final today = employeesToday();
    final kept = businessId == null ? null : _byBusiness[businessId];
    return kept?.rebase(today) ?? Period.preset(PeriodPreset.allTime, today);
  }

  void select(Period period) {
    final businessId = ref.read(activeBusinessIdProvider);
    if (businessId != null) _byBusiness[businessId] = period;
    state = period;
  }

  /// "Clear search and period".
  void reset() => select(Period.preset(PeriodPreset.allTime, employeesToday()));
}

/// The Employees list: [EmployeesController] with the period taken from
/// [employeesPeriodProvider] in every build, so a kept period is in page 1's
/// first request and a preset follows the calendar date on each reload.
/// Search goes through `search`; "Clear search and period" is
/// [EmployeesPeriod.reset] then `clear()`.
final employeesListProvider =
    NotifierProvider.autoDispose<
      EmployeesList,
      PagedState<Employee, EmployeesQuery>
    >(EmployeesList.new);

class EmployeesList extends EmployeesController {
  @override
  EmployeesQuery watchQuery(EmployeesQuery query) => query.withPeriod(
    ref.watch(employeesPeriodProvider).rebase(employeesToday()),
  );
}
