import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/permissions/menu_resource.dart';
import 'package:umo_bars_portal/core/permissions/permissions_providers.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/features/home/application/home_period.dart';
import 'package:umo_bars_portal/features/home/application/open_tabs.dart';
import 'package:umo_bars_portal/features/home/application/out_of_stock.dart';
import 'package:umo_bars_portal/features/home/data/home_models.dart';
import 'package:umo_bars_portal/features/home/data/home_repository.dart';

/// Riverpod's own retry is off for Home's providers: [HomeRepository]
/// already retries connection errors (never timeouts), so the two never
/// stack.
Duration? noProviderRetry(int retryCount, Object error) => null;

/// A portal route and the scope Home needs on it.
typedef HomeGate = ({String route, String scope});

/// What gates Home's buttons (hidden, never dimmed).
abstract final class HomeGates {
  /// The out-of-stock button, its sheet and Purchase; New purchase.
  static const HomeGate purchase = (
    route: '/inventory/purchases',
    scope: Scope.create,
  );

  /// Open tabs (and its count).
  static const HomeGate orders = (route: '/orders', scope: Scope.read);

  static const HomeGate paymentMade = (
    route: '/finance/payments-made',
    scope: Scope.create,
  );

  /// Client loans, and "All client loans" in the Credits sheet.
  static const HomeGate clientLoans = (
    route: '/reports/client-loans',
    scope: Scope.read,
  );

  /// "Add your products" on the empty card.
  static const HomeGate newProduct = (
    route: '/inventory/products',
    scope: Scope.create,
  );

  static const all = [purchase, orders, paymentMade, clientLoans, newProduct];
}

/// True when [HomeGate.route] grants [HomeGate.scope]; null, which hides
/// the button, while the scopes load or after they failed.
final homeAllowsProvider = NotifierProvider.autoDispose
    .family<HomeAllows, bool?, HomeGate>(HomeAllows.new);

class HomeAllows extends Notifier<bool?> {
  HomeAllows(this.gate);

  final HomeGate gate;

  @override
  bool? build() {
    final scopes = ref.watch(routeScopesProvider(gate.route));
    if (scopes.hasError) return null;
    // While the scopes reload after a business switch, a gate that already
    // answered keeps its answer. A new one (Home just opened, maybe for
    // another user) never trusts the value still being replaced.
    if (scopes.isLoading) return stateOrNull;
    return scopes.value?.contains(gate.scope);
  }
}

/// Whether "Add your products" shows on the empty card: the business has no
/// products at all (`GET /core/product?size=1` → 0) and the user may create
/// them. Watch it only while the empty card shows.
final showAddProductsProvider = Provider.autoDispose<bool>((ref) {
  final businessId = ref.watch(activeBusinessIdProvider);
  final value = ref.watch(productCountProvider);
  final data = value.value;
  return businessId != null &&
      !value.hasError &&
      data != null &&
      data.businessId == businessId &&
      data.count == 0;
});

final productCountProvider = FutureProvider.autoDispose<BusinessCount?>((
  ref,
) async {
  final businessId = ref.watch(activeBusinessIdProvider);
  final allowed = ref.watch(homeAllowsProvider(HomeGates.newProduct)) ?? false;
  if (businessId == null || !allowed) return null;
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  final count = await ref
      .read(homeRepositoryProvider)
      .productCount(cancelToken: cancel);
  return (businessId: businessId, count: count);
}, retry: noProviderRetry);

/// What Home's figures area shows.
///
/// - [showSkeleton]: nothing to show yet (first load, a business switch,
///   waiting for T). While a switch is out of step, Home shows its error card
///   from `businessSwitchProvider` instead.
/// - [showError]: nothing on screen and the load failed; [offline] picks
///   the no-connection card over "Couldn't load". Try again → [refresh].
/// - Otherwise [report], for [period], at 70% while [dimmed]; the empty card
///   when `report.isEmpty`; an inline notice when [refreshError] is set
///   (the figures stay).
@immutable
class HomeState {
  const HomeState({
    this.businessId,
    this.report,
    this.period,
    this.selected,
    this.loading = true,
    this.error,
  });

  /// The business [report] belongs to (the active one).
  final String? businessId;

  /// The figures on screen. Kept while another period or a refresh loads.
  final DailyReport? report;

  /// The period [report] covers. Title the sales card and open the sheets
  /// with it: after a failed period change it differs from [selected].
  final Period? period;

  /// The period chosen on the period button (`homePeriodProvider`).
  final Period? selected;

  /// A report (or T) is loading.
  final bool loading;

