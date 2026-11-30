import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_repository.dart';
import 'package:umo_bars_portal/features/auth/presentation/unlock/unlock_widgets.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/big_input_field.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/guidance_line.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/masked_phone.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/otp_step.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/password_rules.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/phone_rules.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/step_bars.dart';

enum _Step { phone, code, password, done }

/// Canvas 1 · Forgot password (flow 5): phone → code → new password →
/// "Password changed" → Sign in.
class ForgotPasswordFlow extends ConsumerStatefulWidget {
  const ForgotPasswordFlow({super.key, this.initialPhone});

  /// Prefills step 1 when opened from Sign in.
  final String? initialPhone;

  @override
  ConsumerState<ForgotPasswordFlow> createState() => _ForgotPasswordFlowState();
}

class _ForgotPasswordFlowState extends ConsumerState<ForgotPasswordFlow> {
  late final _phone = TextEditingController(
    text: _prefill(widget.initialPhone),
  );
  final _phoneFocus = FocusNode();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmationFocus = FocusNode();

  var _step = _Step.phone;
  bool _phoneTried = false;
  bool _sending = false;
  bool _saving = false;
  AuthFailure? _sendFailure;
  AuthFailure? _saveFailure;

  /// The normalised number the code went to; also prefills Sign in.
  String? _username;
  String? _otp;
  bool _codeExpired = false;
  int _codeRound = 0;

  /// When the current code was sent, so coming back from step 3 resumes its
  /// countdown and resend lock instead of restarting them.
  DateTime? _codeSentAt;

