import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/cached_profile.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_repository.dart';
import 'package:umo_bars_portal/features/auth/presentation/unlock/reset_passcode_sheet.dart';
import 'package:umo_bars_portal/features/auth/presentation/unlock/unlock_widgets.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_sheet.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/guidance_line.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/masked_phone.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/otp_step.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/passcode_pad.dart';

enum _Step { lock, otp, newPasscode, confirmPasscode, done }

/// Canvas 1 · Unlock (flow 4): the passcode keypad, the locked-out state,
/// Forgot passcode (sheet → code → new passcode twice) and the result while
/// the configuration loads.
class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  final _pad = PasscodePadController();

  var _step = _Step.lock;
  String? _error;
  bool _busy = false;
  bool _lockedOut = false;
  bool _offline = false;
  bool _leaving = false;

  /// The validated reset code, reused by PATCH /auth/passcode/reset/{otp}.
  String? _otp;
  String? _firstEntry;
  bool _otpExpired = false;
  int _otpRound = 0;
  int _typed = 0;

  /// Bumped on Back so a late code check can't move the flow on.
  int _generation = 0;

  // Latched so the page doesn't flash the keypad or a nameless greeting
  // while it fades out after the stage moves on.
  bool _opening = false;
  CachedProfile? _profile;

  @override
  void dispose() {
    _pad.dispose();
    super.dispose();
  }

  void _clearPad() {
    _typed = 0;
    _pad.clear();
  }

  void _rejectPad() {
    _typed = 0;
    _pad.reject();
  }

  void _onPadChanged(String value) {
    final typedDigit = value.length > _typed;
    _typed = value.length;
    if (typedDigit && _error != null && !_lockedOut) {
      setState(() => _error = null);
    }
  }

  Future<void> _verify(String passcode) async {
    if (_busy || _lockedOut) return;
    final l10n = context.l10n;
    final session = ref.read(sessionControllerProvider.notifier);
    setState(() {
      _busy = true;
      _error = null;
    });
    final outcome = await session.unlock(passcode);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (outcome) {
      case UnlockSucceeded() || UnlockSessionEnded():
        break;
      case UnlockWrongPasscode(:final triesLeft):
        _rejectPad();
        setState(() {
          _offline = false;
          _error = l10n.unlockWrongPasscode(triesLeft);
        });
      case UnlockLockedOut():
        _rejectPad();
        setState(() {
          _offline = false;
          _lockedOut = true;
          _error = l10n.unlockTooManyTries;
        });
      case UnlockFailed(:final failure) when failure is NetworkFailure:
        // The passcode stays entered so Try again can resend it.
        setState(() => _offline = true);
      case UnlockFailed(:final failure):
        _clearPad();
        setState(() {
          _offline = false;
          _error = failure.message ?? l10n.errorBody;
        });
    }
  }

  /// "Use password", "Sign in with password" and the result's Sign out.
  Future<void> _signOut() async {
    if (_leaving) return;
    setState(() => _leaving = true);
    final session = ref.read(sessionControllerProvider.notifier);
    final router = ref.read(appRouterProvider);
    await session.signOut();
    router.go(Routes.signIn);
  }

  Future<void> _openReset(String maskedPhone) async {
    if (_busy || _leaving) return;
    final sent = await showAuthSheet<bool>(
      context,
      barrierLabel: context.l10n.cancel,
      builder: (_) => ResetPasscodeSheet(maskedPhone: maskedPhone),
    );
    if (sent != true || !mounted) return;
    _clearPad();
    setState(() {
      _step = _Step.otp;
      _otpRound++;
      _otpExpired = false;
      _error = null;
      _offline = false;
    });
  }

  Future<AuthFailure?> _checkCode(String code) async {
    final repository = ref.read(authRepositoryProvider);
    final generation = _generation;
    try {
      await repository.validateOtp(code);
    } on AuthFailure catch (failure) {
      return failure;
    }
    if (!mounted || generation != _generation) return null;
    _clearPad();
    setState(() {
      _otp = code;
      _firstEntry = null;
      _error = null;
      _step = _Step.newPasscode;
    });
    return null;
  }

  Future<AuthFailure?> _resendCode() async =>
      (await startPasscodeReset(ref)).failure;

  void _onNewPasscode(String value) {
    if (_busy) return;
    if (_step == _Step.newPasscode) {
      _clearPad();
      setState(() {
        _firstEntry = value;
        _error = null;
        _step = _Step.confirmPasscode;
      });
      return;
    }
    if (value != _firstEntry) {
      _rejectPad();
      setState(() {
        _firstEntry = null;
        _step = _Step.newPasscode;
        _error = context.l10n.unlockPasscodeMismatch;
      });
      return;
    }
    _savePasscode(value);
  }

  Future<void> _savePasscode(String passcode) async {
    final otp = _otp;
    if (otp == null) return;
    final l10n = context.l10n;
    final repository = ref.read(authRepositoryProvider);
    final session = ref.read(sessionControllerProvider.notifier);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await repository.resetPasscode(otp: otp, passcode: passcode);
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      _clearPad();
      setState(() {
        _busy = false;
        if (failure is CodeExpiredFailure) {
          _firstEntry = null;
          _step = _Step.otp;
          _otpExpired = true;
          _otpRound++;
        } else {
          _error = failure is NetworkFailure
              ? l10n.noConnectionTitle
              : failure.message ?? l10n.errorBody;
        }
      });
      return;
    }
    if (!mounted) return;
    UmoHaptic.success.play();
    setState(() {
      _busy = false;
      _step = _Step.done;
    });
    await session.completeUnlock();
  }

  void _toLock() {
    if (_busy) return;
    _generation++;
    _clearPad();
    setState(() {
      _step = _Step.lock;
      _otp = null;
      _firstEntry = null;
      _error = null;
      _otpExpired = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Success plays when the passcode is accepted, not after the
    // configuration loads (which may fail); the reset path plays its own.
    ref.listen(sessionControllerProvider.select((s) => s.stage), (
      previous,
      next,
    ) {
      if (previous == SessionStage.locked &&
          next == SessionStage.loadingConfig &&
          _step == _Step.lock) {
        UmoHaptic.success.play();
      }
    });
    final session = ref.watch(sessionControllerProvider);
    if (session.hasSession) _profile = session.profile;
    if (session.stage == SessionStage.loadingConfig) _opening = true;
    final profile = _profile ?? session.profile;
    final phone = profile?.phone ?? '';
    final maskedPhone = phone.trim().isEmpty
        ? context.l10n.unlockYourPhone
        : maskPhone(phone);

    if (_step == _Step.done || _opening) {
      return _buildResult(session);
    }
    return switch (_step) {
      _Step.otp => _buildCode(maskedPhone),
      _ => _buildKeypad(profile, maskedPhone),
    };
  }

  Widget _buildKeypad(CachedProfile? profile, String maskedPhone) {
    final l10n = context.l10n;
    final isLock = _step == _Step.lock;
    // The canvas puts the links 30 pt up, inside an iPhone's 34 pt home
    // indicator inset; taller insets (Android buttons) push them up.
    final inset = MediaQuery.paddingOf(context).bottom;
    final bottom = inset > 34 ? inset : 30.0;
    final showLinks = isLock && !_lockedOut;

    final Widget? status = _busy && !_offline
        ? PasscodeStatusLine.busy(
            isLock ? l10n.unlockChecking : l10n.authSavingPasscode,
          )
        : _error != null
        ? PasscodeStatusLine.error(_error!)
        : null;

    final header = isLock
        ? _Greeting(profile: profile)
        : StepEnter(
            key: ValueKey(_step),
            child: Center(
              child: AuthIntro(
                centered: true,
                title: _step == _Step.newPasscode
                    ? l10n.unlockNewPasscodeTitle
                    : l10n.authEnterAgainTitle,
                subtitle: _step == _Step.newPasscode
                    ? l10n.unlockNewPasscodeSubtitle
                    : l10n.authEnterAgainSubtitle,
              ),
            ),
          );

    return AuthScaffold(
      onBack: isLock ? null : _toLock,
      body: _KeypadLayout(
        footerHeight: showLinks ? 48 + bottom : 30,
        footer: showLinks
            ? Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, bottom),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    Flexible(
                      child: AuthTextButton(
                        label: l10n.unlockForgotPasscode,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        onPressed: _busy ? null : () => _openReset(maskedPhone),
                      ),
                    ),
                    Flexible(
                      child: AuthTextButton(
                        label: l10n.unlockUsePassword,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        // A verify still in flight could reopen the session.
                        onPressed: _busy ? null : _signOut,
                      ),
                    ),
                  ],
                ),
              )
            : const SizedBox(height: 30),
        children: [
          header,
          PasscodePad(
            controller: _pad,
            onCompleted: isLock ? _verify : _onNewPasscode,
            onChanged: _onPadChanged,
            status: status,
            enabled: !_busy && !_lockedOut && !_offline && !_leaving,
            showKeypad: !_lockedOut && !_offline,
          ),
          if (_lockedOut)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Text(
                  l10n.unlockLockedOutBody,
                  style: AuthType.subtitle,
                  textAlign: TextAlign.center,
                ),
                AuthButton(
                  label: l10n.unlockSignInWithPassword,
                  loading: _leaving,
                  onPressed: _signOut,
                ),
              ],
            )
          else if (_offline)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                AuthBanner(
                  icon: Symbols.wifi_off_rounded,
                  lead: l10n.authNoConnectionLead,
                  body: l10n.unlockNoConnectionBody,
                ),
                AuthButton(
                  label: l10n.tryAgain,
                  loading: _busy,
                  onPressed: () => _verify(_pad.value),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildCode(String maskedPhone) {
    final l10n = context.l10n;
    return AuthScaffold(
      onBack: _toLock,
      stepKey: _Step.otp,
      title: l10n.authCheckMessagesTitle,
      subtitle: l10n.unlockOtpSubtitle(maskedPhone),
      contentGap: 20,
      children: [
        OtpStep(
          key: ValueKey(_otpRound),
          maskedPhone: maskedPhone,
          startExpired: _otpExpired,
          // Still there? may be on top; don't pull the keyboard up under it.
          autofocus: ModalRoute.isCurrentOf(context) ?? true,
          onSubmit: _checkCode,
          onResend: _resendCode,
        ),
      ],
    );
  }

  Widget _buildResult(SessionState session) {
    final l10n = context.l10n;
    final failure = session.error;
    final place = _businessName(session);

    final Widget below;
    if (failure == null) {
      below = BusyRow(
        place == null ? l10n.unlockOpeningNoPlace : l10n.unlockOpening(place),
      );
    } else {
      final offline = failure is NetworkFailure;
      final message = failure is AuthFailure ? failure.message : null;
      below = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          AuthBanner(
            icon: offline ? Symbols.wifi_off_rounded : Symbols.error_rounded,
            lead: offline
                ? l10n.authNoConnectionLead
                : l10n.unlockLoadFailedLead,
            body: offline
                ? l10n.unlockLoadNoConnectionBody
                : message ?? l10n.errorBody,
          ),
          AuthButton(
            label: l10n.tryAgain,
            onPressed: () => ref
                .read(sessionControllerProvider.notifier)
                .loadConfigAndRoute(),
          ),
          AuthTextButton(
            label: l10n.authSignOut,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            onPressed: _leaving ? null : _signOut,
          ),
        ],
      );
    }

    return PopScope(
      canPop: false,
      child: AuthResultView(
        icon: Symbols.lock_open_rounded,
        title: _otp != null
            ? l10n.unlockPasscodeChangedTitle
            : l10n.unlockUnlockedTitle,
        below: below,
      ),
    );
  }

  static String? _businessName(SessionState session) {
    final name =
        session.config?.activeBusiness?.name ?? session.profile?.businessName;
    return name == null || name.trim().isEmpty ? null : name.trim();
  }
}

