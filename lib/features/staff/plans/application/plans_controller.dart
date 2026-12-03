import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/list_query.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_requests.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

const kStaffPlansPageSize = 20;

/// Goes up after every plan write. The Plans list reads page 1 again
/// (keeping its search) and open plan details refetch.
final staffPlansRevisionProvider = NotifierProvider<StaffPlansRevision, int>(
  StaffPlansRevision.new,
);

class StaffPlansRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

/// After a plan is created, updated or deleted: `ref.staffPlansChanged()`.
/// Plans reads page 1 again, open details refetch, and the planId → name
/// map (Home, Customers) is read again.
extension StaffPlansChangedRefX on Ref {
  void staffPlansChanged() {
    read(staffPlansRevisionProvider.notifier).bump();
    invalidate(staffPlanNamesProvider);
  }
}

extension StaffPlansChangedWidgetRefX on WidgetRef {
  void staffPlansChanged() {
    read(staffPlansRevisionProvider.notifier).bump();
    invalidate(staffPlanNamesProvider);
  }
}

extension StaffPlansChangedContainerX on ProviderContainer {
  void staffPlansChanged() {
    read(staffPlansRevisionProvider.notifier).bump();
    invalidate(staffPlanNamesProvider);
  }
}

/// What plan details pop with when the plan left (deleted here, or found
/// gone): Plans lets the row collapse and shows the toast.
@immutable
class PlanRemoved {
  const PlanRemoved(this.plan, {required this.deleted});

  final StaffPlan plan;

  /// False when the server no longer had it (404).
  final bool deleted;
}

/// What Update plan pops with when the plan was gone (404 on load or on
/// save): the details under it leave for Plans with the row removed.
@immutable
class PlanFormGone {
  const PlanFormGone();
}

/// The Plans tab's rows: GET /subscription/plan, 20 a page, id ascending
/// (the portal's order), searched on name and plan type with the same value
/// (the service ORs equal values). The query is the trimmed search; a new
/// one keeps the rows dimmed until its page 1 lands. Fetches only for a
/// staff user with READ on plans. Dropped when Plans closes.
final staffPlansListProvider =
    NotifierProvider.autoDispose<
      StaffPlansController,
      PagedState<StaffPlan, String>
    >(StaffPlansController.new);

class StaffPlansController extends PagedController<StaffPlan, String> {
  @override
  String get initialQuery => '';

  @override
  Gate? get gate => StaffGates.plans;

  @override
  String? watchScope() => ref.watch(staffScopeProvider);

  @override
  PagedState<StaffPlan, String> build() {
    ref.listen(staffPlansRevisionProvider, (_, _) {
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
    });
    return super.build();
  }

  @override
  Future<Paged<StaffPlan>> fetch(
    String query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(staffSubscriptionRepositoryProvider)
      .plans(
        ListQuery(
          page: page,
          size: kStaffPlansPageSize,
          sortField: 'id',
          descending: false,
          filters: ListQuery.search(query, const ['name', 'planType']),
        ),
        cancelToken: cancelToken,
      );

  @override
  Object? idOf(StaffPlan item) => item.id.isEmpty ? null : item.id;

  void search(String text) => setQuery(text.trim());
}

/// GET /subscription/plan/{id}, again after every plan write. Pending while
/// there is no staff session.
final staffPlanDetailProvider = FutureProvider.autoDispose
    .family<StaffPlan, String>((ref, id) {
      ref.watch(staffPlansRevisionProvider);
      final scope = ref.watch(staffScopeProvider);
      if (scope == null) return Completer<StaffPlan>().future;
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      return ref
          .read(staffSubscriptionRepositoryProvider)
          .plan(id, cancelToken: cancel);
    }, retry: noProviderRetry);

/// DELETE /subscription/plan/{id} (a soft delete).
Future<void> deleteStaffPlan(WidgetRef ref, String id) =>
    ref.read(staffSubscriptionRepositoryProvider).deletePlan(id);
