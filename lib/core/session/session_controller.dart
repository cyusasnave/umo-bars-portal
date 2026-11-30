import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/interceptors/refresh_token_interceptor.dart';
import 'package:umo_bars_portal/core/permissions/permissions_providers.dart';
import 'package:umo_bars_portal/core/session/cached_profile.dart';
import 'package:umo_bars_portal/core/session/jwt_claims.dart';
import 'package:umo_bars_portal/core/session/passcode_lockout.dart';
import 'package:umo_bars_portal/core/session/user_config.dart';
import 'package:umo_bars_portal/core/storage/preferences.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_models.dart';
import 'package:umo_bars_portal/features/auth/data/auth_repository.dart';

export 'package:umo_bars_portal/core/api/interceptors/refresh_token_interceptor.dart'
    show RefreshResult;

part 'session_controller.g.dart';

enum SessionStage {
  booting,
  signedOut,

  /// Saved session: Unlock with the passcode before anything loads.
  locked,
  loadingConfig,

  /// Signed out because the account is locked; the unlock flow needs the phone.
  accountLocked,
  needsSetup,
  noBusiness,
  ready,
  staff,
}

/// Shown once on Sign in after the session ended on its own.
enum SessionNotice { sessionExpired }

const _unset = Object();

class SessionState {
  const SessionState({
    this.stage = SessionStage.booting,
    this.profile,
    this.config,
    this.user,
    this.splashDone = false,
    this.notice,
    this.error,
    this.sessionEndsAt,
  });

  final SessionStage stage;

  /// While signed out only `phone` is set, to prefill Sign in.
  final CachedProfile? profile;
  final UserConfig? config;
  final LoggedInUser? user;
  final bool splashDone;
  final SessionNotice? notice;

  /// The [AuthFailure] of the last configuration load (stage stays
  /// [SessionStage.loadingConfig]); the current surface shows Try again.
  final Object? error;

  /// Set 60 s before a JWT refresh token runs out: show "Still there?".
  final DateTime? sessionEndsAt;

  bool get hasSession => switch (stage) {
    SessionStage.locked ||
    SessionStage.loadingConfig ||
    SessionStage.needsSetup ||
    SessionStage.noBusiness ||
    SessionStage.ready ||
    SessionStage.staff => true,
    _ => false,
  };

  SessionState copyWith({
    SessionStage? stage,
    Object? profile = _unset,
    Object? config = _unset,
    Object? user = _unset,
    bool? splashDone,
    Object? notice = _unset,
    Object? error = _unset,
    Object? sessionEndsAt = _unset,
  }) => SessionState(
    stage: stage ?? this.stage,
    profile: profile == _unset ? this.profile : profile as CachedProfile?,
    config: config == _unset ? this.config : config as UserConfig?,
    user: user == _unset ? this.user : user as LoggedInUser?,
    splashDone: splashDone ?? this.splashDone,
    notice: notice == _unset ? this.notice : notice as SessionNotice?,
    error: error == _unset ? this.error : error,
    sessionEndsAt: sessionEndsAt == _unset
        ? this.sessionEndsAt
        : sessionEndsAt as DateTime?,
  );
}

sealed class SignInOutcome {
  const SignInOutcome();
}

/// Tokens stored and the configuration load has run; the router moves on by
/// itself (or [SessionState.error] holds a failed configuration load).
final class SignInSucceeded extends SignInOutcome {
  const SignInSucceeded();
}

/// The typed password is the admin-set default: open First sign-in with
/// [phone]. No request was made.
final class SignInFirstTime extends SignInOutcome {
  const SignInFirstTime(this.phone);

  final String phone;
}

/// [AccountLockedFailure] also moves the stage to accountLocked.
final class SignInFailed extends SignInOutcome {
  const SignInFailed(this.failure);

  final AuthFailure failure;
}

sealed class UnlockOutcome {
  const UnlockOutcome();
}

final class UnlockSucceeded extends UnlockOutcome {
  const UnlockSucceeded();
}

final class UnlockWrongPasscode extends UnlockOutcome {
  const UnlockWrongPasscode(this.triesLeft);

  final int triesLeft;
}