  /// Why the last load failed: the report for [selected], or business-day
  /// when T is unknown. Cleared when Try again starts.
  final Object? error;

  bool get showSkeleton => report == null && error == null;

  bool get showError => report == null && error != null;

  bool get offline => isOfflineError(error);

  /// The figures are not (yet) those of [selected], or are reloading.
  bool get dimmed =>
      report != null && (loading || (selected != null && selected != period));

  /// A failed refresh or period change with figures on screen.
  Object? get refreshError => report == null ? null : error;
}

/// Home's daily report for the active business and its chosen period
/// (critic #37–#41):
///
/// - The figures on screen stay (dimmed) while another period or a refresh
///   loads, and stay when it fails. The skeleton shows only before the first
///   report of a business: first load, a switch, after Unlock.
/// - Waits for T before the first report, so it never shows the calendar
///   day first.
/// - A newer request always wins; an answer for a business that is no longer
///   active is dropped.
/// - Coming back to the app reloads in place (when it didn't lock).
/// - The report is never retried on a timeout.
final homeControllerProvider =
    NotifierProvider.autoDispose<HomeController, HomeState>(HomeController.new);

class HomeController extends Notifier<HomeState> {
  _Shown? _shown;
  _Load? _inflight;
  _Failure? _failure;
  String? _lastBusinessId;
  bool _force = false;
  bool _retrying = false;
  bool _wasHidden = false;
  int _generation = 0;

  @override
  HomeState build() {
    final businessId = ref.watch(activeBusinessIdProvider);
    final selected = ref.watch(homePeriodProvider);
    _listenToLifecycle();
    // The previous build's request was cancelled when this one was
    // scheduled; a late answer for it is dropped by the generation.
    _generation++;
    _inflight = null;
    if (businessId == null) {
      _force = false;
      return const HomeState();
    }
    // Nothing is kept across a switch, even A → B → A before B landed. A
    // failed activate (A → null → A) keeps A's figures.
    if (businessId != _lastBusinessId) {
      _lastBusinessId = businessId;
      _shown = null;
      _failure = null;
    }
    final dayError = selected == null
        ? ref.watch(businessDayProvider.select(_settledError))
        : null;
    if (selected != null) {
      final shown = _shown;
      final loaded =
          shown != null &&
          shown.businessId == businessId &&
          shown.period == selected;
      final failed = _failure?.matches(businessId, selected) ?? false;
      if (_force || (!loaded && !failed)) _start(businessId, selected);
    }
    _force = false;
    return _compose(businessId, selected, dayError);
  }

  /// Pull to refresh, Try again and the inline notice: re-reads the
  /// configuration (a business switched on the portal reloads Home with the
  /// skeleton instead), then T, then the report, the out-of-stock list, the
  /// open tabs and the product count together. Completes when they have
  /// all answered; never throws.
  ///
  /// From the error card the skeleton shows at once. While a switch is out
  /// of step this retries the switch (`BusinessSwitch.sync`).
  Future<void> refresh() async {
    final retrying = state.showError;
    if (retrying) {
      _retrying = true;
      _recompose();
    }
    try {
      final switched = await ref.read(businessSwitchProvider.notifier).sync();
      if (!ref.mounted || switched) return;
      if (ref.read(activeBusinessIdProvider) == null) return;
      _retryFailedGates();
      await ref.read(businessDayProvider.notifier).refresh();
      if (!ref.mounted) return;
      await Future.wait([_reload(), _refreshCounts()]);
    } finally {
      if (retrying) {
        _retrying = false;
        if (ref.mounted) _recompose();
      }
    }
  }

  /// The period button's pick. Always a new request, even for a period whose
  /// last load failed.
  void selectPeriod(Period period) {
    final businessId = ref.read(activeBusinessIdProvider);
    final failedBefore =
        businessId != null && (_failure?.matches(businessId, period) ?? false);
    _failure = null;
    // The same period again: homePeriodProvider won't notify, so build
    // won't rerun.
    if (failedBefore && ref.read(homePeriodProvider) == period) {
      unawaited(_reload());
      return;
    }
    ref.read(homePeriodProvider.notifier).select(period);
  }

  /// Hidden buttons whose scopes failed to load ask again.
  void _retryFailedGates() {
    for (final route in {for (final gate in HomeGates.all) gate.route}) {
      final scopes = routeScopesProvider(route);
      if (ref.exists(scopes) && ref.read(scopes).hasError) {
        ref.invalidate(scopes);
      }
    }
  }

  void _start(String businessId, Period period) {
    final generation = _generation;
    final cancel = CancelToken();
    ref.onDispose(cancel.cancel);
    _failure = null;
    _inflight = _Load(_fetch(businessId, period, generation, cancel));
  }

