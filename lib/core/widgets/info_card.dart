import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';

enum InfoCardTone {
  /// The 20 pt glyph (#B45309 unless given) and 15/21 #3F3F46 text: the
  /// draft banner, the pending sheet's note.
  note,

  /// A 1.5 pt #FCA5A5 ring in place of the shadow, a #B91C1C glyph and
  /// 15/21 #7F1D1D text, announced: "Insufficient stock for Mützig 33 cl…".
  error,
}

/// A white card that explains rather than lists (Canvas 4): padding 12 14,
/// the [icon] 10 pt before the [text], top-aligned. [InfoCard.tile] is the
/// variant with a 36 pt tone tile and a title ("Ineligible for return",
/// the product form's type card, the opening-stock "Counted" summary).
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required IconData this.icon,
    required String this.text,
    this.tone = InfoCardTone.note,
    this.iconColor,
  }) : title = null,
       body = null,
       tileColor = null,
       tileIconColor = null,
       bodyStyle = null,
       crossAxisAlignment = CrossAxisAlignment.start,
       padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12);

  /// The tile card: the 36 pt radius 10 [tileColor] tile with its 20 pt
  /// [tileIconColor] glyph, 12 pt before the 17/22 600 [title] and the
  /// [body] ([bodyStyle], 15/20 #52525B by default; the product form's type
  /// card uses [UmoType.hint]). Padding 14 16 by default (the type card
  /// draws 12 14, centred).
  const InfoCard.tile({
    super.key,
    required IconData this.icon,
    required String this.title,
    this.body,
    this.tileColor = UmoColors.tile,
    this.tileIconColor = UmoColors.tileIcon,
    this.bodyStyle,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  }) : text = null,
       tone = InfoCardTone.note,
       iconColor = null;

  final IconData? icon;
  final String? text;
  final InfoCardTone tone;
  final Color? iconColor;
  final String? title;
  final String? body;
  final Color? tileColor;
  final Color? tileIconColor;
  final TextStyle? bodyStyle;
  final CrossAxisAlignment crossAxisAlignment;
  final EdgeInsets padding;

  static final _noteText = UmoType.errorCard.copyWith(
    color: UmoColors.tileIcon,
  );

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    if (title != null) return _tile(title);

    final error = tone == InfoCardTone.error;
    final content = Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: crossAxisAlignment,
        spacing: 10,
        children: [
          ExcludeSemantics(
            child: Icon(
              icon,
              size: 20,
              color:
                  iconColor ??
                  (error ? UmoColors.danger : UmoColors.glyphAmber),
            ),
          ),
          Expanded(
            child: Text(text!, style: error ? UmoType.errorCard : _noteText),
          ),
        ],
      ),
    );
    if (!error) return UmoCard(child: content);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        decoration: BoxDecoration(
          color: UmoColors.surface,
          borderRadius: BorderRadius.circular(UmoRadius.card),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(UmoRadius.card),
          border: Border.all(color: UmoColors.errorCardRing, width: 1.5),
        ),
        child: content,
      ),
    );
  }

  Widget _tile(String title) {
    final body = this.body;
    return UmoCard(
      child: Padding(
        padding: padding,
        child: Row(
          crossAxisAlignment: crossAxisAlignment,
          spacing: 12,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: tileColor,
                  borderRadius: BorderRadius.circular(UmoRadius.tile),
                ),
                child: Icon(icon, size: 20, color: tileIconColor),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  Text(title, style: UmoType.bodySemibold),
                  if (body != null)
                    Text(
                      body,
                      style:
                          bodyStyle ??
                          UmoType.meta.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
