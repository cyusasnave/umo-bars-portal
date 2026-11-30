import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_repository.dart';
import 'package:umo_bars_portal/features/auth/presentation/sign_up/sign_up_parts.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/big_input_field.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/guidance_line.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/keyboard_bar.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/masked_phone.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/otp_step.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/passcode_pad.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/password_rules.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/phone_rules.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/step_bars.dart';

enum SignUpStep { name, phone, password, code, createPasscode, confirmPasscode }

/// Sign up in five steps (DESIGN rule 11): name, phone, password (creates the
/// account), code, passcode. The passcode save hands the tokens to the
/// session, whose stage then routes; this screen only shows the saving state
/// and, if the configuration load fails, Try again.
class SignUpFlow extends ConsumerStatefulWidget {
  const SignUpFlow({super.key});

  @override
  ConsumerState<SignUpFlow> createState() => _SignUpFlowState();
}

class _SignUpFlowState extends ConsumerState<SignUpFlow> {
  static const _nameMaxLength = 150;
  static const _totalSteps = 5;

  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _lastFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _confirmFocus = FocusNode();
  final _pad = PasscodePadController();

  SignUpStep _step = SignUpStep.name;

  bool _phoneTried = false;
  bool _phoneTaken = false;

  bool _creating = false;
  bool _offline = false;
  String? _passwordError;

  String? _userId;
  String? _registeredPhone;
  String? _registeredPassword;

  bool _activating = false;

  String _firstPasscode = '';
  String? _passcodeError;
  bool _saving = false;
  AuthFailure? _saveFailure;

  /// Tokens went to the session: no way back, and a failed configuration
  /// load shows here.
  bool _handedOff = false;

  /// The configuration failure the user tapped Try again on: its card stays,
  /// with a spinning button, while the reload runs.
  Object? _retriedConfigError;

