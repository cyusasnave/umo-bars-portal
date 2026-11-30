import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_page.dart';

/// Layout for a tab root: fixed top bar over scrolling content, which fades
/// under the bar once scrolled (200 ms) and leaves room for the tab bar below.
/// Pull to refresh works in every state (the list always scrolls) with a light
/// haptic at the threshold.
///
/// The list uses the route's primary scroll controller unless [controller] is
/// given, so tapping the current tab can scroll it to the top.
class TabRootScaffold extends StatefulWidget {
  const TabRootScaffold({
    super.key,
    required this.title,
    required this.children,
    this.leading,
    this.trailing = const [],
    this.onRefresh,
    this.controller,
  });

  final String title;
  final List<Widget> children;
  final Widget? leading;
  final List<Widget> trailing;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;

  @override
  State<TabRootScaffold> createState() => _TabRootScaffoldState();
}

class _TabRootScaffoldState extends State<TabRootScaffold> {
  bool _scrolled = false;
  double _pull = 0;
  bool _armed = false;

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final scrolled = n.metrics.pixels > 24;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    if (widget.onRefresh != null) _trackPull(n);
    return false;
  }

  /// Mirrors RefreshIndicator's arming point (a sixth of the viewport).
  void _trackPull(ScrollNotification n) {
    final m = n.metrics;
    switch (n) {
      case ScrollStartNotification():
        _pull = 0;
        _armed = false;
      case OverscrollNotification(:final dragDetails, :final overscroll)
          when dragDetails != null:
        _pull = math.max(0, _pull - overscroll);
      case ScrollUpdateNotification(:final dragDetails, :final scrollDelta)
          when dragDetails != null:
        if (m.pixels < m.minScrollExtent) {
          _pull = m.minScrollExtent - m.pixels;
        } else if ((scrollDelta ?? 0) > 0) {
          _pull = math.max(0, _pull - scrollDelta!);
        }
      case ScrollEndNotification():
        _pull = 0;
        _armed = false;
      default:
        break;
    }
    if (!_armed && _pull >= m.viewportDimension / 6) {
      _armed = true;
      UmoHaptic.light.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    Widget list = ListView(
      controller: widget.controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        UmoSpace.gutter,
        top + 56 + 22,
        UmoSpace.gutter,
        124,
      ),
      children: widget.children,
    );
    if (widget.onRefresh != null) {
      list = RefreshIndicator.adaptive(
        onRefresh: widget.onRefresh!,
        edgeOffset: top + 56,
        child: list,
      );
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: UmoPage(
        child: Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: list,
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: top + 56 + 22,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _scrolled ? 1 : 0,
                    duration: UmoMotion.expand,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0, 0.82, 1],
                          colors: [
                            UmoColors.page,
                            UmoColors.page,
                            Color(0x00EEF1F9),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: top,
                child: UmoTopBar(
                  title: widget.title,
                  leading: widget.leading,
                  trailing: widget.trailing,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Layout for a pushed screen: the floating back button, optional actions, a
/// 34 pt title that scrolls with the content, blocks [spacing] apart, and a
/// top edge mask so rows fade under the back button. Screens drawn over the
/// tab bar (Settings, Change password) pass [tabBar] false for a 48 pt bottom.
class PushedScaffold extends StatelessWidget {
  const PushedScaffold({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.subtitle,
    this.tabBar = true,
    this.backLabel,
    this.onBack,
    this.spacing = UmoSpace.pushedBlock,
    this.controller,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final List<Widget> actions;

  /// Drill-downs keep the tab bar (124 pt bottom room); screens on the root
  /// navigator cover it (48 pt).
  final bool tabBar;

  /// "Back to Home"; defaults to "Back".
  final String? backLabel;
  final VoidCallback? onBack;
  final double spacing;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final blocks = [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: UmoType.largeTitle),
            ),
            if (subtitle != null) Text(subtitle!, style: UmoType.meta),
          ],
        ),
      ),
      ...children,
    ];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: UmoColors.page,
        body: UmoPage(
          child: Stack(
            children: [
              _TopEdgeMask(
                top: top,
                child: ListView(
                  controller: controller,
                  padding: EdgeInsets.fromLTRB(
                    UmoSpace.gutter,
                    top + 60,
                    UmoSpace.gutter,
                    tabBar ? 124 : 48,
                  ),
                  children: [
                    for (var i = 0; i < blocks.length; i++) ...[
                      if (i > 0) SizedBox(height: spacing),
                      blocks[i],
                    ],
                  ],
                ),
              ),
              Positioned(
                left: 8,
                right: 8,
                top: top,
                height: 56,
                child: Row(
                  children: [
                    // 8 + 6 like the board and AuthScaffold: the circle lines
                    // up with the title's 20 pt inset.
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: UmoBackButton(label: backLabel, onTap: onBack),
                    ),
                    const Spacer(),
                    ...actions,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Content is clear until 24 pt above the safe top and fully shown 42 pt
/// below it (30 → 96 on a 54 pt status bar), under the floating back button.
class _TopEdgeMask extends StatelessWidget {
  const _TopEdgeMask({required this.top, required this.child});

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
            stops: [0, stop(math.max(0, top - 24)), stop(top + 42), 1],
            colors: const [
              Color(0x00000000),
              Color(0x00000000),
              Color(0xFF000000),
              Color(0xFF000000),
            ],
          ).createShader(rect),
          child: child,
        );
      },
    );
  }
}
