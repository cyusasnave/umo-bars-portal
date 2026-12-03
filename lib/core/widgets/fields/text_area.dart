import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';

/// The multi-line field (.area: "Description · optional", "Narration ·
/// optional", "Notes · optional"): min 88, radius 16, white with the solid
/// ring, padding 12 16; the 13/18 600 #52525B [label], 2 pt above the 17/24
/// text ([minLines] lines at least, then it grows). Sentence capitals;
/// return adds a line. With [maxLength] a "12/255" counter shows under the
/// text.
class UmoTextArea extends StatefulWidget {
  const UmoTextArea({
    super.key,
    required this.label,
    required this.controller,
    this.placeholder,
    this.semanticLabel,
    this.focusNode,
    this.maxLength,
    this.minLines = 2,
    this.hasError = false,
    this.enabled = true,
    this.onChanged,
  }) : inline = false;

  /// The in-card look (Canvas 8 ".tarea": tier and add-on descriptions):
  /// no label inside (the card shows it above), radius 12, #F4F4F5, padding
  /// 10 12, two 17/24 lines at least; focused white with a 2 pt blue ring,
  /// [hasError] a 2 pt red one. Placeholder #71717A.
  const UmoTextArea.inline({
    super.key,
    required String this.semanticLabel,
    required this.controller,
    this.placeholder,
    this.focusNode,
    this.maxLength,
    this.hasError = false,
    this.enabled = true,
    this.onChanged,
  }) : label = semanticLabel,
       minLines = 2,
       inline = true;

  final String label;
  final TextEditingController controller;

  /// "Enter narration", "Why it is going back".
  final String? placeholder;

  /// The field's name without "· optional" ("Narration"); defaults to
  /// [label].
  final String? semanticLabel;
  final FocusNode? focusNode;
  final int? maxLength;
  final int minLines;
  final bool hasError;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final bool inline;

  @override
  State<UmoTextArea> createState() => _UmoTextAreaState();
}

class _UmoTextAreaState extends State<UmoTextArea> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
    widget.controller.addListener(_counted);
  }

  @override
  void didUpdateWidget(UmoTextArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_rebuild);
      _focus.addListener(_rebuild);
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_counted);
      widget.controller.addListener(_counted);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_rebuild);
    widget.controller.removeListener(_counted);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _counted() {
    if (widget.maxLength != null) _rebuild();
  }

  @override
  Widget build(BuildContext context) {
    final max = widget.maxLength;
    final text = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2,
      child: TextField(
        controller: widget.controller,
        focusNode: _focus,
        enabled: widget.enabled,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        textCapitalization: TextCapitalization.sentences,
        minLines: widget.minLines,
        maxLines: null,
        inputFormatters: [
          if (max != null) LengthLimitingTextInputFormatter(max),
        ],
        style: UmoType.bodyParagraph,
        cursorColor: UmoColors.primary,
        scrollPadding: FormScrollScope.paddingOf(context),
        onChanged: widget.onChanged,
        decoration: InputDecoration.collapsed(
          hintText: widget.placeholder,
          hintStyle: UmoType.bodyParagraph.copyWith(
            color: UmoColors.textTertiary,
          ),
        ),
      ),
    );
    final counter = max == null
        ? null
        : ExcludeSemantics(
            child: Text(
              '${groupDigits(widget.controller.text.characters.length)}'
              '/${groupDigits(max)}',
              textAlign: TextAlign.right,
              style: UmoType.footnote,
            ),
          );
    if (widget.inline) {
      final focused = _focus.hasFocus;
      final ring = widget.hasError
          ? UmoColors.danger
          : focused
          ? UmoColors.primary
          : null;
      final shape = BorderRadius.circular(UmoRadius.control);
      return MergeSemantics(
        child: Semantics(
          label: widget.semanticLabel ?? widget.label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: widget.enabled ? _focus.requestFocus : null,
            child: AnimatedContainer(
              duration: UmoMotion.reduced(context)
                  ? Duration.zero
                  : UmoMotion.select,
              curve: UmoMotion.ease,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: text,
                  ),
                  ?counter,
                ],
              ),
            ),
          ),
        ),
      );
    }
    return MergeSemantics(
      child: Semantics(
        label: widget.semanticLabel ?? widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: widget.enabled ? _focus.requestFocus : null,
          child: SolidFieldFrame(
            focused: _focus.hasFocus,
            hasError: widget.hasError,
            minHeight: 88,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      widget.label,
                      style: UmoType.sectionHeader.copyWith(
                        color: widget.hasError
                            ? UmoColors.danger
                            : UmoColors.textSecondary,
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(52, widget.minLines * 24.0),
                    ),
                    child: text,
                  ),
                  ?counter,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
