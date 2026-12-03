import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_pad.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_repository.dart';

export 'package:umo_bars_portal/core/widgets/passcode/passcode_pad.dart';
export 'package:umo_bars_portal/core/widgets/umo_sheet.dart'
    show showUmoKeypadSheet;

/// Asks for the POS passcode before a destructive action (Canvas 5 "Confirm
/// with your passcode"): [title] names the action ("Delete PR-0041?"),
/// [message] its consequence, ending "Enter your passcode.".
///
/// Resolves to true only after POST /auth/passcode/verify/{userId} succeeds
/// (or [verify], which throws an [AuthFailure] to refuse); the caller then
/// runs its own request and toast. False when cancelled. A wrong passcode
/// shakes and stays open; no tries are counted here.
///
/// With [onForgot] the sheet shows "Forgot passcode?": it closes the sheet,
/// then calls [onForgot] (to open the reset flow; never a sheet on a sheet).
Future<bool> confirmWithPasscode(
  BuildContext context, {
  required String title,
  required String message,
  VoidCallback? onForgot,
  Future<void> Function(String passcode)? verify,
}) async {
  final check =
      verify ??
      _serverVerify(ProviderScope.containerOf(context, listen: false).read);
  final confirmed = await showPasscodeSheet<bool>(
    context,
    title: title,
    subtitle: message,
    onForgot: onForgot,
    onSubmit: (passcode) async =>
        await _refusal<bool>(check, passcode) ??
        const PasscodeCheck.accepted(true),
  );
  return confirmed ?? false;
}

/// Verifies [passcode] (POST /auth/passcode/verify/{userId}) and, once it is
/// right, runs [action] in the same sheet, for a [showPasscodeSheet]
/// `onSubmit`. A wrong passcode, no connection or a refused check come back
/// as [PasscodeCheck.wrong] / [PasscodeCheck.offline] /
/// [PasscodeCheck.failed] without running [action]. [action] maps its own
/// errors ([PasscodeCheck.failed] with the message to show under the dots),
/// so refusals stay in the sheet.
///
/// The busy line reads the sheet's own label ("Checking your passcode" by
/// default) while the passcode is checked, then [busyLabel] ("Deleting")
/// while [action] runs.
Future<PasscodeCheck<T>> verifyPasscodeThen<T>(
  WidgetRef ref,
  String passcode,
  Future<PasscodeCheck<T>> Function() action, {
  String? busyLabel,
}) async {
  final refusal = await _refusal<T>(_serverVerify(ref.read), passcode);
  if (refusal != null) return refusal;
  if (busyLabel != null) {
    (Zone.current[_busyLabelSetter] as ValueChanged<String>?)?.call(busyLabel);
  }
  return action();
}

/// Null when [check] accepts [passcode], else why not.
Future<PasscodeCheck<T>?> _refusal<T>(
  Future<void> Function(String passcode) check,
  String passcode,
) async {
  try {
    await check(passcode);
    return null;
  } on AuthFailure catch (failure) {
    return switch (failure) {
      NetworkFailure() => PasscodeCheck<T>.offline(),
      WrongPasscodeFailure(:final message) => PasscodeCheck<T>.wrong(
        _unknownServerText(message),
      ),
      _ => PasscodeCheck<T>.failed(failure.message),
    };
  }
}

/// The zone key under which a passcode sheet's submit lets
/// [verifyPasscodeThen] switch its busy line once the passcode is accepted.
final _busyLabelSetter = Object();

/// The outcome of one passcode entry on [showPasscodeSheet].
sealed class PasscodeCheck<T> {
  const PasscodeCheck();

  /// Success haptic, then the sheet closes with [PasscodeAccepted.value].
  const factory PasscodeCheck.accepted(T value) = PasscodeAccepted<T>;

  /// Dots clear and shake, error haptic; the message defaults to "Wrong
  /// passcode. Please try again."
  const factory PasscodeCheck.wrong([String? message]) = PasscodeWrong<T>;

  /// Dots clear without a shake; defaults to "Umo needs a connection to check
  /// your passcode…".
  const factory PasscodeCheck.offline([String? message]) = PasscodeOffline<T>;

  /// Dots clear without a shake; defaults to the generic server error.
  const factory PasscodeCheck.failed([String? message]) = PasscodeFailed<T>;

  /// The sheet closes with [PasscodeHandOff.value], without the success
  /// haptic, so the flow around it can open a message sheet in its place
  /// (critic 54: a refused discard, "Can't delete Bar"). Give the sheet a
  /// result type that tells a hand-off from an accepted value, and open the
  /// next sheet from a `runSheetFlow` step.
  const factory PasscodeCheck.handOff(T value) = PasscodeHandOff<T>;
}

final class PasscodeAccepted<T> extends PasscodeCheck<T> {
  const PasscodeAccepted(this.value);

  final T value;
}

final class PasscodeWrong<T> extends PasscodeCheck<T> {
  const PasscodeWrong([this.message]);

