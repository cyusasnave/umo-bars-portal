import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';

/// Role permissions' card (".orow" rows, full-width hairlines). Rows that
/// arrive or leave after a change fade and collapse in 200 ms (Reduce
/// Motion: they swap).
class RolesCard extends StatelessWidget {
  const RolesCard({super.key, required this.roles, required this.onOpen});

  final List<AdminRole> roles;
  final ValueChanged<AdminRole> onOpen;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    return UmoCard(
      child: AnimatedSize(
        duration: reduced ? Duration.zero : UmoMotion.expand,
        curve: UmoMotion.ease,
        alignment: Alignment.topCenter,
        child: DividedRows(
          children: [
            for (final role in roles)
              RoleRow(
                key: ValueKey(role.id),
                role: role,
                onTap: () => onOpen(role),
              ),
          ],
        ),
      ),
    );
  }
}

/// One role: the name (17/22 500) over its full description (15/20
/// #52525B), both wrapping, then the chevron. A role without a description
/// shows its name alone.
class RoleRow extends StatelessWidget {
  const RoleRow({super.key, required this.role, required this.onTap});

  final AdminRole role;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final description = role.description;
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: description == null
          ? role.name
          : l10n.roleRowA11y(role.name, description),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
          child: Row(
            spacing: 10,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(role.name, style: UmoType.bodyStrong),
                    if (description != null)
                      Text(description, style: UmoType.meta),
                  ],
                ),
              ),
              const UmoChevron(),
            ],
          ),
        ),
      ),
    );
  }
}
