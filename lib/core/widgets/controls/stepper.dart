import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/controls/remove_button.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';

/// The quantity stepper (.step): 40 pt, radius 12, #F4F4F5 (white with
/// [onGrey]), − and + as 40 pt buttons (20 pt #1D4ED8 glyphs, #A1A1AA at a
/// bound) around the 17/22 600 tabular value, at least 40 wide. Critic 47:
///
/// - tapping the value makes it editable on the number pad (the form's Done
///   bar closes it); the typed number is kept within [min]..[max] when the
///   field closes, an empty one restores the value;
/// - holding − or + repeats;
/// - every change plays the selection haptic and is announced.
///
/// With [onDecreaseAtMin] the − at [min] shows [decreaseIconAtMin] (delete)
/// and calls it (promotion items at 1); a hold that repeats down to [min]
/// does not also remove. The whole stepper takes touches 4 pt above and
/// below ([HitSlop]), each landing on the part under it, so − and + are
/// 48 pt targets where the row has room.
class UmoStepper extends StatefulWidget {
  const UmoStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.decreaseLabel,
    required this.increaseLabel,
    this.min = 0,
    this.max,
    this.valueLabel,
    this.decreaseIconAtMin = Symbols.delete_rounded,
    this.onDecreaseAtMin,
    this.decreaseAtMinLabel,
    this.onGrey = false,
    this.enabled = true,
    this.typing = true,
    this.maxDigits = 6,
  });

  final int value;
  final ValueChanged<int> onChanged;

  /// "One fewer Primus 72 cl" / "One more Primus 72 cl".
  final String decreaseLabel;
  final String increaseLabel;
  final int min;
  final int? max;

  /// The value's name for screen readers ("Quantity"); the number itself is
  /// read as its value.
  final String? valueLabel;
  final IconData decreaseIconAtMin;
  final VoidCallback? onDecreaseAtMin;

  /// "Remove Primus 72 cl"; defaults to [decreaseLabel].
  final String? decreaseAtMinLabel;

  /// White fill, inside the grey open-bottle panel.
  final bool onGrey;
  final bool enabled;

  /// Off where a typed number makes no sense.
  final bool typing;
  final int maxDigits;

  @override
  State<UmoStepper> createState() => _UmoStepperState();
}

class _UmoStepperState extends State<UmoStepper> {
  static const _repeatDelay = Duration(milliseconds: 400);
  static const _repeatEvery = Duration(milliseconds: 90);

  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _editing = false;
  Timer? _repeat;

  // A hold that repeated: its release is not also a tap.
  bool _repeated = false;

