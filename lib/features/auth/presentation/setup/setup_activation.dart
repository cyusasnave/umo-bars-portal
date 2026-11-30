import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_controller.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_style.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

/// The portal's five activation steps over a blurred, vignetted form. The
/// running row stays centred; on an error, the row turns red and Try again
/// sits at the bottom.
class SetupActivationOverlay extends StatefulWidget {
  const SetupActivationOverlay({
    super.key,
    required this.activation,
    required this.quantity,
    required this.paid,
    required this.onRetry,
  });

  final SetupActivation activation;
  final int quantity;

  /// The money already went through ("never asks to pay again").
  final bool paid;
  final VoidCallback onRetry;

  @override
  State<SetupActivationOverlay> createState() => _SetupActivationOverlayState();
}

class _SetupActivationOverlayState extends State<SetupActivationOverlay> {
  static const _gap = 16.0;
  final _rowKeys = List.generate(5, (_) => GlobalKey());
  List<double> _heights = List.filled(5, 24);

  void _measure() {
    final heights = [
      for (final key in _rowKeys)
        (key.currentContext?.findRenderObject() as RenderBox?)?.size.height ??
            24,
    ];
    for (var i = 0; i < heights.length; i++) {
      if ((heights[i] - _heights[i]).abs() > 0.5) {
        if (mounted) setState(() => _heights = heights);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final l10n = context.l10n;
    final reduced = UmoMotion.reduced(context);
    final a = widget.activation;
    final current = math.min(a.act, 4);
    final labels = [
      l10n.setupActCompleting,
      l10n.setupActCreating(widget.quantity),
      l10n.setupActSubscription,
      l10n.setupActOptimizing,
      l10n.setupActReady,
    ];
    var shift = -12.0;
    for (var i = 0; i < current; i++) {
      shift -= _heights[i] + _gap;
    }
    final error = a.error;
    final failure = a.failure;
    final server =
        error == ActivationError.complete &&
            failure != null &&
            !failure.isNetwork
        ? failure.message
        : null;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduced ? UmoMotion.reducedFade : UmoMotion.close,
      builder: (context, t, child) => Stack(
        children: [
          Positioned.fill(
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 40 * t, sigmaY: 40 * t),
                child: Opacity(opacity: t, child: const _Vignette()),
              ),
            ),
          ),
          Positioned.fill(
            child: Opacity(opacity: t, child: child),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 40,
            right: 28,
            top: 0,
            bottom: 0,
            child: LayoutBuilder(
              builder: (context, constraints) => OverflowBox(
                alignment: Alignment.topLeft,
                minHeight: 0,
                maxHeight: double.infinity,
                child: Padding(
                  padding: EdgeInsets.only(top: constraints.maxHeight / 2),
                  child: Semantics(
                    liveRegion: true,
                    container: true,
                    label: labels[current],
                    excludeSemantics: true,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: shift),
                      duration: reduced
                          ? Duration.zero
                          : const Duration(milliseconds: 500),
                      curve: UmoMotion.ease,
                      builder: (context, dy, child) => Transform.translate(
                        offset: Offset(0, dy),
                        child: child,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: _gap,
                        children: [
                          for (var i = 0; i < 5; i++)
                            _ActRow(
                              key: _rowKeys[i],
                              text: labels[i],
                              done: a.act > i,
                              running: a.act == i && error == null,
                              failed: error != null && i == current,
                              opacity: math.max(
                                1 - (i - current).abs() * 0.2,
                                0.2,
                              ),
                              animate: !reduced,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (error != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: math.max(MediaQuery.paddingOf(context).bottom - 4, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  SetupAlert(
                    lead: widget.paid && error == ActivationError.complete
                        ? l10n.setupActPaidFailedLead
                        : l10n.setupActFailedLead,
                    body: server == null
                        ? (widget.paid
                              ? l10n.setupActPaidFailedBody
                              : l10n.setupActFailedBody)
                        : (widget.paid
                              ? l10n.setupActPaidServerBody(server)
                              : server),
                  ),
                  AuthButton(label: l10n.tryAgain, onPressed: widget.onRetry),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// White, clear in the middle (to 30% of 900 pt) and opaque at 900 pt.
class _Vignette extends StatelessWidget {
  const _Vignette();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(1.0, constraints.biggest.shortestSide);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 900 / side,
              colors: const [
                Color(0x00FFFFFF),
                Color(0x00FFFFFF),
                Colors.white,
              ],
              stops: const [0, 0.3, 1],
            ),
          ),
        );
      },
    );
  }
}

class _ActRow extends StatelessWidget {
  const _ActRow({
    super.key,
    required this.text,
    required this.done,
    required this.running,
    required this.failed,
    required this.opacity,
    required this.animate,
  });

  final String text;
  final bool done;
  final bool running;
  final bool failed;
  final double opacity;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final strong = running || failed;
    final Widget icon;
    if (failed) {
      icon = const Icon(
        Symbols.error_rounded,
        fill: 1,
        size: 24,
        color: AuthColors.danger,
      );
    } else if (running) {
      icon = const AuthSpinner(size: 20, strokeWidth: 2.5);
    } else if (done) {
      icon = const Icon(
        Symbols.check_circle_rounded,
        fill: 1,
        size: 24,
        color: SetupColors.doneTick,
      );
    } else {
      icon = const Icon(
        Symbols.radio_button_unchecked_rounded,
        size: 24,
        color: SetupColors.ring,
      );
    }
    return AnimatedOpacity(
      opacity: opacity,
      duration: animate ? const Duration(milliseconds: 500) : Duration.zero,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          SizedBox.square(dimension: 24, child: Center(child: icon)),
          Expanded(
            child: Text(
              text,
              style: setupText(
                17,
                24,
                weight: strong ? FontWeight.w600 : FontWeight.w400,
                color: done || strong
                    ? AuthColors.text
                    : AuthColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Free trial started" / "Payment received · RWF …" over Home, in the root
/// overlay so it outlives Setup. Hides after 4 s.
void showSetupDoneToast(
  BuildContext context, {
  required String title,
  String? body,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  SemanticsService.sendAnnouncement(
    View.of(context),
    body == null ? title : '$title. $body',
    Directionality.of(context),
  );
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) =>
        _DoneToast(title: title, body: body, onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _DoneToast extends StatefulWidget {
  const _DoneToast({
    required this.title,
    required this.body,
    required this.onDone,
  });

  final String title;
  final String? body;
  final VoidCallback onDone;

  @override
  State<_DoneToast> createState() => _DoneToastState();
}

class _DoneToastState extends State<_DoneToast> {
  static const _fade = Duration(milliseconds: 250);
  static const _hold = Duration(seconds: 4);
  bool _shown = false;
  Timer? _hide;
  Timer? _remove;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
    _hide = Timer(_hold, () {
      if (mounted) setState(() => _shown = false);
      _remove = Timer(_fade, widget.onDone);
    });
  }

  @override
  void dispose() {
    _hide?.cancel();
    _remove?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Above the tab bar Home opens with.
    return Positioned(
      left: 16,
      right: 16,
      bottom: 104,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: _shown ? 1 : 0,
          duration: _fade,
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: SetupColors.dark,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: SetupColors.toastShadow,
                    offset: Offset(0, 8),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  const Icon(
                    Symbols.check_circle_rounded,
                    fill: 1,
                    size: 22,
                    color: SetupColors.toastIcon,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          widget.title,
                          style: setupText(
                            15,
                            20,
                            weight: FontWeight.w600,
                            color: Colors.white,
                            tabular: true,
                          ),
                        ),
                        if (widget.body != null)
                          Text(
                            widget.body!,
                            style: setupText(
                              13,
                              18,
                              color: SetupColors.toastBody,
                              tabular: true,
                            ),
                          ),
                      ],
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