/// Fifth wrong try: tokens are gone; show the locked-out state, whose button
/// calls [SessionController.signOut].
final class UnlockLockedOut extends UnlockOutcome {
  const UnlockLockedOut();
}

/// [NetworkFailure] → No connection card with Try again; otherwise the
/// server message.
final class UnlockFailed extends UnlockOutcome {
  const UnlockFailed(this.failure);

  final AuthFailure failure;
}

/// The refresh was refused while verifying; the router is already on Sign in.
final class UnlockSessionEnded extends UnlockOutcome {
  const UnlockSessionEnded();
}

enum _Route { accountLocked, needsSetup, noBusiness, ready, staff }

class _Resolved {
  const _Resolved(this.route, this.user, this.config);

  final _Route route;
  final LoggedInUser user;
  final UserConfig? config;
}

@Riverpod(keepAlive: true)
class SessionController extends _$SessionController {
  static const _relockAfter = Duration(minutes: 5);
  static const _refreshLead = Duration(seconds: 60);

  Future<void>? _boot;
  Timer? _refreshTimer;
  Timer? _endingTimer;
  Timer? _expireTimer;
  StreamSubscription<Object?>? _expiredSub;
  AppLifecycleListener? _lifecycle;
  DateTime? _backgroundedAt;
  _Resolved? _pending;

  /// Bumped on every sign-in and sign-out so late answers from an older
  /// session are dropped.
  int _generation = 0;

  /// Bumped on every configuration read and business activation, so an older
  /// read never overwrites a newer business.
  int _configRead = 0;

  /// Bumped by Lock now, so a configuration that lands afterwards never
  /// reopens the app without the passcode.
  int _locks = 0;

  @override
  SessionState build() {
    _expiredSub = ref
        .read(sessionEventsProvider)
        .stream
        .listen((_) => _onSessionExpired());
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
    ref.onDispose(() {
      _cancelTimers();
      _expiredSub?.cancel();
      _lifecycle?.dispose();
    });
    Future.microtask(bootstrap);
    return const SessionState();
  }

  AuthRepository get _auth => ref.read(authRepositoryProvider);
  CachedProfileStore get _profiles => ref.read(cachedProfileStoreProvider);
  PasscodeLockout get _lockout => ref.read(passcodeLockoutProvider);

  bool get hasSeenWelcome =>
      ref.read(sharedPreferencesProvider).getBool(PrefKeys.seenWelcome) ??
      false;

  /// Runs once (build schedules it); later calls return the same future.
  Future<void> bootstrap() => _boot ??= _bootstrap();

  Future<void> _bootstrap() async {
    final tokens = ref.read(tokenStoreProvider);

    // Every signed-in user passed Welcome, so a session without seen_welcome
    // is left over from an earlier install: the iOS Keychain survives deleting
    // the app, prefs (and the passcode lock-out count) don't.
    if (!hasSeenWelcome) {
      await tokens.clear();
      await _profiles.clear();
      state = state.copyWith(stage: SessionStage.signedOut, profile: null);
      return;
    }

    var profile = await _profiles.read();
    final access = await tokens.readAccessToken();
    final refresh = await tokens.readRefreshToken();

    if (access == null ||
        access.isEmpty ||
        refresh == null ||
        refresh.isEmpty ||
        _lockout.isLockedOut) {
      if (access != null || refresh != null) await tokens.clear();
      final phoneOnly = profile?.phoneOnly();
      state = state.copyWith(
        stage: SessionStage.signedOut,
        profile: phoneOnly?.phone.isEmpty ?? true ? null : phoneOnly,
      );
      return;
    }

    final refreshExpiry = JwtClaims.parse(refresh)?.expiresAt;
    if (refreshExpiry != null && refreshExpiry.isBefore(DateTime.now())) {
      await signOut(expired: true);
      return;
    }

    final claims = JwtClaims.parse(access);
    if (claims == null || claims.expiresWithin(const Duration(seconds: 30))) {
      final result = await ref
          .read(tokenRefresherProvider)
          .attempt()
          .timeout(
            const Duration(seconds: 3),
            onTimeout: () => RefreshResult.offline,
          );
      if (result == RefreshResult.rejected) {
        await signOut(expired: true);
        return;
      }
    }

    if (profile == null || !profile.hasIdentity) {
      final current = JwtClaims.parse(await tokens.readAccessToken()) ?? claims;
      profile = CachedProfile(
        phone: profile?.phone ?? '',
        fullName: current?.fullName,
        userId: current?.userId,
        businessName: profile?.businessName,
      );
      await _profiles.write(profile);
    }

    state = state.copyWith(stage: SessionStage.locked, profile: profile);
    unawaited(_scheduleTimers());
  }

