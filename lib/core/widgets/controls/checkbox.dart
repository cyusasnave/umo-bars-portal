import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';

/// The 24 pt checkbox (.ckb): radius 7 with a 2 pt [UmoColors.controlBorder]
/// ring, or #2563EB with the white 18 pt check once [value]; a null [value]
/// is mixed (".ck.mix": blue with a white `remove`, for "Select all" when
/// only some are ticked); 150 ms. Decorative: the row or card holding it
/// carries the checkbox semantics.
class UmoCheckbox extends StatelessWidget {
  const UmoCheckbox({super.key, required this.value});

  final bool? value;

  @override
  Widget build(BuildContext context) {
    final on = value ?? true;
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.select;
    return AnimatedContainer(
      duration: duration,
      curve: UmoMotion.ease,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: on ? UmoColors.primary : const Color(0x00FFFFFF),
        borderRadius: BorderRadius.circular(7),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: on ? const Color(0x00FFFFFF) : UmoColors.controlBorder,
          width: 2,
        ),
      ),
      child: AnimatedOpacity(
        duration: duration,
        opacity: on ? 1 : 0,
        child: Icon(
          value == null ? Symbols.remove_rounded : Symbols.check_rounded,
          size: 18,
          color: UmoColors.onPrimary,
        ),
      ),
    );
  }
}

/// One ticked-or-not row inside a list card (Canvas 6 ".lrowck", the charge
/// form's loans): the whole row is the checkbox. Padding 12 16, the
/// [UmoCheckbox] centred 12 pt before three lines 3 pt apart: [title]
/// 17/22 500 (wraps) with [amount] 17/22 600 tabular on its baseline,
/// [meta] 15/20 #52525B tabular, [detail] 14/19 #71717A tabular. Pressed
/// #F4F4F5; a selection haptic on each toggle. At the accessibility sizes
/// the amount drops under the title. Screen readers hear one checkbox named
/// [semanticLabel] (defaults to "title, meta, amount").
///
/// Put rows in one card with hairlines between them ([DividedRows]).
class CheckRow extends StatelessWidget {
  const CheckRow({
    super.key,
    required this.checked,
    required this.onChanged,
    required this.title,
    this.amount,
    this.meta,
    this.detail,
    this.semanticLabel,
    this.enabled = true,
  });

  final bool checked;
  final ValueChanged<bool> onChanged;
  final String title;
  final String? amount;
  final String? meta;
  final String? detail;
  final String? semanticLabel;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final large = umoLargeText(context);
    final amount = this.amount;
    final meta = this.meta;
    final detail = this.detail;
    final titleText = Text(title, style: UmoType.bodyStrong);
    final amountText = amount == null
        ? null
        : Text(amount, style: UmoType.amount, softWrap: false);
    final Widget line1 = amountText == null
        ? titleText
        : large
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              titleText,
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: amountText,
              ),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 12,
            children: [
              Expanded(child: titleText),
              amountText,
            ],
          );
    void toggle() => onChanged(!checked);
    return Semantics(
      container: true,
      checked: checked,
      enabled: enabled,
      label: semanticLabel ?? [title, ?meta, ?amount].join(', '),
      onTap: enabled ? toggle : null,
      excludeSemantics: true,
      child: Pressable(
        onTap: enabled ? toggle : null,
        scale: 1,
        haptic: UmoHaptic.selection,
        color: UmoColors.surface,
        pressedColor: UmoColors.surfacePressed,
        button: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              UmoCheckbox(value: checked),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 3,
                  children: [
                    line1,
                    if (meta != null) Text(meta, style: UmoType.metaTabular),
                    if (detail != null) Text(detail, style: _detailStyle),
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

final _detailStyle = UmoType.hint.copyWith(
  color: UmoColors.textTertiary,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// "Select all" beside a list's header (Canvas 6): a 48 pt target (drawn
/// 44) with the tri-state [UmoCheckbox] 8 pt before the 15/20 500 [label].
/// [value] true = all ticked, null = some, false = none. One checkbox for
/// screen readers (mixed when null); a selection haptic.
class SelectAllToggle extends StatelessWidget {
  const SelectAllToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool? value;

  /// Called with the next state: all ticked goes to none, anything else to
  /// all (the portal's select-all).
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    void toggle() => onChanged(value != true);
    return Semantics(
      container: true,
      checked: value ?? false,
      mixed: value == null,
      label: label,
      onTap: toggle,
      excludeSemantics: true,
      child: Pressable(
        onTap: toggle,
        haptic: UmoHaptic.selection,
        button: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                UmoCheckbox(value: value),
                Flexible(
                  child: Text(
                    label,
                    style: UmoType.body.copyWith(
                      fontSize: 15,
                      height: 20 / 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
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
