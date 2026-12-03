import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/list_query.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/permissions/permissions_providers.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/features/staff/customers/application/customers_controller.dart';
import 'package:umo_bars_portal/features/staff/shared/data/admin_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/owner_rows.dart';

/// The status names Home counts (critic 8: the seeds fix the mapping). Date
/// filters are left out (owner decision 2): every count is current state.
abstract final class StaffHomeStatus {
  static const active = 'ACTIVE';
  static const trial = 'TRIAL';
  static const overdue = 'OVERDUE';
  static const failed = 'FAILED';
  static const suspended = 'SUSPENDED';
}

/// Every size=1 count on Home. [failed] feeds both the Payments sub and the
/// Failed payments row.
enum StaffHomeCount {
  customers,
  businesses,
  active,
  trial,
  payments,
  failed,
  overdue,
  suspended,
}

/// The queries behind Home's counts and sheets, shared so a sheet lists what
/// its row counted.
abstract final class StaffHomeQueries {
  static ListFilter _equals(String field, String value) =>
      ListFilter(field, FilterOperator.equals, value);

  static ListQuery subscriptionsWithStatus(String status) => ListQuery(
    sortField: _sortsByNextBilling(status) ? 'nextBillingDate' : 'createdOn',
    descending: !_sortsByNextBilling(status),
    filters: [_equals('status.name', status)],
  );

  static bool _sortsByNextBilling(String status) {
    final upper = status.toUpperCase();
    return upper == StaffHomeStatus.active || upper == StaffHomeStatus.trial;
  }

  static final overdueInvoices = ListQuery(
    sortField: 'dueDate',
    descending: false,
    filters: [_equals('status.name', StaffHomeStatus.overdue)],
  );

  static final failedPayments = ListQuery(
    sortField: 'paymentDate',
    filters: [_equals('paymentStatus.name', StaffHomeStatus.failed)],
  );

  static final suspendedCustomers = ListQuery(
    sortField: 'createdOn',
    filters: [_equals('accountStatus.name', StaffHomeStatus.suspended)],
  );

  static const allCustomers = ListQuery(sortField: 'createdOn');
  static const allPayments = ListQuery(sortField: 'paymentDate');
}

/// A payment of Latest payments with its customer's code (null when the
/// record wasn't found).
typedef StaffLatestPayment = ({StaffPayment payment, String? code});

/// One subscription status with its count (null: the count failed, hide it).
typedef StaffStatusCount = ({StaffLookup status, int? count});

/// What Home shows, merged across refreshes: a part that failed keeps what
/// was there before. A null list means that part has never loaded (its
/// section shows InlineRetry); a missing count is hidden, never shown as 0.
@immutable
class StaffHomeData {
  const StaffHomeData({
    this.counts = const {},
    this.statuses,
    this.newCustomers,
    this.latestPayments,
    this.currencyCodes = const {},
  });

  final Map<StaffHomeCount, int> counts;
  final List<StaffStatusCount>? statuses;

  /// The 3 newest owners.
  final List<OwnerRow>? newCustomers;
  final List<StaffLatestPayment>? latestPayments;

  /// currencyId → code, for payment amounts.
  final Map<String, String> currencyCodes;

  int? operator [](StaffHomeCount key) => counts[key];

  /// Overdue, failed and suspended all read 0.
  bool get caughtUp =>
      counts[StaffHomeCount.overdue] == 0 &&
      counts[StaffHomeCount.failed] == 0 &&
      counts[StaffHomeCount.suspended] == 0;

  /// [newer]'s parts, and this one's where [newer] has none.
  StaffHomeData mergedWith(StaffHomeData newer) {
    final older = statuses;
    return StaffHomeData(
      counts: Map.unmodifiable({...counts, ...newer.counts}),
      statuses: newer.statuses == null
          ? older
          : [
              for (final s in newer.statuses!)
                (
                  status: s.status,
                  count:
                      s.count ??
                      older
                          ?.where((o) => o.status.id == s.status.id)
                          .firstOrNull
                          ?.count,
                ),
            ],
      newCustomers: newer.newCustomers ?? newCustomers,
      latestPayments: newer.latestPayments ?? latestPayments,
      currencyCodes: newer.currencyCodes.isEmpty
          ? currencyCodes
          : newer.currencyCodes,
    );
  }
}

/// Staff Home's state.
///
/// - [showSkeleton]: the first load hasn't landed.
/// - [showError]: every figure count failed on the first load; [offline]
///   picks the no-connection card. Try again → [StaffHomeController.refresh].
/// - Otherwise [data], at 70% while [dimmed]; [refreshError] when a refresh
///   failed with data on screen (it stays).
@immutable
class StaffHomeState {
  const StaffHomeState({this.data, this.loading = true, this.error});

  final StaffHomeData? data;
  final bool loading;
  final Object? error;