  // The latest value during a hold, before the parent rebuilds.
  late int _current = widget.value;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
  }

  @override
  void didUpdateWidget(UmoStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    _current = widget.value;
  }

  @override
  void dispose() {
    _repeat?.cancel();
    _focus
      ..removeListener(_focusChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  bool get _atMin => _current <= widget.min;
  bool get _atMax => widget.max != null && _current >= widget.max!;
  bool get _removes => _atMin && widget.onDecreaseAtMin != null;

  int _clamp(int value) {
    final max = widget.max;
    if (value < widget.min) return widget.min;
    if (max != null && value > max) return max;
    return value;
  }

  void _announce(int value) {
    if (!SemanticsBinding.instance.semanticsEnabled) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        [?widget.valueLabel, groupDigits(value)].join(' '),
        Directionality.of(context),
      ),
    );
  }

  /// Steps by [delta]; false once a bound stops it. Screen readers read
  /// the value themselves after an adjust action, so only taps announce.
  bool _step(int delta, {bool announce = true}) {
    if (!widget.enabled) return false;
    final next = _clamp(_current + delta);
    if (next == _current) return false;
    _current = next;
    UmoHaptic.selection.play();
    widget.onChanged(next);
    if (announce) _announce(next);
    return true;
  }

  void _tapStep(int delta) {
    if (_repeated) {
      _repeated = false;
      return;
    }
    _step(delta);
  }

  /// A hold that repeated down to [UmoStepper.min] only leaves the delete
  /// glyph showing; a separate tap removes.
  void _decrease() {
    if (_repeated) {
      _repeated = false;
      return;
    }
    if (_removes) {
      _stopRepeat();
      widget.onDecreaseAtMin!();
      return;
    }
    _step(-1);
  }

  void _startRepeat(int delta) {
    _repeat?.cancel();
    _repeated = false;
    _repeat = Timer(_repeatDelay, () {
      _repeat = Timer.periodic(_repeatEvery, (timer) {
        if (!mounted || !_step(delta, announce: false)) {
          timer.cancel();
          return;
        }
        _repeated = true;
      });
    });
  }

  void _stopRepeat() {
    final repeated = _repeated;
    _repeat?.cancel();
    _repeat = null;
    if (repeated && mounted) _announce(_current);
  }

  void _startEditing() {
    if (!widget.enabled || !widget.typing) return;
    _controller.value = TextEditingValue(
      text: '$_current',
      selection: TextSelection(baseOffset: 0, extentOffset: '$_current'.length),
    );
    setState(() => _editing = true);
    _focus.requestFocus();
  }

  void _focusChanged() {
    if (_focus.hasFocus || !_editing) return;
    final typed = parseDigits(_controller.text);
    setState(() => _editing = false);
    if (typed == null) return;
    final next = _clamp(typed);
    if (next != _current) {
      _current = next;
      UmoHaptic.selection.play();
      widget.onChanged(next);
    }
    _announce(next);
  }

  @override
  Widget build(BuildContext context) {
    final fill = widget.onGrey ? UmoColors.surface : UmoColors.tile;
    final valueStyle = UmoType.amount;
    Widget box(Widget child) => ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Center(
          widthFactor: 1,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 2,
            child: child,
          ),
        ),
      ),
    );

    final Widget valueBox;
    if (_editing) {
      valueBox = MergeSemantics(
        child: Semantics(
          label: widget.valueLabel,
          child: box(
            IntrinsicWidth(
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.maxDigits),
                ],
                style: valueStyle,
                cursorColor: UmoColors.primary,
                scrollPadding: FormScrollScope.paddingOf(context),
                onSubmitted: (_) => _focus.unfocus(),
                decoration: const InputDecoration.collapsed(hintText: null),
              ),
            ),
          ),
        ),
      );
    } else {
      final enabled = widget.enabled;
      valueBox = Semantics(
        container: true,
        label: widget.valueLabel,
        value: groupDigits(widget.value),
        increasedValue: _atMax ? null : groupDigits(_clamp(widget.value + 1)),
        decreasedValue: _atMin ? null : groupDigits(_clamp(widget.value - 1)),
        onIncrease: enabled && !_atMax ? () => _step(1, announce: false) : null,
        onDecrease: enabled && !_atMin
            ? () => _step(-1, announce: false)
            : null,
        onTap: enabled && widget.typing ? _startEditing : null,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: _startEditing,
          child: box(Text(groupDigits(widget.value), style: valueStyle)),
        ),
      );
    }

    final removes = _removes;
    return HitSlop(
      slop: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(UmoRadius.control),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StepButton(
              icon: removes ? widget.decreaseIconAtMin : Symbols.remove_rounded,
              label: removes
                  ? widget.decreaseAtMinLabel ?? widget.decreaseLabel
                  : widget.decreaseLabel,
              active: widget.enabled && (removes || !_atMin),
              onTap: _decrease,
              // A cancelled hold's flag must not swallow the next delete tap.
              onHoldStart: removes
                  ? () => _repeated = false
                  : () => _startRepeat(-1),
              onHoldEnd: _stopRepeat,
            ),
            valueBox,
            _StepButton(
              icon: Symbols.add_rounded,
              label: widget.increaseLabel,
              active: widget.enabled && !_atMax,
              onTap: () => _tapStep(1),
              onHoldStart: () => _startRepeat(1),
              onHoldEnd: _stopRepeat,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepButton extends StatefulWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    required this.onHoldStart,
    required this.onHoldEnd,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback? onHoldStart;
  final VoidCallback onHoldEnd;

  @override
  State<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<_StepButton> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down && mounted) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.active;
    final reduced = UmoMotion.reduced(context);
    return Semantics(
      button: true,
      enabled: active,
      label: widget.label,
      onTap: active ? widget.onTap : null,
      excludeSemantics: true,
      child: Listener(
        onPointerDown: active
            ? (_) {
                _set(true);
                widget.onHoldStart?.call();
              }
            : null,
        onPointerUp: (_) {
          _set(false);
          widget.onHoldEnd();
        },
        onPointerCancel: (_) {
          _set(false);
          widget.onHoldEnd();
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: active ? widget.onTap : null,
          onTapCancel: () {
            _set(false);
            widget.onHoldEnd();
          },
          child: SizedBox.square(
            dimension: 40,
            child: AnimatedScale(
              scale: _down && active && !reduced ? 0.9 : 1,
              duration: UmoMotion.press,
              curve: UmoMotion.ease,
              child: Icon(
                widget.icon,
                size: 20,
                color: active ? UmoColors.primaryPressed : UmoColors.chevron,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
