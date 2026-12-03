import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';

/// How a [runWithPasscode] ended (null: cancelled, nothing ran).
sealed class PasscodeRun<R> {
  const PasscodeRun();
}

/// The server confirmed the action; [value] is what it answered.
final class PasscodeRunDone<R> extends PasscodeRun<R> {
  const PasscodeRunDone(this.value);

  final R value;
}

/// The record was already gone (404): the sheet showed [goneMessage] and
/// was closed. Drop the record from the screen.
final class PasscodeRunGone<R> extends PasscodeRun<R> {
  const PasscodeRunGone();
}

/// A destructive or permission-changing action behind the passcode (Canvas
/// 8: delete a plan, an application, a version, a resource; activate or
/// deactivate a version; switch a policy type; remove a permission type).
///
/// The keypad sheet shows [title] ("Delete Starter?") and [message] ("This
/// can’t be undone. Enter your passcode."). Once the passcode is right,
/// [action] runs in the same sheet under [busyLabel] ("Deleting"). A wrong
/// passcode shakes (no shake with Reduce Motion) and stays; no connection
/// shows [offlineMessage] ("No internet connection. Nothing was deleted.");
/// a 404 shows [goneMessage] and the run ends as [PasscodeRunGone] once the
/// sheet is closed; any other refusal shows [errorText] of the error under
/// the dots (null: the server's own 4xx words, else the generic line).
///
/// The answer decides even when something else closes the sheet while the
/// request is out, so a deleted record never stays on screen. [onForgot]
/// adds "Forgot passcode?" (called once the sheet has closed).
///
/// ```dart
/// final run = await runWithPasscode<void>(
///   context,
///   ref,
///   title: l10n.deleteNameTitle(plan.name),
///   message: l10n.staffPasscodeCantUndo,
///   busyLabel: l10n.deleting,
///   offlineMessage: l10n.staffOfflineNothingDeleted,
///   goneMessage: l10n.staffPlanGone,
///   errorText: (e) => staffErrorText(l10n, e),
///   action: () => repository.deletePlan(plan.id),
/// );
/// ```
Future<PasscodeRun<R>?> runWithPasscode<R>(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String message,
  required String busyLabel,
  required Future<R> Function() action,
  required String offlineMessage,
  String? goneMessage,
  String? Function(Object error)? errorText,
  VoidCallback? onForgot,
}) async {
  var gone = false;
  Future<PasscodeCheck<PasscodeRun<R>>>? pending;
  final result = await showPasscodeSheet<PasscodeRun<R>>(
    context,
    title: title,
    subtitle: message,
    onForgot: onForgot,
    onSubmit: (passcode) => pending = verifyPasscodeThen<PasscodeRun<R>>(
      ref,
      passcode,
      busyLabel: busyLabel,
      () async {
        try {
          return PasscodeCheck.accepted(PasscodeRunDone(await action()));
        } catch (error) {
          if (isOfflineError(error)) {
            return PasscodeCheck.offline(offlineMessage);
          }
          if (error is NotFoundException && goneMessage != null) {
            gone = true;
            return PasscodeCheck.failed(goneMessage);
          }
          return PasscodeCheck.failed(
            errorText != null ? errorText(error) : _serverText(error),
          );
        }
      },
    ),
  );
  if (result != null) return result;
  if (pending case final check?) {
    try {
      if (await check case PasscodeAccepted(:final value)) return value;
    } catch (_) {
      // The sheet reported the failed check; nothing ran.
    }
  }
  return gone ? PasscodeRunGone<R>() : null;
}

/// A 4xx refusal's own words; null (the generic line) for anything else.
String? _serverText(Object error) => switch (error) {
  BadRequestException(:final message) ||
  ForbiddenException(:final message) ||
  ConflictException(:final message) ||
  ValidationException(
    :final message,
  ) when (message ?? '').trim().isNotEmpty => message!.trim(),
  _ => null,
};
