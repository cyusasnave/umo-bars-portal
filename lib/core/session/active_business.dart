import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/session/user_config.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_models.dart';
import 'package:umo_bars_portal/features/auth/data/auth_repository.dart';

export 'package:umo_bars_portal/features/auth/data/auth_models.dart'
    show BusinessSummary;

part 'active_business.g.dart';

/// The business every /core and /administration call is scoped to (the server
/// keeps it per user, so there is no header to send).
///
/// Null when there is no business session, and while a switch runs or the app
/// is out of step with the server, so nothing is fetched against a half
/// switched account. Business-scoped providers watch this, fetch nothing while
/// it is null, and refetch by themselves when it changes.
@Riverpod(keepAlive: true)
String? activeBusinessId(Ref ref) {
  final blocked = ref.watch(businessSwitchProvider.select((s) => s.blocksData));
  if (blocked) return null;
  return ref.watch(
    sessionControllerProvider.select((s) {
      if (s.stage != SessionStage.ready && s.stage != SessionStage.staff) {
        return null;
      }
      final id = s.config?.activeBusiness?.id;
      return id == null || id.isEmpty ? null : id;
    }),
  );
}

/// What staff data is keyed to (M8): the signed-in user's id while the
/// session is a staff one, else null. Staff records aren't business data, so
/// staff lists, counts and lookups watch this instead of [activeBusinessId]:
/// they load without a business, keep their rows through a business switch
/// and Lock, and reset for another user.
final staffScopeProvider = Provider<String?>(
  (ref) => ref.watch(
    sessionControllerProvider.select((s) {
      if (s.stage != SessionStage.staff) return null;
      final id = s.user?.id;
      return id == null || id.isEmpty ? null : id;
    }),
  ),
);

/// Prefix for every amount: `activeBusiness.currency.code`, RWF when absent.
@Riverpod(keepAlive: true)
String currencyCode(Ref ref) {
  final code = ref.watch(
    sessionControllerProvider.select(
      (s) => s.config?.activeBusiness?.currency.code.trim(),
    ),
  );
  return code == null || code.isEmpty ? 'RWF' : code;
}

/// GET /administration/business/user: every business the user is assigned
/// to, in server order. Fetched while someone watches it (Settings, the
/// Switch business sheet); show it only when
/// `config.assignedToMultipleBusinesses`. Throws [AuthFailure].
@riverpod
Future<List<BusinessSummary>> myBusinesses(Ref ref) async {
  final userId = ref.watch(sessionControllerProvider.select((s) => s.user?.id));
  if (userId == null || userId.isEmpty) return const [];
  return ref.read(authRepositoryProvider).businessesForUser();
}

/// Where a business switch stands. Home reads it: [blocksData] shows the
/// skeleton ([BusinessSwitching]) or the error card ([BusinessSwitchOutOfSync]).
sealed class BusinessSwitchState {
  const BusinessSwitchState();

  bool get blocksData => false;
}

final class BusinessSwitchIdle extends BusinessSwitchState {
  const BusinessSwitchIdle();
}

/// Tapped in the sheet; activate and the configuration read are running.
/// Also held while the app is locked mid-switch, until Unlock has read the
/// configuration.
final class BusinessSwitching extends BusinessSwitchState {
  const BusinessSwitching(this.target);

  final BusinessSummary target;

  @override
  bool get blocksData => true;
}

/// The switch landed (or a switch made on the portal was found on resume or
/// refresh). Name, currency and flags are the new business's. Home toasts
/// "Now showing {name}" once its figures arrive.
final class BusinessSwitchDone extends BusinessSwitchState {
  const BusinessSwitchDone(this.business);

  final BusinessSummary business;
}

/// The server refused activate, or a configuration read confirmed the
/// previous business is still active: it stays. Toast [failure] (a
/// [NetworkFailure] when offline).
final class BusinessSwitchFailed extends BusinessSwitchState {
  const BusinessSwitchFailed(this.target, this.failure);

  final BusinessSummary target;
  final AuthFailure failure;

  /// Activate answered one of its two 404s: the business was deleted or is no
  /// longer assigned to this user.
  bool get unavailable {
    final message = failure.message?.toLowerCase() ?? '';
    return message.contains('does not exist') ||
        message.contains('not assigned');
  }
}

