import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

enum MessageTone {
  /// #F0FDF4 tile, filled check_circle #15803D ("Set opening stock for this
  /// product?"); plays the success haptic as it opens.
  success,

  /// #FEF2F2 tile, block #B91C1C ("Can't discard PD-12", "Can't delete
  /// Bar").
  blocked,
}

/// One button of [showUmoMessageSheet]: its [label] and the [value] the
/// sheet closes with.
typedef MessageAction<T> = ({String label, T value});

/// The header-less consequence sheet (Canvas 4: the opening-stock prompt,
/// "Can't discard", "Can't delete", the for-sale confirm): the grabber,
/// then, 10 pt apart and padded 0 16 34 16, the 36 pt [tone] tile (none
/// when null), the 22/28 700 [title], the 17/24 #52525B [body], then the
/// 56 pt [primary] and, under it, the secondary-look [secondary]. Resolves
/// to the pressed button's value, or null once dismissed.
///
/// One sheet at a time: open it from a `runSheetFlow` step when another
/// sheet (a passcode, see `PasscodeCheck.handOff`) leads to it.
Future<T?> showUmoMessageSheet<T>(
  BuildContext context, {
  MessageTone? tone,
  required String title,
  required String body,
  required MessageAction<T> primary,
  MessageAction<T>? secondary,
}) {
  if (tone == MessageTone.success) unawaited(UmoHaptic.success.play());
  return showUmoSheet<T>(
    context,
    semanticLabel: title,
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
    child: _MessageSheet<T>(
      tone: tone,
      title: title,
      body: body,
      primary: primary,
      secondary: secondary,
    ),
  );
}

class _MessageSheet<T> extends StatelessWidget {
  const _MessageSheet({
    required this.tone,
    required this.title,
    required this.body,
    required this.primary,
    required this.secondary,
  });

  final MessageTone? tone;
  final String title;
  final String body;
  final MessageAction<T> primary;
  final MessageAction<T>? secondary;

  @override
  Widget build(BuildContext context) {
    final secondary = this.secondary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        if (tone case final tone?)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: MessageToneTile(tone: tone),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Semantics(
            header: true,
            child: Text(title, style: UmoType.keypadTitle),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(
            body,
            style: UmoType.bodyParagraph.copyWith(
              color: UmoColors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        UmoButton(
          label: primary.label,
          onPressed: () => Navigator.of(context).pop(primary.value),
        ),
        if (secondary != null)
          UmoButton(
            label: secondary.label,
            kind: UmoButtonKind.secondary,
            onPressed: () => Navigator.of(context).pop(secondary.value),
          ),
      ],
    );
  }
}

/// The 36 pt radius 10 tile of a [MessageTone].
class MessageToneTile extends StatelessWidget {
  const MessageToneTile({super.key, required this.tone});

  final MessageTone tone;

  @override
  Widget build(BuildContext context) {
    final (
      Color fill,
      Color glyph,
      IconData icon,
      double filled,
    ) = switch (tone) {
      MessageTone.success => (
        const Color(0xFFF0FDF4),
        UmoColors.glyphGreen,
        Symbols.check_circle_rounded,
        1.0,
      ),
      MessageTone.blocked => (
        UmoColors.dangerSubtle,
        UmoColors.danger,
        Symbols.block_rounded,
        0.0,
      ),
    };
    return ExcludeSemantics(
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(UmoRadius.tile),
        ),
        child: Icon(icon, size: 20, fill: filled, color: glyph),
      ),
    );
  }
}