  void markSplashDone() {
    if (!state.splashDone) state = state.copyWith(splashDone: true);
  }

  Future<void> markWelcomeSeen() =>
      ref.read(sharedPreferencesProvider).setBool(PrefKeys.seenWelcome, true);

  void clearNotice() {
    if (state.notice != null) state = state.copyWith(notice: null);
  }

  /// [username] is already normalised (phone digits, or a trimmed
  /// username/email).
  Future<SignInOutcome> signIn(String username, String password) async {
    final defaultPassword = Environment.defaultPassword;
    if (defaultPassword.isNotEmpty && password == defaultPassword) {
      await _forgetOtherAccount(username);
      return SignInFirstTime(username);
    }

    try {
      final tokens = await _auth.login(
        emailOrUsername: username,
        password: password,
      );
      await completeWithTokens(tokens, username: username);
      return const SignInSucceeded();
    } on AuthFailure catch (failure) {
      if (failure is AccountLockedFailure) await _enterAccountLocked(username);
      return SignInFailed(failure);
    }
  }

  /// Stores [tokens] from login or passcode/set, caches the profile, then runs
  /// [loadConfigAndRoute]. Throws [OtherFailure] when the access token is not
  /// a readable JWT ("we could not start your session").
  Future<void> completeWithTokens(
    TokenPair tokens, {
    required String username,
  }) async {
    final claims = JwtClaims.parse(tokens.accessToken);
    if (claims == null || claims.userId.isEmpty) throw const OtherFailure();

    _generation++;
    await _forgetOtherAccount(username);
    await ref
        .read(tokenStoreProvider)
        .saveTokens(
          accessToken: tokens.accessToken,
          refreshToken: tokens.refreshToken,
        );
    await _lockout.reset();

    final previous = await _profiles.read();
    final profile = CachedProfile(
      phone: username,
      fullName: claims.fullName,
      userId: claims.userId,
      businessName: previous?.phone == username ? previous?.businessName : null,
    );
    await _profiles.write(profile);

    state = state.copyWith(
      profile: profile,
      notice: null,
      error: null,
      user: null,
      config: null,
      sessionEndsAt: null,
    );
    unawaited(_scheduleTimers());
    await loadConfigAndRoute();
  }

  Future<UnlockOutcome> unlock(String passcode) async {
    if (_lockout.isLockedOut) return const UnlockLockedOut();
    final userId = await _currentUserId();
    if (userId == null) {
      await signOut(expired: true);
      return const UnlockSessionEnded();
    }

    final generation = _generation;
    try {
      await _auth.verifyPasscode(userId: userId, passcode: passcode);
    } on AuthFailure catch (failure) {
      if (generation != _generation || !state.hasSession) {
        return const UnlockSessionEnded();
      }
      if (failure is! WrongPasscodeFailure) return UnlockFailed(failure);

      final triesLeft = await _lockout.recordFailure();
      if (triesLeft > 0) return UnlockWrongPasscode(triesLeft);

      // Keep the in-memory profile so the locked-out screen can still greet.
      _generation++;
      _cancelTimers();
      await ref.read(tokenStoreProvider).clear();
      final profile = state.profile;
      if (profile != null && profile.phone.isNotEmpty) {
        await _profiles.write(profile.phoneOnly());
      } else {
        await _profiles.clear();
      }
      return const UnlockLockedOut();
    }

    if (generation != _generation || !state.hasSession) {
      return const UnlockSessionEnded();
    }
    await completeUnlock();
    return const UnlockSucceeded();
  }

