import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/controls/checkbox.dart';

/// The ringed tick card of a sheet (Canvas 7 ".bizc", Manage business
/// access): radius 16, white with a 1 pt #E4E4E7 inner ring, padding 12 14,
/// the [UmoCheckbox] 12 pt before the 17/22 500 [title] (wraps, never
/// truncated) and its 13/18 #52525B [subtitle]. Checked: #EFF6FF with a
/// 1.5 pt #2563EB inner edge. Colours change in 150 ms and the subtitle
/// cross-fades.
///
/// [fixed] is a checked card that can't be changed ("Has access"): it keeps
/// the checked look, ignores taps and plays no haptic, and reads "checked,
/// dimmed". While not [enabled] (a save running) taps are ignored too. One
/// checkbox for screen readers: "title, subtitle".
class AccessCard extends StatelessWidget {
  const AccessCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.checked,
    required this.onChanged,
    this.fixed = false,
    this.enabled = true,
  });

  final String title;
  final String subtitle;
  final bool checked;
  final bool fixed;
  final bool enabled;
  final ValueChanged<bool>? onChanged;

  static const _radius = 16.0;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    final duration = reduced ? Duration.zero : UmoMotion.select;
    final on = checked || fixed;
    final changed = onChanged;
    final tappable = !fixed && enabled && changed != null;

    void toggle() {
      UmoHaptic.selection.play();
      changed!(!checked);
    }

    return Semantics(
      container: true,
      checked: on,
      enabled: !fixed && enabled,
      label: '$title, $subtitle',
      onTap: tappable ? toggle : null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: tappable ? toggle : null,
        child: AnimatedContainer(
          duration: duration,
          curve: UmoMotion.ease,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: on ? UmoColors.primarySubtle : UmoColors.surface,
            borderRadius: BorderRadius.circular(_radius),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(
              color: on ? UmoColors.primary : UmoColors.hairline,
              width: on ? 1.5 : 1,
            ),
          ),
          child: Row(
            spacing: 12,
            children: [
              UmoCheckbox(value: on),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 2,
                  children: [
                    Text(title, style: UmoType.bodyStrong),
                    AnimatedSwitcher(
                      duration: duration,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: AlignmentDirectional.centerStart,
                        children: [...previous, ?current],
                      ),
                      child: Text(
                        subtitle,
                        key: ValueKey(subtitle),
                        style: UmoType.alertBody,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