  bool get showSkeleton => data == null && error == null;
  bool get showError => data == null && error != null;
  bool get offline => isOfflineError(error);
  bool get dimmed => data != null && loading;
  Object? get refreshError => data == null ? null : error;
}

/// Staff Home: about 20 calls on the staff scope (never a business), at most
/// 6 in flight, cancelled together by a refresh, with stale answers dropped.
/// Super administrators also get the Businesses count (owner decision 3).
/// Coming back to the app reloads in place.
final staffHomeControllerProvider =
    NotifierProvider.autoDispose<StaffHomeController, StaffHomeState>(
      StaffHomeController.new,
    );

class StaffHomeController extends Notifier<StaffHomeState> {
  StaffHomeData? _data;
  String? _scope;
  Future<void>? _inflight;
  int _generation = 0;
  bool _wasHidden = false;

  @override
  StaffHomeState build() {
    final scope = ref.watch(staffScopeProvider);
    final superAdmin = ref.watch(
      sessionControllerProvider.select(
        (s) => s.config?.superAdministrator ?? false,
      ),
    );
    _listenToLifecycle();
    final generation = ++_generation;
    if (scope == null) {
      _inflight = null;
      return const StaffHomeState(loading: false);
    }
    if (scope != _scope) {
      _scope = scope;
      _data = null;
    }
    final cancel = CancelToken();
    ref.onDispose(cancel.cancel);
    _inflight = _load(generation, superAdmin, cancel);
    return StaffHomeState(data: _data);
  }

  /// Pull to refresh, Try again and every section's Retry: everything again,
  /// with what is on screen dimmed. Completes when it has landed; never
  /// throws.
  Future<void> refresh() {
    _retryFailedGates();
    ref.invalidate(staffOwnerBusinessesProvider);
    ref.invalidateSelf();
    // Reading the state runs build now, which starts the load.
    state;
    return _inflight ?? Future<void>.value();
  }

  /// The staff tabs, routes and gated actions come from these scopes; one
  /// that failed to load stays failed (and its tab hidden) until read again.
  void _retryFailedGates() {
    for (final route in const {
      StaffGates.customersRoute,
      StaffGates.plansRoute,
      StaffGates.appsRoute,
      StaffGates.permissionsRoute,
    }) {
      final scopes = routeScopesProvider(route);
      if (ref.exists(scopes) && ref.read(scopes).hasError) {
        ref.invalidate(scopes);
      }
    }
  }

