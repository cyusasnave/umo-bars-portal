import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// A decision with a consequence ("Sign out?"): a centred card 56 pt from the
/// sides with the title, an optional message and two verb buttons (never OK),
/// over the 40% scrim. Fades in 200 ms. Resolves true only for [actionLabel];
/// Cancel, the scrim and Back give false. Drawn the same on iOS and Android.
Future<bool> showUmoAlert(
  BuildContext context, {
  required String title,
  String? message,
  required String cancelLabel,
  required String actionLabel,
  bool destructive = false,
}) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: cancelLabel,
    barrierColor: UmoColors.scrim,
    transitionDuration: UmoMotion.toastFade,
    pageBuilder: (context, _, _) => _UmoAlert(
      title: title,
      message: message,
      cancelLabel: cancelLabel,
      actionLabel: actionLabel,
      destructive: destructive,
    ),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: UmoMotion.ease,
        reverseCurve: UmoMotion.easeIn.flipped,
      ),
      child: child,
    ),
  );
  return result ?? false;
}

class _UmoAlert extends StatelessWidget {
  const _UmoAlert({
    required this.title,
    required this.message,
    required this.cancelLabel,
    required this.actionLabel,
    required this.destructive,
  });

  final String title;
  final String? message;
  final String cancelLabel;
  final String actionLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return SafeArea(
      child: Center(
        child: Padding(
          padding: EdgeInsets.fromLTRB(56, padding.top > 0 ? 0 : 24, 56, 24),
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: title,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: UmoColors.surface,
                borderRadius: BorderRadius.circular(UmoRadius.alert),
                boxShadow: UmoShadow.alert,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                        child: Column(
                          spacing: 4,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                textAlign: TextAlign.center,
                                style: UmoType.alertTitle,
                              ),
                            ),
                            if (message != null)
                              Text(
                                message!,
                                textAlign: TextAlign.center,
                                style: UmoType.alertBody,
                              ),
                          ],
                        ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: UmoColors.hairline,
                      ),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _AlertButton(
                                label: cancelLabel,
                                color: UmoColors.primary,
                                weight: FontWeight.w500,
                                onTap: () => Navigator.of(context).pop(false),
                              ),
                            ),
                            const VerticalDivider(
                              width: 1,
                              thickness: 1,
                              color: UmoColors.hairline,
                            ),
                            Expanded(
                              child: _AlertButton(
                                label: actionLabel,
                                color: destructive
                                    ? UmoColors.destructive
                                    : UmoColors.primary,
                                weight: FontWeight.w600,
                                onTap: () => Navigator.of(context).pop(true),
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
        ),
      ),
    );
  }
}

class _AlertButton extends StatelessWidget {
  const _AlertButton({
    required this.label,
    required this.color,
    required this.weight,
    required this.onTap,
  });

  final String label;
  final Color color;
  final FontWeight weight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: UmoType.body.copyWith(color: color, fontWeight: weight),
            ),
          ),
        ),
      ),
    );
  }
}

/// Canvas 0's action sheet for leaving typed input: "You have changes that
/// aren't saved." over a red "Discard changes", then "Keep editing" on its
/// own card, 8 pt from the sides and above the home indicator. Slides up
/// (fades under Reduce Motion) with the warning haptic. True means discard.
Future<bool> showUmoDiscardPrompt(BuildContext context) async {
  final l10n = context.l10n;
  final reduced = UmoMotion.reduced(context);
  UmoHaptic.warning.play();
  final result = await showGeneralDialog<bool>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: l10n.keepEditing,
    barrierColor: UmoColors.scrim,
    transitionDuration: reduced ? UmoMotion.reducedFade : UmoMotion.sheetOpen,
    pageBuilder: (context, _, _) => const _DiscardPrompt(),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: UmoMotion.ease,
        reverseCurve: UmoMotion.easeIn.flipped,
      );
      if (reduced) return FadeTransition(opacity: curved, child: child);
      return SlideTransition(
        position: Tween(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
  return result ?? false;
}

class _DiscardPrompt extends StatelessWidget {
  const _DiscardPrompt();

  static const _shadow = [
    BoxShadow(color: UmoColors.hairline, spreadRadius: 1),
    BoxShadow(color: Color(0x1A09090B), offset: Offset(0, 8), blurRadius: 24),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    final decoration = BoxDecoration(
      color: UmoColors.surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: _shadow,
    );
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(8, 0, 8, bottom > 0 ? bottom : 8),
        child: Material(
          type: MaterialType.transparency,
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: l10n.discardPrompt,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: decoration,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Text(
                          l10n.discardPrompt,
                          textAlign: TextAlign.center,
                          style: UmoType.alertBody,
                        ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: UmoColors.hairline,
                      ),
                      _SheetChoice(
                        label: l10n.discardChanges,
                        color: UmoColors.destructive,
                        weight: FontWeight.w500,
                        onTap: () => Navigator.of(context).pop(true),
                      ),
                    ],
                  ),
                ),
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: decoration,
                  child: _SheetChoice(
                    label: l10n.keepEditing,
                    color: UmoColors.primary,
                    weight: FontWeight.w600,
                    onTap: () => Navigator.of(context).pop(false),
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

class _SheetChoice extends StatelessWidget {
  const _SheetChoice({
    required this.label,
    required this.color,
    required this.weight,
    required this.onTap,
  });

  final String label;
  final Color color;
  final FontWeight weight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: UmoType.body.copyWith(color: color, fontWeight: weight),
            ),
          ),
        ),
      ),
    );
  }
}
