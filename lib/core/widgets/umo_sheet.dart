import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// Builds a sheet body around the sheet's [controller]. Give the controller to
/// your scrollable (and `shrinkWrap: true` to a list) so the sheet still hugs
/// its content and a drag at the top of the list moves the sheet.
typedef UmoSheetBuilder = Widget Function(
  BuildContext context,
  ScrollController controller,
);

/// Opens the app's sheet on the root navigator (over the tab bar): grabber,
/// an optional header ([title] + Close), then the body. The sheet is as tall
/// as its content, stops 64 pt from the top and scrolls inside; it rises above
/// the keyboard. Drag down, tap the scrim, Close or Back dismisses it; a
/// [PopScope] inside can refuse (e.g. to ask "Discard changes").
///
/// Pass either [child] (scrolls inside [UmoSheetBody] with [padding]) or
/// [builder] (your own scrollable, e.g. a paged list). [footer] is pinned
/// under the body (12 16 34 16, or [footerPadding]) and rides up with the
/// keyboard. For a footer that comes and goes, build [UmoSheetBody] yourself
/// from [builder]. [headerAction] sits between the title and Close ("Clear
/// all", see [UmoSheetTextAction]). With [onBack] the header leads with a
/// back chevron named [backLabel] and has no Close (a sheet one step into a
/// [runSheetFlow], "Pick a group"). [subtitle] goes under the title
/// (Canvas 8: "Under Inventory", "On Purchases", "3 invoices").
///
/// One sheet at a time: to open another from this one, close it with a result
/// and open the next from a [runSheetFlow].
///
/// Opens in 350 ms (scrim 250 ms) and closes in 250 ms; Reduce Motion fades
/// in 150 ms.
Future<T?> showUmoSheet<T>(
  BuildContext context, {
  String? title,
  Widget? child,
  UmoSheetBuilder? builder,
  Widget? footer,
  EdgeInsets padding = UmoSheetBody.defaultPadding,
  EdgeInsets? footerPadding,
  Widget? headerAction,
  bool grey = false,
  String? semanticLabel,
  String? subtitle,
  VoidCallback? onBack,
  String? backLabel,
}) {
  assert(
    (child == null) != (builder == null),
    'Pass exactly one of child or builder.',
  );
  return _push<T>(
    context,
    semanticLabel: semanticLabel ?? title,
    build: (context, controller) => UmoSheetFrame(
      title: title,
      subtitle: subtitle,
      headerAction: headerAction,
      grey: grey,
      onBack: onBack,
      backLabel: backLabel,
      child: child != null
          ? UmoSheetBody(
              controller: controller,
              padding: padding,
              footer: footer,
              footerPadding: footerPadding,
              child: child,
            )
          : footer == null
          ? builder!(context, controller)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(child: builder!(context, controller)),
                UmoSheetFooter(padding: footerPadding, child: footer),
              ],
            ),
    ),
  );
}

/// The header-less keypad sheet (passcode): grabber, then [builder]'s content
/// centred in a column padded 0 24 30 24, 14 pt under the grabber. Lay your
/// content out with 14 pt gaps (title, subtitle, dots, status, keypad,
/// buttons).
Future<T?> showUmoKeypadSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  required String semanticLabel,
}) {
  return _push<T>(
    context,
    semanticLabel: semanticLabel,
    build: (context, controller) => UmoSheetFrame(
      child: SingleChildScrollView(
        controller: controller,
        padding: EdgeInsets.fromLTRB(
          24,
          14,
          24,
          MediaQuery.viewInsetsOf(context).bottom > 0 ? 12 : 30,
        ),
        child: Center(child: Builder(builder: builder)),
      ),
    ),
  );
}

