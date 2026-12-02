import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/fields/keyboard_bar.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_alert.dart';
import 'package:umo_bars_portal/core/widgets/umo_page.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';

/// The room a focused field keeps around itself when it scrolls into view
/// (the fields' `scrollPadding`). [FullScreenFormScaffold] adds the floating
/// back button's band on top; elsewhere it is Flutter's 20 pt.
class FormScrollScope extends InheritedWidget {
  const FormScrollScope({
    super.key,
    required this.padding,
    required super.child,
  });

  static const _default = EdgeInsets.all(20);

  final EdgeInsets padding;

  static EdgeInsets paddingOf(BuildContext context, {bool listen = true}) {
    final scope = listen
        ? context.dependOnInheritedWidgetOfExactType<FormScrollScope>()
        : context.getInheritedWidgetOfExactType<FormScrollScope>();
    return scope?.padding ?? _default;
  }

  @override
  bool updateShouldNotify(FormScrollScope oldWidget) =>
      padding != oldWidget.padding;
}

/// The Canvas 4 full-screen form (product, purchase, opening stock, counts,
/// removals, new return; M5–M8 forms): the frosted back chevron alone at
/// the top, the 34 pt [title] (and 15/20 [subtitle], 4 pt under it) that
/// scrolls with [children] ([spacing] apart: 24 product form, 20 purchase
/// form, 18 movement forms), then the sticky [bottomBar] over a page-colour
/// fade (12 16 34 16; 12 pt over the keyboard). The route around it (the
/// router's `_fullScreen`) slides it up over the tab bar.
///
/// - The chevron is Cancel: it closes at once when nothing is [dirty],
///   otherwise it asks first ([showUmoDiscardPrompt]); Android back does
///   the same. While [saving] the inputs ignore touches and back is
///   ignored, so an unanswered save keeps the form open (critic 52); the
///   form's own closes (Navigator.pop, a business switch) still work.
/// - The bar rides up with the keyboard; a focused field scrolls clear of
///   the chevron band and the bar; dragging the form closes the keyboard.
/// - Every number or phone field gets the [KeyboardBar] (Done) on iOS; pass
///   [keyboardBars] for fields that also move to their neighbours.
/// - It closes at once, without the prompt, when the active business
///   changes.
/// - A [bottomBar] that comes or goes (the product form's Save bar after the
///   first category pick) fades and slides in 200 ms.
/// - A [FormReveal] child carries [spacing] inside its reveal, so a hidden
///   section leaves no gap.
class FullScreenFormScaffold extends StatefulWidget {
  const FullScreenFormScaffold({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.bottomBar,
    this.dirty = false,
    this.saving = false,
    this.keyboardBars = const {},
    this.backLabel,
    this.spacing = 24,
    this.actions = const [],
    this.controller,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  /// The primary [UmoButton] ("Save product", "Add purchase · RWF 79,200").
  final Widget? bottomBar;
  final bool dirty;
  final bool saving;
  final Map<FocusNode, KeyboardBar> keyboardBars;

  /// "Back to Products"; defaults to "Back".
  final String? backLabel;
  final double spacing;

  /// Buttons at the right of the chevron's row (none on Canvas 4).
  final List<Widget> actions;
  final ScrollController? controller;

  @override
  State<FullScreenFormScaffold> createState() => _FullScreenFormScaffoldState();
}

class _FullScreenFormScaffoldState extends State<FullScreenFormScaffold> {
  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_focusChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focusChanged);
    super.dispose();
  }

  void _focusChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _onPopInvoked(bool didPop, Object? _) async {
    if (didPop || widget.saving) return;
    FocusScope.of(context).unfocus();
    final discard = await showUmoDiscardPrompt(context);
    if (!discard || !mounted) return;
    final route = ModalRoute.of(context);
    if (route != null && route.isCurrent) Navigator.of(context).pop();
  }

