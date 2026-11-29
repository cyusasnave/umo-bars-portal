import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';

/// Dark toast for completed actions; sits above the tab bar when there is one
/// and is announced to screen readers.
void showUmoToast(
  BuildContext context,
  String message, {
  bool aboveTabBar = true,
  bool error = false,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    Directionality.of(context),
  );
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _Toast(
      message: message,
      error: error,
      bottom: aboveTabBar ? 104.0 : 34.0,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
    Future.delayed(UmoMotion.close + UmoMotion.toastHold, () {
      if (mounted) setState(() => _shown = false);
      Future.delayed(UmoMotion.close, widget.onDone);
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    return Positioned(
      left: 16,
      right: 16,
      bottom: widget.bottom,
      child: IgnorePointer(
        child: AnimatedSlide(
          offset: _shown || reduced ? Offset.zero : const Offset(0, 0.4),
          duration: UmoMotion.close,
          curve: _shown ? UmoMotion.ease : UmoMotion.easeIn,
          child: AnimatedOpacity(
            opacity: _shown ? 1 : 0,
            duration: UmoMotion.close,
            child: Material(
              color: UmoColors.toast,
              borderRadius: BorderRadius.circular(16),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  spacing: 12,
                  children: [
                    Icon(
                      widget.error ? Symbols.error_rounded : Symbols.check_circle_rounded,
                      fill: 1,
                      size: 22,
                      color: widget.error ? const Color(0xFFF87171) : const Color(0xFF4ADE80),
                    ),
                    Expanded(
                      child: Text(
                        widget.message,
                        style: UmoType.meta.copyWith(
                          color: UmoColors.onPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