Future<T?> _push<T>(
  BuildContext context, {
  required String? semanticLabel,
  required UmoSheetBuilder build,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  return navigator.push(
    _UmoSheetRoute<T>(
      build: build,
      semanticLabel: semanticLabel,
      barrierLabel: context.l10n.close,
      reduced: UmoMotion.reduced(context),
      themes: InheritedTheme.capture(from: context, to: navigator.context),
    ),
  );
}

/// A sheet's bottom margin over the home indicator (34 pt), or 12 pt above
/// the keyboard.
double umoSheetBottomMargin(BuildContext context) {
  if (MediaQuery.viewInsetsOf(context).bottom > 0) return 12;
  return math.max(
    UmoSpace.sheetBottom,
    MediaQuery.viewPaddingOf(context).bottom,
  );
}

/// The sheet chrome: white (or page-grey) surface with 28 pt top corners,
/// the grabber and, with a [title], the 52 pt header with Close (and
/// [headerAction] before it), or led by Back when [onBack] is set.
class UmoSheetFrame extends StatelessWidget {
  const UmoSheetFrame({
    super.key,
    this.title,
    required this.child,
    this.grey = false,
    this.headerAction,
    this.subtitle,
    this.onBack,
    this.backLabel,
  });

  final String? title;
  final Widget child;
  final bool grey;
  final Widget? headerAction;
  final String? subtitle;
  final VoidCallback? onBack;
  final String? backLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: grey ? UmoColors.page : UmoColors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(UmoRadius.sheet),
        ),
        boxShadow: UmoShadow.sheet,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(UmoRadius.sheet),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const UmoSheetGrabber(),
              if (title != null)
                UmoSheetHeader(
                  title: title!,
                  action: headerAction,
                  subtitle: subtitle,
                  onBack: onBack,
                  backLabel: backLabel,
                ),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 20 pt strip with the 36 × 5 #D4D4D8 handle. Decorative: sheets hug
/// their content, so there is nothing to expand.
class UmoSheetGrabber extends StatelessWidget {
  const UmoSheetGrabber({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: 20,
        child: Center(
          child: Container(
            width: 36,
            height: 5,
            decoration: BoxDecoration(
              color: UmoColors.grabber,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    );
  }
}

/// A sheet's 52 pt header: the 20/25 title, an optional [action], then
/// Close. A long title wraps (names are never cut) and the buttons stay at
/// the top. [UmoSheetFrame] draws it from its title; a sheet whose header
/// action follows its own state builds it at the top of its body instead.
/// [subtitle] (14/19 #52525B tabular, wraps) sits under the title and the
/// two are centred in the row together.
///
/// With [onBack] (Canvas 5 "Pick a group") the row starts 4 pt in with a
/// 48 pt back button (chevron_left 26 #09090B, named [backLabel], "Back" by
/// default) before the title, and there is no Close.
class UmoSheetHeader extends StatelessWidget {
  const UmoSheetHeader({
    super.key,
    required this.title,
    this.action,
    this.subtitle,
    this.onBack,
    this.backLabel,
  });

  final String title;
  final Widget? action;
  final String? subtitle;
  final VoidCallback? onBack;

  /// "Back to the account form".
  final String? backLabel;

  @override
  Widget build(BuildContext context) {
    // One line sits centred in the 52 pt row, as before titles could wrap.
    final scaler = MediaQuery.textScalerOf(context);
    final subtitle = this.subtitle;
    final line =
        scaler.scale(20) * 25 / 20 +
        (subtitle == null ? 0 : scaler.scale(14) * 19 / 14);
    final titleInset = math.max(0.0, (52 - line) / 2);
    // At the largest sizes the action takes its own row, so the title keeps
    // whole words.
    final stackAction = action != null && scaler.scale(17) > 17 * 1.35;
    final onBack = this.onBack;
    final header = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: EdgeInsets.fromLTRB(onBack == null ? 20 : 4, 0, 8, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            if (onBack != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Pressable(
                  onTap: onBack,
                  semanticLabel: backLabel ?? context.l10n.back,
                  excludeSemantics: true,
                  child: const SizedBox.square(
                    dimension: 48,
                    child: Center(
                      child: Icon(
                        Symbols.chevron_left_rounded,
                        size: 26,
                        color: UmoColors.text,
                      ),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: titleInset),
                child: subtitle == null
                    ? Semantics(
                        header: true,
                        child: Text(title, style: UmoType.sheetTitle),
                      )
                    : Semantics(
                        header: true,
                        container: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: UmoType.sheetTitle),
                            Text(subtitle, style: _subtitleStyle),
                          ],
                        ),
                      ),
              ),
            ),
            if (action != null && !stackAction)
              Padding(padding: const EdgeInsets.only(top: 2), child: action),
            if (onBack == null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Pressable(
                  onTap: () => Navigator.of(context).maybePop(),
                  semanticLabel: context.l10n.close,
                  excludeSemantics: true,
                  child: const SizedBox.square(
                    dimension: 48,
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: UmoColors.closeDisc,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox.square(
                          dimension: 32,
                          child: Icon(
                            Symbols.close_rounded,
                            size: 20,
                            color: UmoColors.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (!stackAction) return header;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Align(alignment: Alignment.centerRight, child: action),
        ),
      ],
    );
  }
}

final _subtitleStyle = UmoType.hint.copyWith(
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// A scrolling sheet body with an optional sticky [footer]. Without a footer
/// the body carries the 34 pt bottom margin; with one it ends 8 pt above it.
/// [padding]'s bottom is added to that.
class UmoSheetBody extends StatelessWidget {
  const UmoSheetBody({
    super.key,
    required this.controller,
    required this.child,
    this.footer,
    this.padding = defaultPadding,
    this.footerPadding,
  });

  /// Canvas 0 ".sbody": 4 16 (8 | 34) 16.
  static const defaultPadding = EdgeInsets.fromLTRB(16, 4, 16, 0);

  /// Edge-to-edge rows (language, businesses, out of stock).
  static const listPadding = EdgeInsets.zero;

  final ScrollController controller;
  final Widget child;
  final Widget? footer;
  final EdgeInsets padding;

  /// See [UmoSheetFooter.padding].
  final EdgeInsets? footerPadding;

  @override
  Widget build(BuildContext context) {
    final bottom = footer != null ? 8.0 : umoSheetBottomMargin(context);
    // Always a Column, so a footer that appears later doesn't move the body
    // in the tree (which would rebuild it mid-gesture).
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            controller: controller,
            padding: padding.copyWith(bottom: padding.bottom + bottom),
            child: child,
          ),
        ),
        if (footer != null)
          UmoSheetFooter(padding: footerPadding, child: footer!),
      ],
    );
  }
}

/// The pinned action under a sheet body: 12 16 34 16, never scrolls, rides up
/// with the keyboard (12 pt above it).
class UmoSheetFooter extends StatelessWidget {
  const UmoSheetFooter({super.key, required this.child, this.padding});

  final Widget child;

  /// Overrides 12 16 34 16 (Export draws 20 16 34 16). The bottom never drops
  /// under the home indicator and becomes 12 pt over the keyboard.
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final p = padding;
    final margin = umoSheetBottomMargin(context);
    return Padding(
      padding: p == null
          ? EdgeInsets.fromLTRB(16, 12, 16, margin)
          : EdgeInsets.fromLTRB(
              p.left,
              p.top,
              p.right,
              MediaQuery.viewInsetsOf(context).bottom > 0
                  ? margin
                  : math.max(p.bottom, margin),
            ),
      child: child,
    );
  }
}

/// A text button for a sheet header ("Clear all"): 17/22 500 blue, drawn
/// 44 pt tall with padding 0 8 inside a 48 pt target; #A1A1AA and inactive
/// without [onPressed].
class UmoSheetTextAction extends StatelessWidget {
  const UmoSheetTextAction({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.select;
    return Pressable(
      onTap: onPressed,
      haptic: UmoHaptic.selection,
      semanticLabel: label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Center(
            widthFactor: 1,
            child: AnimatedDefaultTextStyle(
              duration: duration,
              style: UmoType.bodyStrong.copyWith(
                color: onPressed == null
                    ? UmoColors.chevron
                    : UmoColors.primary,
              ),
              child: Text(label, textAlign: TextAlign.center),
            ),
          ),
        ),
      ),
    );
  }
}