  @override
  void initState() {
    super.initState();
    for (final listenable in [_password, _confirmation, _confirmationFocus]) {
      listenable.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _phoneFocus.dispose();
    _password.dispose();
    _confirmation.dispose();
    _passwordFocus.dispose();
    _confirmationFocus.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  static String _prefill(String? phone) {
    if (phone == null || phone.trim().isEmpty) return '';
    return displayPhone(phone);
  }

  void _backToSignIn() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.signIn);
    }
  }

  Future<void> _sendCode() async {
    if (_sending) return;
    if (!checkPhone(_phone.text, allowUsername: true).isValid) {
      setState(() => _phoneTried = true);
      UmoHaptic.error.play();
      return;
    }
    final username = normalizeUsername(_phone.text);
    final repository = ref.read(authRepositoryProvider);
    FocusScope.of(context).unfocus();
    setState(() {
      _sending = true;
      _sendFailure = null;
    });
    AuthFailure? failure;
    try {
      await repository.initiatePasswordReset(username);
    } on AuthFailure catch (error) {
      failure = error;
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _sendFailure = failure;
      if (failure == null) {
        _username = username;
        _codeSentAt = DateTime.now();
        _codeExpired = false;
        _codeRound++;
        _step = _Step.code;
      }
    });
  }

  Future<AuthFailure?> _checkCode(String code) async {
    final repository = ref.read(authRepositoryProvider);
    final round = _codeRound;
    try {
      await repository.validateOtp(code);
    } on AuthFailure catch (failure) {
      return failure;
    }
    if (!mounted || round != _codeRound || _step != _Step.code) return null;
    setState(() {
      _otp = code;
      _saveFailure = null;
      _step = _Step.password;
    });
    return null;
  }

  Future<AuthFailure?> _resendCode() async {
    final username = _username;
    if (username == null) return const OtherFailure();
    try {
      await ref.read(authRepositoryProvider).initiatePasswordReset(username);
      _codeSentAt = DateTime.now();
      return null;
    } on AuthFailure catch (failure) {
      return failure;
    }
  }

  Future<void> _save() async {
    final otp = _otp;
    final password = _password.text;
    final confirmation = _confirmation.text;
    if (_saving ||
        otp == null ||
        !PasswordRules.canSave(password, confirmation)) {
      return;
    }
    final repository = ref.read(authRepositoryProvider);
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _saveFailure = null;
    });
    try {
      await repository.resetPassword(
        otp: otp,
        newPassword: password,
        confirmationPassword: confirmation,
      );
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (failure is CodeExpiredFailure) {
          _codeExpired = true;
          _codeRound++;
          _step = _Step.code;
        } else {
          _saveFailure = failure;
        }
      });
      return;
    }
    if (!mounted) return;
    UmoHaptic.success.play();
    setState(() {
      _saving = false;
      _step = _Step.done;
    });
  }

  @override
  Widget build(BuildContext context) {
    return switch (_step) {
      _Step.phone => _buildPhone(context),
      _Step.code => _buildCode(context),
      _Step.password => _buildPassword(context),
      _Step.done => _buildDone(context),
    };
  }

  Widget _buildPhone(BuildContext context) {
    final l10n = context.l10n;
    final text = _phone.text;
    final check = checkPhone(text, allowUsername: true);
    final failure = _sendFailure;
    final offline = failure is NetworkFailure;
    final String? error = _phoneTried && !check.isValid
        ? phoneErrorText(l10n, text, allowUsername: true)
        : failure != null && !offline
        ? failure.message ?? l10n.errorBody
        : null;
    final guidance = phoneGuidanceText(l10n, text, allowUsername: true);

    return AuthScaffold(
      onBack: _backToSignIn,
      backLabel: l10n.authBackToSignIn,
      stepKey: _Step.phone,
      banner: offline
          ? AuthBanner(
              icon: Symbols.wifi_off_rounded,
              lead: l10n.authNoConnectionLead,
              body: l10n.forgotPasswordNoConnectionBody,
            )
          : null,
      title: l10n.forgotPasswordTitle,
      subtitle: l10n.forgotPasswordSubtitle,
      steps: const StepBars(current: 1, total: 3),
      cta: AuthButton(
        label: offline ? l10n.tryAgain : l10n.forgotPasswordSendCode,
        enabled: check.isValid,
        loading: _sending,
        onPressed: _sendCode,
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
              keyboardType: looksLikeUsername(text)
                  ? TextInputType.emailAddress
                  : TextInputType.phone,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.telephoneNumber],
              inputFormatters: const [PhoneInputFormatter(allowUsername: true)],
              autocorrect: false,
              enableSuggestions: false,
              tabularFigures: true,
              hasError: error != null,
              showValidTick: check.kind == PhoneCheckKind.valid,
              onChanged: (_) => setState(() {
                _phoneTried = false;
                _sendFailure = null;
              }),
              onSubmitted: (_) => _sendCode(),
            ),
            if (error != null)
              GuidanceLine.error(error)
            else if (guidance != null)
              GuidanceLine(
                guidance,
                tone: check.kind == PhoneCheckKind.valid
                    ? GuidanceTone.met
                    : GuidanceTone.hint,
                liveRegion: true,
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildCode(BuildContext context) {
    final l10n = context.l10n;
    final masked = maskPhone(_username ?? '');
    return AuthScaffold(
      onBack: () => setState(() => _step = _Step.phone),
      stepKey: _Step.code,
      title: l10n.authCheckMessagesTitle,
      subtitle: l10n.forgotPasswordCodeSubtitle(masked),
      contentGap: 20,
      steps: const StepBars(current: 2, total: 3),
      children: [
        OtpStep(
          key: ValueKey(_codeRound),
          maskedPhone: masked,
          startExpired: _codeExpired,
          sentAt: _codeSentAt,
          onSubmit: _checkCode,
          onResend: _resendCode,
        ),
      ],
    );
  }

  Widget _buildPassword(BuildContext context) {
    final l10n = context.l10n;
    final password = _password.text;
    final confirmation = _confirmation.text;
    final canSave = PasswordRules.canSave(password, confirmation);
    final failure = _saveFailure;
    final offline = failure is NetworkFailure;
    final serverError = failure != null && !offline
        ? failure.message ?? l10n.errorBody
        : null;

    return AuthScaffold(
      onBack: () {
        if (_saving) return;
        setState(() {
          _codeExpired = false;
          _codeRound++;
          _step = _Step.code;
        });
      },
      stepKey: _Step.password,
      banner: offline
          ? AuthBanner(
              icon: Symbols.wifi_off_rounded,
              lead: l10n.authNoConnectionLead,
              body: l10n.forgotPasswordNoConnectionBody,
            )
          : null,
      title: l10n.forgotPasswordNewTitle,
      subtitle: l10n.forgotPasswordNewSubtitle,
      steps: const StepBars(current: 3, total: 3),
      cta: AuthButton(
        label: l10n.forgotPasswordSave,
        enabled: canSave,
        loading: _saving,
        onPressed: canSave ? _save : null,
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            BigInputField(
              label: l10n.authNewPasswordLabel,
              controller: _password,
              focusNode: _passwordFocus,
              icon: Symbols.lock_rounded,
              obscurable: true,
              hasError: serverError != null,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_saveFailure != null) setState(() => _saveFailure = null);
              },
              onSubmitted: (_) => _confirmationFocus.requestFocus(),
            ),
            if (serverError != null) GuidanceLine.error(serverError),
          ],
        ),
        BigInputField(
          label: l10n.authTypeItAgainLabel,
          controller: _confirmation,
          focusNode: _confirmationFocus,
          icon: Symbols.lock_rounded,
          obscurable: true,
          hasError: PasswordRules.confirmationInError(
            password,
            confirmation,
            confirmationFocused: _confirmationFocus.hasFocus,
          ),
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          onChanged: (_) {
            if (_saveFailure != null) setState(() => _saveFailure = null);
          },
          onSubmitted: (_) => _save(),
        ),
        PasswordRulesList(password: password, confirmation: confirmation),
      ],
    );
  }

  Widget _buildDone(BuildContext context) {
    final l10n = context.l10n;
    void toSignIn() => context.go(Routes.signIn, extra: _username);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) toSignIn();
      },
      child: AuthResultView(
        icon: Symbols.check_circle_rounded,
        title: l10n.forgotPasswordDoneTitle,
        body: l10n.forgotPasswordDoneBody,
        bottom: AuthButton(label: l10n.authSignIn, onPressed: toSignIn),
      ),
    );
  }
}
