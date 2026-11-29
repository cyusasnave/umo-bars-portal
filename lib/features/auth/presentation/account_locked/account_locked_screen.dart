import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

// Placeholder until the flow agent builds this screen.
class AccountLockedScreen extends StatelessWidget {
  const AccountLockedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'AccountLockedScreen',
      children: [Text(context.l10n.screenComingSoon, style: AuthType.subtitle)],
    );
  }
}