/// An icon button for a sheet header (the account sheet's Activity): a
/// 24 pt #2563EB [icon] centred in a 48 pt target, no disc; pressed 0.95.
class UmoSheetIconAction extends StatelessWidget {
  const UmoSheetIconAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;

  /// "Activity".
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      scale: 0.95,
      haptic: UmoHaptic.light,
      semanticLabel: label,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 48,
        child: Center(child: Icon(icon, size: 24, color: UmoColors.primary)),
      ),
    );
  }
}

/// What one sheet of a [runSheetFlow] leads to.
sealed class SheetStep<S, R> {
  const SheetStep();

  /// Open the sheet for [SheetNext.state] next (the state carries what each
  /// sheet keeps, so Cancel on the next one can bring this one back as it
  /// was).
  const factory SheetStep.next(S state) = SheetNext<S, R>;

  /// End the flow with [SheetDone.result].
  const factory SheetStep.done([R? result]) = SheetDone<S, R>;
}

final class SheetNext<S, R> extends SheetStep<S, R> {
  const SheetNext(this.state);

  final S state;
}

final class SheetDone<S, R> extends SheetStep<S, R> {
  const SheetDone([this.result]);

  final R? result;
}

/// Runs sheets one at a time (Canvas 0: never a sheet on a sheet). [step]
/// opens the sheet for a state, awaits it and says what comes next; the
/// next sheet opens only once the previous one has finished closing. Ends
/// with the [SheetDone] result, or null once [context] is gone.
///
/// Filter → Product picker → Filter: the filter sheet closes with its draft,
/// the step for the picker state opens the picker, and the next step reopens
/// the filter with the picked product in the kept draft.
Future<R?> runSheetFlow<S, R>(
  BuildContext context, {
  required S initial,
  required Future<SheetStep<S, R>> Function(S state) step,
}) async {
  var state = initial;
  while (true) {
    await umoSheetsClosed();
    if (!context.mounted) return null;
    switch (await step(state)) {
      case SheetNext<S, R>(state: final next):
        state = next;
      case SheetDone<S, R>(:final result):
        return result;
    }
  }
}

