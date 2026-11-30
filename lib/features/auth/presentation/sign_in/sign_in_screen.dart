import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/presentation/sign_in/status_views.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/big_input_field.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/guidance_line.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/keyboard_bar.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/masked_phone.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/password_rules.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/phone_rules.dart';

enum _Failure { none, wrongPassword, offline, other }

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.initialPhone});

  final String? initialPhone;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();

  String _lastPhone = '';
  String _lastPassword = '';
  bool _phoneTried = false;
  bool _loading = false;
  bool _sessionEnded = false;
  _Failure _failure = _Failure.none;
  String? _failureMessage;

  /// Forgot password is open on top of this page.
  bool _recovering = false;

  @override
  void initState() {
    super.initState();
    final session = ref.read(sessionControllerProvider);
    final passed = widget.initialPhone;
    final saved = passed != null && passed.isNotEmpty
        ? passed
        : session.profile?.phone;
    if (saved != null && saved.isNotEmpty) {
      _phone.text = displayPhone(saved);
      _lastPhone = _phone.text;
    }
    if (session.notice == SessionNotice.sessionExpired) {
      _sessionEnded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(sessionControllerProvider.notifier).clearNotice();
      });
    }
    _phone.addListener(_onPhoneEdited);
    _password.addListener(_onPasswordEdited);
  }

  @override
  void didUpdateWidget(SignInScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A finished reset comes back with go(Routes.signIn, extra: phone), and
    // go_router keys this page by its path, so this State is reused. A new
    // phone, or the same one once Forgot password has left the stack, means
    // the old password and its error are stale. Back pops and completes the
    // push first, which clears _recovering; other rebuilds come while this
    // page is still covered.
    final phone = widget.initialPhone;
    if (phone == null || phone.isEmpty) return;
    if (phone != oldWidget.initialPhone ||
        (_recovering && ModalRoute.isCurrentOf(context) == true)) {
      _startOver(phone);
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  /// After a password reset: the phone it used, an empty password and no
  /// leftover errors or banners. Callers rebuild.
  void _startOver(String phone) {
    _recovering = false;
    // Set the "last" values first so the edit listeners stay quiet.
    _lastPhone = displayPhone(phone);
    _lastPassword = '';
    _phone.text = _lastPhone;
    _password.clear();
    _phoneTried = false;
    _sessionEnded = false;
    _failure = _Failure.none;
    _failureMessage = null;
  }

  void _onPhoneEdited() {
    if (_phone.text == _lastPhone) return;
    _lastPhone = _phone.text;
    setState(() {
      _phoneTried = false;
      if (_failure == _Failure.wrongPassword) _failure = _Failure.none;
    });
  }

  void _onPasswordEdited() {
    if (_password.text == _lastPassword) return;
    _lastPassword = _password.text;
    setState(() {
      if (_failure == _Failure.wrongPassword) _failure = _Failure.none;
    });
  }

  bool get _canSubmit =>
      checkPhone(_phone.text, allowUsername: true).isValid &&
      _password.text.length >= PasswordRules.signInMinLength;

  String? get _typedUsername {
    final value = normalizeUsername(_phone.text);
    return value.isEmpty ? null : value;
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!checkPhone(_phone.text, allowUsername: true).isValid) {
      setState(() => _phoneTried = true);
      UmoHaptic.error.play();
      return;
    }
    if (!_canSubmit) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _sessionEnded = false;
      _failure = _Failure.none;
      _failureMessage = null;
    });

    final outcome = await ref
        .read(sessionControllerProvider.notifier)
        .signIn(normalizeUsername(_phone.text), _password.text);
    if (!mounted) return;

    switch (outcome) {
      case SignInSucceeded():
        setState(() => _loading = false);
      case SignInFirstTime(:final phone):
        setState(() => _loading = false);
        context.go(Routes.firstSignIn, extra: phone);
      case SignInFailed(:final failure):
        setState(() {
          _loading = false;
          switch (failure) {
            case NetworkFailure():
              _failure = _Failure.offline;
            case WrongPasswordFailure(:final message):
              _failure = _Failure.wrongPassword;
              _failureMessage = message;
            case AccountLockedFailure():
              // The router opens Account locked.
              _failure = _Failure.none;
            default:
              _failure = _Failure.other;
              _failureMessage = failure.message;
          }
        });
        if (failure is! AccountLockedFailure) UmoHaptic.error.play();
    }
  }

  /// Back from Forgot password pops with no result and keeps the form; a
  /// finished reset that pops with its phone starts the form over (one that
  /// uses go() is caught in didUpdateWidget).
  Future<void> _openForgotPassword() async {
    _recovering = true;
    final phone = await context.push<String>(
      Routes.forgotPassword,
      extra: _typedUsername,
    );
    if (!mounted) return;
    if (phone != null && phone.isNotEmpty) {
      setState(() => _startOver(phone));
    } else {
      _recovering = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider);
    final notifier = ref.read(sessionControllerProvider.notifier);
    ref.listen(sessionControllerProvider.select((s) => s.stage), (
      previous,
      next,
    ) {
      // Login went through: the credentials are right, let the password
      // manager save them before the form leaves the tree.
      if (next == SessionStage.loadingConfig && _loading) {
        TextInput.finishAutofillContext();
      }
    });
    ref.listen(sessionControllerProvider.select((s) => s.notice), (_, next) {
      if (next == SessionNotice.sessionExpired) {
        setState(() => _sessionEnded = true);
        Future.microtask(notifier.clearNotice);
      }
    });

    final l10n = context.l10n;
    final Widget child;
    final String key;
    if (session.stage == SessionStage.loadingConfig && session.error != null) {
      key = 'error';
      child = ConfigErrorView(
        error: session.error!,
        onRetry: notifier.loadConfigAndRoute,
        onSignOut: notifier.signOut,
      );
    } else if (session.stage == SessionStage.loadingConfig) {
      final business = session.profile?.businessName;
      key = 'opening';
      child = ConfigLoadingView(
        label: business == null || business.isEmpty
            ? l10n.signInOpeningUmo
            : l10n.signInOpening(business),
      );
    } else {
      key = 'form';
      child = _buildForm(context);
    }

    return AnimatedSwitcher(
      duration: UmoMotion.of(context, UmoMotion.close),
      child: KeyedSubtree(key: ValueKey(key), child: child),
    );
  }

  Widget _buildForm(BuildContext context) {
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    final keyboardUp = media.viewInsets.bottom > 0;
    final phoneCheck = checkPhone(_phone.text, allowUsername: true);
    final phoneError = _phoneTried
        ? phoneErrorText(l10n, _phone.text, allowUsername: true)
        : null;
    // DESIGN rule 4: "Enter N more digits" → "Looks right" while typing;
    // nothing for an empty field or a username.
    final phoneGuidance = phoneGuidanceText(
      l10n,
      _phone.text,
      allowUsername: true,
    );
    final wrongPassword = _failure == _Failure.wrongPassword;

    // iPhone SE: the subtitle hides while the keyboard is up so both fields
    // and the button stay in view.
    final compact = keyboardUp && media.size.height < 700;

    final banner = switch (_failure) {
      _Failure.offline => AuthBanner(
        icon: Symbols.wifi_off_rounded,
        lead: l10n.authNoConnectionLead,
        body: l10n.authNoConnectionSignInBody,
      ),
      _Failure.other => AuthBanner(
        icon: Symbols.error_rounded,
        tone: AuthBannerTone.danger,
        lead: l10n.signInFailedLead,
        body: _failureMessage ?? l10n.errorBody,
      ),
      _ when _sessionEnded => AuthBanner(
        icon: Symbols.lock_clock_rounded,
        lead: l10n.authSessionEnded,
      ),
      _ => null,
    };

    final form = AutofillGroup(
      onDisposeAction: AutofillContextAction.cancel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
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
                keyboardType: phoneCheck.kind == PhoneCheckKind.username
                    ? TextInputType.emailAddress
                    : TextInputType.phone,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.telephoneNumber,
                ],
                inputFormatters: const [
                  PhoneInputFormatter(allowUsername: true),
                ],
                tabularFigures: true,
                autocorrect: false,
                enableSuggestions: false,
                hasError: phoneError != null,
                showValidTick: phoneCheck.kind == PhoneCheckKind.valid,
                onSubmitted: (_) => _passwordFocus.requestFocus(),
              ),
              if (phoneError != null)
                GuidanceLine.error(phoneError)
              else if (phoneGuidance != null)
                GuidanceLine(
                  phoneGuidance,
                  tone: phoneCheck.kind == PhoneCheckKind.valid
                      ? GuidanceTone.met
                      : GuidanceTone.hint,
                  liveRegion: true,
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              BigInputField(
                label: l10n.authPasswordLabel,
                controller: _password,
                focusNode: _passwordFocus,
                icon: Symbols.lock_rounded,
                obscurable: true,
                textInputAction: TextInputAction.go,
                autofillHints: const [AutofillHints.password],
                hasError: wrongPassword,
                onSubmitted: (_) => _submit(),
              ),
              if (wrongPassword)
                GuidanceLine.error(_failureMessage ?? l10n.signInWrongPassword),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AuthTextButton(
              label: wrongPassword
                  ? l10n.signInResetPassword
                  : l10n.signInForgotPassword,
              onPressed: _openForgotPassword,
            ),
          ),
        ],
      ),
    );

    final scaffold = AuthScaffold(
      onBack: () => context.go(Routes.welcome),
      title: l10n.authSignIn,
      subtitle: compact ? null : l10n.signInSubtitle,
      banner: banner,
      cta: AuthButton(
        label: _failure == _Failure.offline ? l10n.tryAgain : l10n.authSignIn,
        loadingLabel: l10n.signInSigningIn,
        loading: _loading,
        enabled: _canSubmit,
        onPressed: _submit,
      ),
      belowCta: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          Text(
            l10n.signInNewToUmo,
            style: AuthType.link.copyWith(color: AuthColors.textSecondary),
          ),
          AuthTextButton(
            label: l10n.signInCreateAccount,
            fontWeight: FontWeight.w600,
            onPressed: () => context.push(Routes.signUp),
          ),
        ],
      ),
      children: [form],
    );

    // The iOS phone pad has no return key: the bar over it goes down to
    // Password or closes the keyboard (device check · iPhone SE).
    return KeyboardBarHost(
      bars: {_phoneFocus: KeyboardBar(onNext: _passwordFocus.requestFocus)},
      child: scaffold,
    );
  }
}
