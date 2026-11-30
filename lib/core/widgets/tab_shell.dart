import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';

class UmoTab {
  const UmoTab({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// The approved BK-style bar: full width, white 92% with blur, five equal tabs;
/// the current tab only colours its filled icon and label. Never hides on scroll.
class UmoTabShell extends StatelessWidget {
  const UmoTabShell({
    super.key,
    required this.navigationShell,
    required this.tabs,
  });

  final StatefulNavigationShell navigationShell;
  final List<UmoTab> tabs;

  void _select(int index) {
    UmoHaptic.selection.play();
    // Tapping the current tab returns its stack to the root.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final barBottom = math.max(bottomInset - 8, 8.0);
    return Scaffold(
      backgroundColor: UmoColors.page,
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(child: navigationShell),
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
                    colors: [Color(0x00EEF1F9), Color(0x99EEF1F9), Color(0xD9EEF1F9)],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ClipRect(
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
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    child: _TabButton(
                      tab: tabs[i],
                      selected: i == navigationShell.currentIndex,
                      onTap: () => _select(i),
                    ),
                  ),
              ],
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
              Text(
                widget.tab.label,
                maxLines: 1,
                softWrap: false,
                style: UmoType.tab.copyWith(
                  color: color,
                  fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
