import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// A row that opens in place (Home server rows): [leading], the [header]
/// texts, then expand_more 20 #A1A1AA turning 180° as the [details] open with
/// AnimatedSize and a fade (200 ms; Reduce Motion opens without moving).
/// Reports its expanded state to screen readers.
///
/// Controlled when [expanded] and [onToggle] are given (Home keeps one row
/// open at a time); otherwise it keeps its own state from [initiallyExpanded].
class ExpandableRow extends StatefulWidget {
  const ExpandableRow({
    super.key,
    required this.header,
    required this.details,
    this.leading,
    this.expanded,
    this.onToggle,
    this.initiallyExpanded = false,
    this.minHeight = 64,
    this.detailsPadding = const EdgeInsets.fromLTRB(64, 0, 44, 12),
    this.detailsGap = 6,
    this.semanticLabel,
  });

  final Widget header;
  final List<Widget> details;
  final Widget? leading;
  final bool? expanded;
  final VoidCallback? onToggle;
  final bool initiallyExpanded;
  final double minHeight;

  /// 0 44 12 64: the lines line up with the name, clear of the chevron.
  final EdgeInsets detailsPadding;
  final double detailsGap;

  /// Reads instead of the header texts when given.
  final String? semanticLabel;

  @override
  State<ExpandableRow> createState() => _ExpandableRowState();
}

class _ExpandableRowState extends State<ExpandableRow> {
  late bool _open = widget.initiallyExpanded;

  bool get _expanded => widget.expanded ?? _open;

  void _toggle() {
    if (widget.onToggle != null) {
      widget.onToggle!();
    } else {
      setState(() => _open = !_open);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    final duration = reduced ? Duration.zero : UmoMotion.expand;
    final expanded = _expanded;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Pressable(
          onTap: _toggle,
          scale: 1,
          pressedColor: UmoColors.surfacePressed,
          haptic: UmoHaptic.selection,
          expanded: expanded,
          semanticLabel: widget.semanticLabel,
          excludeSemantics: widget.semanticLabel != null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: widget.minHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
              child: Row(
                spacing: 12,
                children: [
                  ?widget.leading,
                  Expanded(child: widget.header),
                  ExcludeSemantics(
                    child: AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: duration,
                      curve: UmoMotion.ease,
                      child: const Icon(
                        Symbols.expand_more_rounded,
                        size: 20,
                        color: UmoColors.chevron,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: duration,
          curve: UmoMotion.ease,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: duration,
            switchInCurve: UmoMotion.ease,
            // Only the incoming child sizes the box, so closing shrinks while
            // the lines fade instead of after.
            layoutBuilder: (current, previous) => Stack(
              children: [
                for (final p in previous)
                  Positioned(left: 0, right: 0, top: 0, child: p),
                ?current,
              ],
            ),
            child: expanded
                ? Padding(
                    key: const ValueKey(true),
                    padding: widget.detailsPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: widget.detailsGap,
                      children: widget.details,
                    ),
                  )
                : const SizedBox(key: ValueKey(false), width: double.infinity),
          ),
        ),
      ],
    );
  }
}
