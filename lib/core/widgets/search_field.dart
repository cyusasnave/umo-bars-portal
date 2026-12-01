import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/debouncer.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

enum UmoSearchFieldTone {
  /// On the page: white with the field shadow (Orders, Clients).
  page,

  /// Inside a white sheet: #F4F4F5, no shadow (pickers, Canvas 5).
  sheet,
}

/// The list search (".search"): 44 pt, radius 12, `search` 22 #71717A, the
/// 17 pt text, and a filled `cancel` 20 #71717A clear button (36 pt drawn,
/// 48 pt target) while there is text. Search key, no autocorrect.
///
/// [onQuery] gets the trimmed text [debounce] after typing stops (300 ms;
/// pass [Duration.zero] to filter as you type), at once on the Search key,
/// on the clear button and whenever the field is emptied. It fires only when
/// the trimmed text changes. Give a [controller] to empty or fill the field
/// from outside (an empty card's "Clear search").
///
/// Drawn 44 pt tall; this box is 48 pt ([hitSlop] more above and below) so
/// the clear button is a 48 pt target, so place it 2 pt further out than the
/// board's margins. The placeholder is the field's label for screen readers.
class UmoSearchField extends StatefulWidget {
  const UmoSearchField({
    super.key,
    required this.placeholder,
    this.onQuery,
    this.onChanged,
    this.onClear,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.autofocus = false,
    this.debounce = const Duration(milliseconds: 300),
    this.tone = UmoSearchFieldTone.page,
    this.clearLabel,
    this.keyboardType = TextInputType.text,
  });

  final String placeholder;
  final ValueChanged<String>? onQuery;

  /// Every change, as typed (not trimmed, not debounced).
  final ValueChanged<String>? onChanged;

  /// After the clear button empties the field (focus stays).
  final VoidCallback? onClear;
  final TextEditingController? controller;

  /// Ignored when a [controller] is given.
  final String? initialValue;
  final FocusNode? focusNode;
  final bool autofocus;
  final Duration debounce;
  final UmoSearchFieldTone tone;

  /// The clear button's label; defaults to "Clear search".
  final String? clearLabel;
  final TextInputType keyboardType;

  static const hitSlop = 2.0;

  @override
  State<UmoSearchField> createState() => _UmoSearchFieldState();
}

class _UmoSearchFieldState extends State<UmoSearchField> {
  TextEditingController? _own;
  FocusNode? _ownFocus;
  late Debouncer _debouncer = Debouncer(widget.debounce);
  late String _sent = _controller.text.trim();
  late bool _filled = _controller.text.isNotEmpty;

  TextEditingController get _controller =>
      widget.controller ??
      (_own ??= TextEditingController(text: widget.initialValue));
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
  }

  @override
  void didUpdateWidget(UmoSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_onText);
      _controller.addListener(_onText);
      _sent = _controller.text.trim();
      _filled = _controller.text.isNotEmpty;
    }
    if (old.debounce != widget.debounce) {
      _debouncer.cancel();
      _debouncer = Debouncer(widget.debounce);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onText);
    _debouncer.dispose();
    _own?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _onText() {
    final text = _controller.text;
    final filled = text.isNotEmpty;
    if (filled != _filled) setState(() => _filled = filled);
    if (text.trim().isEmpty) {
      _debouncer.cancel();
      _send();
    } else {
      _debouncer.run(_send);
    }
  }

  void _send() {
    final query = _controller.text.trim();
    if (query == _sent) return;
    _sent = query;
    widget.onQuery?.call(query);
  }

  void _submit(String _) {
    _debouncer.cancel();
    _send();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    final onSheet = widget.tone == UmoSearchFieldTone.sheet;
    final input = Stack(
      alignment: AlignmentDirectional.centerStart,
      children: [
        if (!_filled)
          ExcludeSemantics(
            // One line like the system field; the label reads it in full.
            child: Text(
              widget.placeholder,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: UmoType.body.copyWith(color: UmoColors.textTertiary),
            ),
          ),
        TextField(
          controller: _controller,
          focusNode: _focus,
          autofocus: widget.autofocus,
          keyboardType: widget.keyboardType,
          textInputAction: TextInputAction.search,
          autocorrect: false,
          enableSuggestions: false,
          style: UmoType.body,
          cursorColor: UmoColors.primary,
          onChanged: widget.onChanged,
          onSubmitted: _submit,
          decoration: const InputDecoration.collapsed(hintText: null),
        ),
      ],
    );

    final field = Container(
      constraints: const BoxConstraints(minHeight: 44),
      // The clear button's 36 pt drawing sits 6 pt from the end, 8 pt after
      // the text.
      padding: EdgeInsetsDirectional.only(start: 12, end: _filled ? 50 : 6),
      decoration: BoxDecoration(
        color: onSheet ? UmoColors.tile : UmoColors.surface,
        borderRadius: BorderRadius.circular(UmoRadius.search),
        boxShadow: onSheet ? null : UmoShadow.field,
      ),
      child: MergeSemantics(
        child: Semantics(
          label: widget.placeholder,
          child: Row(
            spacing: 8,
            children: [
              const ExcludeSemantics(
                child: Icon(
                  Symbols.search_rounded,
                  size: 22,
                  color: UmoColors.textTertiary,
                ),
              ),
              Expanded(child: input),
            ],
          ),
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _focus.requestFocus,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: UmoSearchField.hitSlop,
            ),
            child: field,
          ),
          if (_filled)
            PositionedDirectional(
              end: 0,
              top: 0,
              bottom: 0,
              width: 48,
              child: _ClearButton(label: widget.clearLabel, onTap: _clear),
            ),
        ],
      ),
    );
  }
}

/// `cancel` FILL 1 20 #71717A centred on the 36 pt drawing; the target is
/// 48 pt and reaches the slop above and below the field.
class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.label, required this.onTap});

  final String? label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.92,
      haptic: UmoHaptic.selection,
      semanticLabel: label ?? context.l10n.clearSearch,
      excludeSemantics: true,
      child: const SizedBox.expand(
        child: Center(
          child: Icon(
            Symbols.cancel_rounded,
            fill: 1,
            size: 20,
            color: UmoColors.textTertiary,
          ),
        ),
      ),
    );
  }
}