/// The server is, or may be, on [target] but its configuration couldn't be
/// read, so the app can't show its name or currency yet. Home shows its error
/// card; Try again calls [BusinessSwitch.retry]. A full configuration load
/// (Unlock) settles it too.
final class BusinessSwitchOutOfSync extends BusinessSwitchState {
  const BusinessSwitchOutOfSync(this.target, this.failure);

  final BusinessSummary target;
  final AuthFailure failure;

  @override
  bool get blocksData => true;
}

@Riverpod(keepAlive: true)
class BusinessSwitch extends _$BusinessSwitch {
  /// Bumped on every build (a new user, signing out) and when a full
  /// configuration load settles a waiting switch, so a switch that was
  /// running lands nowhere. The notifier itself survives rebuilds.
  int _epoch = 0;

  /// True while POST activate is out: its answer is still to come.
  bool _activating = false;

  /// Activate answered while a full configuration load was out. That load may
  /// have been read before the server switched, so it can't fail the switch:
  /// the configuration is read again once it lands.
  bool _rereadAfterLoad = false;

  /// What activate answered (null when it succeeded), for the toast when a
  /// full configuration load settles the switch.
  AuthFailure? _activateFailure;

  /// Picked while a switch runs; it runs next, so the last pick wins.
  BusinessSummary? _queued;

  /// A pull to refresh and a resume refresh that overlap share one read.
  Future<bool>? _syncing;

  @override
  BusinessSwitchState build() {
    ref.watch(sessionControllerProvider.select((s) => s.user?.id));
    ref.listen(sessionControllerProvider.select((s) => s.stage), (
      previous,
      next,
    ) {
      if (_inApp(next) && !_inApp(previous)) _settleAfterFullLoad();
    });
    _epoch++;
    _activating = false;
    _rereadAfterLoad = false;
    _activateFailure = null;
    _queued = null;
    _syncing = null;
    return const BusinessSwitchIdle();
  }

  SessionController get _session =>
      ref.read(sessionControllerProvider.notifier);

  String? get _currentId =>
      ref.read(sessionControllerProvider).config?.activeBusiness?.id;

  bool _current(int epoch) => ref.mounted && epoch == _epoch;

  static bool _inApp(SessionStage? stage) =>
      stage == SessionStage.ready || stage == SessionStage.staff;

  /// The business the app ends on while a switch runs: the last one picked.
  /// Null when no switch is running.
  String? get pendingId => switch (state) {
    BusinessSwitching(:final target) => (_queued ?? target).id,
    _ => null,
  };

  /// Call after closing the sheet and returning to Home (`context.go`), and
  /// after the selection haptic. Picking the current business does nothing.
  /// A pick made while a switch runs waits for it, then runs; only the last
  /// pick's result is announced.
  Future<void> switchTo(BusinessSummary next) async {
    if (state case BusinessSwitching(:final target)) {
      _queued = target.id == next.id ? null : next;
      return;
    }
    if (next.id == _currentId && state is! BusinessSwitchOutOfSync) return;
    await _switch(next, _epoch);
  }

  /// Try again on Home's error card while [BusinessSwitchOutOfSync].
  Future<void> retry() async {
    final current = state;
    if (current is! BusinessSwitchOutOfSync) return;
    state = BusinessSwitching(current.target);
    await _land(current.target, _epoch);
  }

  /// Re-reads the configuration to catch a business switched elsewhere (the
  /// portal switches the same account). Home's pull to refresh awaits it
  /// before refetching; Home's resume refresh runs it. True when the active
  /// business changed (business-scoped providers then refetch).
  Future<bool> sync() =>
      _syncing ??= _sync().whenComplete(() => _syncing = null);

  Future<bool> _sync() async {
    final current = state;
    if (current is BusinessSwitching) return false;
    if (current is BusinessSwitchOutOfSync) {
      await retry();
      return true;
    }
    final stage = ref.read(sessionControllerProvider).stage;
    if (!_inApp(stage)) return false;
    final epoch = _epoch;
    final before = _currentId;
    try {
      await _session.recheckConfig();
    } on AuthFailure {
      return false;
    }
    if (!_current(epoch) || state is BusinessSwitching) return false;
    final after = ref.read(sessionControllerProvider).config?.activeBusiness;
    if (after == null || after.id == before) return false;
    state = BusinessSwitchDone(_summary(after));
    return true;
  }

