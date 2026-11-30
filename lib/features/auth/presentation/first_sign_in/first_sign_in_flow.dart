import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_repository.dart';
import 'package:umo_bars_portal/features/auth/presentation/sign_in/status_views.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/big_input_field.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/guidance_line.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/masked_phone.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/otp_step.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/passcode_pad.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/password_rules.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/step_bars.dart';

enum _Step { code, password, passcode, confirmPasscode }

/// Flow 3: an account an admin created with the default password. Code sent
/// on entry → new password → passcode twice → signed in (DESIGN rule 2).
class FirstSignInFlow extends ConsumerStatefulWidget {
  const FirstSignInFlow({super.key, required this.phone});

  /// Carried over from Sign in (the default-password check).
  final String phone;

  @override
  ConsumerState<FirstSignInFlow> createState() => _FirstSignInFlowState();
}

class _FirstSignInFlowState extends ConsumerState<FirstSignInFlow> {
  static const _totalSteps = 3;

  late final AuthRepository _auth = ref.read(authRepositoryProvider);

  _Step _step = _Step.code;

  // Code step.
  int _codeRound = 0;
  bool _codeStartsExpired = false;
  AuthFailure? _sendFailure;
  bool _resending = false;
  String? _otp;

  // Password step.
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _confirmFocus = FocusNode();
  bool _savingPassword = false;
  bool _passwordOffline = false;
  String? _passwordError;
  String? _userId;

  // Passcode steps.
  final _pad = PasscodePadController();
  String? _firstPasscode;
  String? _passcodeError;
  bool _savingPasscode = false;

  /// passcode/set returned tokens; the session now loads the configuration
  /// and the router moves on.
  bool _handedOff = false;

  @override
  void initState() {
    super.initState();
    _newPassword.addListener(_rebuild);
    _confirmPassword.addListener(_rebuild);
    _confirmFocus.addListener(_rebuild);
    _sendInitialCode();
  }

  @override
  void dispose() {
    _newPassword.dispose();
    _confirmPassword.dispose();
    _confirmFocus.dispose();
    _pad.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  // Sign in was replaced on the way here, so it gets the phone back.
  void _backToSignIn() => context.go(Routes.signIn, extra: widget.phone);

  Future<AuthFailure?> _sendCode() async {
    try {
      await _auth.sendOtp(widget.phone);
      return null;
    } on AuthFailure catch (failure) {
      return failure;
    }
  }

  Future<void> _sendInitialCode() async {
    final failure = await _sendCode();
    if (!mounted || failure == null) return;
    setState(() => _sendFailure = failure);
  }

  /// The banner's Try again after the first send failed: a new code, fresh
  /// timers.
  Future<void> _retrySend() async {
    if (_resending) return;
    setState(() => _resending = true);
    final failure = await _sendCode();
    if (!mounted) return;
    setState(() {
      _resending = false;
      _sendFailure = failure;
      if (failure == null) {
        _codeRound++;
        _codeStartsExpired = false;
      }
    });
  }

  Future<AuthFailure?> _resend() async {
    final failure = await _sendCode();
    if (failure == null && mounted && _sendFailure != null) {
      setState(() => _sendFailure = null);
    }
    return failure;
  }

  Future<AuthFailure?> _checkCode(String code) async {
    try {
      await _auth.validateOtp(code);
    } on AuthFailure catch (failure) {
      return failure;
    }
    if (mounted) {
      setState(() {
        _otp = code;
        _sendFailure = null;
        _step = _Step.password;
      });
    }
    return null;
  }

  bool get _canSavePassword =>
      PasswordRules.canSave(_newPassword.text, _confirmPassword.text);

  Future<void> _savePassword() async {
    final otp = _otp;
    if (!_canSavePassword || _savingPassword || otp == null) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _savingPassword = true;
      _passwordOffline = false;
      _passwordError = null;
    });

