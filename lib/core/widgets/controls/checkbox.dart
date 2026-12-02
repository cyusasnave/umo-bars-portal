import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';

/// The 24 pt checkbox (.ckb): radius 7 with a 2 pt [UmoColors.controlBorder]
/// ring, or #2563EB with the white 18 pt check once [value]; 150 ms.
/// Decorative: the row or card holding it carries the checkbox semantics.
class UmoCheckbox extends StatelessWidget {
  const UmoCheckbox({super.key, required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) {
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.select;
    return AnimatedContainer(
      duration: duration,
      curve: UmoMotion.ease,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: value ? UmoColors.primary : const Color(0x00FFFFFF),
        borderRadius: BorderRadius.circular(7),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: value ? const Color(0x00FFFFFF) : UmoColors.controlBorder,
          width: 2,
        ),
      ),
      child: AnimatedOpacity(
        duration: duration,
        opacity: value ? 1 : 0,
        child: const Icon(
          Symbols.check_rounded,
          size: 18,
          color: UmoColors.onPrimary,
        ),
      ),
    );
  }
}

/// A card that is ticked to take part (the new return's purchased items):
/// white card, padding 12 12 12 14, the [UmoCheckbox] 12 pt before the
/// 17/22 600 [title] and its 14/19 #52525B tabular [lines] ("Purchased 48 ·
/// Returned 0 · Available 48", "Unit price RWF 1,050"); [expanded] (the
/// return-quantity row) shows under a hairline, 10 pt below, while
/// [checked]. Not [enabled]: half opacity and no taps. One checkbox for
/// screen readers.
class CheckCard extends StatelessWidget {
  const CheckCard({
    super.key,
    required this.checked,
    required this.title,
    required this.onChanged,
    this.lines = const [],
    this.enabled = true,
    this.expanded,
  });

  final bool checked;
  final String title;
  final List<String> lines;
  final bool enabled;
  final Widget? expanded;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    void toggle() {
      UmoHaptic.selection.play();
      onChanged(!checked);
    }

    final head = Semantics(
      checked: checked,
      enabled: enabled,
      label: [title, ...lines].join(', '),
      onTap: enabled ? toggle : null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? toggle : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            UmoCheckbox(value: checked),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  Text(title, style: UmoType.bodySemibold),
                  for (final line in lines)
                    Text(
                      line,
                      style: UmoType.hint.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final extra = expanded;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: UmoCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: AnimatedSize(
          duration: reduced ? Duration.zero : UmoMotion.expand,
          curve: UmoMotion.ease,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              head,
              if (checked && extra != null) ...[
                const SizedBox(height: 10),
                const ColoredBox(
                  color: UmoColors.hairline,
                  child: SizedBox(height: 1),
                ),
                Padding(padding: const EdgeInsets.only(top: 10), child: extra),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
