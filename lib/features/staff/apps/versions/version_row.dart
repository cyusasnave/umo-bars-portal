import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/staff/shared/data/device_models.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_dates.dart';

/// "Tue 1/12 · 08:00" (year outside the device's year), never converted.
String versionDate(UmoDateFormat f, DateTime? at) =>
    at == null ? '' : staffDateTime(f, at);

/// "Tue 1/12 · 08:00 → no end".
String versionWhen(AppLocalizations l10n, UmoDateFormat f, VersionRule rule) =>
    l10n.staffVersionWhen(
      versionDate(f, rule.effectiveFrom),
      rule.effectiveTo == null
          ? l10n.staffVersionNoEnd
          : versionDate(f, rule.effectiveTo),
    );

/// 'Min version 2.4.0' or '>=2.2.0 <2.3.0' (rows) / 'Version …' (sheets).
String versionTitle(
  AppLocalizations l10n,
  VersionRule rule, {
  bool sheet = false,
}) => switch (rule.kind) {
  VersionKind.policy => l10n.staffVersionMinVersion(rule.version),
  VersionKind.allowance =>
    sheet ? l10n.staffVersionVersion(rule.version) : rule.version,
};

IconData scopeIcon(String scope) => scope == VersionScope.user
    ? Symbols.person_rounded
    : Symbols.tablet_android_rounded;

/// The Active / Inactive (amber) chip.
StatusChip activeChip(AppLocalizations l10n, bool active) => StatusChip(
  label: active ? l10n.staffVersionActive : l10n.staffVersionInactive,
  tone: active ? ChipTone.success : ChipTone.caution,
);

/// The Mandatory (blue) / Not mandatory (grey) chip.
StatusChip mandatoryChip(AppLocalizations l10n, bool mandatory) => StatusChip(
  label: mandatory ? l10n.staffVersionMandatory : l10n.staffVersionNotMandatory,
  tone: mandatory ? ChipTone.info : ChipTone.muted,
);

/// A version policy or allowance in the Versions card (Canvas 8): the title
/// (tabular, wrapping); for an allowance the scope line ("Device · Counter
/// tablet 2", the raw id until the name is known); the dates line
/// (calendar_today); the status and mandatory chips; the chevron centred.
class VersionRow extends StatelessWidget {
  const VersionRow({
    super.key,
    required this.rule,
    required this.onTap,
    this.scopeLabel,
    this.targetName,
  });

  final VersionRule rule;
  final VoidCallback onTap;

  /// The scope lookup's label ('Device').
  final String? scopeLabel;

  /// The device or user name; null shows the raw id.
  final String? targetName;

  static final _metaStyle = UmoType.hint.copyWith(
    color: UmoColors.tileIcon,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = staffDateFormat(context);
    final when = versionWhen(l10n, f, rule);
    final title = versionTitle(l10n, rule);
    final status = rule.isActive
        ? l10n.staffVersionActiveLower
        : l10n.staffVersionInactiveLower;

    String? scopeLine;
    String label;
    if (rule case final VersionAllowance a) {
      final scope = scopeLabel ?? a.scope;
      final name = targetName ?? a.scopeId;
      scopeLine = l10n.staffVersionScopeTarget(scope, name);
      label = l10n.staffVersionAllowanceRowA11y(
        l10n.staffVersionVersion(a.version),
        scope,
        name,
        status,
        when,
      );
    } else {
      label = l10n.staffVersionRowA11y(title, status, when);
    }
    final mandatory = rule.mandatory
        ? l10n.staffVersionMandatory
        : l10n.staffVersionNotMandatory;

    Widget meta(IconData icon, String text) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1.5),
          child: Icon(icon, size: 16, color: UmoColors.textTertiary),
        ),
        Expanded(child: Text(text, style: _metaStyle)),
      ],
    );

    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: '$label, $mandatory',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
        child: Row(
          spacing: 10,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    title,
                    style: UmoType.bodyStrong.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (rule case final VersionAllowance a)
                    meta(scopeIcon(a.scope), scopeLine!),
                  meta(Symbols.calendar_today_rounded, when),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        activeChip(l10n, rule.isActive),
                        mandatoryChip(l10n, rule.mandatory),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const UmoChevron(),
          ],
        ),
      ),
    );
  }
}
