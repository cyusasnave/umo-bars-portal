import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_controller.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_style.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

/// Step 3 of 5: every business added in this setup, plus "Add another".
List<Widget> setupListStep(
  BuildContext context, {
  required SetupState state,
  required SetupController ctrl,
}) {
  final l10n = context.l10n;
  // Rows go inert while "Choose a plan" saves, so the save can't land mid-edit.
  final saving = state.saving;
  return [
    AuthIntro(title: l10n.setupListTitle, subtitle: l10n.setupListSubtitle),
    SetupCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < state.count; i++)
            _BusinessRow(
              entry: state.businesses[i],
              onTap: saving ? null : () => ctrl.editBusiness(i),
            ),
          Pressable(
            onTap: saving ? null : ctrl.addBusiness,
            scale: 1,
            pressedColor: SetupColors.pressed,
            haptic: UmoHaptic.light,
            semanticLabel: l10n.setupAddAnotherBusiness,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 72),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  spacing: 12,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AuthColors.selectedRow,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Symbols.add_rounded,
                        size: 24,
                        color: AuthColors.link,
                      ),
                    ),
                    Expanded(
                      child: ExcludeSemantics(
                        child: Text(
                          l10n.setupAddAnotherBusiness,
                          style: setupText(
                            17,
                            22,
                            weight: FontWeight.w600,
                            color: AuthColors.link,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        l10n.setupListFooter,
        style: setupText(15, 20, color: AuthColors.textSecondary),
      ),
    ),
  ];
}

class _BusinessRow extends StatelessWidget {
  const _BusinessRow({required this.entry, required this.onTap});

  final SetupEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = entry.data;
    final name = data.name.trim();
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: SetupColors.pressed,
      haptic: UmoHaptic.light,
      semanticLabel: l10n.setupListEditA11y(name),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: SetupColors.hairline)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 76),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              spacing: 12,
              children: [
                SetupBusinessTile(entry: entry),
                Expanded(
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          name,
                          style: setupText(17, 22, weight: FontWeight.w600),
                        ),
                        Text(
                          l10n.setupListMeta(
                            data.registrationNumber.trim(),
                            data.address.trim(),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: setupText(
                            15,
                            20,
                            color: AuthColors.textSecondary,
                            tabular: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Icon(
                  Symbols.chevron_right_rounded,
                  size: 24,
                  color: AuthColors.fieldBorder,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 48 pt list tile: the logo, or initials (gold on navy when a logo is set
/// but its image can't be shown).
class SetupBusinessTile extends StatelessWidget {
  const SetupBusinessTile({super.key, required this.entry});

  final SetupEntry entry;

  @override
  Widget build(BuildContext context) {
    final initials = setupInitials(entry.data.name);
    final hasLogo = entry.hasLogo;
    Widget initialsTile() => Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: hasLogo ? SetupColors.logoFill : SetupColors.hairline,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        initials.isEmpty ? '?' : initials,
        style: setupText(
          17,
          22,
          weight: FontWeight.w800,
          em: -0.02,
          color: hasLogo ? AuthColors.brandGold : AuthColors.textSecondary,
        ),
      ),
    );

    if (!hasLogo) return initialsTile();
    final preview = entry.preview;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox.square(
        dimension: 48,
        child: preview != null
            ? Image.memory(preview, fit: BoxFit.cover, gaplessPlayback: true)
            : Image.network(
                entry.data.logo!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => initialsTile(),
              ),
      ),
    );
  }
}

/// "Removed Kigali Heights Lounge" with Undo, for 5 s after a removal.
class SetupRemovedToast extends StatelessWidget {
  const SetupRemovedToast({
    super.key,
    required this.name,
    required this.onUndo,
  });

  final String name;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 250),
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.fromLTRB(16, 0, 4, 0),
          decoration: BoxDecoration(
            color: SetupColors.dark,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: SetupColors.toastShadow,
                offset: Offset(0, 8),
                blurRadius: 24,
              ),
            ],
          ),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    l10n.setupRemoved(name),
                    style: setupText(15, 20, color: Colors.white),
                  ),
                ),
              ),
              Pressable(
                onTap: onUndo,
                haptic: UmoHaptic.selection,
                semanticLabel: l10n.setupUndo,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 48,
                    minWidth: 48,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Center(
                      widthFactor: 1,
                      child: ExcludeSemantics(
                        child: Text(
                          l10n.setupUndo,
                          style: setupText(
                            15,
                            20,
                            weight: FontWeight.w600,
                            color: SetupColors.undo,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
