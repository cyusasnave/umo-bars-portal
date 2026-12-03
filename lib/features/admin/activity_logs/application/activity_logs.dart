import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/widgets/record_activity/activity_requests.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

/// The phone's calendar date. Audit filters `operation_time` by calendar
/// day, so Activity logs' presets count from it, not from the business date
/// T (critic 4): "Today" at 02:00 before a 04:00 cutoff is still today.
DateTime activityLogsToday() => dateOnly(DateTime.now());

/// What Activity logs lists. Value equality, as [PagedController] needs.
@immutable
class ActivityLogsQuery {
  const ActivityLogsQuery({
    required this.period,
    this.search = '',
    this.operation,
  });

  final Period period;

  /// Trimmed; empty sends no search.
  final String search;

  /// Null is Any.
  final ActivityOperation? operation;

  /// A search, an operation or a bounded period narrows the list.
  bool get narrowed =>
      search.isNotEmpty || operation != null || !period.isOpenEnded;

  ActivityLogsQuery copyWith({
    Period? period,
    String? search,
    ActivityOperation? Function()? operation,
  }) => ActivityLogsQuery(
    period: period ?? this.period,
    search: search ?? this.search,
    operation: operation == null ? this.operation : operation(),
  );

  @override
  bool operator ==(Object other) =>
      other is ActivityLogsQuery &&
      other.period == period &&
      other.search == search &&
      other.operation == operation;

  @override
  int get hashCode => Object.hash(period, search, operation);
}

/// Activity logs' period, kept in memory per (user, business) for the
/// session (critic 5); All time for a business opened the first time.
/// Presets count from [activityLogsToday]; custom ranges stay as picked.
final activityLogsPeriodProvider = NotifierProvider<ActivityLogsPeriod, Period>(
  ActivityLogsPeriod.new,
);

class ActivityLogsPeriod extends Notifier<Period> {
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
    final today = activityLogsToday();
    final saved = businessId == null ? null : _byBusiness[businessId];
    final period =
        saved?.rebase(today) ?? Period.preset(PeriodPreset.allTime, today);
    if (businessId != null) _byBusiness[businessId] = period;
    return period;
  }

  /// A tile or the wheels' range from the period sheet.
  void select(Period period) {
    final businessId = ref.read(activeBusinessIdProvider);
    if (businessId != null) _byBusiness[businessId] = period;
    if (period != state) state = period;
  }

  /// Moves a preset to a new calendar day (the screen opening, a pull to
  /// refresh after midnight).
  void syncDay() => select(state.rebase(activityLogsToday()));
}

/// The Activity logs rows, 10 a page, with READ on
/// /administration/activity-logs. Follows the period, the search and the
/// operation (rows dimmed until page 1 of the new query lands). A business
/// switch reloads it for the new business; nothing polls. Search and
/// operation start empty each time the screen opens.
final activityLogsProvider =
    NotifierProvider.autoDispose<
      ActivityLogsController,
      PagedState<ActivityLog, ActivityLogsQuery>
    >(ActivityLogsController.new);

class ActivityLogsController
    extends PagedController<ActivityLog, ActivityLogsQuery> {
  @override
  ActivityLogsQuery get initialQuery =>
      ActivityLogsQuery(period: ref.read(activityLogsPeriodProvider));

  @override
  Gate? get gate => AdminGates.activityLogs;

  @override
  ActivityLogsQuery watchQuery(ActivityLogsQuery query) =>
      query.copyWith(period: ref.watch(activityLogsPeriodProvider));

  /// Set 300 ms after typing stops; trimmed here.
  void setSearch(String text) =>
      updateQuery((q) => q.copyWith(search: text.trim()));

  void setOperation(ActivityOperation? operation) =>
      updateQuery((q) => q.copyWith(operation: () => operation));

  /// The empty card's "Clear search and filters": no search, Any, All time.
  void clearAll() {
    updateQuery((q) => q.copyWith(search: '', operation: () => null));
    ref
        .read(activityLogsPeriodProvider.notifier)
        .select(Period.preset(PeriodPreset.allTime, activityLogsToday()));
  }

  @override
  Future<Paged<ActivityLog>> fetch(
    ActivityLogsQuery query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(apiClientProvider)
      .runRetrying(
        () => ActivityLogsRequest(
          page: page,
          search: query.search,
          operation: query.operation,
          startDate: query.period.from,
          endDate: query.period.to,
          cancelToken: cancelToken,
        ),
      );

  @override
  Object? idOf(ActivityLog item) => item.id.isEmpty ? null : item.id;
}
