import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/controls/remove_button.dart';
import 'package:umo_bars_portal/core/widgets/controls/switch_row.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';

/// A feature, tier or add-on card (padding 12 12 [bottom] 16): [blocks]
/// 10 pt apart, each with its error line 6 pt under it.
class PlanRowCard extends StatelessWidget {
  const PlanRowCard({super.key, required this.blocks, this.bottom = 12});

  final List<(Widget, Widget?)> blocks;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      padding: EdgeInsets.fromLTRB(16, 12, 12, bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (block, error)) in blocks.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            block,
            if (error != null) ...[const SizedBox(height: 6), error],
          ],
        ],
      ),
    );
  }
}

/// The card's first row: [field] and the red remove square at its right,
/// bottom-aligned (2 pt up).
class PlanRemoveRow extends StatelessWidget {
  const PlanRemoveRow({
    super.key,
    required this.fields,
    required this.removeLabel,
    required this.onRemove,
  });

  final List<Widget> fields;
  final String removeLabel;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        for (final f in fields) Expanded(child: f),
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: RemoveButton(semanticLabel: removeLabel, onTap: onRemove),
        ),
      ],
    );
  }
}

/// The 13/18 600 #52525B label over an in-card field, 4 pt above it.
/// Screen readers get the field's own label instead.
class PlanFieldLabel extends StatelessWidget {
  const PlanFieldLabel({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        ExcludeSemantics(child: Text(label, style: UmoType.sectionHeader)),
        child,
      ],
    );
  }
}

/// A whole number in a card (.tfield on the number pad: order, min and max
/// quantity): 44 pt, radius 12, #F4F4F5, padding 0 12, 17 pt; focused white
/// with a 2 pt blue ring, [hasError] a 2 pt red one; placeholder #71717A.
class PlanNumberField extends StatefulWidget {
  const PlanNumberField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.semanticLabel,
    this.placeholder,
    this.hasError = false,
    this.enabled = true,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String semanticLabel;
  final String? placeholder;
  final bool hasError;
  final bool enabled;

  @override
  State<PlanNumberField> createState() => _PlanNumberFieldState();
}

class _PlanNumberFieldState extends State<PlanNumberField> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(PlanNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_rebuild);
      widget.focusNode.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final focused = widget.focusNode.hasFocus;
    final ring = widget.hasError
        ? UmoColors.danger
        : focused
        ? UmoColors.primary
        : null;
    final shape = BorderRadius.circular(UmoRadius.control);
    final field = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2,
      child: TextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        enabled: widget.enabled,
        keyboardType: TextInputType.number,
        inputFormatters: digitsOnlyFormatters(),
        style: UmoType.body,
        cursorColor: UmoColors.primary,
        scrollPadding: FormScrollScope.paddingOf(context),
        decoration: InputDecoration.collapsed(
          hintText: widget.placeholder,
          hintStyle: UmoType.body.copyWith(color: UmoColors.textTertiary),
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        label: widget.semanticLabel,
        child: HitSlop(
          slop: const EdgeInsets.symmetric(vertical: 2),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: widget.enabled ? widget.focusNode.requestFocus : null,
            child: AnimatedContainer(
              duration: UmoMotion.reduced(context)
                  ? Duration.zero
                  : UmoMotion.select,
              curve: UmoMotion.ease,
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: focused ? UmoColors.surface : UmoColors.tile,
                borderRadius: shape,
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: shape,
                border: Border.all(
                  color: ring ?? const Color(0x00000000),
                  width: 2,
                ),
              ),
              child: field,
            ),
          ),
        ),
      ),
    );
  }
}

/// A switch line (.swrow: label 17/22 filling the row, the switch 12 pt
/// after it) at least [minHeight] tall: 52 for Public plan, 44 for a
/// feature's Highlighted, 48 for an add-on's Recurring and Active. The whole
/// line toggles and reads as one switch named [semanticLabel].
class PlanSwitchLine extends StatelessWidget {
  const PlanSwitchLine({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.minHeight,
    this.semanticLabel,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final double minHeight;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    void toggle() {
      UmoHaptic.selection.play();
      onChanged!(!value);
    }

    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: semanticLabel ?? label,
      onTap: onChanged == null ? null : toggle,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : toggle,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Row(
            spacing: 12,
            children: [
              Expanded(child: Text(label, style: UmoType.body)),
              IgnorePointer(
                child: UmoSwitch(value: value, onChanged: onChanged),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "No features yet." in a card (padding 20, centred 15/20 #52525B).
class PlanEmptyCard extends StatelessWidget {
  const PlanEmptyCard({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      padding: const EdgeInsets.all(20),
      child: Text(text, textAlign: TextAlign.center, style: UmoType.meta),
    );
  }
}

/// A 1 pt #E4E4E7 hairline over [child] (the switch lines at a card's foot).
class PlanHairlineTop extends StatelessWidget {
  const PlanHairlineTop({super.key, required this.child, this.gap = 0});

  final Widget child;

  /// Room between the hairline and [child].
  final double gap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: UmoColors.hairline)),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: gap),
        child: child,
      ),
    );
  }
}