  /// After a correct passcode, or after Forgot passcode reset it.
  Future<void> completeUnlock() async {
    await _lockout.reset();
    await loadConfigAndRoute();
  }

  /// Forgot passcode needs a live access token. Returns false (and signs out
  /// with the expired notice) when the refresh is refused.
  Future<bool> ensureFreshToken() async {
    final access = await ref.read(tokenStoreProvider).readAccessToken();
    final claims = JwtClaims.parse(access);
    if (claims != null && !claims.expiresWithin(const Duration(seconds: 30))) {
      return true;
    }
    final result = await ref.read(tokenRefresherProvider).attempt();
    if (result == RefreshResult.rejected) {
      await signOut(expired: true);
      return false;
    }
    if (result == RefreshResult.refreshed) unawaited(_scheduleTimers());
    return true;
  }

  /// logged-in-user → configuration → route (DESIGN rule 5). A failure leaves
  /// the stage on loadingConfig with [SessionState.error] set.
  Future<void> loadConfigAndRoute() async {
    final generation = _generation;
    state = state.copyWith(stage: SessionStage.loadingConfig, error: null);
    // Drops any recheck still running; this read always lands.
    _configRead++;
    try {
      final resolved = await _resolve();
      if (generation != _generation) return;
      await _apply(resolved);
    } on AuthFailure catch (failure) {
      if (generation != _generation ||
          state.stage != SessionStage.loadingConfig) {
        return;
      }
      state = state.copyWith(error: failure);
    }
  }

  /// "Check again", a business switch, resume and pull to refresh: reloads
  /// without the loading stage and returns where the user now is. Throws
  /// [AuthFailure] and leaves the stage as it was. A read that finishes after
  /// Lock now, or after a newer read or activation started, is dropped.
  Future<SessionStage> recheckConfig() async {
    final generation = _generation;
    final locks = _locks;
    final read = ++_configRead;
    final resolved = await _resolve();
    if (generation == _generation &&
        locks == _locks &&
        read == _configRead &&
        state.stage != SessionStage.locked) {
      await _apply(resolved, read: read);
    }
    return state.stage;
  }

  /// After PATCH /process/{id}/complete: polls until a business is active
  /// without leaving Setup. True when ready; then show "Done" and call
  /// [enterApp].
  Future<bool> awaitActiveBusiness({
    int attempts = 5,
    Duration interval = const Duration(seconds: 2),
  }) async {
    final generation = _generation;
    for (var i = 0; i < attempts; i++) {
      if (i > 0) await Future<void>.delayed(interval);
      if (generation != _generation) return false;
      try {
        final resolved = await _resolve();
        if (resolved.route == _Route.ready || resolved.route == _Route.staff) {
          _pending = resolved;
          state = state.copyWith(user: resolved.user, config: resolved.config);
          return true;
        }
      } on AuthFailure {
        // Keep polling; the last attempt decides.
      }
    }
    return false;
  }

  /// Leaves Setup for Home with what [awaitActiveBusiness] found.
  Future<void> enterApp() async {
    final pending = _pending;
    _pending = null;
    if (pending == null) return loadConfigAndRoute();
    await _apply(pending);
  }

  /// POST activate only; throws [AuthFailure]. Use [BusinessSwitch.switchTo],
  /// which then re-reads the configuration ([recheckConfig]); the new
  /// business's menu loads before it is applied, its route scopes after.
  Future<void> activateBusiness(String businessId) async {
    _configRead++;
    await _auth.activateBusiness(businessId);
  }

  /// Shows Unlock over the app (cold start, ≥5 min away, or "Lock now").
  void lockNow() {
    if (state.stage == SessionStage.ready ||
        state.stage == SessionStage.staff) {
      _locks++;
      state = state.copyWith(stage: SessionStage.locked, error: null);
    }
  }

  /// "Stay signed in" on the Still there? sheet.
  Future<RefreshResult> staySignedIn() async {
    final result = await ref.read(tokenRefresherProvider).attempt();
    switch (result) {
      case RefreshResult.refreshed:
        state = state.copyWith(sessionEndsAt: null);
        unawaited(_scheduleTimers());
      case RefreshResult.rejected:
        await signOut(expired: true);
      case RefreshResult.offline:
        break;
    }
    return result;
  }

