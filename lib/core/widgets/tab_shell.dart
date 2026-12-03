import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';

class UmoTab {
  const UmoTab({required this.icon, required this.label, this.visible = true});

  final IconData icon;
  final String label;

  /// A hidden tab keeps its branch (indexes stay stable) but has no bar item.
  final bool visible;
}

/// Remembers the top route of one branch navigator, so tapping the current
/// tab can scroll the screen showing in it.
class TabStackObserver extends NavigatorObserver {
  Route<dynamic>? _top;

  /// The list on the top screen of this branch, when it uses the route's
  /// primary scroll controller (a ListView without its own controller does).
  ScrollController? get topScrollController {
    final route = _top;
    if (route is! ModalRoute) return null;
    final context = route.subtreeContext;
    return context == null ? null : PrimaryScrollController.maybeOf(context);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _top = route;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (identical(route, _top)) _top = previousRoute;
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (identical(route, _top)) _top = previousRoute;
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (identical(oldRoute, _top)) _top = newRoute;
  }
}

/// The approved BK-style bar: full width, white 92% with blur, equal tabs;
/// the current tab only colours its filled icon and label. Never hides on scroll.
class UmoTabShell extends StatefulWidget {
  const UmoTabShell({
    super.key,
    required this.navigationShell,
    required this.tabs,
    this.observers = const [],
    this.resetOnSelect,
  });

  final StatefulNavigationShell navigationShell;

  /// One per branch, in branch order.
  final List<UmoTab> tabs;

  /// One per branch, in branch order (the same instances given to the
  /// branches), for tapping the current tab.
  final List<TabStackObserver> observers;

  /// True when a branch's kept stack must be dropped as it is selected, so
  /// it opens on its root.
  final bool Function(int branch)? resetOnSelect;

  @override
  State<UmoTabShell> createState() => _UmoTabShellState();
}

class _UmoTabShellState extends State<UmoTabShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    value: 1,
  );
  bool _rising = false;
  int? _pending;

  StatefulNavigationShell get _shell => widget.navigationShell;

  @override
  void didUpdateWidget(UmoTabShell old) {
    super.didUpdateWidget(old);
    if (old.navigationShell.currentIndex != _shell.currentIndex) {
      _pending = null;
      _fadeIn();
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  void _fadeIn() {
    if (UmoMotion.reduced(context)) {
      _fade.value = 1;
      return;
    }
    _rising = true;
    _fade.value = 0;
    _fade.animateTo(1, duration: UmoMotion.tabIn, curve: UmoMotion.ease);
  }

  Future<void> _select(int index) async {
    UmoHaptic.selection.play();
    if (index == _shell.currentIndex) {
      _reselect(index);
      return;
    }
    if (UmoMotion.reduced(context)) {
      _goBranch(index);
      return;
    }
    setState(() => _pending = index);
    _rising = false;
    // An interrupted fade never completes, so only the last tap navigates.
    await _fade.animateTo(
      0,
      duration: UmoMotion.tabOut,
      curve: UmoMotion.easeIn,
    );
    if (!mounted || _pending != index) return;
    _goBranch(index);
  }

  void _goBranch(int index) => _shell.goBranch(
    index,
    initialLocation: widget.resetOnSelect?.call(index) ?? false,
  );

  /// Canvas 9: the first tap scrolls the showing screen to the top, the next
  /// one pops the tab back to its root.
  void _reselect(int index) {
    final controller = index < widget.observers.length
        ? widget.observers[index].topScrollController
        : null;
    final positions = controller?.positions.where(
      (p) => p.hasPixels && p.pixels > p.minScrollExtent + 0.5,
    );
    if (positions != null && positions.isNotEmpty) {
      final reduced = UmoMotion.reduced(context);
      for (final position in positions.toList()) {
        if (reduced) {
          position.jumpTo(position.minScrollExtent);
        } else {
          position.animateTo(
            position.minScrollExtent,
            duration: UmoMotion.push,
            curve: UmoMotion.ease,
          );
        }
      }
      return;
    }
    _shell.goBranch(index, initialLocation: true);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final barBottom = math.max(bottomInset - 8, 8.0);
    final selected = _pending ?? _shell.currentIndex;
    return Scaffold(
      backgroundColor: UmoColors.page,
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _fade,
              builder: (context, child) => Opacity(
                opacity: _fade.value,
                child: Transform.translate(
                  offset: Offset(
                    0,
                    _rising ? UmoMotion.tabRise * (1 - _fade.value) : 0,
                  ),
                  child: child,
                ),
              ),
              child: _shell,
            ),
          ),
          // Content fades softly under the bar instead of stopping at a line.
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 130,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, 0.7, 1],
                    colors: [
                      Color(0x00EEF1F9),
                      Color(0x99EEF1F9),
                      Color(0xD9EEF1F9),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Semantics(
        container: true,
        explicitChildNodes: true,
        label: context.l10n.tabBarA11y,
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                boxShadow: UmoShadow.tabBar,
              ),
              padding: EdgeInsets.fromLTRB(6, 8, 6, barBottom),
              child: Row(
                children: [
                  for (var i = 0; i < widget.tabs.length; i++)
                    if (widget.tabs[i].visible)
                      Expanded(
                        child: _TabButton(
                          tab: widget.tabs[i],
                          selected: i == selected,
                          onTap: () => _select(i),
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

class _TabButton extends StatefulWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final UmoTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_TabButton> createState() => _TabButtonState();
}

class _TabButtonState extends State<_TabButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.selected ? UmoColors.primary : UmoColors.tabInactive;
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.tab.label,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: SizedBox(
          height: 50,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              AnimatedScale(
                scale: _down ? 0.92 : 1,
                duration: UmoMotion.press,
                curve: UmoMotion.ease,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: color),
                  duration: UmoMotion.select,
                  builder: (context, c, _) => Icon(
                    widget.tab.icon,
                    size: 26,
                    fill: widget.selected ? 1 : 0,
                    color: c,
                  ),
                ),
              ),
              // Like the system tab bar, labels stop growing at the largest
              // standard size (26 + 4 + 14 × 1.35 fits the 50 pt item); longer
              // fr/rw labels shrink rather than clip.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.tab.label,
                  maxLines: 1,
                  softWrap: false,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.35),
                  style: UmoType.tab.copyWith(
                    color: color,
                    fontWeight: widget.selected
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