  Future<void> _switch(BusinessSummary target, int epoch) async {
    state = BusinessSwitching(target);
    AuthFailure? failure;
    _activating = true;
    try {
      await _session.activateBusiness(target.id);
    } on AuthFailure catch (error) {
      failure = error;
    } finally {
      if (epoch == _epoch) _activating = false;
    }
    if (!_current(epoch)) return;
    if (failure != null) {
      final refused = BusinessSwitchFailed(target, failure);
      // Only the two 404s are answers; a timeout, a lost answer or a 5xx
      // doesn't prove the server stayed on the previous business.
      if (refused.unavailable) return _settle(refused, epoch);
    }
    await _land(target, epoch, activateFailure: failure);
  }

  Future<void> _land(
    BusinessSummary target,
    int epoch, {
    AuthFailure? activateFailure,
  }) async {
    _activateFailure = activateFailure;
    _rereadAfterLoad = false;
    // Locked: Unlock's configuration load is read after this and settles the
    // switch (see build). Loading: a read racing that load could be
    // overwritten by it, so wait for it and read again.
    final now = ref.read(sessionControllerProvider).stage;
    if (now == SessionStage.locked || now == SessionStage.loadingConfig) {
      _rereadAfterLoad = now == SessionStage.loadingConfig;
      return;
    }
    final SessionStage stage;
    try {
      stage = await _session.recheckConfig();
    } on AuthFailure catch (failure) {
      if (_current(epoch)) {
        await _settle(BusinessSwitchOutOfSync(target, failure), epoch);
      }
      return;
    }
    if (!_current(epoch)) return;
    // Lock now, the relock or a full load dropped the read. That load starts
    // after this read did, so the configuration it loads settles the switch.
    if (stage == SessionStage.locked || stage == SessionStage.loadingConfig) {
      return;
    }
    final active = ref.read(sessionControllerProvider).config?.activeBusiness;
    if (active == null) {
      // Lost access to every business: the router has moved on already.
      _queued = null;
      state = const BusinessSwitchIdle();
    } else if (active.id == target.id) {
      await _settle(BusinessSwitchDone(_summary(active)), epoch);
    } else {
      await _settle(
        BusinessSwitchFailed(target, activateFailure ?? const OtherFailure()),
        epoch,
      );
    }
  }

  /// Ends a switch on [result], unless another business was picked while it
  /// ran: that one runs next and only its result shows.
  Future<void> _settle(BusinessSwitchState result, int epoch) async {
    final next = _queued;
    _queued = null;
    if (next == null) {
      state = result;
    } else if (result is BusinessSwitchFailed && next.id == _currentId) {
      // The switch didn't happen and the last pick is the business still on.
      state = const BusinessSwitchIdle();
    } else {
      await _switch(next, epoch);
    }
  }

  /// Unlock (or Check again) loaded the configuration in full while a switch
  /// waited on a dropped read or was out of step: settle it on what it says,
  /// or read again when that load may predate activate's answer.
  void _settleAfterFullLoad() {
    final current = state;
    final target = switch (current) {
      // Activate's own answer is still to come and lands the switch.
      BusinessSwitching(:final target) when !_activating => target,
      BusinessSwitchOutOfSync(:final target) => target,
      _ => null,
    };
    if (target == null) return;
    final active = ref.read(sessionControllerProvider).config?.activeBusiness;
    final reread = _rereadAfterLoad;
    _rereadAfterLoad = false;
    if (reread &&
        current is BusinessSwitching &&
        active != null &&
        active.id != target.id) {
      unawaited(_land(target, _epoch, activateFailure: _activateFailure));
      return;
    }
    final epoch = ++_epoch;
    if (active != null && active.id == target.id) {
      unawaited(_settle(BusinessSwitchDone(_summary(active)), epoch));
    } else if (active != null && current is BusinessSwitching) {
      final failure = _activateFailure ?? const OtherFailure();
      unawaited(_settle(BusinessSwitchFailed(target, failure), epoch));
    } else {
      _queued = null;
      state = const BusinessSwitchIdle();
    }
  }

  static BusinessSummary _summary(Business business) => BusinessSummary(
    id: business.id,
    name: business.name,
    logo: business.logo,
  );
}
