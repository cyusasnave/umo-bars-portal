import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/brand_background.dart';

/// The frame around Setup's five form steps: the glass back button (and
/// "Sign out" on the very first step), a scrolling column that fades under
/// the header, and the dock (alert, step bars, main button, secondary) that
/// rides above the keyboard. The dock fades out while activation runs.
class SetupShell extends StatefulWidget {
  const SetupShell({
    super.key,
    required this.stepKey,
    required this.children,
    required this.cta,
    this.onBack,
    this.headerTrailing,
    this.steps,
    this.alert,
    this.secondaryCta,
    this.toast,
    this.dockHidden = false,
    this.overlay,
    this.focusNodes = const [],
  });

  /// A new key replays the step entry and starts the scroll at the top.
  final Object stepKey;
  final List<Widget> children;
  final Widget cta;
  final VoidCallback? onBack;
  final Widget? headerTrailing;
  final Widget? steps;

  /// Above the step bars, 12 pt apart ("Not saved yet.").
  final Widget? alert;
  final Widget? secondaryCta;

  /// The "Removed …" toast; the scroll gains 60 pt while it shows.
  final Widget? toast;
  final bool dockHidden;

  /// Over everything (activation).
  final Widget? overlay;

  /// Focused fields are scrolled to the middle of the visible area.
  final List<FocusNode> focusNodes;

  @override
  State<SetupShell> createState() => _SetupShellState();
}

class _SetupShellState extends State<SetupShell> {
  final _scroll = ScrollController();
  double _dockHeight = 0;

  @override
  void initState() {
    super.initState();
    for (final node in widget.focusNodes) {
      node.addListener(_onFocus);
    }
  }

  @override
  void didUpdateWidget(SetupShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final node in oldWidget.focusNodes) {
      node.removeListener(_onFocus);
    }
    for (final node in widget.focusNodes) {
      node.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    for (final node in widget.focusNodes) {
      node.removeListener(_onFocus);
    }
    _scroll.dispose();
    super.dispose();
  }

  void _onFocus() {
    final node = widget.focusNodes.where((n) => n.hasFocus).firstOrNull;
    if (node == null) return;
    // Once right away, and again when the keyboard has finished rising.
    for (final ms in const [60, 360]) {
      Timer(Duration(milliseconds: ms), () => _centre(node));
    }
  }

  void _centre(FocusNode node) {
    if (!mounted || !node.hasFocus || !_scroll.hasClients) return;
    final box = node.context?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final media = MediaQuery.of(context);
    final top = media.padding.top + AuthScaffold.contentInset(context);
    final bottom = media.size.height - media.viewInsets.bottom - _dockHeight;
    final centre = box.localToGlobal(box.size.center(Offset.zero)).dy;
    final position = _scroll.position;
    final target = (_scroll.offset + centre - (top + bottom) / 2).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - _scroll.offset).abs() < 1) return;
    if (UmoMotion.reduced(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: UmoMotion.push,
        curve: UmoMotion.ease,
      );
    }
  }

  void _onDockSize(Size size) {
    if (mounted && size.height != _dockHeight) {
      setState(() => _dockHeight = size.height);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final safeTop = media.padding.top;
    final keyboard = media.viewInsets.bottom;
    final keyboardUp = keyboard > 0;
    final safeBottom = math.max(media.padding.bottom, 16.0);
    final toastSpace = widget.toast != null ? 60.0 : 0.0;

    final content = _EdgeFade(
      top: safeTop,
      child: SingleChildScrollView(
        key: ValueKey(widget.stepKey),
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
        padding: EdgeInsets.fromLTRB(
          20,
          safeTop + AuthScaffold.contentInset(context),
          20,
          24,
        ),
        child: StepEnter(
          key: ValueKey(widget.stepKey),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: widget.children,
          ),
        ),
      ),
    );

    final dock = AnimatedOpacity(
      opacity: widget.dockHidden ? 0 : 1,
      duration: const Duration(milliseconds: 200),
      child: IgnorePointer(
        ignoring: widget.dockHidden,
        child: _MeasureSize(
          onChange: _onDockSize,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              keyboardUp ? 12 : safeBottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.alert != null) ...[
                  widget.alert!,
                  const SizedBox(height: 12),
                ],
                if (widget.steps != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
                    child: widget.steps,
                  ),
                widget.cta,
                if (widget.secondaryCta != null) ...[
                  const SizedBox(height: 4),
                  widget.secondaryCta!,
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AuthColors.page,
      resizeToAvoidBottomInset: false,
      body: BrandBackground(
        child: Stack(
          children: [
            // The scroll ends where the dock starts, so content fades out
            // above the step bars instead of running under them.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: keyboard + _dockHeight + toastSpace,
              child: content,
            ),
            Positioned(left: 0, right: 0, bottom: keyboard, child: dock),
            if (widget.toast != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: keyboard + safeBottom + 76,
                child: widget.toast!,
              ),
            Positioned(
              left: 0,
              right: 0,
              top: safeTop,
              height: AuthScaffold.headerHeight(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  spacing: 12,
                  children: [
                    if (widget.onBack != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: AuthBackButton(onTap: widget.onBack!),
                      ),
                    const Spacer(),
                    ?widget.headerTrailing,
                  ],
                ),
              ),
            ),
            if (widget.overlay != null) Positioned.fill(child: widget.overlay!),
          ],
        ),
      ),
    );
  }
}

