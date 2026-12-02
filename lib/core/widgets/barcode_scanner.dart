import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:url_launcher/url_launcher.dart';

/// Outside the frame the camera is dimmed to 55% black.
const _dim = Color(0x8C000000);
const _frameRadius = 20.0;
const _frameStroke = 3.0;

/// Opens the full-screen barcode scanner over the current screen (root
/// navigator: it covers the form and the tab bar) and returns the first
/// non-empty code it reads, raw, or null when closed. Matching the code to a
/// product is the caller's job.
///
/// Back camera, one read (no duplicates), the success haptic on a read; a
/// framed cut-out (only codes inside it count), Close at the top left and
/// the torch at the top right when the phone has one. The camera stops
/// while the app is in the background. A refused camera shows "Allow camera
/// access in Settings to scan barcodes." with Open Settings. Rises like a
/// full-screen form (350 ms up, 250 ms down); Reduce Motion fades.
Future<String?> showBarcodeScanner(BuildContext context, {String? title}) {
  final reduced = UmoMotion.reduced(context);
  return Navigator.of(context, rootNavigator: true).push<String>(
    PageRouteBuilder<String>(
      fullscreenDialog: true,
      opaque: true,
      transitionDuration: reduced ? UmoMotion.reducedFade : UmoMotion.formOpen,
      reverseTransitionDuration: reduced
          ? UmoMotion.reducedFade
          : UmoMotion.formClose,
      pageBuilder: (_, _, _) => _ScannerScreen(title: title),
      transitionsBuilder: (context, animation, _, child) {
        if (UmoMotion.reduced(context)) {
          return FadeTransition(opacity: animation, child: child);
        }
        return SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
            CurvedAnimation(
              parent: animation,
              curve: UmoMotion.ease,
              reverseCurve: UmoMotion.easeIn,
            ),
          ),
          child: child,
        );
      },
    ),
  );
}

class _ScannerScreen extends StatefulWidget {
  const _ScannerScreen({this.title});

  final String? title;

