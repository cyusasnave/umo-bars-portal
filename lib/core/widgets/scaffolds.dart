import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_page.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';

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
  }) : header = const [],
       body = const [],
       bodyKey = null,
       contentTop = 56 + 22,
       _slivers = false;

  /// A lazily built list screen (Orders): the same bar, top fade and pull to
  /// refresh over a [CustomScrollView] that starts [contentTop] under the
  /// status bar (56: Orders' tabs sit right under the bar), 16 pt gutters and
  /// 124 pt at the bottom for the tab bar. Dragging the list closes the
  /// keyboard.
  ///
  /// [header] (tabs, period row, search, chips) and [body] (a skeleton, a
  /// state card or [PagedCardSliver]) are slivers; wrap boxes in
  /// [SliverToBoxAdapter]. When [bodyKey] changes (a tab switch) the old body
  /// fades out in 75 ms and the new one in over 150 ms; Reduce Motion swaps
  /// them. Leave [controller] null to keep the tab bar's scroll-to-top.
  const TabRootScaffold.slivers({
    super.key,
    required this.title,
    required this.body,
    this.header = const [],
    this.bodyKey,
    this.leading,
    this.trailing = const [],
    this.onRefresh,
    this.controller,
    this.contentTop = 56,
  }) : children = const [],
       _slivers = true;

  final String title;
  final List<Widget> children;
  final Widget? leading;
  final List<Widget> trailing;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;
  final List<Widget> header;
  final List<Widget> body;
  final Object? bodyKey;
  final double contentTop;
  final bool _slivers;

  @override
  State<TabRootScaffold> createState() => _TabRootScaffoldState();
}

typedef _Body = ({Object? key, List<Widget> slivers});

