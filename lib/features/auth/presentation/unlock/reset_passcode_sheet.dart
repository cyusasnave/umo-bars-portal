import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_repository.dart';
import 'package:umo_bars_portal/features/auth/presentation/unlock/unlock_widgets.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_sheet.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/guidance_line.dart';

/// [sessionEnded]: the refresh was refused, the session signed out and the
/// router is on its way to Sign in; there is nothing left to show.
typedef PasscodeResetStart = ({bool sessionEnded, AuthFailure? failure});

/// DESIGN rule 9: refresh if needed, then
/// `POST /auth/passcode/initiate-reset/{userId}`. Also the OTP step's resend.
Future<PasscodeResetStart> startPasscodeReset(WidgetRef ref) async {
  final session = ref.read(sessionControllerProvider.notifier);
  final repository = ref.read(authRepositoryProvider);
  final userId = ref.read(sessionControllerProvider).profile?.userId;
  try {
    if (!await session.ensureFreshToken()) {
      return (sessionEnded: true, failure: null);
    }
    if (userId == null || userId.isEmpty) {
      return (sessionEnded: false, failure: const OtherFailure());
    }
    await repository.initiatePasscodeReset(userId);
    return (sessionEnded: false, failure: null);
  } catch (error) {
    return (sessionEnded: false, failure: classifyAuthError(error));
  }
}

/// "Reset your passcode?" over Unlock. Pops true once the code is sent.
class ResetPasscodeSheet extends ConsumerStatefulWidget {
  const ResetPasscodeSheet({super.key, required this.maskedPhone});

  final String maskedPhone;

  @override
  ConsumerState<ResetPasscodeSheet> createState() => _ResetPasscodeSheetState();
}

class _ResetPasscodeSheetState extends ConsumerState<ResetPasscodeSheet> {
  bool _sending = false;
  AuthFailure? _failure;

  Future<void> _send() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _failure = null;
    });
    final route = ModalRoute.of(context);
    final result = await startPasscodeReset(ref);
    if (!mounted) return;
    if (result.sessionEnded || result.failure == null) {
      // Cancel, the scrim or Back may have closed the sheet meanwhile; a
      // second pop would close Unlock underneath.
      final navigator = route?.navigator;
      if (route == null || navigator == null || !route.isActive) return;
      final sent = !result.sessionEnded;
      if (route.isCurrent) {
        navigator.pop(sent);
      } else {
        // "Still there?" opened on top while the code was being sent.
        navigator.removeRoute(route, sent);
      }
      return;
    }
    setState(() {
      _sending = false;
      _failure = result.failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = _failure;
    return AuthSheet(
      title: l10n.unlockResetSheetTitle,
      semanticLabel: l10n.unlockResetSheetLabel,
      body: l10n.unlockResetSheetBody(widget.maskedPhone),
      actions: [
        if (failure is NetworkFailure)
          SheetNotice(
            lead: l10n.authNoConnectionLead,
            body: l10n.unlockSendNoConnectionBody,
          )
        else if (failure != null)
          GuidanceLine.error(failure.message ?? l10n.errorBody),
        AuthButton(
          label: l10n.unlockSendCode,
          loading: _sending,
          onPressed: _send,
        ),
        AuthTextButton(
          label: l10n.cancel,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