  final String? message;
}

final class PasscodeOffline<T> extends PasscodeCheck<T> {
  const PasscodeOffline([this.message]);

  final String? message;
}

final class PasscodeFailed<T> extends PasscodeCheck<T> {
  const PasscodeFailed([this.message]);

  final String? message;
}

final class PasscodeHandOff<T> extends PasscodeCheck<T> {
  const PasscodeHandOff(this.value);

  final T value;
}

/// The one-step keypad sheet: [onSubmit] runs 220 ms after the 4th digit,
/// with the keys off and [busyLabel] ("Checking your passcode") under the
/// dots, and its [PasscodeCheck] decides what happens next. Resolves to the
/// accepted value, or null when cancelled or after "Forgot passcode?" (shown
/// only with [onForgot], called once the sheet has closed). [onCancel] runs
/// once the sheet has closed through Cancel, not a scrim, swipe or Back.
Future<T?> showPasscodeSheet<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required Future<PasscodeCheck<T>> Function(String passcode) onSubmit,
  VoidCallback? onForgot,
  VoidCallback? onCancel,
  String? semanticLabel,
  String? busyLabel,
}) async {
  var forgot = false;
  var cancelled = false;
  final result = await showUmoKeypadSheet<T>(
    context,
    semanticLabel: semanticLabel ?? context.l10n.passcodeConfirmA11y,
    builder: (_) => _PasscodeCheckSheet<T>(
      title: title,
      subtitle: subtitle,
      onSubmit: onSubmit,
      busyLabel: busyLabel,
      onForgot: onForgot == null
          ? null
          : () {
              forgot = true;
            },
      onCancel: onCancel == null
          ? null
          : () {
              cancelled = true;
            },
    ),
  );
  if (forgot) {
    onForgot!();
    return null;
  }
  if (cancelled) {
    onCancel!();
    return null;
  }
  return result;
}

/// The keypad sheet's column (Canvas 2 Change passcode, Canvas 5 confirm):
/// title, subtitle, dots, the error or busy line, the keypad, then "Forgot
/// passcode?" (with [onForgot]) and Cancel, 14 pt apart. Place it in
/// [showUmoKeypadSheet]; the flow around it owns the steps, the error and the
/// busy state.
///
/// A new [title] fades in over 150 ms and is announced with [subtitle].
class PasscodeSheetContent extends StatefulWidget {
  const PasscodeSheetContent({
    super.key,
    required this.title,
    this.subtitle,
    required this.controller,
    required this.onCompleted,
    this.onDigit,
    this.error,
    this.busyLabel,
    this.enabled = true,
    this.onForgot,
    this.onCancel,
  });

  final String title;
  final String? subtitle;
  final PasscodePadController controller;

  /// Runs 220 ms after the 4th digit.
  final ValueChanged<String> onCompleted;

  /// A digit was typed (not a delete): flows clear [error] here.
  final VoidCallback? onDigit;

  /// The red line under the dots. [busyLabel] replaces it while set.
  final String? error;

  /// "Checking your passcode", "Saving your passcode": a spinner row, and the
  /// keys do nothing.
  final String? busyLabel;
  final bool enabled;
  final VoidCallback? onForgot;

  /// Defaults to closing the sheet.
  final VoidCallback? onCancel;

  @override
  State<PasscodeSheetContent> createState() => _PasscodeSheetContentState();
}

