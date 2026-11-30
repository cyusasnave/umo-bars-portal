import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/presentation/sign_in/status_views.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/guidance_line.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/masked_phone.dart';

/// Signed in, but the account has no business and may not create one
/// (DESIGN rule 5). "Check again" reloads the configuration in place.
class NoBusinessScreen extends ConsumerStatefulWidget {
  const NoBusinessScreen({super.key});

  @override
  ConsumerState<NoBusinessScreen> createState() => _NoBusinessScreenState();
}

class _NoBusinessScreenState extends ConsumerState<NoBusinessScreen> {
  bool _checking = false;
  bool _stillNone = false;
  String? _error;

  Future<void> _checkAgain() async {
    if (_checking) return;
    final l10n = context.l10n;
    setState(() {
      _checking = true;
      _stillNone = false;
      _error = null;
    });
    try {
      final stage = await ref
          .read(sessionControllerProvider.notifier)
          .recheckConfig();
      if (!mounted) return;
      setState(() {
        _checking = false;
        _stillNone = stage == SessionStage.noBusiness;
      });
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _error = failure is NetworkFailure
            ? l10n.noBusinessOffline
            : failure.message ?? l10n.errorBody;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(sessionControllerProvider);
    final phone = displayPhone(session.profile?.phone ?? '');
    final userName = session.user?.displayName ?? '';
    final name = userName.isNotEmpty
        ? userName
        : (session.profile?.fullName ?? '').trim();
    final tabular = const [FontFeature.tabularFigures()];

    return AuthStateLayout(
      icon: Symbols.storefront_rounded,
      title: l10n.noBusinessTitle,
      body: l10n.noBusinessBody(phone),
      actions: [
        AuthButton(
          label: l10n.noBusinessCheckAgain,
          loadingLabel: l10n.noBusinessChecking,
          loading: _checking,
          onPressed: _checkAgain,
        ),
        AuthTextButton(
          label: l10n.authSignOut,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          onPressed: () =>
              ref.read(sessionControllerProvider.notifier).signOut(),
        ),
      ],
      children: [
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
                l10n.noBusinessSignedInAs(name.isNotEmpty ? name : phone),
                style: AuthType.status.copyWith(
                  color: AuthColors.text,
                  fontWeight: FontWeight.w600,
                  fontFeatures: name.isEmpty ? tabular : null,
                ),
              ),
              if (name.isNotEmpty && phone.isNotEmpty)
                Text(
                  phone,
                  style: AuthType.status.copyWith(fontFeatures: tabular),
                ),
            ],
          ),
        ),
        if (_error != null)
          GuidanceLine.error(_error!)
        else if (_stillNone)
          GuidanceLine(
            l10n.noBusinessStillNone,
            icon: Symbols.info_rounded,
            liveRegion: true,
          ),
      ],
    );
  }
}