  /// Clears tokens and keeps only the phone for Sign in. Used for Sign out,
  /// "Use password", leaving a lock-out, and leaving Account locked.
  Future<void> signOut({bool expired = false}) async {
    _generation++;
    _pending = null;
    _cancelTimers();
    await ref.read(tokenStoreProvider).clear();
    final phone = state.profile?.phone ?? (await _profiles.read())?.phone;
    final kept = phone == null || phone.isEmpty
        ? null
        : CachedProfile(phone: phone);
    if (kept == null) {
      await _profiles.clear();
    } else {
      await _profiles.write(kept);
    }
    state = SessionState(
      stage: SessionStage.signedOut,
      profile: kept,
      splashDone: state.splashDone,
      notice: expired ? SessionNotice.sessionExpired : null,
    );
  }

  Future<_Resolved> _resolve() async {
    final user = await _auth.loggedInUser();
    if (user.accountLocked) return _Resolved(_Route.accountLocked, user, null);

    var config = await _auth.userConfiguration();
    if (config.superAdministrator || config.supportStaff) {
      return _Resolved(_Route.staff, user, config);
    }
    final noBusinessRoute = config.canCreateConfigurations
        ? _Route.needsSetup
        : _Route.noBusiness;
    if (!config.assignedToBusiness) {
      return _Resolved(noBusinessRoute, user, config);
    }

    if (!config.hasActiveBusiness || config.activeBusiness == null) {
      final businesses = await _auth.businessesForUser();
      if (businesses.isEmpty) return _Resolved(noBusinessRoute, user, config);
      await _auth.activateBusiness(businesses.first.id);
      config = await _auth.userConfiguration();
    }
    return _Resolved(_Route.ready, user, config);
  }

  /// [read] is the recheck's token: a newer read or activation drops it.
  Future<void> _apply(_Resolved resolved, {int? read}) async {
    if (resolved.route == _Route.accountLocked) {
      await _enterAccountLocked(state.profile?.phone ?? '');
      return;
    }

    // The menu and route scopes are kept per user and business
    // (PermissionsOwner): after a sign-in or a switch (here or on the portal)
    // nothing loaded for the previous user or business shows, even while the
    // new owner's are still loading. Only a reload for the same owner keeps
    // its last answer on screen. Route scopes follow the owner by themselves;
    // the menu loads below, before the stage changes.
    final previous = permissionsOwnerOf(
      state.user?.id,
      state.config?.activeBusiness?.id,
    );
    final next = permissionsOwnerOf(
      resolved.user.id,
      resolved.config?.activeBusiness?.id,
    );
    final generation = _generation;
    final locks = _locks;
    // Checked after every await: a sign-out, Lock now or a newer read may
    // have landed meanwhile.
    bool stale() =>
        generation != _generation ||
        locks != _locks ||
        (read != null && read != _configRead);
    if (resolved.route == _Route.ready && next != null) {
      await _preloadMenu(next, changed: next != previous);
    }
    if (stale()) return;

    var profile = state.profile;
    final businessName = resolved.config?.activeBusiness?.name;
    if (profile != null &&
        businessName != null &&
        businessName.isNotEmpty &&
        businessName != profile.businessName) {
      profile = profile.copyWith(businessName: businessName);
      await _profiles.write(profile);
      if (stale()) return;
    }

    state = state.copyWith(
      stage: switch (resolved.route) {
        _Route.staff => SessionStage.staff,
        _Route.needsSetup => SessionStage.needsSetup,
        _Route.noBusiness => SessionStage.noBusiness,
        _ => SessionStage.ready,
      },
      user: resolved.user,
      config: resolved.config,
      profile: profile,
      error: null,
    );
  }

  /// Account locked is a signed-out state that remembers the phone.
  Future<void> _enterAccountLocked(String phone) async {
    _generation++;
    _cancelTimers();
    await ref.read(tokenStoreProvider).clear();
    final kept = phone.isEmpty ? null : CachedProfile(phone: phone);
    if (kept != null) await _profiles.write(kept);
    state = SessionState(
      stage: SessionStage.accountLocked,
      profile: kept,
      splashDone: state.splashDone,
    );
  }

