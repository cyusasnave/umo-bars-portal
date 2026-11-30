import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_repository.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/guidance_line.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/masked_phone.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/otp_step.dart';

enum _Step { panel, code }

/// "Your account is locked" (DESIGN rule 10): send-otp → code →
/// validate-otp → unlock-account → toast → Sign in with the phone kept.
class AccountLockedScreen extends ConsumerStatefulWidget {
  const AccountLockedScreen({super.key});

  @override
  ConsumerState<AccountLockedScreen> createState() =>
      _AccountLockedScreenState();
}

class _AccountLockedScreenState extends ConsumerState<AccountLockedScreen> {
  late final String _phone =
      ref.read(sessionControllerProvider).profile?.phone.trim() ?? '';

  var _step = _Step.panel;
  bool _sending = false;
  bool _leaving = false;
  AuthFailure? _failure;
  int _codeRound = 0;

  /// Back, "Back to sign in" and a successful unlock all end here.
  Future<void> _leave() async {
    if (_leaving) return;
    setState(() => _leaving = true);
    final session = ref.read(sessionControllerProvider.notifier);
    final router = ref.read(appRouterProvider);
    await session.signOut();
    // Account locked is also a signed-out route, so the redirect won't move.
    router.go(Routes.signIn);
  }

  Future<void> _send() async {
    if (_sending || _phone.isEmpty) return;
    final repository = ref.read(authRepositoryProvider);
    setState(() {
      _sending = true;
      _failure = null;
    });
    AuthFailure? failure;
    try {
      await repository.sendOtp(_phone);
    } on AuthFailure catch (error) {
      failure = error;
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _failure = failure;
      if (failure == null) {
        _codeRound++;
        _step = _Step.code;
      }
    });
  }

  Future<AuthFailure?> _resend() async {
    try {
      await ref.read(authRepositoryProvider).sendOtp(_phone);
      return null;
    } on AuthFailure catch (failure) {
      return failure;
    }
  }

  Future<AuthFailure?> _unlock(String code) async {
    final l10n = context.l10n;
    final repository = ref.read(authRepositoryProvider);
    final round = _codeRound;
    try {
      await repository.validateOtp(code);
      await repository.unlockAccount(code);
    } on AuthFailure catch (failure) {
      if (failure is CodeWrongFailure ||
          failure is CodeExpiredFailure ||
          failure is NetworkFailure) {
        return failure;
      }
      // The server refused the unlock (e.g. the business locked the
      // account): back to the panel with its message.
      if (mounted && round == _codeRound) {
        setState(() {
          _failure = failure;
          _step = _Step.panel;
        });
      }
      return null;
    }
    // Unlocked on the server, so leave even if Back was tapped meanwhile.
    if (!mounted) return null;
    UmoHaptic.success.play();
    showUmoToast(context, l10n.authAccountUnlocked, aboveTabBar: false);
    await _leave();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return switch (_step) {
      _Step.panel => _buildPanel(context),
      _Step.code => _buildCode(context),
    };
  }

  Widget _buildPanel(BuildContext context) {
    final l10n = context.l10n;
    final failure = _failure;
    final offline = failure is NetworkFailure;
    final phone = _phone.isEmpty
        ? l10n.accountLockedYourPhone
        : maskPhone(_phone);

    return AuthScaffold(
      onBack: _leave,
      backLabel: l10n.authBackToSignIn,
      stepKey: _Step.panel,
      banner: offline
          ? AuthBanner(
              icon: Symbols.wifi_off_rounded,
              lead: l10n.authNoConnectionLead,
              body: l10n.accountLockedNoConnectionBody,
            )
          : null,
      cta: AuthButton(
        label: l10n.accountLockedSendCode,
        loading: _sending,
        onPressed: _phone.isEmpty || _leaving ? null : _send,
      ),
      secondaryCta: AuthTextButton(
        label: l10n.authBackToSignIn,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        onPressed: _sending || _leaving ? null : _leave,
      ),
      children: [
        const Padding(
          // The canvas starts this screen 8 pt lower than the form screens.
          padding: EdgeInsets.only(top: 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ExcludeSemantics(
              child: Icon(
                Symbols.lock_rounded,
                size: 40,
                color: AuthColors.warningIcon,
              ),
            ),
          ),
        ),
        Semantics(
          header: true,
          child: Text(
            l10n.accountLockedTitle,
            style: AuthType.title,
            textScaler: AuthType.titleScaler(context),
          ),
        ),
        Text(
          l10n.accountLockedBody(phone),
          style: AuthType.body.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AuthColors.onPrimary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                l10n.accountLockedCardTitle,
                style: AuthType.status.copyWith(
                  color: AuthColors.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(l10n.accountLockedCardBody, style: AuthType.status),
            ],
          ),
        ),
        if (failure != null && !offline)
          GuidanceLine.error(failure.message ?? l10n.errorBody),
      ],
    );
  }

  Widget _buildCode(BuildContext context) {
    final l10n = context.l10n;
    final masked = maskPhone(_phone);
    return AuthScaffold(
      onBack: () => setState(() {
        _codeRound++;
        _step = _Step.panel;
      }),
      stepKey: _Step.code,
      title: l10n.authCheckMessagesTitle,
      subtitle: l10n.accountLockedCodeSubtitle(masked),
      contentGap: 20,
      children: [
        OtpStep(
          key: ValueKey(_codeRound),
          maskedPhone: masked,
          onSubmit: _unlock,
          onResend: _resend,
        ),
      ],
    );
  }
}
