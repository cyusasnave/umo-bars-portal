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
  /// Bar", "No loans charged").
  blocked,

  /// #ECFDF3 tile, outlined check_circle #15803D ("Loans charged: 2"); plays
  /// the success haptic as it opens.
  done,

  /// #FFFBEB tile, warning #92400E; plays the warning haptic as it opens.
  warning,
}

/// How [showUmoMessageSheet] spaces its parts.
enum MessageSheetLayout {
  /// Canvas 4: 10 pt gaps, the tile above the title, the buttons in the
  /// scrolling body.
  prompt,

  /// Canvas 6 ("Revert this charge?", the charge result): 12 pt gaps, the
  /// title 16 pt under the grabber, [MessageToneTile] beside the title, the
  /// buttons pinned under the scrolling body (16 pt below it, 12 apart), so
  /// a long list or the keyboard never hides them.
  dialog,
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
/// [content] goes between the body and the buttons (a summary panel, a
/// text area, a notice); [primaryKind] paints the primary (destructive for
/// "Revert charge"); [primary] may be left out when only [secondary] makes
/// sense ("No loans charged" · Close). [layout] picks the Canvas 6 spacing.
///
/// One sheet at a time: open it from a `runSheetFlow` step when another
/// sheet (a passcode, see `PasscodeCheck.handOff`) leads to it.
Future<T?> showUmoMessageSheet<T>(
  BuildContext context, {
  MessageTone? tone,
  required String title,
  String? body,
  MessageAction<T>? primary,
  MessageAction<T>? secondary,
  List<Widget> content = const [],
  UmoButtonKind primaryKind = UmoButtonKind.primary,
  MessageSheetLayout layout = MessageSheetLayout.prompt,
}) {
  switch (tone) {
    case MessageTone.success || MessageTone.done:
      unawaited(UmoHaptic.success.play());
    case MessageTone.warning:
      unawaited(UmoHaptic.warning.play());
    case MessageTone.blocked || null:
      break;
  }
  if (layout == MessageSheetLayout.dialog) {
    return showUmoSheet<T>(
      context,
      semanticLabel: title,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      footerPadding: const EdgeInsets.fromLTRB(16, 8, 16, 34),
      footer: primary == null && secondary == null
          ? null
          : _MessageButtons<T>(
              primary: primary,
              secondary: secondary,
              primaryKind: primaryKind,
              spacing: 12,
            ),
      child: _DialogBody(
        tone: tone,
        title: title,
        body: body,
        content: content,
      ),
    );
  }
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
      content: content,
      primaryKind: primaryKind,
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
    required this.content,
    required this.primaryKind,
  });

  final MessageTone? tone;
  final String title;
  final String? body;
  final MessageAction<T>? primary;
  final MessageAction<T>? secondary;
  final List<Widget> content;
  final UmoButtonKind primaryKind;

  @override
  Widget build(BuildContext context) {
    final body = this.body;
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
        if (body != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(body, style: _bodyStyle),
          ),
        ...content,
        _MessageButtons<T>(
          primary: primary,
          secondary: secondary,
          primaryKind: primaryKind,
          spacing: 10,
        ),
      ],
    );
  }
}

final _bodyStyle = UmoType.bodyParagraph.copyWith(
  color: UmoColors.textSecondary,
  fontFeatures: const [FontFeature.tabularFigures()],
);

class _DialogBody extends StatelessWidget {
  const _DialogBody({
    required this.tone,
    required this.title,
    required this.body,
    required this.content,
  });

  final MessageTone? tone;
  final String title;
  final String? body;
  final List<Widget> content;

  @override
  Widget build(BuildContext context) {
    final body = this.body;
    final heading = Semantics(
      header: true,
      child: Text(
        title,
        style: UmoType.keypadTitle.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          child: switch (tone) {
            final tone? => Row(
              spacing: 12,
              children: [
                MessageToneTile(tone: tone),
                Expanded(child: heading),
              ],
            ),
            null => heading,
          },
        ),
        if (body != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(body, style: _bodyStyle),
          ),
        ...content,
      ],
    );
  }
}

class _MessageButtons<T> extends StatelessWidget {
  const _MessageButtons({
    required this.primary,
    required this.secondary,
    required this.primaryKind,
    required this.spacing,
  });

  final MessageAction<T>? primary;
  final MessageAction<T>? secondary;
  final UmoButtonKind primaryKind;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final primary = this.primary;
    final secondary = this.secondary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: spacing,
      children: [
        if (primary != null)
          UmoButton(
            label: primary.label,
            kind: primaryKind,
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
      MessageTone.done => (
        UmoColors.successSubtle,
        UmoColors.glyphGreen,
        Symbols.check_circle_rounded,
        0.0,
      ),
      MessageTone.warning => (
        UmoColors.warningSubtle,
        UmoColors.warning,
        Symbols.warning_rounded,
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
