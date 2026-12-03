import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';

OverlayEntry? _current;

/// Dark toast for completed actions, announced to screen readers. It sits
/// 104 pt above the bottom (over the tab bar, also on Settings), 34 pt with
/// [aboveTabBar] false, or at [bottom] (Change password: 114). A new toast
/// replaces the one on screen. Rises 12 pt and fades in over 200 ms, stays
/// 2.8 s, fades out over 200 ms; Reduce Motion fades without rising.
void showUmoToast(
  BuildContext context,
  String message, {
  bool aboveTabBar = true,
  double? bottom,
  bool error = false,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    Directionality.of(context),
  );
  dismissUmoToast();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _Toast(
      message: message,
      error: error,
      bottom: bottom ?? (aboveTabBar ? 104.0 : 34.0),
      onDone: () {
        if (_current == entry) _current = null;
        entry.remove();
      },
    ),
  );
  _current = entry;
  overlay.insert(entry);
}

/// A context inside one of the root overlay's entries, as [showUmoToast]
/// needs when the screen that asked is gone (the navigator's own context has
/// no Overlay above it).
BuildContext? rootOverlayContext(GlobalKey<NavigatorState> navigatorKey) {
  final overlay = navigatorKey.currentState?.overlay;
  if (overlay == null || !overlay.mounted) return null;
  BuildContext? inside;
  void visit(Element element) {
    if (inside != null) return;
    if (Overlay.maybeOf(element) != null) {
      inside = element;
    } else {
      element.visitChildElements(visit);
    }
  }

  overlay.context.visitChildElements(visit);
  return inside;
}

/// Removes the toast on screen at once, if any.
void dismissUmoToast() {
  final entry = _current;
  _current = null;
  // Its state is disposed with it, so its own timer never removes it again.
  entry?.remove();
}

class _Toast extends StatefulWidget {
  const _Toast({
    required this.message,
    required this.error,
    required this.bottom,
    required this.onDone,
  });

  final String message;
  final bool error;
  final double bottom;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> {
  bool _shown = false;
  bool _leaving = false;
  Timer? _hold;
  Timer? _out;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
    _hold = Timer(UmoMotion.toastFade + UmoMotion.toastHold, () {
      if (!mounted) return;
      setState(() {
        _shown = false;
        _leaving = true;
      });
      _out = Timer(UmoMotion.toastFade, widget.onDone);
    });
  }

  @override
  void dispose() {
    _hold?.cancel();
    _out?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    // Only the way in rises; the way out is a plain fade.
    final rise = !_shown && !reduced && !_leaving;
    return Positioned(
      left: 16,
      right: 16,
      bottom: widget.bottom,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: AnimatedOpacity(
            opacity: _shown ? 1 : 0,
            duration: UmoMotion.toastFade,
            curve: _shown ? UmoMotion.ease : UmoMotion.easeIn,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: rise ? UmoMotion.toastRise : 0),
              duration: UmoMotion.toastFade,
              curve: UmoMotion.ease,
              builder: (context, dy, child) =>
                  Transform.translate(offset: Offset(0, dy), child: child),
              child: Material(
                type: MaterialType.transparency,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: UmoColors.toast,
                    borderRadius: BorderRadius.circular(UmoRadius.toast),
                    boxShadow: UmoShadow.toast,
                  ),
                  child: Row(
                    spacing: 12,
                    children: [
                      Icon(
                        widget.error
                            ? Symbols.error_rounded
                            : Symbols.check_circle_rounded,
                        fill: 1,
                        size: 22,
                        color: widget.error
                            ? UmoColors.toastError
                            : UmoColors.toastSuccess,
                      ),
                      Expanded(
                        child: Text(widget.message, style: UmoType.toast),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
