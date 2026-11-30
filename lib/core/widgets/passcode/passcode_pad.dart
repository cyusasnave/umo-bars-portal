import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';

enum PasscodePadStyle {
  /// Canvas 1 (Unlock, first sign-in, sign-up): white keys with a hairline
  /// shadow and slate dots, on the photo backdrop.
  auth,

  /// The in-app keypad sheets (Canvases 2–9): flat #F4F4F5 keys, #09090B dots
  /// with an #A1A1AA empty ring, 14 pt gaps.
  inApp,
}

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

/// Dots, a status line and the round keypad. [onCompleted] runs [settle]
/// after the last digit; keys are ignored until the flow clears or rejects.
class PasscodePad extends StatefulWidget {
  const PasscodePad({
    super.key,
    required this.onCompleted,
    this.controller,
    this.onChanged,
    this.status,
    this.enabled = true,
    this.showKeypad = true,
    this.style = PasscodePadStyle.auth,
  });

  /// Pause after the 4th digit before acting on it (one value app-wide).
  static const settle = Duration(milliseconds: 220);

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
  final PasscodePadStyle style;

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
      _settle = Timer(PasscodePad.settle, () {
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
    final look = _Look.of(widget.style);
    return _StyleScope(
      style: widget.style,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: look.keypadGap,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: look.statusGap,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: look.dotsPadding),
                child: PasscodeDots(
                  filled: _controller.value.length,
                  length: _controller.length,
                  shakeTrigger: _controller.shakeCount,
                  style: widget.style,
                ),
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
              style: widget.style,
            ),
        ],
      ),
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
    this.style = PasscodePadStyle.auth,
  });

  final int filled;
  final int length;
  final int shakeTrigger;
  final PasscodePadStyle style;

  @override
  Widget build(BuildContext context) {
    final look = _Look.of(style);
    final reduced = UmoMotion.reduced(context);
    return Semantics(
      label: context.l10n.authPasscodeDigitsEntered(filled, length),
      liveRegion: true,
      excludeSemantics: true,
      child: _Shake(
        trigger: shakeTrigger,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 18,
          children: [
            for (var i = 0; i < length; i++)
              TweenAnimationBuilder<double>(
                key: ValueKey('$i-${i < filled}'),
                tween: Tween(begin: i < filled && !reduced ? 0.6 : 1, end: 1),
                duration: look.dotPop,
                curve: UmoMotion.spring,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < filled ? look.ink : Colors.transparent,
                    border: Border.all(
                      width: 2,
                      color: i < filled ? look.ink : look.dotEmpty,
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
    this.style = PasscodePadStyle.auth,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;
  final bool enabled;
  final PasscodePadStyle style;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['', '0', '<'],
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final look = _Look.of(style);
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
                    scale: look.keyScale,
                    haptic: UmoHaptic.selection,
                    semanticLabel: l10n.authDeleteLastDigit,
                    child: SizedBox.square(
                      dimension: 76,
                      child: Icon(
                        Symbols.backspace_rounded,
                        size: 28,
                        color: look.ink,
                      ),
                    ),
                  ),
                  _ => _DigitKey(
                    digit: key,
                    look: look,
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
  const _DigitKey({
    required this.digit,
    required this.look,
    required this.onTap,
  });

  final String digit;
  final _Look look;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // In-app keys darken while held; the auth keys only scale.
    final flat = look.keyPressed != null;
    return Pressable(
      onTap: onTap,
      scale: look.keyScale,
      haptic: UmoHaptic.selection,
      semanticLabel: digit,
      color: flat ? look.keyFill : null,
      pressedColor: look.keyPressed,
      borderRadius: flat ? BorderRadius.circular(38) : null,
      child: Container(
        width: 76,
        height: 76,
        decoration: flat
            ? null
            : BoxDecoration(
                color: look.keyFill,
                shape: BoxShape.circle,
                boxShadow: look.keyShadow,
              ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: ExcludeSemantics(
            child: Text(
              digit,
              style: UmoType.body.copyWith(
                fontSize: 28,
                height: 34 / 28,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: look.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The 15 pt centred line under the dots: an error ("Wrong passcode. 4 tries
/// left.") or a busy row with a spinner ("Saving your passcode"). Inside a
/// [PasscodePad] it takes the pad's style unless [style] is given; the in-app
/// line fades in over 150 ms.
class PasscodeStatusLine extends StatelessWidget {
  const PasscodeStatusLine.error(this.text, {super.key, this.style})
    : busy = false;

  const PasscodeStatusLine.busy(this.text, {super.key, this.style})
    : busy = true;

  final String text;
  final bool busy;
  final PasscodePadStyle? style;

  @override
  Widget build(BuildContext context) {
    final resolved =
        style ?? _StyleScope.maybeOf(context) ?? PasscodePadStyle.auth;
    final look = _Look.of(resolved);
    Widget line = Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: look.statusInset),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            if (busy) const UmoSpinner(),
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: UmoType.meta.copyWith(
                  color: busy ? look.busyText : UmoColors.danger,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (resolved == PasscodePadStyle.inApp) {
      line = TweenAnimationBuilder<double>(
        key: ValueKey('$busy$text'),
        tween: Tween(begin: 0, end: 1),
        duration: UmoMotion.select,
        curve: UmoMotion.ease,
        builder: (context, opacity, child) =>
            Opacity(opacity: opacity, child: child),
        child: line,
      );
    }
    return line;
  }
}

class _StyleScope extends InheritedWidget {
  const _StyleScope({required this.style, required super.child});

  final PasscodePadStyle style;

  static PasscodePadStyle? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StyleScope>()?.style;

  @override
  bool updateShouldNotify(_StyleScope oldWidget) => oldWidget.style != style;
}

class _Look {
  const _Look({
    required this.ink,
    required this.dotEmpty,
    required this.keyFill,
    required this.keyPressed,
    required this.keyShadow,
    required this.keyScale,
    required this.dotPop,
    required this.busyText,
    required this.statusInset,
    required this.dotsPadding,
    required this.statusGap,
    required this.keypadGap,
  });

  /// Dots, digits and the delete glyph.
  final Color ink;
  final Color dotEmpty;
  final Color keyFill;

  /// Null: the key only scales when pressed.
  final Color? keyPressed;
  final List<BoxShadow>? keyShadow;
  final double keyScale;
  final Duration dotPop;
  final Color busyText;
  final double statusInset;
  final double dotsPadding;

  /// Dots to the status line, and the status line to the keypad.
  final double statusGap;
  final double keypadGap;

  // Canvas 1 slate values (AuthColors), kept exactly as M1 drew them.
  static const _auth = _Look(
    ink: Color(0xFF0F172A),
    dotEmpty: Color(0xFF8190A5),
    keyFill: Color(0xFFFFFFFF),
    keyPressed: null,
    keyShadow: [
      BoxShadow(color: Color(0x140F172A), offset: Offset(0, 1), blurRadius: 2),
      BoxShadow(color: Color(0x0A0F172A), spreadRadius: 1),
    ],
    keyScale: 0.92,
    dotPop: UmoMotion.push,
    busyText: Color(0xFF475569),
    statusInset: 24,
    dotsPadding: 0,
    statusGap: 12,
    keypadGap: 24,
  );

  // Canvas 2/5 sheet (.key #F4F4F5, dots #09090B / #A1A1AA, gap 14, dots
  // row padding 6 0); Canvas 9: 250 ms dot pop, keys darken while held.
  static const _inApp = _Look(
    ink: UmoColors.text,
    dotEmpty: Color(0xFFA1A1AA),
    keyFill: UmoColors.tile,
    keyPressed: Color(0xFFD4D4D8),
    keyShadow: null,
    keyScale: 0.97,
    dotPop: Duration(milliseconds: 250),
    busyText: UmoColors.textSecondary,
    statusInset: 0,
    dotsPadding: 6,
    statusGap: 14,
    keypadGap: 14,
  );

  static _Look of(PasscodePadStyle style) => switch (style) {
    PasscodePadStyle.auth => _auth,
    PasscodePadStyle.inApp => _inApp,
  };
}

/// Shakes [child] sideways each time [trigger] changes: 0 → -10 → 9 → -6 →
/// 4 → 0 over 380 ms. Nothing moves under Reduce Motion.
class _Shake extends StatefulWidget {
  const _Shake({required this.trigger, required this.child});

  final int trigger;
  final Widget child;

  @override
  State<_Shake> createState() => _ShakeState();
}

class _ShakeState extends State<_Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: UmoMotion.shake,
  );

  static final _offset = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 20),
    TweenSequenceItem(tween: Tween(begin: -10, end: 9), weight: 20),
    TweenSequenceItem(tween: Tween(begin: 9, end: -6), weight: 20),
    TweenSequenceItem(tween: Tween(begin: -6, end: 4), weight: 20),
    TweenSequenceItem(tween: Tween(begin: 4, end: 0), weight: 20),
  ]).chain(CurveTween(curve: UmoMotion.shakeCurve));

  @override
  void didUpdateWidget(_Shake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger && !UmoMotion.reduced(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => Transform.translate(
        offset: Offset(_offset.evaluate(_controller), 0),
        child: child,
      ),
    );
  }
}