class _TabRootScaffoldState extends State<TabRootScaffold>
    with SingleTickerProviderStateMixin {
  final _pull = _PullHaptic();
  bool _scrolled = false;
  late final AnimationController _bodyFade = AnimationController(
    vsync: this,
    value: 1,
  );
  _Body? _outgoing;
  int _swap = 0;

  @override
  void didUpdateWidget(TabRootScaffold old) {
    super.didUpdateWidget(old);
    if (widget._slivers && old.bodyKey != widget.bodyKey) {
      _swapBody(old);
    }
  }

  @override
  void dispose() {
    _bodyFade.dispose();
    super.dispose();
  }

  void _swapBody(TabRootScaffold old) {
    final run = ++_swap;
    if (UmoMotion.reduced(context)) {
      _outgoing = null;
      _bodyFade.value = 1;
      return;
    }
    // Quick switches keep fading what is on screen, then show the latest.
    _outgoing ??= (key: old.bodyKey, slivers: old.body);
    _bodyFade
        .animateTo(0, duration: UmoMotion.tabOut, curve: UmoMotion.easeIn)
        .then((_) {
          if (!mounted || run != _swap) return;
          setState(() => _outgoing = null);
          _bodyFade.animateTo(
            1,
            duration: UmoMotion.tabIn,
            curve: UmoMotion.ease,
          );
        });
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final scrolled = n.metrics.pixels > 24;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    if (widget.onRefresh != null) _pull.track(n);
    return false;
  }

  Widget _sliverList(double top) {
    final shown = _outgoing ?? (key: widget.bodyKey, slivers: widget.body);
    return CustomScrollView(
      controller: widget.controller,
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            UmoSpace.gutter,
            top + widget.contentTop,
            UmoSpace.gutter,
            124,
          ),
          sliver: SliverMainAxisGroup(
            slivers: [
              ...widget.header,
              SliverFadeTransition(
                opacity: _bodyFade,
                sliver: SliverMainAxisGroup(
                  key: ValueKey(('body', shown.key)),
                  slivers: shown.slivers,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    Widget list = widget._slivers
        ? _sliverList(top)
        : ListView(
            controller: widget.controller,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              UmoSpace.gutter,
              top + widget.contentTop,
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
              _TopFade(top: top, shown: _scrolled),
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
///
/// [bottomBar] (the sale screen's Receipt) is pinned under the scroll with
/// padding 12 16 12, just above the tab bar (12 16 34 over the home
/// indicator when [tabBar] is false), and rides up with the keyboard; the
/// scroll then ends 24 pt above it. [onRefresh] adds pull to refresh with the
/// light haptic at the threshold.
///
/// Canvas 4 additions:
/// - [titleStyle]: a details screen's 30/36 700 title ([UmoType.detailTitle]);
/// - [titleFooter]: a block 2 pt under the subtitle (the product's chip row,
///   a Wrap 6/6), part of the title block;
/// - [actions] sit 4 pt apart (Products' ⋯ and +);
/// - [bottomBarBacking]: the ".stickybar" backing, page colour fading in over
///   the bar's top 22%, so the page shapes stay out from under a form's
///   button;
/// - [animateBottomBar]: the bar slides in and out (size 200 ms + fade
///   150 ms; Reduce Motion: fade only) as [bottomBar] turns non-null and
///   null (Portion sizes' bar appears once something changed). The scroll
///   then always ends 24 pt above the bar's place.
class PushedScaffold extends StatefulWidget {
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
    this.bottomBar,
    this.subtitleGap = 6,
    this.onRefresh,
    this.titleStyle,
    this.titleFooter,
    this.bottomBarBacking = false,
    this.animateBottomBar = false,
    this.collapsingTitle = false,
  }) : slivers = const [],
       _slivers = false;

  /// A lazily built pushed list (Clients): the title block, then [slivers]
  /// ([spacing] apart; wrap boxes in [SliverToBoxAdapter]) in a
  /// [CustomScrollView] that closes the keyboard on drag. With
  /// [collapsingTitle] (Canvas 9 "Large title") the small title (17/22 600,
  /// centred) fades into the bar, rising 4 pt in 150 ms, once the large title
  /// has passed under it, and the page-colour top fade appears; Reduce Motion
  /// fades without moving.
  const PushedScaffold.slivers({
    super.key,
    required this.title,
    required this.slivers,
    this.actions = const [],
    this.subtitle,
    this.tabBar = true,
    this.backLabel,
    this.onBack,
    this.spacing = UmoSpace.pushedBlock,
    this.controller,
    this.bottomBar,
    this.subtitleGap = 6,
    this.onRefresh,
    this.titleStyle,
    this.titleFooter,
    this.bottomBarBacking = false,
    this.animateBottomBar = false,
    this.collapsingTitle = true,
  }) : children = const [],
       _slivers = true;

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final List<Widget> slivers;
  final List<Widget> actions;

  /// Drill-downs keep the tab bar (124 pt bottom room); screens on the root
  /// navigator cover it (48 pt).
  final bool tabBar;

  /// "Back to Home"; defaults to "Back".
  final String? backLabel;
  final VoidCallback? onBack;
  final double spacing;
  final ScrollController? controller;
  final Widget? bottomBar;

  /// Title to subtitle: 6 pt (Settings), 4 pt on the sale screen.
  final double subtitleGap;
  final Future<void> Function()? onRefresh;
  final bool collapsingTitle;

  /// Defaults to [UmoType.largeTitle] (34/41 700).
  final TextStyle? titleStyle;
  final Widget? titleFooter;
  final bool bottomBarBacking;
  final bool animateBottomBar;
  final bool _slivers;

  @override
  State<PushedScaffold> createState() => _PushedScaffoldState();
}

class _PushedScaffoldState extends State<PushedScaffold> {
  final _pull = _PullHaptic();
  final _titleKey = GlobalKey();
  bool _collapsed = false;

  bool get _listens => widget.collapsingTitle || widget.onRefresh != null;

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (widget.collapsingTitle) {
      // Collapsed once the title's bottom (60 pt under the status bar at
      // rest) has gone above the bar's bottom (56 pt under it).
      final height = _titleKey.currentContext?.size?.height ?? 41;
      final collapsed = n.metrics.pixels > height + 4;
      if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
    }
    if (widget.onRefresh != null) _pull.track(n);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final bar = widget.bottomBar;
    final hasBarArea = bar != null || widget.animateBottomBar;
    final scrollBottom = hasBarArea ? 24.0 : (widget.tabBar ? 124.0 : 48.0);
    final titleStyle = widget.titleStyle ?? UmoType.largeTitle;
    final padding = EdgeInsets.fromLTRB(
      UmoSpace.gutter,
      top + 60,
      UmoSpace.gutter,
      scrollBottom,
    );
    final hideLargeTitle = widget.collapsingTitle && _collapsed;
    final titleBlock = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: widget.subtitleGap,
        children: [
          // Once collapsed, the small title in the bar is the header.
          ExcludeSemantics(
            excluding: hideLargeTitle,
            child: Semantics(
              header: true,
              // Stops growing where iOS's Large Title does (60 pt at AX5),
              // and only breaks between words.
              child: WholeWordsText(
                widget.title,
                key: _titleKey,
                style: titleStyle,
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 60 / (titleStyle.fontSize ?? 34)),
              ),
            ),
          ),
          if (widget.subtitle != null)
            Text(widget.subtitle!, style: UmoType.meta),
          if (widget.titleFooter case final footer?)
            Padding(padding: const EdgeInsets.only(top: 2), child: footer),
        ],
      ),
    );

    Widget scroll;
    if (widget._slivers) {
      scroll = CustomScrollView(
        controller: widget.controller,
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: padding,
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(child: titleBlock),
                for (final sliver in widget.slivers) ...[
                  SliverToBoxAdapter(child: SizedBox(height: widget.spacing)),
                  sliver,
                ],
              ],
            ),
          ),
        ],
      );
    } else {
      final blocks = [titleBlock, ...widget.children];
      scroll = ListView(
        controller: widget.controller,
        physics: widget.onRefresh != null
            ? const AlwaysScrollableScrollPhysics()
            : null,
        padding: padding,
        children: [
          for (var i = 0; i < blocks.length; i++) ...[
            if (i > 0) SizedBox(height: widget.spacing),
            blocks[i],
          ],
        ],
      );
    }
    if (widget.onRefresh != null) {
      scroll = RefreshIndicator.adaptive(
        onRefresh: widget.onRefresh!,
        edgeOffset: top + 56,
        child: scroll,
      );
    }
    if (_listens) {
      scroll = NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: scroll,
      );
    }

    Widget body = Stack(
      children: [
        _TopEdgeMask(top: top, child: scroll),
        if (widget.collapsingTitle) _TopFade(top: top, shown: _collapsed),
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
                child: UmoBackButton(
                  label: widget.backLabel,
                  onTap: widget.onBack,
                ),
              ),
              const Spacer(),
              for (var i = 0; i < widget.actions.length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                widget.actions[i],
              ],
            ],
          ),
        ),
        if (widget.collapsingTitle)
          Positioned(
            left: 0,
            right: 0,
            top: top,
            height: 56,
            child: _SmallTitle(title: widget.title, shown: _collapsed),
          ),
      ],
    );

    if (hasBarArea) {
      final double barBottom;
      if (widget.tabBar) {
        barBottom = 12;
      } else {
        // Read above the inner Scaffold, which hides the keyboard inset.
        final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
        barBottom = keyboard
            ? 12
            : math.max(
                UmoSpace.sheetBottom,
                MediaQuery.viewPaddingOf(context).bottom,
              );
      }
      Widget? barBox;
      if (bar != null) {
        barBox = Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, barBottom),
          child: bar,
        );
        if (widget.bottomBarBacking) {
          barBox = DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.22],
                colors: [Color(0x00EEF1F9), UmoColors.page],
              ),
            ),
            child: barBox,
          );
        }
      }
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: body),
          if (widget.animateBottomBar) _BarPresence(child: barBox) else barBox!,
          // Inside a tab, the shell's bar height (0 while the keyboard is up).
          if (widget.tabBar)
            Builder(
              builder: (context) =>
                  SizedBox(height: MediaQuery.paddingOf(context).bottom),
            ),
        ],
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: UmoColors.page,
        body: UmoPage(child: body),
      ),
    );
  }
}