final _closingSheets = <Future<void>>{};

/// Completes once every sheet that is closing has left the screen.
Future<void> umoSheetsClosed() => Future.wait(_closingSheets.toList());

void _trackClose(Future<void> closed) {
  // A route that is never disposed must not hold a flow forever.
  final done = closed
      .catchError((Object _) {})
      .timeout(const Duration(seconds: 1), onTimeout: () {});
  _closingSheets.add(done);
  unawaited(done.whenComplete(() => _closingSheets.remove(done)));
}

class _UmoSheetRoute<T> extends PopupRoute<T> {
  _UmoSheetRoute({
    required this.build,
    required this.semanticLabel,
    required this.barrierLabel,
    required this.reduced,
    required this.themes,
  });

  final UmoSheetBuilder build;
  final String? semanticLabel;
  final bool reduced;
  final CapturedThemes themes;

  @override
  final String barrierLabel;

  /// Set when a drag hands over to the close, so the rest of the way out
  /// continues linearly from where the finger left the sheet.
  bool _linearClose = false;

  @override
  Color get barrierColor => UmoColors.scrim;

  @override
  bool get barrierDismissible => true;

  @override
  late final Curve barrierCurve = _ScrimCurve(this);

  @override
  Duration get transitionDuration =>
      reduced ? UmoMotion.reducedFade : UmoMotion.sheetOpen;

  @override
  Duration get reverseTransitionDuration =>
      reduced ? UmoMotion.reducedFade : UmoMotion.close;

  bool get _reversing => animation?.status == AnimationStatus.reverse;

  /// How far the sheet has risen (0 hidden, 1 open) for the slide.
  double get progress {
    final t = animation?.value ?? 1;
    if (reduced || t == 0 || t == 1) return reduced ? 1 : t;
    if (_reversing) {
      return _linearClose ? t : UmoMotion.easeIn.flipped.transform(t);
    }
    return UmoMotion.ease.transform(t);
  }

  @override
  bool didPop(T? result) {
    final popped = super.didPop(result);
    _trackClose(completed.then((_) {}));
    return popped;
  }

  void closeFromDrag(double visibleFraction) {
    if (!isCurrent) return;
    if (!reduced) {
      _linearClose = true;
      controller!.value = visibleFraction.clamp(0.0, 1.0);
    }
    navigator!.pop();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return themes.wrap(_SheetShell(route: this));
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (!reduced) return child;
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: UmoMotion.ease,
        reverseCurve: UmoMotion.easeIn.flipped,
      ),
      child: child,
    );
  }
}

/// The scrim reaches 40% in 250 ms of the 350 ms rise, fades out with the
/// sheet, and follows linearly after a drag.
class _ScrimCurve extends Curve {
  const _ScrimCurve(this.route);

  final _UmoSheetRoute<dynamic> route;

  static final _in = Interval(
    0,
    UmoMotion.scrimIn.inMilliseconds / UmoMotion.sheetOpen.inMilliseconds,
    curve: UmoMotion.ease,
  );

  @override
  double transformInternal(double t) {
    if (route.reduced) return t;
    if (route._reversing) {
      return route._linearClose ? t : UmoMotion.easeIn.flipped.transform(t);
    }
    return _in.transform(t);
  }
}

class _SheetShell extends StatefulWidget {
  const _SheetShell({required this.route});

