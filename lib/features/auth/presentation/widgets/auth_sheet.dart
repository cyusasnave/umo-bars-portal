import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

/// Opens a Canvas 1 bottom sheet ("Reset your passcode?", "Still there?",
/// Language): white, 28 pt top corners, over a 40% slate scrim. Slides up in
/// 350 ms; fades under Reduce Motion. Tapping the scrim closes it unless
/// [dismissible] is false; screen readers call the scrim [barrierLabel]
/// ("Close" by default).
Future<T?> showAuthSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
  String? barrierLabel,
}) {
  final reduced = UmoMotion.reduced(context);
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: dismissible,
    barrierLabel: barrierLabel ?? context.l10n.close,
    barrierColor: AuthColors.scrim,
    transitionDuration: reduced ? UmoMotion.reducedFade : UmoMotion.sheetOpen,
    pageBuilder: (context, _, _) => Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        type: MaterialType.transparency,
        child: Builder(builder: builder),
      ),
    ),
    transitionBuilder: (context, animation, _, child) {
      if (reduced) return FadeTransition(opacity: animation, child: child);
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
  );
}

/// The sheet body: title, body text, then actions (8 pt apart).
class AuthSheet extends StatelessWidget {
  const AuthSheet({
    super.key,
    required this.title,
    this.body,
    this.bodyWidget,
    this.actions = const [],
    this.semanticLabel,
  });

  final String title;
  final String? body;

  /// Rich body (e.g. "Your sign-in ends in **0:42** …"); replaces [body].
  final Widget? bodyWidget;

  /// Placed under the text, [AuthButton]s first.
  final List<Widget> actions;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final bottom = padding.bottom;
    final sheet = Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: semanticLabel ?? title,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(16, 24, 16, bottom > 0 ? bottom : 34),
        decoration: const BoxDecoration(
          color: AuthColors.onPrimary,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: AuthType.sheetTitle),
                  ),
                  if (bodyWidget != null)
                    bodyWidget!
                  else if (body != null)
                    Text(
                      body!,
                      style: AuthType.subtitle.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
            if (actions.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: actions,
              ),
          ],
        ),
      ),
    );
    // The largest text sizes can make a sheet taller than the screen.
    return Padding(
      padding: EdgeInsets.only(top: padding.top),
      child: SingleChildScrollView(child: sheet),
    );
  }
}