class _PasscodeSheetContentState extends State<PasscodeSheetContent> {
  late int _typed = widget.controller.value.length;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onValue);
  }

  @override
  void didUpdateWidget(PasscodeSheetContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onValue);
      widget.controller.addListener(_onValue);
      _typed = widget.controller.value.length;
    }
    if (oldWidget.title != widget.title) {
      SemanticsService.sendAnnouncement(
        View.of(context),
        [widget.title, ?widget.subtitle].join('. '),
        Directionality.of(context),
      );
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onValue);
    super.dispose();
  }

  void _onValue() {
    final length = widget.controller.value.length;
    final typedDigit = length > _typed;
    _typed = length;
    if (typedDigit) widget.onDigit?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = widget.busyLabel;
    // Like Unlock's links: nothing to cancel or reset while a check or save
    // is in flight.
    final idle = busy == null;
    final error = widget.error;
    final status = busy != null
        ? PasscodeStatusLine.busy(busy)
        : error != null
        ? PasscodeStatusLine.error(error)
        : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [
        // The old step's words leave at once; the new ones fade in.
        AnimatedSwitcher(
          duration: UmoMotion.select,
          switchInCurve: UmoMotion.ease,
          layoutBuilder: (current, previous) => current ?? const SizedBox(),
          child: Column(
            key: ValueKey(widget.title),
            mainAxisSize: MainAxisSize.min,
            spacing: 14,
            children: [
              Semantics(
                header: true,
                child: Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: UmoType.keypadTitle,
                ),
              ),
              if (widget.subtitle case final subtitle?)
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: UmoType.metaTabular,
                ),
            ],
          ),
        ),
        PasscodePad(
          style: PasscodePadStyle.inApp,
          controller: widget.controller,
          onCompleted: widget.onCompleted,
          status: status,
          enabled: widget.enabled && idle,
        ),
        // The board's buttons keep the browser's 6 pt side padding, so the
        // two words sit 20 pt apart.
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            if (widget.onForgot != null)
              UmoTextButton(
                label: l10n.unlockForgotPasscode,
                weight: FontWeight.w500,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                onPressed: idle ? widget.onForgot : null,
              ),
            UmoTextButton(
              label: l10n.cancel,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              onPressed: idle
                  ? (widget.onCancel ?? () => Navigator.of(context).maybePop())
                  : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _PasscodeCheckSheet<T> extends StatefulWidget {
  const _PasscodeCheckSheet({
    required this.title,
    required this.subtitle,
    required this.onSubmit,
    required this.busyLabel,
    required this.onForgot,
    required this.onCancel,
  });

  final String title;
  final String? subtitle;
  final Future<PasscodeCheck<T>> Function(String passcode) onSubmit;
  final String? busyLabel;
  final VoidCallback? onForgot;
  final VoidCallback? onCancel;

  @override
  State<_PasscodeCheckSheet<T>> createState() => _PasscodeCheckSheetState<T>();
}

class _PasscodeCheckSheetState<T> extends State<_PasscodeCheckSheet<T>> {
  final _pad = PasscodePadController();
  String? _error;
  bool _busy = false;
  String? _actionLabel;

  void _setActionLabel(String label) {
    if (mounted && _busy) setState(() => _actionLabel = label);
  }

  @override
  void dispose() {
    _pad.dispose();
    super.dispose();
  }

  Future<void> _submit(String passcode) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _actionLabel = null;
      _error = null;
    });
    PasscodeCheck<T> check;
    try {
      check = await runZoned(
        () => widget.onSubmit(passcode),
        zoneValues: {_busyLabelSetter: _setActionLabel},
      );
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'passcode sheet',
        ),
      );
      check = PasscodeFailed<T>();
    }
    if (!mounted) return;
    final l10n = context.l10n;
    switch (check) {
      case PasscodeAccepted(:final value):
        // Keys stay off while the sheet closes.
        UmoHaptic.success.play();
        _close(value);
      case PasscodeHandOff(:final value):
        _close(value);
      case PasscodeWrong(:final message):
        _pad.reject();
        setState(() {
          _busy = false;
          _actionLabel = null;
          _error = message ?? l10n.passcodeWrong;
        });
      case PasscodeOffline(:final message):
        _pad.clear();
        setState(() {
          _busy = false;
          _actionLabel = null;
          _error = message ?? l10n.unlockNoConnectionBody;
        });
      case PasscodeFailed(:final message):
        _pad.clear();
        setState(() {
          _busy = false;
          _actionLabel = null;
          _error = message ?? l10n.errorBody;
        });
    }
  }

  void _close(T value) {
    final route = ModalRoute.of(context);
    if (route == null) return;
    if (route.isCurrent) {
      Navigator.of(context).pop(value);
    } else {
      // Covered (e.g. by "Still there?"): close it underneath.
      route.navigator?.removeRoute(route, value);
    }
  }

  void _forgot() {
    widget.onForgot!();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // The scrim, a swipe and Back can't close it mid-check or mid-action,
    // so a delete never lands unseen.
    return PopScope(
      canPop: !_busy,
      child: PasscodeSheetContent(
        title: widget.title,
        subtitle: widget.subtitle,
        controller: _pad,
        onCompleted: _submit,
        onDigit: () {
          if (_error != null) setState(() => _error = null);
        },
        error: _error,
        busyLabel: _busy
            ? _actionLabel ?? widget.busyLabel ?? context.l10n.unlockChecking
            : null,
        onForgot: widget.onForgot == null ? null : _forgot,
        onCancel: widget.onCancel == null
            ? null
            : () {
                widget.onCancel!();
                Navigator.of(context).pop();
              },
      ),
    );
  }
}

typedef _Read = T Function<T>(ProviderListenable<T> provider);

Future<void> Function(String) _serverVerify(_Read read) => (passcode) async {
  // The id from the cached profile (logged-in-user), not the JWT.
  final userId = read(sessionControllerProvider).profile?.userId;
  if (userId == null || userId.isEmpty) throw const OtherFailure();
  await read(authRepositoryProvider)
      .verifyPasscode(userId: userId, passcode: passcode);
};

/// The server's English "Invalid passcode" becomes the app's own wording;
/// anything else it says is shown as sent.
String? _unknownServerText(String? message) {
  final lower = message?.toLowerCase() ?? '';
  if (lower.contains('invalid passcode') || lower.contains('wrong passcode')) {
    return null;
  }
  return message;
}