  /// The given bars, plus a Done bar for a focused number or phone field of
  /// this form that has none.
  Map<FocusNode, KeyboardBar> _bars() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null || widget.keyboardBars.containsKey(focus)) {
      return widget.keyboardBars;
    }
    final context = focus.context;
    if (context == null || !context.mounted) return widget.keyboardBars;
    if (context.findAncestorStateOfType<_FullScreenFormScaffoldState>() !=
        this) {
      return widget.keyboardBars;
    }
    final editable = context.findAncestorWidgetOfExactType<EditableText>();
    final type = editable?.keyboardType.index;
    if (type != TextInputType.number.index &&
        type != TextInputType.phone.index) {
      return widget.keyboardBars;
    }
    return {...widget.keyboardBars, focus: const KeyboardBar()};
  }

  List<Widget> _blocks() {
    final blocks = <Widget>[];
    for (final child in widget.children) {
      if (child is FormReveal) {
        blocks.add(
          FormReveal(
            key: child.key,
            visible: child.visible,
            gapBefore: widget.spacing,
            child: child.child,
          ),
        );
        continue;
      }
      blocks
        ..add(SizedBox(height: widget.spacing))
        ..add(child);
    }
    return blocks;
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final top = media.padding.top;
    final keyboard = media.viewInsets.bottom > 0;
    final barBottom = keyboard
        ? 12.0
        : math.max(UmoSpace.sheetBottom, media.viewPadding.bottom);

    final titleBlock = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Semantics(
            header: true,
            child: WholeWordsText(
              widget.title,
              style: UmoType.largeTitle,
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 60 / 34),
            ),
          ),
          if (widget.subtitle case final subtitle?)
            Text(subtitle, style: UmoType.meta),
        ],
      ),
    );

    final scroll = SingleChildScrollView(
      controller: widget.controller,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        UmoSpace.gutter,
        top + 60,
        UmoSpace.gutter,
        24,
      ),
      child: AbsorbPointer(
        absorbing: widget.saving,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [titleBlock, ..._blocks()],
        ),
      ),
    );

    final bar = widget.bottomBar;
    final reduced = UmoMotion.reduced(context);
    final stickyBar = AnimatedSwitcher(
      duration: reduced ? UmoMotion.reducedFade : UmoMotion.expand,
      switchInCurve: UmoMotion.ease,
      switchOutCurve: UmoMotion.easeIn,
      transitionBuilder: (child, animation) => reduced
          ? FadeTransition(opacity: animation, child: child)
          : SizeFadeTransition(
              animation: animation,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
      child: bar == null
          ? const SizedBox(key: ValueKey(false), width: double.infinity)
          : DecoratedBox(
              key: const ValueKey(true),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, 0.22],
                  colors: [Color(0x00EEF1F9), UmoColors.page],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, barBottom),
                child: bar,
              ),
            ),
    );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            children: [
              _FormEdgeMask(top: top, child: scroll),
              Positioned(
                left: 8,
                right: 8,
                top: top,
                height: 56,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: UmoBackButton(label: widget.backLabel),
                    ),
                    const Spacer(),
                    ...widget.actions,
                  ],
                ),
              ),
            ],
          ),
        ),
        stickyBar,
      ],
    );

    return PopFormOnBusinessSwitch(
      child: PopScope<Object?>(
        canPop: !widget.saving && !widget.dirty,
        onPopInvokedWithResult: _onPopInvoked,
        child: FormScrollScope(
          // Clear of the chevron band (60 pt under the status bar) on top.
          padding: EdgeInsets.fromLTRB(20, top + 60 + 20, 20, 20),
          child: KeyboardBarHost(
            bars: _bars(),
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.dark,
              child: Scaffold(
                backgroundColor: UmoColors.page,
                resizeToAvoidBottomInset: true,
                body: UmoPage(child: body),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A section that appears once the form allows it (the product form's rest
/// after the first category pick, a pricing structure's fields): it fades
/// in rising 6 pt while its height opens, 200 ms; it closes the same way.
/// Reduce Motion only fades. [gapBefore] is the room above it, kept inside
/// the reveal so a hidden section leaves no gap ([FullScreenFormScaffold]
/// fills it in for its direct children).
class FormReveal extends StatelessWidget {
  const FormReveal({
    super.key,
    required this.visible,
    required this.child,
    this.gapBefore = 0,
  });

  final bool visible;
  final Widget child;
  final double gapBefore;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    return AnimatedSwitcher(
      duration: reduced ? UmoMotion.reducedFade : UmoMotion.expand,
      switchInCurve: UmoMotion.ease,
      switchOutCurve: UmoMotion.easeIn,
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.passthrough,
        alignment: Alignment.topLeft,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => reduced
          ? FadeTransition(opacity: animation, child: child)
          : SizeFadeTransition(
              animation: animation,
              rise: UmoMotion.rowRise,
              child: child,
            ),
      child: visible
          ? KeyedSubtree(
              key: const ValueKey(true),
              child: Padding(
                padding: EdgeInsets.only(top: gapBefore),
                child: child,
              ),
            )
          : const SizedBox(key: ValueKey(false), width: double.infinity),
    );
  }
}

/// Content is clear 14 pt above the safe top and fully shown 58 pt under it
/// (the boards' .edge: 40 → 112 under a 54 pt status bar), so it fades
/// under the chevron.
class _FormEdgeMask extends StatelessWidget {
  const _FormEdgeMask({required this.top, required this.child});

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
            stops: [0, stop(math.max(0, top - 14)), stop(top + 58), 1],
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
