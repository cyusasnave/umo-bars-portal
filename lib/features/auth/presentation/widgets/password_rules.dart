import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/guidance_line.dart';

/// Client rules for every new password (DESIGN rule 13). The server's
/// PASSWORD_REGEX is checked on save and its message shown under the field.
abstract final class PasswordRules {
  static const minLength = 8;

  /// Sign in only needs this many before the button lights up.
  static const signInMinLength = 4;

  static bool longEnough(String password) => password.length >= minLength;

  static bool match(String password, String confirmation) =>
      password.isNotEmpty && password == confirmation;

  static bool canSave(String password, String confirmation) =>
      longEnough(password) && match(password, confirmation);

  /// "Type it again" turns red only once it has text, doesn't match and has
  /// lost focus.
  static bool confirmationInError(
    String password,
    String confirmation, {
    required bool confirmationFocused,
  }) =>
      confirmation.isNotEmpty &&
      confirmation != password &&
      !confirmationFocused;
}

/// The live rule rows under the two password fields.
class PasswordRulesList extends StatelessWidget {
  const PasswordRulesList({
    super.key,
    required this.password,
    required this.confirmation,
    this.showLength = true,
  });

  final String password;
  final String confirmation;
  final bool showLength;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Each row announces its own change; no live region, so opening the
    // form stays silent.
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (showLength)
            GuidanceLine.rule(
              l10n.authPasswordRuleLength(PasswordRules.minLength),
              met: PasswordRules.longEnough(password),
            ),
          GuidanceLine.rule(
            l10n.authPasswordRuleMatch,
            met: PasswordRules.match(password, confirmation),
          ),
        ],
      ),
    );
  }
}