  Future<void> _fetch(
    String businessId,
    Period period,
    int generation,
    CancelToken cancel,
  ) async {
    try {
      final report = await ref
          .read(homeRepositoryProvider)
          .dailyReport(period, cancelToken: cancel);
      if (!_current(generation, businessId)) return;
      _shown = _Shown(businessId, period, report);
    } catch (error) {
      if (!_current(generation, businessId)) return;
      _failure = _Failure(businessId, period, error);
    }
    _inflight = null;
    state = _compose(businessId, period, null);
  }

  /// Same build, same business: anything else means a newer request, a
  /// switch, or Home has gone.
  bool _current(int generation, String businessId) =>
      ref.mounted &&
      generation == _generation &&
      ref.read(activeBusinessIdProvider) == businessId;

  HomeState _compose(String businessId, Period? selected, Object? dayError) {
    final shown = _shown?.businessId == businessId ? _shown : null;
    final failure =
        selected != null && _failure?.matches(businessId, selected) == true
        ? _failure
        : null;
    // Try again from the error card shows the skeleton until figures come.
    final retrying = _retrying && shown == null;
    return HomeState(
      businessId: businessId,
      report: shown?.report,
      period: shown?.period,
      selected: selected,
      loading:
          retrying ||
          _inflight != null ||
          (selected == null && dayError == null),
      error: retrying ? null : (selected == null ? dayError : failure?.error),
    );
  }

  /// [_compose] from the current inputs, outside build.
  void _recompose() {
    final businessId = ref.read(activeBusinessIdProvider);
    if (businessId == null) return;
    final selected = ref.read(homePeriodProvider);
    final dayError = selected == null
        ? _settledError(ref.read(businessDayProvider))
        : null;
    state = _compose(businessId, selected, dayError);
  }

  /// Reloads the report for the current business and period, joining a
  /// request already running for them.
  Future<void> _reload() {
    // Reading the state catches up with a new T or period first.
    state;
    final running = _inflight;
    if (running != null) return running.future;
    _force = true;
    ref.invalidateSelf();
    state;
    return _inflight?.future ?? Future<void>.value();
  }

  Future<void> _refreshCounts() => Future.wait([
    if (ref.exists(outOfStockProvider))
      ref.read(outOfStockProvider.notifier).refresh(),
    if (ref.exists(openTabsCountProvider))
      _settle(ref.refresh(openTabsCountProvider.future)),
    if (ref.exists(productCountProvider))
      _settle(ref.refresh(productCountProvider.future)),
  ]);

  void _listenToLifecycle() {
    final listener = AppLifecycleListener(
      onHide: () => _wasHidden = true,
      onResume: () {
        if (!_wasHidden) return;
        _wasHidden = false;
        // After the session has decided whether to lock (5 min away): then
        // Home goes and Unlock reloads everything anyway.
        scheduleMicrotask(_refreshAfterResume);
      },
    );
    ref.onDispose(listener.dispose);
  }

  /// Runs `BusinessSwitch.sync` first, as [refresh] does, so a business
  /// switched on the portal while away reloads with the skeleton instead of
  /// showing its figures under the old name. Then the report and the counts
  /// reload (T checks its own rollover).
  void _refreshAfterResume() {
    if (!ref.mounted) return;
    if (ref.read(sessionControllerProvider).stage != SessionStage.ready) {
      return;
    }
    unawaited(_resumeRefresh());
  }

  Future<void> _resumeRefresh() async {
    // A switch reloads Home by itself.
    final switched = await ref.read(businessSwitchProvider.notifier).sync();
    if (!ref.mounted || switched) return;
    if (ref.read(sessionControllerProvider).stage != SessionStage.ready) {
      return;
    }
    if (ref.read(activeBusinessIdProvider) == null) return;
    await Future.wait([_reload(), _refreshCounts()]);
  }

  static Object? _settledError(AsyncValue<BusinessDay> day) =>
      day.isLoading ? null : day.error;

  static Future<void> _settle(Future<Object?> future) =>
      future.then((_) {}, onError: (Object _) {});
}

class _Shown {
  const _Shown(this.businessId, this.period, this.report);

  final String businessId;
  final Period period;
  final DailyReport report;
}

class _Load {
  const _Load(this.future);

  final Future<void> future;
}

class _Failure {
  const _Failure(this.businessId, this.period, this.error);

  final String businessId;
  final Period period;
  final Object error;

  bool matches(String businessId, Period period) =>
      this.businessId == businessId && this.period == period;
}
