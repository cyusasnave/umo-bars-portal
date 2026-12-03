import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';

/// Canvas 9 inline errors for a form whose fields are [F] (an enum, a line
/// id with a field, …), promoted from the M3 client form (critic 53):
/// errors show only once [tried] (the first Save), then follow the input
/// live; a failed save plays one error haptic, scrolls the first failing
/// field into view and moves the screen reader to its error line.
///
/// ```dart
/// final _errors = FormErrors<_Field>(_Field.values);
///
/// void _save() {
///   setState(() => _errors.tried = true);
///   final errors = _validate();
///   if (errors.isNotEmpty) return _errors.fail(context, errors);
///   …
/// }
///
/// // In build, under each field (wrap the field in KeyedSubtree(key:
/// // _errors.fieldKey(f)) so the field itself scrolls into view):
/// if (_errors.shown(f, errors[f]) case final line?) line,
/// ```
class FormErrors<F extends Object> {
  FormErrors(Iterable<F> order) : order = List.unmodifiable(order);

  /// The fields from top to bottom; the first failing one is pointed to.
  /// Fields missing here count after the listed ones, in map order.
  final List<F> order;

  /// Set on the first Save attempt; errors stay hidden until then.
  bool tried = false;

  final Map<F, GlobalKey> _fieldKeys = {};
  final Map<F, GlobalKey> _lineKeys = {};
  final Map<F, String> _pointed = {};

  /// Put on the field (or section) [field] belongs to, so a failed save
  /// scrolls the whole field into view rather than its error line alone.
  GlobalKey fieldKey(F field) =>
      _fieldKeys.putIfAbsent(field, () => GlobalKey(debugLabel: '$field'));

  GlobalKey _lineKey(F field) =>
      _lineKeys.putIfAbsent(field, () => GlobalKey(debugLabel: '$field error'));

  /// The [InlineError] for [field] while [tried] and [message] is set,
  /// else null. A line the screen reader was just moved to isn't also
  /// announced; once its message changes it is again.
  Widget? shown(F field, String? message) {
    if (!tried || message == null) return null;
    final pointed = _pointed[field] == message;
    if (!pointed) _pointed.remove(field);
    return InlineError(message, anchorKey: _lineKey(field), announce: !pointed);
  }

  /// After a failed save with [errors] (non-empty): the error haptic, then,
  /// once the lines are drawn, the first failing field scrolls into view
  /// (clear of the chevron band, see `FormScrollScope`) and the screen
  /// reader moves to its line (one announcement of every error where moving
  /// isn't supported). Call it with [tried] already set, in the same frame
  /// as the setState that shows the lines.
  void fail(BuildContext context, Map<F, String> errors) {
    if (errors.isEmpty) return;
    unawaited(UmoHaptic.error.play());
    _pointed
      ..clear()
      ..addAll(errors);
    final first = [
      ...order.where(errors.containsKey),
      ...errors.keys.where((f) => !order.contains(f)),
    ].first;
    final view = View.of(context);
    final direction = Directionality.of(context);
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.push;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final target =
          _fieldKeys[first]?.currentContext ?? _lineKeys[first]?.currentContext;
      if (target != null && target.mounted) {
        await _reveal(target, duration);
      }
      if (!SemanticsBinding.instance.semanticsEnabled) return;
      switch (defaultTargetPlatform) {
        case TargetPlatform.iOS || TargetPlatform.android:
          _lineKeys[first]?.currentContext
              ?.findRenderObject()
              ?.sendSemanticsEvent(const FocusSemanticEvent());
        default:
          unawaited(
            SemanticsService.sendAnnouncement(
              view,
              [
                for (final f in [
                  ...order,
                  ...errors.keys.where((f) => !order.contains(f)),
                ])
                  ?errors[f],
              ].join(' '),
              direction,
            ),
          );
      }
    });
  }

  /// [fail] for a form split into parts (Canvas 8's plan form): when the
  /// first failing field (by [order]) is in another part than [current],
  /// [show] switches to that part (call setState in it) and the field is
  /// revealed once that part is drawn. [partOf] names each field's part.
  void failIn<P>(
    BuildContext context,
    Map<F, String> errors, {
    required P Function(F field) partOf,
    required P current,
    required void Function(P part) show,
  }) {
    if (errors.isEmpty) return;
    final part = partOf(_first(errors));
    if (part != current) show(part);
    fail(context, errors);
  }

  /// The parts holding an error, for the segment dots; empty until [tried].
  Set<P> partsWithErrors<P>(
    Map<F, String> errors,
    P Function(F field) partOf,
  ) => tried ? {for (final f in errors.keys) partOf(f)} : const {};

  F _first(Map<F, String> errors) => [
    ...order.where(errors.containsKey),
    ...errors.keys.where((f) => !order.contains(f)),
  ].first;
}

/// Scrolls [target] fully into view, clear of the [FormScrollScope] padding
/// (the chevron band on top); its top wins when it is taller than the room.
/// Nothing moves when it is already in view.
Future<void> _reveal(BuildContext target, Duration duration) async {
  final object = target.findRenderObject();
  final scrollable = Scrollable.maybeOf(target);
  if (object == null || scrollable == null || !object.attached) return;
  final viewport = RenderAbstractViewport.maybeOf(object);
  if (viewport == null) return;
  final position = scrollable.position;
  final pad = FormScrollScope.paddingOf(target, listen: false);
  final top = viewport.getOffsetToReveal(object, 0).offset - pad.top;
  final bottom = viewport.getOffsetToReveal(object, 1).offset + pad.bottom;
  var to = position.pixels;
  if (to < bottom) to = bottom;
  if (to > top) to = top;
  to = to.clamp(position.minScrollExtent, position.maxScrollExtent);
  if ((to - position.pixels).abs() < 0.5) return;
  if (duration == Duration.zero) {
    position.jumpTo(to);
  } else {
    await position.animateTo(to, duration: duration, curve: UmoMotion.ease);
  }
}
