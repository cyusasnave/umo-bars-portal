import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_alert.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_repository.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/big_input_field.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/guidance_line.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/password_rules.dart';

/// Change password (Routes.changePassword, pushed over Settings on the root
/// navigator): Canvas 1's onboarding fields in the app's zinc look, then
/// PATCH /auth/user/update-password. The tokens stay valid, so success shows
/// the toast and a Done button.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  final _currentFocus = FocusNode();
  final _newFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _saving = false;
  bool _done = false;
  bool _offline = false;
  bool _wrongCurrent = false;

  /// A 5xx, 401/403 or textless refusal: no field is at fault.
  bool _failed = false;

  /// The server's own rule message (PASSWORD_REGEX), under New password.
  String? _ruleError;

  Animation<double>? _pushAnimation;
  bool _autofocusArranged = false;

  @override
  void initState() {
    super.initState();
    _confirmFocus.addListener(_rebuild);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_autofocusArranged) return;
    _autofocusArranged = true;
    // The keyboard opens with the first field once the push has settled.
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusFirst());
    } else {
      _pushAnimation = animation..addStatusListener(_onPushStatus);
    }
  }

  void _onPushStatus(AnimationStatus status) {
    if (!status.isCompleted) return;
    _pushAnimation?.removeStatusListener(_onPushStatus);
    _pushAnimation = null;
    _focusFirst();
  }

  void _focusFirst() {
    if (mounted && !_saving && !_done) _currentFocus.requestFocus();
  }

  @override
  void dispose() {
    _pushAnimation?.removeStatusListener(_onPushStatus);
    _confirmFocus.removeListener(_rebuild);
    for (final controller in [_current, _new, _confirm]) {
      controller.dispose();
    }
    for (final node in [_currentFocus, _newFocus, _confirmFocus]) {
      node.dispose();
    }
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  bool get _canSave =>
      _current.text.isNotEmpty &&
      PasswordRules.canSave(_new.text, _confirm.text) &&
      !_saving &&
      !_done;

  bool get _hasInput =>
      _current.text.isNotEmpty ||
      _new.text.isNotEmpty ||
      _confirm.text.isNotEmpty;

  Future<void> _back() async {
    if (_saving) return;
    if (!_done && _hasInput) {
      FocusScope.of(context).unfocus();
      final discard = await showUmoDiscardPrompt(context);
      if (!discard || !mounted) return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _save() async {
    if (!_canSave) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _offline = false;
      _failed = false;
      _wrongCurrent = false;
      _ruleError = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .updatePassword(
            currentPassword: _current.text,
            newPassword: _new.text,
            confirmationPassword: _confirm.text,
          );
      if (!mounted) return;
      // Lets the password manager offer to update the saved password.
      TextInput.finishAutofillContext();
      setState(() {
        _saving = false;
        _done = true;
      });
      // viewPadding ignores the closing keyboard, so this is where the bar
      // settles: 12 pt above it, 114 on a phone with a home bar.
      final bottomInset = math.max(
        MediaQuery.viewPaddingOf(context).bottom,
        16.0,
      );
      showUmoToast(
        context,
        context.l10n.changePasswordToast,
        bottom: bottomInset + 80,
      );
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        // Only a 400 is about a field; its text says which one.
        switch (failure) {
          case NetworkFailure():
            _offline = true;
          case OtherFailure(status: 400) when _isWrongCurrent(failure.message):
            _wrongCurrent = true;
          case OtherFailure(status: 400, :final message?):
            _ruleError = message;
          default:
            _failed = true;
        }
      });
      if (failure is! NetworkFailure) UmoHaptic.error.play();
    }
  }

  void _edited({bool current = false, bool fresh = false}) {
    setState(() {
      _offline = false;
      _failed = false;
      if (current) _wrongCurrent = false;
      if (fresh) _ruleError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locked = _saving || _done;
    final confirmInError = PasswordRules.confirmationInError(
      _new.text,
      _confirm.text,
      confirmationFocused: _confirmFocus.hasFocus,
    );

    final button = _done
        ? AuthButton(
            key: const ValueKey('done'),
            label: l10n.changePasswordDone,
            onPressed: () => Navigator.of(context).pop(),
          )
        : AuthButton(
            key: const ValueKey('save'),
            label: l10n.changePasswordSave,
            loadingLabel: l10n.changePasswordSaving,
            loading: _saving,
            enabled: _canSave,
            onPressed: _canSave ? _save : null,
          );

    return AuthScaffold(
      palette: AuthPalette.app,
      onBack: _back,
      canPop: !_saving && (_done || !_hasInput),
      backLabel: l10n.changePasswordBackA11y,
      title: l10n.settingsChangePassword,
      subtitle: l10n.changePasswordSubtitle,
      cta: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_offline)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ComeIn(
                child: InlineNotice(
                  lead: l10n.authNoConnectionLead,
                  body: l10n.changePasswordOffline,
                ),
              ),
            ),
          if (_failed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ComeIn(
                child: InlineNotice(
                  lead: l10n.changePasswordFailedLead,
                  body: l10n.changePasswordFailedBody,
                ),
              ),
            ),
          button,
        ],
      ),
      children: [
        AutofillGroup(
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
                    label: l10n.changePasswordCurrentLabel,
                    controller: _current,
                    focusNode: _currentFocus,
                    icon: Symbols.key_rounded,
                    obscurable: true,
                    readOnly: locked,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.password],
                    hasError: _wrongCurrent,
                    onChanged: (_) => _edited(current: true),
                    onSubmitted: (_) => _newFocus.requestFocus(),
                  ),
                  if (_wrongCurrent)
                    _ComeIn(
                      child: GuidanceLine.error(
                        l10n.changePasswordWrongCurrent,
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  BigInputField(
                    label: l10n.authNewPasswordLabel,
                    controller: _new,
                    focusNode: _newFocus,
                    icon: Symbols.lock_rounded,
                    obscurable: true,
                    readOnly: locked,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    hasError: _ruleError != null,
                    onChanged: (_) => _edited(fresh: true),
                    onSubmitted: (_) => _confirmFocus.requestFocus(),
                  ),
                  if (_ruleError case final error?)
                    _ComeIn(child: GuidanceLine.error(error)),
                ],
              ),
              BigInputField(
                label: l10n.authTypeItAgainLabel,
                controller: _confirm,
                focusNode: _confirmFocus,
                icon: Symbols.lock_rounded,
                obscurable: true,
                readOnly: locked,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                hasError: confirmInError,
                onChanged: (_) => _edited(),
                onSubmitted: (_) => _save(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: PasswordRulesList(
                  password: _new.text,
                  confirmation: _confirm.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The server's 400 "Wrong current password" (its messages are English).
/// Its other refusals are rules about the new password.
bool _isWrongCurrent(String? message) {
  final lower = message?.toLowerCase() ?? '';
  return lower.contains('current') && !lower.contains('required');
}

/// Inline errors slide down 4 pt while fading in (150 ms); Reduce Motion
/// only fades.
class _ComeIn extends StatelessWidget {
  const _ComeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: UmoMotion.select,
      curve: UmoMotion.ease,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: reduced
            ? child
            : Transform.translate(
                offset: Offset(0, -4 * (1 - t)),
                child: child,
              ),
      ),
    );
  }
}
