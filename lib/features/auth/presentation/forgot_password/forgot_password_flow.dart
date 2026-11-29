import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

// Placeholder until the flow agent builds this screen.
class ForgotPasswordFlow extends StatelessWidget {
  const ForgotPasswordFlow({super.key, this.initialPhone});

  /// Prefills step 1 when opened from Sign in.
  final String? initialPhone;

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'ForgotPasswordFlow',
      children: [Text(context.l10n.screenComingSoon, style: AuthType.subtitle)],
    );
  }
}