  @override
  State<_ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<_ScannerScreen>
    with WidgetsBindingObserver {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
  );
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final value = _controller.value;
    final denied =
        value.error?.errorCode == MobileScannerErrorCode.permissionDenied;
    // While the permission prompt is up the camera isn't running yet.
    if (!value.isInitialized && !denied) return;
    switch (state) {
      case AppLifecycleState.resumed:
        // Back from Settings, perhaps with the camera allowed now.
        unawaited(_start());
      case AppLifecycleState.inactive:
        if (!denied) unawaited(_controller.stop());
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        return;
    }
  }

  Future<void> _start() async {
    try {
      await _controller.start();
    } catch (_) {
      // The error lands in the controller's value and is drawn from there.
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done || !mounted) return;
    for (final barcode in capture.barcodes) {
      final code = barcode.rawValue;
      if (code == null || code.trim().isEmpty) continue;
      _done = true;
      unawaited(UmoHaptic.success.play());
      Navigator.of(context).pop(code);
      return;
    }
  }

  Future<void> _openSettings() async {
    if (Platform.isIOS) {
      await launchUrl(Uri.parse('app-settings:'));
    } else {
      // Android has no settings link here; asking again shows the system
      // prompt unless the user chose "Don't ask again".
      await _start();
    }
  }

  void _close() => Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = widget.title ?? l10n.scannerTitle;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: Material(
          color: Colors.black,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final frame = _frameRect(context, constraints.biggest);
              return Stack(
                fit: StackFit.expand,
                children: [
                  ExcludeSemantics(
                    child: MobileScanner(
                      controller: _controller,
                      onDetect: _onDetect,
                      scanWindow: frame,
                      errorBuilder: (context, error) => const SizedBox(),
                    ),
                  ),
                  ValueListenableBuilder<MobileScannerState>(
                    valueListenable: _controller,
                    builder: (context, state, _) {
                      final error = state.error;
                      if (error != null) {
                        return _Problem(
                          denied:
                              error.errorCode ==
                              MobileScannerErrorCode.permissionDenied,
                          onOpenSettings: _openSettings,
                          onRetry: _start,
                        );
                      }
                      return _Viewfinder(frame: frame, hint: l10n.scannerHint);
                    },
                  ),
                  _TopBar(
                    title: title,
                    controller: _controller,
                    onClose: _close,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// The cut-out: 40 pt from each side, 0.62 as tall as wide (barcodes are
  /// wide), a little above the middle.
  Rect _frameRect(BuildContext context, Size size) {
    final width = (size.width - 80).clamp(200.0, 420.0);
    final height = width * 0.62;
    final padding = MediaQuery.paddingOf(context);
    final centreY =
        padding.top + (size.height - padding.top - padding.bottom) * 0.45;
    return Rect.fromCenter(
      center: Offset(size.width / 2, centreY),
      width: width,
      height: height,
    );
  }
}

/// The dimmed surround, the white frame and the hint under it.
class _Viewfinder extends StatelessWidget {
  const _Viewfinder({required this.frame, required this.hint});

  final Rect frame;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(child: CustomPaint(painter: _FramePainter(frame))),
        Positioned(
          left: 24,
          right: 24,
          top: frame.bottom + 20,
          child: Text(
            hint,
            textAlign: TextAlign.center,
            style: UmoType.notice.copyWith(color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter(this.frame);

  final Rect frame;

  @override
  void paint(Canvas canvas, Size size) {
    final cutOut = RRect.fromRectAndRadius(
      frame,
      const Radius.circular(_frameRadius),
    );
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRRect(cutOut),
      Paint()..color = _dim,
    );
    canvas.drawRRect(
      cutOut,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = _frameStroke,
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.frame != frame;
}

/// Close, the title and the torch, under the status bar.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.controller,
    required this.onClose,
  });

  final String title;
  final MobileScannerController controller;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 8,
            children: [
              UmoCircleButton.compact(
                icon: Symbols.close_rounded,
                label: l10n.close,
                onTap: onClose,
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: UmoType.bodySemibold.copyWith(color: Colors.white),
                  ),
                ),
              ),
              ValueListenableBuilder<MobileScannerState>(
                valueListenable: controller,
                builder: (context, state, _) {
                  final torch = state.torchState;
                  if (state.error != null || torch == TorchState.unavailable) {
                    return const SizedBox.square(dimension: 48);
                  }
                  return _TorchButton(
                    on: torch == TorchState.on,
                    onTap: () => unawaited(controller.toggleTorch()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The torch toggle: the pushbar's 44 pt white circle, the glyph filled
/// while the torch is on.
class _TorchButton extends StatelessWidget {
  const _TorchButton({required this.on, required this.onTap});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      toggled: on,
      child: Pressable(
        onTap: onTap,
        scale: 0.94,
        haptic: UmoHaptic.selection,
        semanticLabel: on ? l10n.scannerTorchOff : l10n.scannerTorchOn,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: UmoColors.surface,
                shape: BoxShape.circle,
                boxShadow: UmoShadow.circleButton,
              ),
              child: Icon(
                on
                    ? Symbols.flashlight_on_rounded
                    : Symbols.flashlight_off_rounded,
                size: 22,
                fill: on ? 1 : 0,
                color: UmoColors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The camera couldn't start: refused (Open Settings) or anything else
/// (Try again).
class _Problem extends StatelessWidget {
  const _Problem({
    required this.denied,
    required this.onOpenSettings,
    required this.onRetry,
  });

  final bool denied;
  final VoidCallback onOpenSettings;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ColoredBox(
      color: Colors.black,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 72, 32, 24),
            child: Semantics(
              liveRegion: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      denied
                          ? Symbols.no_photography_rounded
                          : Symbols.error_rounded,
                      size: 44,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    denied
                        ? l10n.scannerCameraDenied
                        : l10n.scannerCameraFailed,
                    textAlign: TextAlign.center,
                    style: UmoType.body.copyWith(color: Colors.white),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: UmoButton(
                      label: denied ? l10n.openSettings : l10n.tryAgain,
                      onPressed: denied ? onOpenSettings : onRetry,
                      size: UmoButtonSize.compact,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
