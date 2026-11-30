import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/jwt_claims.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/session/user_config.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/avatar.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/masked_phone.dart';

/// `authorities[0]` of the access token, for the role words under the name.
final settingsAuthorityProvider = FutureProvider.autoDispose<String?>((
  ref,
) async {
  ref.watch(sessionControllerProvider.select((s) => s.user?.id));
  final token = await ref.read(tokenStoreProvider).readAccessToken();
  final authorities = JwtClaims.parse(token)?.authorities ?? const <String>[];
  return authorities.isEmpty ? null : authorities.first;
});

/// The role in words: known authorities get app strings; anything else is
/// the portal's rule (`_` → space) in sentence case. Without an authority the
/// configuration flags decide.
String? settingsRoleWords(
  AppLocalizations l10n, {
  String? authority,
  UserConfig? config,
}) {
  final words = (authority ?? '')
      .trim()
      .replaceFirst(RegExp('^role_', caseSensitive: false), '')
      .replaceAll(RegExp(r'[_\s-]+'), ' ')
      .trim()
      .toLowerCase();
  if (words.isNotEmpty) {
    return switch (words) {
      'business owner' || 'owner' => l10n.roleBusinessOwner,
      'manager' => l10n.roleManager,
      'cashier' => l10n.roleCashier,
      'super administrator' || 'super admin' => l10n.roleSuperAdministrator,
      'support staff' => l10n.roleSupportStaff,
      _ => '${words[0].toUpperCase()}${words.substring(1)}',
    };
  }
  if (config == null) return null;
  if (config.superAdministrator) return l10n.roleSuperAdministrator;
  if (config.supportStaff) return l10n.roleSupportStaff;
  if (config.businessOwner) return l10n.roleBusinessOwner;
  if (config.cashier) return l10n.roleCashier;
  return null;
}

/// Initials, name and "{role} · {phone}" under the Settings title.
class SettingsProfileHeader extends ConsumerWidget {
  const SettingsProfileHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(sessionControllerProvider);
    final userName = session.user?.displayName.trim() ?? '';
    final name = userName.isNotEmpty
        ? userName
        : (session.profile?.fullName ?? '');
    final role = settingsRoleWords(
      l10n,
      authority: ref.watch(settingsAuthorityProvider).value,
      config: session.config,
    );
    final stored = session.profile?.phone.trim() ?? '';
    final phone = stored.isEmpty ? null : displayPhone(stored);
    final line = role != null && phone != null
        ? l10n.settingsRoleLine(role, phone)
        : (role ?? phone);

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
      child: Row(
        spacing: 14,
        children: [
          InitialsAvatar.forName(name, size: 56, tone: AvatarTone.profile),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(name, style: UmoType.cardTitle),
                if (line != null) Text(line, style: UmoType.metaTabular),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A sentence-case header with its card 8 pt below ("Business", "Security").
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UmoSpace.headerToCard,
      children: [
        UmoSectionHeader(title),
        UmoGroupedCard(children: children),
      ],
    );
  }
}

/// The active business: navy tile, name, then [meta] ("Active · 3
/// businesses", "Your business") or a one-line skeleton while [loading].
/// With [onTap] it reads as one button ending in "Switch" and a chevron;
/// without, it is static text.
class SettingsBusinessRow extends StatelessWidget {
  const SettingsBusinessRow({
    super.key,
    required this.name,
    this.meta,
    this.loading = false,
    this.onTap,
  });

  final String name;
  final String? meta;
  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final action = onTap == null ? null : context.l10n.settingsSwitch;
    // At the accessibility sizes "Switch" moves under the meta line so the
    // name and the count wrap by words, never mid-word.
    final stacked = action != null && umoLargeText(context);
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        child: Row(
          spacing: 12,
          children: [
            InitialsAvatar.forName(name, tone: AvatarTone.business),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(name, style: UmoType.bodySemibold),
                  if (loading)
                    const SizedBox(
                      height: 20,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Skeleton(width: 120, height: 14),
                      ),
                    )
                  else if (meta != null)
                    Text(meta!, style: UmoType.metaTabular),
                  if (stacked) Text(action, style: UmoType.rowAction),
                ],
              ),
            ),
            if (action != null && !stacked)
              Text(action, style: UmoType.rowAction),
            if (action != null) const UmoChevron(),
          ],
        ),
      ),
    );
    final label = [name, if (!loading) ?meta, ?action].join(', ');
    if (onTap == null) {
      return Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: row,
      );
    }
    return Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        scale: 1,
        pressedColor: UmoColors.surfacePressed,
        child: row,
      ),
    );
  }
}

/// The red "Sign out" text button at the end of Settings: 48 pt tall, not in
/// a card; pressing only dims it.
class SettingsSignOutButton extends StatefulWidget {
  const SettingsSignOutButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<SettingsSignOutButton> createState() => _SettingsSignOutButtonState();
}

class _SettingsSignOutButtonState extends State<SettingsSignOutButton> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.authSignOut;
    final style = UmoType.bodyStrong.copyWith(color: UmoColors.danger);
    return Center(
      child: Semantics(
        container: true,
        button: true,
        label: label,
        onTap: widget.onTap,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _set(true),
          onTapUp: (_) => _set(false),
          onTapCancel: () => _set(false),
          onTap: widget.onTap,
          child: AnimatedOpacity(
            opacity: _down ? 0.55 : 1,
            duration: _down ? UmoMotion.press : UmoMotion.select,
            curve: UmoMotion.ease,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    const Icon(
                      Symbols.logout_rounded,
                      size: 22,
                      color: UmoColors.danger,
                    ),
                    Flexible(child: Text(label, style: style)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
