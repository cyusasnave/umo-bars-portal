import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_repository.dart';

/// Settings › Change passcode: the keypad sheet (current, new, again), then
/// PATCH /auth/user/update-passcode. Resolves to true once the passcode has
/// changed; Settings then shows the toast. False when cancelled.
Future<bool> showChangePasscodeSheet(BuildContext context) async {
  final changed = await showUmoKeypadSheet<bool>(
    context,
    semanticLabel: context.l10n.settingsChangePasscode,
    builder: (_) => const _ChangePasscodeFlow(),
  );
  return changed ?? false;
}

enum _Step { current, fresh, confirm }

class _ChangePasscodeFlow extends ConsumerStatefulWidget {
  const _ChangePasscodeFlow();

  @override
  ConsumerState<_ChangePasscodeFlow> createState() =>
      _ChangePasscodeFlowState();
}

class _ChangePasscodeFlowState extends ConsumerState<_ChangePasscodeFlow> {
  final _pad = PasscodePadController();
  _Step _step = _Step.current;

  // The server checks the current passcode only with the update, so it is
  // kept across the steps.
  String? _current;
  String? _fresh;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _pad.dispose();
    super.dispose();
  }

  void _onCompleted(String code) {
    final l10n = context.l10n;
    switch (_step) {
      case _Step.current:
        setState(() {
          _current = code;
          _step = _Step.fresh;
          _error = null;
        });
        _pad.clear();
      case _Step.fresh when code == _current:
        setState(() => _error = l10n.changePasscodeSameAsOld);
        _pad.reject();
      case _Step.fresh:
        setState(() {
          _fresh = code;
          _step = _Step.confirm;
          _error = null;
        });
        _pad.clear();
      case _Step.confirm when code != _fresh:
        setState(() {
          _fresh = null;
          _step = _Step.fresh;
          _error = l10n.unlockPasscodeMismatch;
        });
        _pad.reject();
      case _Step.confirm:
        _save(code);
    }
  }

  Future<void> _save(String confirmation) async {
    final current = _current;
    final fresh = _fresh;
    if (_saving || current == null || fresh == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .updatePasscode(
            currentPasscode: current,
            newPasscode: fresh,
            confirmationPasscode: confirmation,
          );
      if (!mounted) return;
      UmoHaptic.success.play();
      // The keys stay off while the sheet closes.
      Navigator.of(context).pop(true);
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      final l10n = context.l10n;
      switch (failure) {
        case NetworkFailure():
          // Typing the new passcode again here retries.
          setState(() {
            _saving = false;
            _error = l10n.changePasscodeOffline;
          });
          _pad.clear();
        case _ when _isWrongCurrent(failure.message):
          setState(() {
            _saving = false;
            _current = null;
            _fresh = null;
            _step = _Step.current;
            _error = l10n.changePasscodeWrongCurrent;
          });
          _pad.reject();
        default:
          // e.g. a 500 for a legacy passcode stored without a salt.
          setState(() {
            _saving = false;
            _error = l10n.changePasscodeFailed;
          });
          _pad.clear();
          UmoHaptic.error.play();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, subtitle) = switch (_step) {
      _Step.current => (
        l10n.changePasscodeCurrentTitle,
        l10n.changePasscodeCurrentSubtitle,
      ),
      _Step.fresh => (
        l10n.changePasscodeNewTitle,
        l10n.changePasscodeNewSubtitle,
      ),
      _Step.confirm => (l10n.authEnterAgainTitle, l10n.authEnterAgainSubtitle),
    };

    // Cancel, the scrim and a swipe can't close it mid-save, so a change
    // never lands unseen.
    return PopScope(
      canPop: !_saving,
      child: PasscodeSheetContent(
        title: title,
        subtitle: subtitle,
        controller: _pad,
        onCompleted: _onCompleted,
        onDigit: () {
          if (_error != null) setState(() => _error = null);
        },
        error: _error,
        busyLabel: _saving ? l10n.authSavingPasscode : null,
      ),
    );
  }
}

/// The server's 400 "Wrong current passcode" (its messages are English).
bool _isWrongCurrent(String? message) {
  final lower = message?.toLowerCase() ?? '';
  return lower.contains('current') && !lower.contains('required');
}