/// Centres [children] (24 pt apart) between the header and [footer], and
/// scrolls when they don't fit (iPhone SE, largest text).
class _KeypadLayout extends StatelessWidget {
  const _KeypadLayout({
    required this.children,
    required this.footer,
    required this.footerHeight,
  });

  final List<Widget> children;
  final Widget footer;
  final double footerHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: Column(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(0, constraints.maxHeight - footerHeight),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 24,
                    children: children,
                  ),
                ),
              ),
            ),
            footer,
          ],
        ),
      ),
    );
  }
}

/// Avatar with two-letter initials, "Welcome back, {first name}" and
/// "{business} · your POS passcode" (the masked phone when there is no
/// business yet).
class _Greeting extends StatelessWidget {
  const _Greeting({required this.profile});

  final CachedProfile? profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final firstName = profile?.firstName ?? '';
    final initials = profile?.initials ?? '';
    final business = profile?.businessName?.trim() ?? '';
    final phone = profile?.phone.trim() ?? '';
    final place = business.isNotEmpty
        ? business
        : phone.isNotEmpty
        ? maskPhone(phone)
        : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        ExcludeSemantics(
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AuthColors.avatarFill,
              shape: BoxShape.circle,
            ),
            child: initials.isEmpty
                ? const Icon(
                    Symbols.person_rounded,
                    size: 32,
                    color: AuthColors.link,
                  )
                : Padding(
                    padding: const EdgeInsets.all(8),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        initials,
                        style: AuthType.sheetTitle.copyWith(
                          letterSpacing: 0,
                          color: AuthColors.link,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Semantics(
              header: true,
              child: Text(
                firstName.isEmpty
                    ? l10n.unlockWelcomeBackNoName
                    : l10n.unlockWelcomeBack(firstName),
                style: AuthType.sheetTitle,
                textAlign: TextAlign.center,
              ),
            ),
            Text(
              place == null
                  ? l10n.unlockSubtitleNoPlace
                  : l10n.unlockSubtitle(place),
              style: AuthType.subtitle.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ],
    );
  }
}