    try {
      final userId = await _auth.setAccountPassword(
        otp: otp,
        newPassword: _newPassword.text,
        confirmationPassword: _confirmPassword.text,
      );
      if (userId.isEmpty) throw const OtherFailure();
      if (!mounted) return;
      setState(() {
        _savingPassword = false;
        _userId = userId;
        _step = _Step.passcode;
      });
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      final l10n = context.l10n;
      setState(() {
        _savingPassword = false;
        switch (failure) {
          case CodeExpiredFailure():
            _otp = null;
            _codeRound++;
            _codeStartsExpired = true;
            _step = _Step.code;
          case NetworkFailure():
            _passwordOffline = true;
          default:
            _passwordError = failure.message ?? l10n.errorBody;
        }
      });
    }
  }

  void _onPasscode(String value) {
    switch (_step) {
      case _Step.passcode:
        setState(() {
          _firstPasscode = value;
          _passcodeError = null;
          _step = _Step.confirmPasscode;
        });
        _pad.clear();
      case _Step.confirmPasscode when value != _firstPasscode:
        setState(() {
          _firstPasscode = null;
          _passcodeError = context.l10n.authPasscodeMismatch;
          _step = _Step.passcode;
        });
        _pad.reject();
      case _Step.confirmPasscode:
        _savePasscode(value);
      default:
        break;
    }
  }

  Future<void> _savePasscode(String passcode) async {
    final userId = _userId;
    if (userId == null || _savingPasscode) return;
    // Read before awaiting: once the tokens exist the session must start
    // even if this screen has gone.
    final session = ref.read(sessionControllerProvider.notifier);
    setState(() {
      _savingPasscode = true;
      _passcodeError = null;
    });

    try {
      final tokens = await _auth.setPasscode(
        userId: userId,
        passcode: passcode,
      );
      if (mounted) setState(() => _handedOff = true);
      await session.completeWithTokens(tokens, username: widget.phone);
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      final l10n = context.l10n;
      setState(() {
        _savingPasscode = false;
        _handedOff = false;
        _passcodeError = failure is NetworkFailure
            ? l10n.firstSignInPasscodeOffline
            : failure.message ?? l10n.errorBody;
      });
      _pad.clear();
    }
  }

  Future<void> _signOutAfterError() async {
    await ref.read(sessionControllerProvider.notifier).signOut();
    if (mounted) _backToSignIn();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider);
    final configFailed =
        _handedOff &&
        session.stage == SessionStage.loadingConfig &&
        session.error != null;

    final Widget child = configFailed
        ? ConfigErrorView(
            error: session.error!,
            onRetry: ref
                .read(sessionControllerProvider.notifier)
                .loadConfigAndRoute,
            onSignOut: _signOutAfterError,
          )
        : switch (_step) {
            _Step.code => _buildCode(context),
            _Step.password => _buildPassword(context),
            _Step.passcode || _Step.confirmPasscode => _buildPasscode(context),
          };

    return AnimatedSwitcher(
      duration: UmoMotion.of(context, UmoMotion.close),
      child: KeyedSubtree(
        key: ValueKey(configFailed ? 'error' : 'flow'),
        child: child,
      ),
    );
  }

  Widget _buildCode(BuildContext context) {
    final l10n = context.l10n;
    final masked = maskPhone(widget.phone);
    final failure = _sendFailure;

    Widget? banner;
    if (failure != null) {
      banner = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (failure is NetworkFailure)
            AuthBanner(
              icon: Symbols.wifi_off_rounded,
              lead: l10n.authNoConnectionLead,
              body: l10n.firstSignInCodeNotSentOffline,
            )
          else
            AuthBanner(
              icon: Symbols.error_rounded,
              tone: AuthBannerTone.danger,
              lead: l10n.firstSignInCodeNotSent,
              body: failure.message ?? l10n.errorBody,
            ),
          AuthTextButton(
            label: l10n.tryAgain,
            onPressed: _resending ? null : _retrySend,
          ),
        ],
      );
    }

    return AuthScaffold(
      stepKey: _Step.code,
      onBack: _backToSignIn,
      backLabel: l10n.authBackToSignIn,
      banner: banner,
      title: l10n.authCheckMessagesTitle,
      subtitle: l10n.firstSignInCodeSubtitle(masked),
      contentGap: 20,
      steps: const StepBars(current: 1, total: _totalSteps),
      children: [
        OtpStep(
          key: ValueKey(_codeRound),
          maskedPhone: masked,
          startExpired: _codeStartsExpired,
          onSubmit: _checkCode,
          onResend: _resend,
        ),
      ],
    );
  }

  Widget _buildPassword(BuildContext context) {
    final l10n = context.l10n;
    final confirmInError = PasswordRules.confirmationInError(
      _newPassword.text,
      _confirmPassword.text,
      confirmationFocused: _confirmFocus.hasFocus,
    );

    return AuthScaffold(
      stepKey: _Step.password,
      onBack: _backToSignIn,
      backLabel: l10n.authBackToSignIn,
      banner: _passwordOffline
          ? AuthBanner(
              icon: Symbols.wifi_off_rounded,
              lead: l10n.authNoConnectionLead,
              body: l10n.firstSignInPasswordOffline,
            )
          : null,
      title: l10n.firstSignInPasswordTitle,
      subtitle: l10n.firstSignInPasswordSubtitle,
      steps: const StepBars(current: 2, total: _totalSteps),
      cta: AuthButton(
        label: l10n.firstSignInSavePassword,
        loadingLabel: l10n.firstSignInSavingPassword,
        loading: _savingPassword,
        enabled: _canSavePassword,
        onPressed: _savePassword,
      ),
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  BigInputField(
                    label: l10n.authNewPasswordLabel,
                    controller: _newPassword,
                    icon: Symbols.lock_rounded,
                    obscurable: true,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    hasError: _passwordError != null,
                    onChanged: (_) {
                      if (_passwordError != null) {
                        setState(() => _passwordError = null);
                      }
                    },
                    onSubmitted: (_) => _confirmFocus.requestFocus(),
                  ),
                  if (_passwordError != null)
                    GuidanceLine.error(_passwordError!),
                ],
              ),
              BigInputField(
                label: l10n.authTypeItAgainLabel,
                controller: _confirmPassword,
                focusNode: _confirmFocus,
                icon: Symbols.lock_rounded,
                obscurable: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                hasError: confirmInError,
                onSubmitted: (_) => _savePassword(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: PasswordRulesList(
                  password: _newPassword.text,
                  confirmation: _confirmPassword.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPasscode(BuildContext context) {
    final l10n = context.l10n;
    final confirming = _step == _Step.confirmPasscode;
    final busy = _savingPasscode;

    final Widget? status = busy
        ? PasscodeStatusLine.busy(l10n.authSavingPasscode)
        : _passcodeError != null
        ? PasscodeStatusLine.error(_passcodeError!)
        : null;

    // The back button stays (FirstSignIn shows it on every step) but does
    // nothing while the passcode saves and the session starts.
    return AuthScaffold(
      onBack: () {
        if (!busy) _backToSignIn();
      },
      backLabel: l10n.authBackToSignIn,
      steps: const StepBars(current: 3, total: _totalSteps),
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 24,
              children: [
                StepEnter(
                  key: ValueKey(_step),
                  child: AuthIntro(
                    centered: true,
                    title: confirming
                        ? l10n.authEnterAgainTitle
                        : l10n.authCreatePasscodeTitle,
                    subtitle: confirming
                        ? l10n.authEnterAgainSubtitle
                        : l10n.authCreatePasscodeSubtitle,
                  ),
                ),
                PasscodePad(
                  controller: _pad,
                  enabled: !busy,
                  status: status,
                  onCompleted: _onPasscode,
                  onChanged: (_) {
                    if (_passcodeError != null) {
                      setState(() => _passcodeError = null);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