  /// Bumped when the user leaves a step or the screen, so late answers are
  /// dropped.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    for (final listenable in [_first, _last, _phone, _password, _confirm]) {
      listenable.addListener(_refresh);
    }
    _confirmFocus.addListener(_refresh);
  }

  @override
  void dispose() {
    _generation++;
    for (final controller in [_first, _last, _phone, _password, _confirm]) {
      controller.dispose();
    }
    _lastFocus.dispose();
    _phoneFocus.dispose();
    _confirmFocus.dispose();
    _pad.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  bool _isCurrent(int generation) => mounted && generation == _generation;

  int get _stepNumber => switch (_step) {
    SignUpStep.name => 1,
    SignUpStep.phone => 2,
    SignUpStep.password => 3,
    SignUpStep.code => 4,
    SignUpStep.createPasscode || SignUpStep.confirmPasscode => 5,
  };

  void _go(SignUpStep step) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _step = step);
  }

  // Step 1 · name

  bool get _nameOk =>
      _first.text.trim().isNotEmpty && _last.text.trim().isNotEmpty;

  void _nameNext() {
    if (_nameOk) _go(SignUpStep.phone);
  }

  // Step 2 · phone

  String get _phoneDigits => normalizePhoneDigits(_phone.text);

  void _phoneNext() {
    // That number can't register: only Sign in, Forgot or a new number.
    if (_phoneTaken) return;
    if (!checkPhone(_phone.text).isValid) {
      setState(() => _phoneTried = true);
      return;
    }
    _go(SignUpStep.password);
  }

  void _onPhoneEdited(String _) {
    if (_phoneTried || _phoneTaken) {
      setState(() {
        _phoneTried = false;
        _phoneTaken = false;
      });
    }
  }

  // Step 3 · password, creates the account

  /// After "Change number" back to the same number and password, the account
  /// already exists: send a fresh code instead of registering again.
  bool get _accountExists =>
      _userId != null &&
      _phoneDigits == _registeredPhone &&
      _password.text == _registeredPassword;

  Future<void> _createAccount() async {
    if (_creating || !PasswordRules.canSave(_password.text, _confirm.text)) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final auth = ref.read(authRepositoryProvider);
    final phone = _phoneDigits;
    final password = _password.text;
    final exists = _accountExists;
    final generation = ++_generation;
    setState(() {
      _creating = true;
      _offline = false;
      _passwordError = null;
    });

    try {
      if (exists) {
        await auth.sendOtp(phone);
      } else {
        final userId = await auth.registerUser(
          firstName: _first.text,
          lastName: _last.text,
          phone: phone,
          password: password,
        );
        _userId = userId;
        _registeredPhone = phone;
        _registeredPassword = password;
      }
      if (!_isCurrent(generation)) return;
      setState(() => _creating = false);
      _go(SignUpStep.code);
    } on AuthFailure catch (failure) {
      if (!mounted || generation != _generation) return;
      final l10n = context.l10n;
      setState(() {
        _creating = false;
        switch (failure) {
          case DuplicateNumberFailure():
            _phoneTried = false;
            _phoneTaken = true;
            _step = SignUpStep.phone;
          case NetworkFailure():
            _offline = true;
          default:
            _passwordError = failure.message ?? l10n.errorBody;
        }
      });
    }
  }

  void _onPasswordEdited(String _) {
    if (_passwordError != null) setState(() => _passwordError = null);
  }

  // Step 4 · code

  /// "Change number" waits while this runs: leaving mid-check would drop an
  /// activation the server already made.
  Future<AuthFailure?> _activate(String code) async {
    final auth = ref.read(authRepositoryProvider);
    final generation = _generation;
    setState(() => _activating = true);
    try {
      await auth.activateAccount(code);
    } on AuthFailure catch (failure) {
      return failure;
    } finally {
      if (mounted) setState(() => _activating = false);
    }
    if (_isCurrent(generation)) {
      _firstPasscode = '';
      _pad.clear();
      _go(SignUpStep.createPasscode);
    }
    return null;
  }

  Future<AuthFailure?> _resendCode() async {
    final phone = _registeredPhone;
    if (phone == null) return const OtherFailure();
    final auth = ref.read(authRepositoryProvider);
    try {
      await auth.sendOtp(phone);
      return null;
    } on AuthFailure catch (failure) {
      return failure;
    }
  }

  void _changeNumber() {
    if (_activating) return;
    _generation++;
    _phoneTried = false;
    _go(SignUpStep.phone);
  }

  // Step 5 · passcode, then the session takes over

  void _onPasscode(String value) {
    if (_step == SignUpStep.createPasscode) {
      _firstPasscode = value;
      _pad.clear();
      setState(() => _step = SignUpStep.confirmPasscode);
    } else if (value == _firstPasscode) {
      _savePasscode();
    } else {
      _firstPasscode = '';
      _pad.reject();
      setState(() {
        _step = SignUpStep.createPasscode;
        _passcodeError = context.l10n.authPasscodeMismatch;
      });
    }
  }

  void _onPasscodeTyped(String value) {
    if (_passcodeError != null && value.isNotEmpty) {
      setState(() => _passcodeError = null);
    }
  }

  void _restartPasscode() {
    _generation++;
    _firstPasscode = '';
    _pad.clear();
    setState(() {
      _step = SignUpStep.createPasscode;
      _passcodeError = null;
      _saveFailure = null;
    });
  }

  Future<void> _savePasscode() async {
    final userId = _userId;
    final phone = _registeredPhone;
    if (userId == null || phone == null || _saving) return;
    final auth = ref.read(authRepositoryProvider);
    final session = ref.read(sessionControllerProvider.notifier);
    final generation = _generation;
    setState(() {
      _saving = true;
      _saveFailure = null;
      _passcodeError = null;
    });

    try {
      final tokens = await auth.setPasscode(
        userId: userId,
        passcode: _firstPasscode,
      );
      if (_isCurrent(generation)) setState(() => _handedOff = true);
      // Once the passcode is saved the user is signed in, even if this screen
      // has gone; the session stage routes from here.
      await session.completeWithTokens(tokens, username: phone);
    } on AuthFailure catch (failure) {
      if (!_isCurrent(generation)) return;
      setState(() {
        _saving = false;
        _handedOff = false;
        _saveFailure = failure;
      });
    }
  }

  void _retryConfig(Object failure) {
    setState(() => _retriedConfigError = failure);
    ref.read(sessionControllerProvider.notifier).loadConfigAndRoute();
  }

  /// The stage listener in [build] takes the user to Sign in.
  // Keeps the card on screen while the page fades out to Sign in.
  void _signOut(Object shown) {
    setState(() => _retriedConfigError = shown);
    ref.read(sessionControllerProvider.notifier).signOut();
  }

  // Build

  VoidCallback? get _onBack => switch (_step) {
    SignUpStep.name => () => context.go(Routes.signIn),
    SignUpStep.phone => () => _go(SignUpStep.name),
    SignUpStep.password => _creating ? null : () => _go(SignUpStep.phone),
    SignUpStep.confirmPasscode =>
      _saving || _handedOff ? null : _restartPasscode,
    SignUpStep.code || SignUpStep.createPasscode => null,
  };

  @override
  Widget build(BuildContext context) {
    // Signed out after the hand-off (Sign out on the error card, or the
    // session ended): /sign-up is a signed-out route and sits pushed over
    // Sign in, so the redirect alone would leave this screen up.
    ref.listen(sessionControllerProvider.select((s) => s.stage), (_, next) {
      if (_handedOff && next == SessionStage.signedOut && mounted) {
        context.go(Routes.signIn, extra: _registeredPhone);
      }
    });
    final steps = StepBars(
      current: _stepNumber,
      total: _totalSteps,
      inactiveColor: AuthColors.stepInactiveSoft,
    );
    // Steps without a back button must not leave through the system gesture;
    // AuthScaffold handles it on the others.
    return PopScope(
      canPop: false,
      child: KeyboardBarHost(
        // The phone pad has no return key; its only field needs just Done.
        bars: {_phoneFocus: const KeyboardBar()},
        child: switch (_step) {
          SignUpStep.name => _buildName(context, steps),
          SignUpStep.phone => _buildPhone(context, steps),
          SignUpStep.password => _buildPassword(context, steps),
          SignUpStep.code => _buildCode(context, steps),
          SignUpStep.createPasscode ||
          SignUpStep.confirmPasscode => _buildPasscode(context, steps),
        },
      ),
    );
  }

  Widget _buildName(BuildContext context, Widget steps) {
    final l10n = context.l10n;
    final first = _first.text.trim();
    final last = _last.text.trim();
    return AuthScaffold(
      stepKey: _step,
      title: l10n.signUpNameTitle,
      onBack: _onBack,
      backLabel: l10n.authBackToSignIn,
      steps: steps,
      cta: AuthButton(
        label: l10n.signUpNextPhone,
        onPressed: _nameOk ? _nameNext : null,
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            BigInputField(
              label: l10n.signUpFirstNameLabel,
              controller: _first,
              icon: Symbols.person_rounded,
              maxLength: _nameMaxLength,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.givenName],
              onEditingComplete: _lastFocus.requestFocus,
            ),
            BigInputField(
              label: l10n.signUpLastNameLabel,
              controller: _last,
              focusNode: _lastFocus,
              icon: Symbols.person_rounded,
              maxLength: _nameMaxLength,
              textCapitalization: TextCapitalization.words,
              // iOS shows "Continue"; Android has no such key.
              textInputAction: defaultTargetPlatform == TargetPlatform.iOS
                  ? TextInputAction.continueAction
                  : TextInputAction.done,
              autofillHints: const [AutofillHints.familyName],
              onSubmitted: (_) => _nameNext(),
            ),
          ],
        ),
        GuidanceLine(
          _nameOk
              ? l10n.signUpNamePreview('$first $last')
              : l10n.signUpNameHelp,
          liveRegion: true,
        ),
      ],
    );
  }

  Widget _buildPhone(BuildContext context, Widget steps) {
    final l10n = context.l10n;
    final check = checkPhone(_phone.text);
    final error = _phoneTaken
        ? l10n.signUpPhoneTaken
        : _phoneTried && !check.isValid
        ? phoneErrorText(l10n, _phone.text)
        : null;
    final hint = phoneGuidanceText(
      l10n,
      _phone.text,
      emptyHint: l10n.signUpPhoneHint,
    );

    return AuthScaffold(
      stepKey: _step,
      title: l10n.signUpPhoneTitle,
      subtitle: l10n.signUpPhoneSubtitle,
      onBack: _onBack,
      steps: steps,
      cta: AuthButton(
        label: l10n.signUpNextPassword,
        enabled: check.isValid,
        onPressed: _phoneTaken ? null : _phoneNext,
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            BigInputField(
              label: l10n.authPhoneLabel,
              controller: _phone,
              focusNode: _phoneFocus,
              icon: Symbols.smartphone_rounded,
              placeholder: l10n.authPhonePlaceholder,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              inputFormatters: const [PhoneInputFormatter()],
              tabularFigures: true,
              autocorrect: false,
              enableSuggestions: false,
              hasError: error != null,
              showValidTick: check.kind == PhoneCheckKind.valid && !_phoneTaken,
              onChanged: _onPhoneEdited,
              onSubmitted: (_) => _phoneNext(),
            ),
            if (error != null)
              GuidanceLine.error(error)
            else if (hint != null)
              SignUpPhoneHint(hint, valid: check.kind == PhoneCheckKind.valid),
          ],
        ),
        if (_phoneTaken) ...[
          AuthButton(
            kind: AuthButtonKind.tinted,
            label: l10n.signUpSignInInstead,
            onPressed: () => context.go(Routes.signIn, extra: _phoneDigits),
          ),
          AuthTextButton(
            label: l10n.signUpForgotPassword,
            onPressed: () =>
                context.go(Routes.forgotPassword, extra: _phoneDigits),
          ),
        ],
      ],
    );
  }

  Widget _buildPassword(BuildContext context, Widget steps) {
    final l10n = context.l10n;
    final password = _password.text;
    final confirmation = _confirm.text;
    final canSave = PasswordRules.canSave(password, confirmation);

    return AuthScaffold(
      stepKey: _step,
      title: l10n.signUpPasswordTitle,
      subtitle: l10n.signUpPasswordSubtitle,
      banner: _offline
          ? AuthBanner(
              icon: Symbols.wifi_off_rounded,
              lead: l10n.authNoConnectionLead,
              body: l10n.signUpNoConnectionBody,
            )
          : null,
      onBack: _onBack,
      steps: steps,
      cta: AuthButton(
        label: _offline ? l10n.tryAgain : l10n.signUpAgree,
        loading: _creating,
        loadingLabel: _accountExists ? null : l10n.signUpCreating,
        onPressed: canSave ? _createAccount : null,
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
                    label: l10n.authPasswordLabel,
                    controller: _password,
                    icon: Symbols.lock_rounded,
                    obscurable: true,
                    hasError: _passwordError != null,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    onChanged: _onPasswordEdited,
                    onEditingComplete: _confirmFocus.requestFocus,
                  ),
                  if (_passwordError != null)
                    GuidanceLine.error(_passwordError!),
                ],
              ),
              BigInputField(
                label: l10n.authTypeItAgainLabel,
                controller: _confirm,
                focusNode: _confirmFocus,
                icon: Symbols.lock_rounded,
                obscurable: true,
                hasError: PasswordRules.confirmationInError(
                  password,
                  confirmation,
                  confirmationFocused: _confirmFocus.hasFocus,
                ),
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: _onPasswordEdited,
                onSubmitted: (_) => _createAccount(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: PasswordRulesList(
            password: password,
            confirmation: confirmation,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(l10n.signUpTerms, style: AuthType.help),
        ),
      ],
    );
  }

  Widget _buildCode(BuildContext context, Widget steps) {
    final l10n = context.l10n;
    final masked = maskPhone(_registeredPhone ?? _phoneDigits);
    return AuthScaffold(
      stepKey: _step,
      title: l10n.authCheckMessagesTitle,
      subtitle: l10n.signUpCodeSubtitle(masked),
      contentGap: 20,
      steps: steps,
      children: [
        OtpStep(
          onSubmit: _activate,
          onResend: _resendCode,
          maskedPhone: masked,
          extraActions: [
            AuthTextButton(
              label: l10n.signUpChangeNumber,
              onPressed: _activating ? null : _changeNumber,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPasscode(BuildContext context, Widget steps) {
    final l10n = context.l10n;
    final session = ref.watch(sessionControllerProvider);
    final loadingConfig =
        _handedOff && session.stage == SessionStage.loadingConfig;
    // Without an error, the first load keeps "Saving your passcode"; a retry
    // keeps the card that already said the passcode is saved.
    final leaving = _handedOff && session.stage == SessionStage.signedOut;
    final configError = loadingConfig
        ? session.error ?? _retriedConfigError
        : leaving
        ? _retriedConfigError
        : null;
    final creating = _step == SignUpStep.createPasscode;

    Widget content;
    if (configError != null) {
      final offline = configError is NetworkFailure;
      final message = configError is AuthFailure ? configError.message : null;
      content = SignUpRetryCard(
        offline: offline,
        lead: offline ? l10n.authNoConnectionLead : l10n.signUpOpenFailedLead,
        body: offline
            ? l10n.signUpOpenOfflineBody
            : message ?? l10n.signUpOpenFailedBody,
        loading: loadingConfig && session.error == null,
        onRetry: () => _retryConfig(configError),
        onSignOut: () => _signOut(configError),
      );
    } else if (_saveFailure case final failure?) {
      final offline = failure is NetworkFailure;
      content = SignUpRetryCard(
        offline: offline,
        lead: offline ? l10n.authNoConnectionLead : l10n.signUpNotSavedLead,
        body: offline
            ? l10n.signUpPasscodeOfflineBody
            : failure.message ?? l10n.signUpNotSavedBody,
        onRetry: _savePasscode,
      );
    } else {
      content = PasscodePad(
        controller: _pad,
        enabled: !_saving,
        onCompleted: _onPasscode,
        onChanged: _onPasscodeTyped,
        status: _saving
            ? PasscodeStatusLine.busy(l10n.authSavingPasscode)
            : _passcodeError != null
            ? PasscodeStatusLine.error(_passcodeError!)
            : null,
      );
    }

    return AuthScaffold(
      onBack: _onBack,
      steps: steps,
      body: SignUpPasscodeLayout(
        titleKey: _step,
        title: creating
            ? l10n.authCreatePasscodeTitle
            : l10n.authEnterAgainTitle,
        subtitle: creating
            ? l10n.authCreatePasscodeSubtitle
            : l10n.authEnterAgainSubtitle,
        child: content,
      ),
    );
  }
}