  Future<void> _load(
    int generation,
    bool superAdmin,
    CancelToken cancel,
  ) async {
    final subscriptions = ref.read(staffSubscriptionRepositoryProvider);
    final admin = ref.read(staffAdminRepositoryProvider);
    final pool = _Pool(6);
    final errors = <Object>[];
    final figureErrors = <Object>[];

    Future<T?> guard<T>(Future<T> Function() call, {bool figure = false}) =>
        pool
            .run(call)
            .then<T?>(
              (value) => value,
              onError: (Object error) {
                errors.add(error);
                if (figure) figureErrors.add(error);
                return null;
              },
            );

    // One call per distinct query: the Active and Trial status rows reuse
    // the Subscriptions figure's counts.
    final memo = <(String, ListQuery), Future<int?>>{};
    Future<int?> count(String path, ListQuery query, {bool figure = false}) =>
        memo.putIfAbsent(
          (path, query),
          () => guard(
            () => subscriptions.count(path, query, cancelToken: cancel),
            figure: figure,
          ),
        );

    final figures = {
      StaffHomeCount.customers: count(
        SubscriptionPaths.customers,
        StaffHomeQueries.allCustomers,
        figure: true,
      ),
      if (superAdmin)
        StaffHomeCount.businesses: guard(
          () => admin.businessesCount(cancelToken: cancel),
          figure: true,
        ),
      StaffHomeCount.active: count(
        SubscriptionPaths.subscriptions,
        StaffHomeQueries.subscriptionsWithStatus(StaffHomeStatus.active),
        figure: true,
      ),
      StaffHomeCount.trial: count(
        SubscriptionPaths.subscriptions,
        StaffHomeQueries.subscriptionsWithStatus(StaffHomeStatus.trial),
      ),
      StaffHomeCount.payments: count(
        SubscriptionPaths.payments,
        StaffHomeQueries.allPayments,
        figure: true,
      ),
      StaffHomeCount.failed: count(
        SubscriptionPaths.payments,
        StaffHomeQueries.failedPayments,
      ),
      StaffHomeCount.overdue: count(
        SubscriptionPaths.invoices,
        StaffHomeQueries.overdueInvoices,
      ),
      StaffHomeCount.suspended: count(
        SubscriptionPaths.customers,
        StaffHomeQueries.suspendedCustomers,
      ),
    };

    Future<List<StaffStatusCount>?> statuses() async {
      final lookup = await guard(
        () => subscriptions.lookup(
          SubscriptionLookup.subscriptionStatuses,
          cancelToken: cancel,
        ),
      );
      if (lookup == null) return null;
      final counts = await Future.wait([
        for (final status in lookup)
          count(
            SubscriptionPaths.subscriptions,
            StaffHomeQueries.subscriptionsWithStatus(status.name),
          ),
      ]);
      return [
        for (var i = 0; i < lookup.length; i++)
          (status: lookup[i], count: counts[i]),
      ];
    }

    Future<List<OwnerRow>?> newCustomers() async {
      final page = await guard(
        () => subscriptions.customers(
          StaffHomeQueries.allCustomers,
          cancelToken: cancel,
        ),
      );
      if (page == null) return null;
      return groupCustomers(page.items).take(3).toList(growable: false);
    }

    Future<List<StaffLatestPayment>?> latestPayments() async {
      final page = await guard(
        () => subscriptions.payments(
          StaffHomeQueries.allPayments.copyWith(size: 4),
          cancelToken: cancel,
        ),
      );
      if (page == null) return null;
      final records = await guard(
        () => subscriptions.customersByIds(
          page.items.map((p) => p.customerId),
          cancelToken: cancel,
        ),
      );
      // Without the codes the rows still show, titled by payment number.
      final codes = {
        for (final r in records ?? const <CustomerRecord>[])
          r.id: r.customerCode,
      };
      return [
        for (final p in page.items) (payment: p, code: codes[p.customerId]),
      ];
    }

    Future<Map<String, String>> currencyCodes() async {
      final currencies = await guard(
        () => subscriptions.lookup(
          SubscriptionLookup.currencies,
          cancelToken: cancel,
        ),
      );
      return {
        for (final c in currencies ?? const <StaffLookup>[])
          if (c.code != null) c.id: c.code!,
      };
    }

    final statusesF = statuses();
    final newCustomersF = newCustomers();
    final paymentsF = latestPayments();
    final currenciesF = currencyCodes();
    final countValues = await Future.wait(figures.values);
    final keys = figures.keys.toList(growable: false);
    final fresh = StaffHomeData(
      counts: Map.unmodifiable({
        for (var i = 0; i < keys.length; i++)
          if (countValues[i] != null) keys[i]: countValues[i]!,
      }),
      statuses: await statusesF,
      newCustomers: await newCustomersF,
      latestPayments: await paymentsF,
      currencyCodes: await currenciesF,
    );

    if (!ref.mounted || generation != _generation) return;
    final previous = _data;
    final figureCount = superAdmin ? 4 : 3;
    final allFiguresFailed = figureErrors.length >= figureCount;
    if (previous == null) {
      if (allFiguresFailed) {
        state = StaffHomeState(loading: false, error: figureErrors.first);
        return;
      }
      _data = fresh;
      state = StaffHomeState(data: fresh, loading: false);
      return;
    }
    _data = previous.mergedWith(fresh);
    state = StaffHomeState(
      data: _data,
      loading: false,
      error: errors.isEmpty ? null : errors.first,
    );
  }

  void _listenToLifecycle() {
    final listener = AppLifecycleListener(
      onHide: () => _wasHidden = true,
      onResume: () {
        if (!_wasHidden) return;
        _wasHidden = false;
        // After the session has decided whether to lock.
        scheduleMicrotask(() {
          if (!ref.mounted) return;
          if (ref.read(sessionControllerProvider).stage != SessionStage.staff) {
            return;
          }
          unawaited(refresh());
        });
      },
    );
    ref.onDispose(listener.dispose);
  }
}

/// How many businesses an owner has (deleted ones dropped; an unknown
/// account reads 0). Shared by New customers and the Suspended customers
/// sheet; it reads the Customers tab's [staffOwnerBusinessesProvider], so
/// these calls share its four slots and its cache, and Home's refresh reads
/// them again.
final staffOwnerBusinessCountProvider = FutureProvider.autoDispose
    .family<int, String>((ref, accountId) async {
      if (accountId.isEmpty) return 0;
      final businesses = await ref.watch(
        staffOwnerBusinessesProvider(accountId).future,
      );
      return businesses.length;
    }, retry: noProviderRetry);

/// Runs at most [max] calls at once, in the order asked.
class _Pool {
  _Pool(this.max);

  final int max;
  int _running = 0;
  final _waiting = Queue<Completer<void>>();

  Future<T> run<T>(Future<T> Function() call) async {
    if (_running >= max) {
      final turn = Completer<void>();
      _waiting.add(turn);
      await turn.future;
    }
    _running++;
    try {
      return await call();
    } finally {
      _running--;
      if (_waiting.isNotEmpty) _waiting.removeFirst().complete();
    }
  }
}
