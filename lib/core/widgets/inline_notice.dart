import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';

/// The compact warning's text (StockCount's open-bottle notice).
const _compactWarningText = Color(0xFF78350F);

enum InlineNoticeTone {
  /// #FEF2F2 with the #B91C1C `error` glyph.
  danger,

  /// #FFFBEB with an #B45309 glyph.
  warning,
}

/// Canvas 0 inline notice: radius 12, padding 12 16, a 22 pt glyph, then
/// 15/20 text with a bold [lead] ("Not saved. Nothing was recorded.") and an
/// optional [action] link at the end ("Try again"). Used when a refresh fails
/// with figures on screen: the figures stay, the notice sits above them.
class InlineNotice extends StatelessWidget {
  const InlineNotice({
    super.key,
    this.lead,
    this.body,
    this.actionLabel,
    this.onAction,
    this.icon,
    this.tone = InlineNoticeTone.danger,
  }) : _compact = false;

  /// The smaller warning panel inside a card (Canvas 4 stock count: "The
  /// system expects an open one …"): #FFFBEB, radius 14, padding 10 12, an
  /// 18 pt #B45309 `warning` glyph 8 pt before 14/19 #78350F text, top
  /// aligned. Read as one block.
  const InlineNotice.compact({super.key, required String text, this.icon})
    : body = text,
      lead = null,
      actionLabel = null,
      onAction = null,
      tone = InlineNoticeTone.warning,
      _compact = true;

  final String? lead;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Defaults to `error` for danger and `info` for warning.
  final IconData? icon;
  final InlineNoticeTone tone;
  final bool _compact;

  @override
  Widget build(BuildContext context) {
    if (_compact) return _compactPanel();
    final danger = tone == InlineNoticeTone.danger;
    final hasAction = actionLabel != null && onAction != null;
    final text = Text.rich(
      TextSpan(
        children: [
          if (lead != null) TextSpan(text: lead, style: UmoType.noticeLead),
          if (lead != null && body != null) const TextSpan(text: ' '),
          if (body != null) TextSpan(text: body),
        ],
      ),
      style: UmoType.notice,
    );
    // At the accessibility sizes the action moves under the text, so the text
    // wraps by words and a long label never overflows the row.
    final stacked = hasAction && umoLargeText(context);
    final action = hasAction
        ? Pressable(
            onTap: onAction,
            haptic: UmoHaptic.selection,
            semanticLabel: actionLabel,
            excludeSemantics: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Padding(
                padding: stacked
                    ? const EdgeInsetsDirectional.only(end: 12)
                    : const EdgeInsets.symmetric(horizontal: 12),
                child: Center(
                  widthFactor: 1,
                  child: Text(actionLabel!, style: UmoType.link),
                ),
              ),
            ),
          )
        : null;
    final inline = hasAction && !stacked;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          inline ? 4 : 12,
          inline ? 4 : 16,
          hasAction ? 4 : 12,
        ),
        decoration: BoxDecoration(
          color: danger ? UmoColors.dangerSubtle : UmoColors.warningSubtle,
          borderRadius: BorderRadius.circular(UmoRadius.notice),
        ),
        child: Row(
          crossAxisAlignment: inline
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          spacing: 12,
          children: [
            ExcludeSemantics(
              child: Icon(
                icon ?? (danger ? Symbols.error_rounded : Symbols.info_rounded),
                size: 22,
                color: danger ? UmoColors.danger : UmoColors.glyphAmber,
              ),
            ),
            Expanded(
              child: stacked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [text, action!],
                    )
                  : inline
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: text,
                    )
                  : text,
            ),
            if (inline) action!,
          ],
        ),
      ),
    );
  }

  Widget _compactPanel() {
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: UmoColors.warningSubtle,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            ExcludeSemantics(
              child: Icon(
                icon ?? Symbols.warning_rounded,
                size: 18,
                color: UmoColors.glyphAmber,
              ),
            ),
            Expanded(
              child: Text(
                body ?? '',
                style: UmoType.hint.copyWith(color: _compactWarningText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Partial state: what failed ("By server couldn't load") and a small tinted
/// Retry (36 pt, radius 12, refresh 18) in place of the missing part.
class InlineRetry extends StatelessWidget {
  const InlineRetry({
    super.key,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
    this.center = false,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Wrap(
        alignment: center ? WrapAlignment.center : WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Text(
            message,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: UmoType.noticeLead,
          ),
          Pressable(
            onTap: onRetry,
            haptic: UmoHaptic.selection,
            semanticLabel: retryLabel,
            excludeSemantics: true,
            // 36 pt drawn inside a 48 pt target.
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Center(
                widthFactor: 1,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: UmoColors.primarySubtle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      const Icon(
                        Symbols.refresh_rounded,
                        size: 18,
                        color: UmoColors.primaryPressed,
                      ),
                      Text(
                        retryLabel,
                        style: UmoType.compactButton.copyWith(
                          color: UmoColors.primaryPressed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
