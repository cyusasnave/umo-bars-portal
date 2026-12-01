import 'dart:async' hide TimeoutException;

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/retry_policy.dart';
import 'package:umo_bars_portal/core/business_day/business_day.dart';
import 'package:umo_bars_portal/core/business_day/business_day_request.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';

export 'package:umo_bars_portal/core/business_day/business_day.dart';

/// The active business's business day (T), kept alive for the session.
///
/// - Loads when [activeBusinessIdProvider] has a business and reloads when it
///   changes to another business; stays loading and fetches nothing while it
///   is null. Coming back to the business it last showed (a refused switch,
///   Unlock) reuses that T at once while its window is still open.
/// - Rolls over by itself: every 60 s while the app is in the foreground, and
///   on resume, it refetches once the clock passes the window's end.
/// - When business-day fails with a server answer, T is read from
///   daily-report's `start_date` instead. Offline errors are thrown, and only
///   a refused connection is retried, so a hanging one fails after one
///   timeout and Home can show its offline card.
///
/// Home's pull to refresh awaits [BusinessDayNotifier.refresh]. Most screens
/// only need [businessDateProvider].
final businessDayProvider =
    AsyncNotifierProvider<BusinessDayNotifier, BusinessDay>(
      BusinessDayNotifier.new,
      retry: _connectionRetry,
    );

Duration? _connectionRetry(int retryCount, Object error) =>
    error is TimeoutException || !isOfflineError(error)
    ? null
    : apiRetryPolicy(retryCount, error);

/// Why T failed once its load has settled; null while it loads (a retry or
/// a refresh included) and once it has loaded. For screens whose period
/// waits on T: `ref.watch(businessDayProvider.select(settledBusinessDayError))`.
Object? settledBusinessDayError(AsyncValue<BusinessDay> day) =>
    day.isLoading ? null : day.error;

/// T for the active business, or null until it is known for that business
/// (first load, a switch to another business, or a first load that failed).
/// A refused switch and Unlock keep the T already shown while its window is
/// open. Presets compute from it: `Period.preset(preset, date)` and
/// `period.rebase(date)` after a rollover. A refresh keeps the current date
/// until the new one arrives.
final businessDateProvider = Provider<DateTime?>((ref) {
  final businessId = ref.watch(activeBusinessIdProvider);
  final day = ref.watch(businessDayProvider);
  if (businessId == null || day.isLoading || day.hasError) return null;
  final value = day.value;
  if (value == null || value.businessId != businessId) return null;
  return value.date;
});

class BusinessDayNotifier extends AsyncNotifier<BusinessDay> {
  static const _tick = Duration(seconds: 60);

  /// How long to wait before asking again for the fallback day (no window),
  /// after a failed refresh, and when the phone's clock is more than this past
  /// the window's end.
  static const _recheck = Duration(minutes: 5);

  /// Bumped on every build so late answers for an older business are dropped.
  int _epoch = 0;
  DateTime _nextCheck = DateTime.now();
  Future<BusinessDay?>? _refreshing;

  /// The last day published and the user it was read for (the window follows
  /// the user's zone). One entry only, so a real switch still refetches.
  BusinessDay? _last;
  String? _lastUser;

  @override
  FutureOr<BusinessDay> build() {
    final userId = ref.watch(
      sessionControllerProvider.select((s) => s.user?.id),
    );
    final businessId = ref.watch(activeBusinessIdProvider);
    final epoch = ++_epoch;
    _refreshing = null;
    if (userId != _lastUser) {
      _last = null;
      _lastUser = userId;
    }
    if (businessId == null) return Completer<BusinessDay>().future;

    final cancel = CancelToken();
    Timer? ticker;
    void startTicking() {
      ticker?.cancel();
      ticker = Timer.periodic(_tick, (_) => checkRollover());
    }

    final lifecycle = AppLifecycleListener(
      onShow: () {
        startTicking();
        checkRollover();
      },
      onHide: () {
        ticker?.cancel();
        ticker = null;
      },
    );
    ref.onDispose(() {
      cancel.cancel();
      ticker?.cancel();
      lifecycle.dispose();
    });
    startTicking();

    final last = _last;
    if (last != null &&
        last.businessId == businessId &&
        !last.isFallback &&
        !last.hasEnded(DateTime.now())) {
      _scheduleNext(last);
      return last;
    }
    return _first(businessId, cancel, epoch);
  }

  Future<BusinessDay> _first(
    String businessId,
    CancelToken cancel,
    int epoch,
  ) async {
    final day = await _load(businessId, cancel);
    if (epoch == _epoch) {
      _scheduleNext(day);
      _last = day;
    }
    return day;
  }

  /// Refetches T (pull to refresh, Try again). Keeps the current value on
  /// screen while it loads and when it fails; without one, a failure lands in
  /// the state as an error. Never throws; returns the day now shown, or null.
  Future<BusinessDay?> refresh() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  /// Refetches only when the current business day has ended (or, without a
  /// window, every 5 minutes); until the server rolls over, on every tick.
  /// Runs on the 60 s tick and on resume.
  Future<void> checkRollover() async {
    if (!ref.mounted || !state.hasValue || state.isLoading) return;
    if (DateTime.now().isBefore(_nextCheck)) return;
    await refresh();
  }

  Future<BusinessDay?> _refresh() async {
    final businessId = ref.read(activeBusinessIdProvider);
    if (businessId == null) return null;
    final epoch = _epoch;
    final shown = state.value;
    final kept = shown?.businessId == businessId && !state.hasError
        ? shown
        : null;
    if (kept == null) {
      if (state.isLoading) {
        try {
          return await future;
        } catch (_) {
          return null;
        }
      }
      state = const AsyncLoading();
    }
    try {
      final day = await _load(businessId, null);
      if (!_current(epoch)) return null;
      _scheduleNext(day);
      _last = day;
      state = AsyncData(day);
      return day;
    } catch (error, stackTrace) {
      if (!_current(epoch)) return null;
      if (kept != null) {
        _nextCheck = DateTime.now().add(_recheck);
        return kept;
      }
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  bool _current(int epoch) => ref.mounted && epoch == _epoch;

  Future<BusinessDay> _load(String businessId, CancelToken? cancel) async {
    final api = ref.read(apiClientProvider);
    try {
      final day = await api.run(BusinessDayRequest(cancelToken: cancel));
      return day.forBusiness(businessId);
    } catch (error) {
      if (!_worthFallback(error)) rethrow;
      DateTime? date;
      try {
        date = await api.run(ReportBusinessDateRequest(cancelToken: cancel));
      } catch (_) {
        date = null;
      }
      if (date == null) rethrow;
      return BusinessDay.fallback(date: date, businessId: businessId);
    }
  }

  /// Only a server answer (404, 500, an unreadable body) is worth a second
  /// call; offline, cancelled and signed-out errors would fail again.
  static bool _worthFallback(Object error) =>
      !isOfflineError(error) &&
      error is! CancelledException &&
      error is! UnauthorizedException;

  void _scheduleNext(BusinessDay day) {
    final now = DateTime.now();
    final end = day.windowEnd;
    if (end == null) {
      _nextCheck = now.add(_recheck);
    } else if (end.isAfter(now)) {
      _nextCheck = end.toLocal();
    } else {
      // The server hasn't rolled over yet: the phone's clock is a little
      // ahead. `now` lets the next tick ask again.
      _nextCheck = now.difference(end) < _recheck ? now : now.add(_recheck);
    }
  }
}
