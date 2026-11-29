import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_page.dart';

/// Layout for a tab root: fixed top bar over scrolling content, which fades
/// under the bar once scrolled and leaves room for the tab bar below.
class TabRootScaffold extends StatefulWidget {
  const TabRootScaffold({
    super.key,
    required this.title,
    required this.children,
    this.leading,
    this.trailing = const [],
    this.onRefresh,
  });

  final String title;
  final List<Widget> children;
  final Widget? leading;
  final List<Widget> trailing;
  final Future<void> Function()? onRefresh;

  @override
  State<TabRootScaffold> createState() => _TabRootScaffoldState();
}

class _TabRootScaffoldState extends State<TabRootScaffold> {
  bool _scrolled = false;

  bool _onScroll(ScrollNotification n) {
    final scrolled = n.metrics.pixels > 24;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    Widget list = ListView(
      padding: EdgeInsets.fromLTRB(UmoSpace.gutter, top + 56 + 22, UmoSpace.gutter, 124),
      children: widget.children,
    );
    if (widget.onRefresh != null) {
      list = RefreshIndicator.adaptive(
        onRefresh: widget.onRefresh!,
        edgeOffset: top + 56,
        child: list,
      );
    }
    return UmoPage(
      child: Stack(
        children: [
          NotificationListener<ScrollNotification>(onNotification: _onScroll, child: list),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: top + 56 + 22,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _scrolled ? 1 : 0,
                duration: UmoMotion.select,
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
    );
  }
}

/// Layout for a pushed screen: back button, optional actions, a 34 pt title
/// that scrolls with the content.
class PushedScaffold extends StatelessWidget {
  const PushedScaffold({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: UmoColors.page,
      body: UmoPage(
        child: Stack(
          children: [
            ListView(
              // Drill-downs keep the tab bar (Canvas 9), so leave room for it.
              padding: EdgeInsets.fromLTRB(UmoSpace.gutter, top + 60, UmoSpace.gutter, 124),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Semantics(header: true, child: Text(title, style: UmoType.largeTitle)),
                      if (subtitle != null) Text(subtitle!, style: UmoType.meta),
                    ],
                  ),
                ),
                ...children,
              ],
            ),
            Positioned(
              left: 8,
              right: 8,
              top: top,
              height: 56,
              child: Row(
                children: [
                  const UmoBackButton(),
                  const Spacer(),
                  ...actions,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