/// A bottom bar that comes and goes: its room opens and closes in 200 ms
/// while it fades in 150 ms (out in 90); Reduce Motion only fades.
class _BarPresence extends StatelessWidget {
  const _BarPresence({required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    final shown = child;
    return AnimatedSize(
      duration: reduced ? Duration.zero : UmoMotion.expand,
      curve: UmoMotion.ease,
      // Anchored at the bottom, so the bar rises into view.
      alignment: Alignment.bottomCenter,
      child: AnimatedSwitcher(
        duration: UmoMotion.select,
        reverseDuration: UmoMotion.fadeOut,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.bottomCenter,
          children: [...previous, ?current],
        ),
        child: shown == null
            ? const SizedBox(key: ValueKey(false), width: double.infinity)
            : KeyedSubtree(key: const ValueKey(true), child: shown),
      ),
    );
  }
}

/// The pushed bar's small title: 17/22 600, centred clear of the side
/// buttons, scaled down rather than cut. Read only while shown.
class _SmallTitle extends StatelessWidget {
  const _SmallTitle({required this.title, required this.shown});

  final String title;
  final bool shown;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    final text = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: UmoSpace.gutter + UmoTopBar.sideColumn,
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            maxLines: 1,
            softWrap: false,
            style: UmoType.bodySemibold,
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.35),
          ),
        ),
      ),
    );
    return IgnorePointer(
      child: Semantics(
        header: shown,
        excludeSemantics: !shown,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: shown ? 1 : 0),
          duration: UmoMotion.select,
          curve: shown ? UmoMotion.ease : UmoMotion.easeIn,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, reduced ? 0 : 4 * (1 - t)),
              child: child,
            ),
          ),
          child: text,
        ),
      ),
    );
  }
}

/// The 132 pt page-colour fade under the bar (stops 0 / .82 / 1), shown in
/// 200 ms once content scrolls under it. Not hit-testable.
class _TopFade extends StatelessWidget {
  const _TopFade({required this.top, required this.shown});

  final double top;
  final bool shown;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      height: top + 56 + 22,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: shown ? 1 : 0,
          duration: UmoMotion.expand,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.82, 1],
                colors: [UmoColors.page, UmoColors.page, Color(0x00EEF1F9)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Plays the light haptic once a pull passes RefreshIndicator's arming point
/// (a sixth of the viewport).
class _PullHaptic {
  double _pull = 0;
  bool _armed = false;

  void track(ScrollNotification n) {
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
