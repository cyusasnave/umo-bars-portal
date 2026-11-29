import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// Opens a sheet as tall as its content (stopping 64 pt from the top), with a
/// grabber, title and close button. Swipe down or tap the scrim to dismiss.
Future<T?> showUmoSheet<T>(
  BuildContext context, {
  required String title,
  required Widget child,
  bool grey = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: UmoColors.scrim,
    elevation: 0,
    sheetAnimationStyle: AnimationStyle(
      duration: UmoMotion.sheetOpen,
      reverseDuration: UmoMotion.close,
      curve: UmoMotion.ease,
      reverseCurve: UmoMotion.easeIn,
    ),
    builder: (context) => UmoSheetFrame(title: title, grey: grey, child: child),
  );
}

class UmoSheetFrame extends StatelessWidget {
  const UmoSheetFrame({
    super.key,
    required this.title,
    required this.child,
    this.grey = false,
  });

  final String title;
  final Widget child;
  final bool grey;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(top: 64, bottom: media.viewInsets.bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          decoration: BoxDecoration(
            color: grey ? UmoColors.page : UmoColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(UmoRadius.sheet)),
            boxShadow: UmoShadow.sheet,
          ),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 34),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 20,
                  child: Center(
                    child: Container(
                      width: 36,
                      height: 5,
                      decoration: BoxDecoration(
                        color: UmoColors.chevron,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
                  child: SizedBox(
                    height: 52,
                    child: Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(title, style: UmoType.cardTitle),
                          ),
                        ),
                        Pressable(
                          onTap: () => Navigator.of(context).maybePop(),
                          semanticLabel: context.l10n.close,
                          child: const SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: CircleAvatar(
                                radius: 15,
                                backgroundColor: UmoColors.tile,
                                child: Icon(Symbols.close_rounded, size: 20, color: UmoColors.textSecondary),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Flexible(child: SingleChildScrollView(child: child)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