  /// Signing in as another number wipes the old profile and lock-out count.
  Future<void> _forgetOtherAccount(String username) async {
    final stored = await _profiles.read();
    if (stored != null && stored.phone.isNotEmpty && stored.phone != username) {
      await _profiles.clear();
      await _lockout.reset();
    }
  }

  Future<String?> _currentUserId() async {
    final cached = state.profile?.userId;
    if (cached != null && cached.isNotEmpty) return cached;
    final access = await ref.read(tokenStoreProvider).readAccessToken();
    final id = JwtClaims.parse(access)?.userId;
    return id == null || id.isEmpty ? null : id;
  }

  /// The tab bar shows Admin only with READ under /administration: load
  /// [owner]'s menu before Home opens so the bar doesn't jump from four tabs
  /// to five. When [owner] has just become current ([changed]), a menu kept
  /// from an earlier sign-in or visit to this business may be out of date,
  /// so it is fetched again.
  Future<void> _preloadMenu(
    PermissionsOwner owner, {
    required bool changed,
  }) async {
    final menu = menuTreeProvider(owner);
    if (ref.exists(menu) && (changed || ref.read(menu).hasError)) {
      ref.invalidate(menu);
    }
    try {
      await ref.read(menu.future).timeout(const Duration(seconds: 8));
    } catch (_) {
      // Fail closed: no Admin tab until this owner's menu loads.
    }
  }

  Future<void> _scheduleTimers() async {
    _cancelTimers();
    final generation = _generation;
    final tokens = ref.read(tokenStoreProvider);
    final access = JwtClaims.parse(await tokens.readAccessToken());
    final refresh = JwtClaims.parse(await tokens.readRefreshToken());
    if (generation != _generation) return;

    final now = DateTime.now().toUtc();
    final accessExpiry = access?.expiresAt;
    if (accessExpiry != null) {
      _refreshTimer = Timer(
        _nonNegative(accessExpiry.difference(now) - _refreshLead),
        _proactiveRefresh,
      );
    }

    // Only a JWT refresh token tells us when the session really ends.
    final refreshExpiry = refresh?.expiresAt;
    if (refreshExpiry != null) {
      _endingTimer = Timer(
        _nonNegative(refreshExpiry.difference(now) - _refreshLead),
        () => state = state.copyWith(sessionEndsAt: refreshExpiry),
      );
      _expireTimer = Timer(
        _nonNegative(refreshExpiry.difference(now)),
        () => signOut(expired: true),
      );
    }
  }

  Future<void> _proactiveRefresh() async {
    if (!state.hasSession) return;
    final generation = _generation;
    final result = await ref.read(tokenRefresherProvider).attempt();
    if (generation != _generation) return;
    switch (result) {
      case RefreshResult.refreshed:
        if (state.sessionEndsAt != null) {
          state = state.copyWith(sessionEndsAt: null);
        }
        await _scheduleTimers();
      case RefreshResult.rejected:
        await signOut(expired: true);
      case RefreshResult.offline:
        _refreshTimer = Timer(const Duration(seconds: 30), _proactiveRefresh);
    }
  }

  void _cancelTimers() {
    _refreshTimer?.cancel();
    _endingTimer?.cancel();
    _expireTimer?.cancel();
    _refreshTimer = _endingTimer = _expireTimer = null;
  }

  void _onSessionExpired() {
    if (state.hasSession) unawaited(signOut(expired: true));
  }

  void _onLifecycle(AppLifecycleState lifecycle) {
    switch (lifecycle) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _backgroundedAt ??= DateTime.now();
      case AppLifecycleState.resumed:
        final since = _backgroundedAt;
        _backgroundedAt = null;
        if (since == null || !state.hasSession) return;
        unawaited(_scheduleTimers());
        // A portal switch made while away is caught by Home's resume
        // refresh (BusinessSwitch.sync); reading BusinessSwitch from here
        // would be a circular dependency, as it watches this controller.
        if (DateTime.now().difference(since) >= _relockAfter) lockNow();
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  static Duration _nonNegative(Duration d) => d.isNegative ? Duration.zero : d;
}
