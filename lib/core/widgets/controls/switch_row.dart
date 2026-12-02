import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// The switch (.tgl), drawn the same on iOS and Android: a 51 × 31 track,
/// #E4E4E7 off and #2563EB on, with the 27 pt white knob and its two soft
/// shadows sliding 20 pt in 200 ms (Reduce Motion: the colour changes, the
/// knob jumps). Switches live in rows ([SwitchRow]) and take effect at once.
class UmoSwitch extends StatelessWidget {
  const UmoSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;

  /// Null shows it inactive.
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  static const _knobShadow = [
    BoxShadow(color: Color(0x2609090B), offset: Offset(0, 3), blurRadius: 8),
    BoxShadow(color: Color(0x2909090B), offset: Offset(0, 1), blurRadius: 1),
  ];

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    final onChanged = this.onChanged;
    final track = AnimatedContainer(
      duration: UmoMotion.expand,
      curve: Curves.ease,
      width: 51,
      height: 31,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: value ? UmoColors.primary : UmoColors.hairline,
        borderRadius: BorderRadius.circular(16),
      ),
      child: AnimatedAlign(
        duration: reduced ? Duration.zero : UmoMotion.expand,
        curve: UmoMotion.ease,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 27,
          height: 27,
          decoration: const BoxDecoration(
            color: UmoColors.surface,
            shape: BoxShape.circle,
            boxShadow: _knobShadow,
          ),
        ),
      ),
    );
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: semanticLabel,
      onTap: onChanged == null ? null : () => _toggle(onChanged),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => _toggle(onChanged),
        child: Opacity(opacity: onChanged == null ? 0.5 : 1, child: track),
      ),
    );
  }

  void _toggle(ValueChanged<bool> onChanged) {
    UmoHaptic.selection.play();
    onChanged(!value);
  }
}

/// A row holding a switch (.trow: min 60, padding 8 12 8 16, gap 12, 17/22):
/// the [title] (and 14/19 #52525B [subtitle]) and the [UmoSwitch]; the whole
/// row toggles and reads as one switch. In a white card unless [card] is
/// false (rows already inside a card).
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.card = true,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool card;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    void toggle() {
      UmoHaptic.selection.play();
      onChanged!(!value);
    }

    final row = Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: [title, ?subtitle].join(', '),
      onTap: onChanged == null ? null : toggle,
      excludeSemantics: true,
      child: Pressable(
        onTap: onChanged == null ? null : toggle,
        scale: 1,
        pressedColor: UmoColors.surfacePressed,
        button: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 2,
                    children: [
                      Text(title, style: UmoType.body),
                      if (subtitle case final subtitle?)
                        Text(subtitle, style: UmoType.hint),
                    ],
                  ),
                ),
                IgnorePointer(
                  child: UmoSwitch(value: value, onChanged: onChanged),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return card ? UmoCard(child: row) : row;
  }
}