/// The light page for Setup's full-screen states (loading, pending, failed):
/// a centred message and optional bottom buttons, 16 pt from the sides.
class SetupPlainPage extends StatelessWidget {
  const SetupPlainPage({
    super.key,
    required this.child,
    this.bottom,
    this.headerTrailing,
  });

  final Widget child;
  final Widget? bottom;
  final Widget? headerTrailing;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottomPad = math.max(media.padding.bottom - 4, 16.0);
    // Equal top and bottom room keeps the message centred on the screen.
    final room = math.max(
      media.padding.top + AuthScaffold.contentInset(context),
      bottom == null ? 24.0 : bottomPad + 140,
    );
    return Scaffold(
      backgroundColor: AuthColors.page,
      resizeToAvoidBottomInset: false,
      body: BrandBackground(
        child: Stack(
          children: [
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: room),
                        child: Center(child: child),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (bottom != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: bottomPad,
                child: bottom!,
              ),
            if (headerTrailing != null)
              Positioned(
                top: media.padding.top,
                right: 8,
                height: AuthScaffold.headerHeight(context),
                child: Center(child: headerTrailing),
              ),
          ],
        ),
      ),
    );
  }
}

/// Fades content out under the floating header and at the very bottom.
class _EdgeFade extends StatelessWidget {
  const _EdgeFade({required this.top, required this.child});

  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        if (!h.isFinite || h <= 0) return child;
        double stop(double y) => (y / h).clamp(0.0, 1.0);
        return ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [
              0,
              stop(math.max(0, top - 14)),
              stop(top + 58),
              stop(h - 20),
              1,
            ],
            colors: const [
              Color(0x00000000),
              Color(0x00000000),
              Color(0xFF000000),
              Color(0xFF000000),
              Color(0x00000000),
            ],
          ).createShader(rect),
          child: child,
        );
      },
    );
  }
}

class _MeasureSize extends SingleChildRenderObjectWidget {
  const _MeasureSize({required this.onChange, required super.child});

  final ValueChanged<Size> onChange;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasureSize(onChange);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasureSize render) {
    render.onChange = onChange;
  }
}

class _RenderMeasureSize extends RenderProxyBox {
  _RenderMeasureSize(this.onChange);

  ValueChanged<Size> onChange;
  Size? _last;

  @override
  void performLayout() {
    super.performLayout();
    if (size == _last) return;
    _last = size;
    final measured = size;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(measured));
  }
}
