import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/shake.dart';

/// Lets a flow clear the entry or reject it (clear + shake + error haptic).
class PasscodePadController extends ChangeNotifier {
  PasscodePadController({this.length = 4});

  final int length;
  String _value = '';
  int _shakes = 0;

  String get value => _value;
  int get shakeCount => _shakes;
  bool get isComplete => _value.length >= length;

  void clear() {
    if (_value.isEmpty) return;
    _value = '';
    notifyListeners();
  }

  void reject() {
    _value = '';
    _shakes++;
    UmoHaptic.error.play();
    notifyListeners();
  }

  bool _append(String digit) {
    if (isComplete) return false;
    _value += digit;
    notifyListeners();
    return true;
  }

  void _deleteLast() {
    if (_value.isEmpty) return;
    _value = _value.substring(0, _value.length - 1);
    notifyListeners();
  }
}

/// Dots, a status line and the round keypad. [onCompleted] runs 220 ms after
/// the last digit; keys are ignored until the flow clears or rejects.
class PasscodePad extends StatefulWidget {
  const PasscodePad({
    super.key,
    required this.onCompleted,
    this.controller,
    this.onChanged,
    this.status,
    this.enabled = true,
    this.showKeypad = true,
  });

  final ValueChanged<String> onCompleted;
  final PasscodePadController? controller;

  /// Every digit and delete; flows clear their error line on a new digit.
  final ValueChanged<String>? onChanged;

  /// Usually a [PasscodeStatusLine]; keeps its 20 pt height when empty.
  final Widget? status;

  /// False while saving or verifying: keys do nothing.
  final bool enabled;

  /// Unlock's locked-out state hides the keypad.
  final bool showKeypad;

  @override
  State<PasscodePad> createState() => _PasscodePadState();
}

class _PasscodePadState extends State<PasscodePad> {
  PasscodePadController? _own;
  Timer? _settle;

  PasscodePadController get _controller =>
      widget.controller ?? (_own ??= PasscodePadController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(PasscodePad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _own)?.removeListener(_changed);
      _controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _settle?.cancel();
    _controller.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  void _changed() {
    if (!_controller.isComplete) _settle?.cancel();
    setState(() {});
  }

  void _digit(String digit) {
    if (!widget.enabled || !_controller._append(digit)) return;
    widget.onChanged?.call(_controller.value);
    if (_controller.isComplete) {
      final value = _controller.value;
      _settle?.cancel();
      _settle = Timer(AuthMotion.passcodeSettle, () {
        if (mounted && _controller.value == value) widget.onCompleted(value);
      });
    }
  }

  void _delete() {
    if (!widget.enabled || _controller.isComplete) return;
    _controller._deleteLast();
    widget.onChanged?.call(_controller.value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 24,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            PasscodeDots(
              filled: _controller.value.length,
              length: _controller.length,
              shakeTrigger: _controller.shakeCount,
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 20),
              child: widget.status ?? const SizedBox(height: 20),
            ),
          ],
        ),
        if (widget.showKeypad)
          PasscodeKeypad(
            onDigit: _digit,
            onDelete: _delete,
            enabled: widget.enabled,
          ),
      ],
    );
  }
}

/// Four 14 pt dots; a new dot pops on the spring curve.
class PasscodeDots extends StatelessWidget {
  const PasscodeDots({
    super.key,
    required this.filled,
    this.length = 4,
    this.shakeTrigger = 0,
  });

  final int filled;
  final int length;
  final int shakeTrigger;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    return Semantics(
      label: context.l10n.authPasscodeDigitsEntered(filled, length),
      liveRegion: true,
      excludeSemantics: true,
      child: Shake(
        trigger: shakeTrigger,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 18,
          children: [
            for (var i = 0; i < length; i++)
              TweenAnimationBuilder<double>(
                key: ValueKey('$i-${i < filled}'),
                tween: Tween(begin: i < filled && !reduced ? 0.6 : 1, end: 1),
                duration: UmoMotion.push,
                curve: UmoMotion.spring,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < filled ? AuthColors.text : Colors.transparent,
                    border: Border.all(
                      width: 2,
                      color: i < filled ? AuthColors.text : AuthColors.dotEmpty,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 1–9, blank, 0, delete: 76 pt keys, 28 pt apart, rows 12 pt apart.
class PasscodeKeypad extends StatelessWidget {
  const PasscodeKeypad({
    super.key,
    required this.onDigit,
    required this.onDelete,
    this.enabled = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;
  final bool enabled;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['', '0', '<'],
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        for (final row in _rows)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 28,
            children: [
              for (final key in row)
                switch (key) {
                  '' => const SizedBox.square(dimension: 76),
                  '<' => Pressable(
                    onTap: enabled ? onDelete : null,
                    scale: 0.92,
                    haptic: UmoHaptic.selection,
                    semanticLabel: l10n.authDeleteLastDigit,
                    child: const SizedBox.square(
                      dimension: 76,
                      child: Icon(
                        Symbols.backspace_rounded,
                        size: 28,
                        color: AuthColors.text,
                      ),
                    ),
                  ),
                  _ => _DigitKey(
                    digit: key,
                    onTap: enabled ? () => onDigit(key) : null,
                  ),
                },
            ],
          ),
      ],
    );
  }
}

class _DigitKey extends StatelessWidget {
  const _DigitKey({required this.digit, required this.onTap});

  final String digit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.92,
      haptic: UmoHaptic.selection,
      semanticLabel: digit,
      child: Container(
        width: 76,
        height: 76,
        decoration: const BoxDecoration(
          color: AuthColors.onPrimary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x140F172A),
              offset: Offset(0, 1),
              blurRadius: 2,
            ),
            BoxShadow(color: Color(0x0A0F172A), spreadRadius: 1),
          ],
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: ExcludeSemantics(
            child: Text(digit, style: AuthType.keypadDigit),
          ),
        ),
      ),
    );
  }
}

/// The 15 pt centred line under the dots: an error ("Wrong passcode. 4 tries
/// left.") or a busy row with a spinner ("Saving your passcode").
class PasscodeStatusLine extends StatelessWidget {
  const PasscodeStatusLine.error(this.text, {super.key}) : busy = false;

  const PasscodeStatusLine.busy(this.text, {super.key}) : busy = true;

  final String text;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            if (busy) const AuthSpinner(),
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: AuthType.status.copyWith(
                  color: busy ? AuthColors.textSecondary : AuthColors.danger,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