  final _UmoSheetRoute<dynamic> route;

  @override
  State<_SheetShell> createState() => _SheetShellState();
}

class _SheetShellState extends State<_SheetShell>
    with SingleTickerProviderStateMixin
    implements _SheetDragTarget {
  static const _flingVelocity = 700.0;

  final _sheetKey = GlobalKey();
  final _drag = ValueNotifier<double>(0);
  late final _SheetScrollController _scroll = _SheetScrollController(this);
  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: UmoMotion.close,
  );
  Animation<double>? _settleAnimation;

  _UmoSheetRoute<dynamic> get route => widget.route;

  double get _height => _sheetKey.currentContext?.size?.height ?? 1;

  @override
  double get offset => _drag.value;

  @override
  void initState() {
    super.initState();
    _settle.addListener(() {
      final a = _settleAnimation;
      if (a != null) _drag.value = a.value;
    });
  }

  @override
  void dispose() {
    _settle.dispose();
    _scroll.dispose();
    _drag.dispose();
    super.dispose();
  }

  @override
  void dragBy(double delta) {
    if (!route.isCurrent ||
        route.animation?.status != AnimationStatus.completed) {
      return;
    }
    _settle.stop();
    _settleAnimation = null;
    _drag.value = math.max(0, _drag.value + delta);
  }

  @override
  void release(double velocity) {
    if (_drag.value <= 0) return;
    final height = _height;
    final closing =
        velocity > _flingVelocity ||
        (velocity > -_flingVelocity &&
            _drag.value > math.min(height * 0.5, 200));
    if (closing && route.popDisposition != RoutePopDisposition.doNotPop) {
      final visible = 1 - _drag.value / height;
      if (!route.reduced) _drag.value = 0;
      route.closeFromDrag(visible);
      return;
    }
    _springBack();
    // Lets a PopScope inside react (e.g. ask "Discard changes").
    if (closing) Navigator.of(context).maybePop();
  }

  void _springBack() {
    _settleAnimation = Tween(
      begin: _drag.value,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _settle, curve: UmoMotion.ease));
    _settle.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final sheet = Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: route.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Its scroll actions would merge the title, Close and loose text into
        // one node; screen readers close with Close or the barrier.
        excludeFromSemantics: true,
        onVerticalDragUpdate: (d) => dragBy(d.primaryDelta ?? 0),
        onVerticalDragEnd: (d) => release(d.primaryVelocity ?? 0),
        onVerticalDragCancel: () => release(0),
        child: KeyedSubtree(
          key: _sheetKey,
          child: route.build(context, _scroll),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.only(top: 64, bottom: keyboard),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: AnimatedBuilder(
          animation: Listenable.merge([route.animation, _drag]),
          builder: (context, child) => Transform.translate(
            offset: Offset(0, _drag.value),
            child: FractionalTranslation(
              translation: Offset(0, 1 - route.progress),
              child: child,
            ),
          ),
          child: sheet,
        ),
      ),
    );
  }
}

abstract interface class _SheetDragTarget {
  double get offset;
  void dragBy(double delta);
  void release(double velocity);
}

/// Hands a downward drag at the top of the sheet's list to the sheet, like
/// DraggableScrollableSheet does, and back again.
class _SheetScrollController extends ScrollController {
  _SheetScrollController(this.sheet);

  final _SheetDragTarget sheet;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) {
    return _SheetScrollPosition(
      physics: physics.applyTo(const AlwaysScrollableScrollPhysics()),
      context: context,
      oldPosition: oldPosition,
      sheet: sheet,
    );
  }
}

class _SheetScrollPosition extends ScrollPositionWithSingleContext {
  _SheetScrollPosition({
    required super.physics,
    required super.context,
    super.oldPosition,
    required this.sheet,
  });

  final _SheetDragTarget sheet;

  @override
  void applyUserOffset(double delta) {
    if (sheet.offset > 0 || (pixels <= minScrollExtent && delta > 0)) {
      sheet.dragBy(delta);
      return;
    }
    super.applyUserOffset(delta);
  }

  @override
  void goBallistic(double velocity) {
    // Only the end of a finger drag hands over; relayouts also call this.
    if (sheet.offset > 0 && activity is DragScrollActivity) {
      // Scroll velocity is positive when the finger moves up.
      sheet.release(-velocity);
      super.goBallistic(0);
      return;
    }
    super.goBallistic(velocity);
  }
}
