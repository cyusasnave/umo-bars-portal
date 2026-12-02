import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// True at the accessibility text sizes, where rows stack their trailing
/// text under the title instead of squeezing it.
bool umoLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(17) > 17 * 1.35;

/// Leading glyphs for [UmoListRow]. Decorative.
class RowIcon extends StatelessWidget {
  /// Settings rows: bare 22 pt #52525B.
  const RowIcon.plain(this.icon, {super.key})
    : _shape = _RowIconShape.plain,
      size = 22;

  /// Payment-mode rows: 36 pt #F4F4F5 circle, 20 pt #3F3F46 glyph; Canvas 4
  /// supplier rows pass [size] 40.
  const RowIcon.circle(this.icon, {super.key, this.size = 36})
    : _shape = _RowIconShape.circle;

  /// Hub rows: 36 pt #F4F4F5 square, radius 10.
  const RowIcon.tile(this.icon, {super.key, this.size = 36})
    : _shape = _RowIconShape.tile;

  final IconData icon;

  /// The circle's or tile's side (the glyph stays 20 pt).
  final double size;
  final _RowIconShape _shape;

  @override
  Widget build(BuildContext context) {
    if (_shape == _RowIconShape.plain) {
      return ExcludeSemantics(
        child: Icon(icon, size: 22, color: UmoColors.textSecondary),
      );
    }
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: UmoColors.tile,
          shape: _shape == _RowIconShape.circle
              ? BoxShape.circle
              : BoxShape.rectangle,
          borderRadius: _shape == _RowIconShape.tile
              ? BorderRadius.circular(UmoRadius.tile)
              : null,
        ),
        child: Icon(icon, size: 20, color: UmoColors.tileIcon),
      ),
    );
  }
}

enum _RowIconShape { plain, circle, tile }

/// The app row (".row"): 52 pt (64 with a [subtitle]), padding 0 12 0 16,
/// gap 12, 17/22 title that wraps, then optional trailing text: [value]
/// (15 #52525B), [actionWord] (15/500 blue, "Switch"), [amount] (17/600,
/// never wraps), any [trailing] widget, and a chevron only when the row opens
/// something. Pressed fill #F4F4F5. Rows without [onTap] read as text and
/// get 16 pt on the right.
class UmoListRow extends StatelessWidget {
  const UmoListRow({
    super.key,
    required this.title,
    this.leading,
    this.subtitle,
    this.value,
    this.actionWord,
    this.amount,
    this.trailing,
    this.chevron = false,
    this.onTap,
    this.minHeight,
    this.padding,
    this.titleWeight = FontWeight.w400,
    this.semanticLabel,
  });

  final String title;
  final Widget? leading;
  final String? subtitle;
  final String? value;
  final String? actionWord;
  final String? amount;
  final Widget? trailing;
  final bool chevron;
  final VoidCallback? onTap;

  /// 52 by default, 64 with a [subtitle].
  final double? minHeight;

  /// 0 12 0 16; read-only rows (no [onTap]) 0 16 0 16.
  final EdgeInsets? padding;

  /// 400 for Settings rows, 500 for data rows, 600 for the business name.
  final FontWeight titleWeight;

  /// Defaults to the visible texts in reading order.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final large = umoLargeText(context);
    final stackValue = large && value != null;
    final label =
        semanticLabel ??
        [title, ?subtitle, ?amount, ?value, ?actionWord].join(', ');

    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(title, style: UmoType.body.copyWith(fontWeight: titleWeight)),
        if (subtitle != null) Text(subtitle!, style: UmoType.metaTabular),
        if (stackValue) Text(value!, style: UmoType.rowValue),
      ],
    );

    final row = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: minHeight ?? (subtitle != null ? 64 : 52),
      ),
      child: Padding(
        padding:
            padding ?? EdgeInsets.fromLTRB(16, 8, onTap == null ? 16 : 12, 8),
        child: Row(
          spacing: 12,
          children: [
            ?leading,
            Expanded(child: texts),
            if (value != null && !stackValue)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                ),
                child: Text(
                  value!,
                  style: UmoType.rowValue,
                  textAlign: TextAlign.end,
                ),
              ),
            if (actionWord != null) Text(actionWord!, style: UmoType.rowAction),
            if (amount != null)
              Text(amount!, style: UmoType.amount, softWrap: false),
            ?trailing,
            if (chevron) const UmoChevron(),
          ],
        ),
      ),
    );

    if (onTap == null) {
      return Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: row,
      );
    }
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: label,
      excludeSemantics: true,
      child: row,
    );
  }
}

/// chevron_right 20 pt #A1A1AA, decorative.
class UmoChevron extends StatelessWidget {
  const UmoChevron({super.key, this.icon = Symbols.chevron_right_rounded});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Icon(icon, size: 20, color: UmoColors.chevron),
    );
  }
}

/// Rows separated by full-width 1 pt #E4E4E7 lines (none above the first).
class DividedRows extends StatelessWidget {
  const DividedRows({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            const Divider(height: 1, thickness: 1, color: UmoColors.hairline),
          children[i],
        ],
      ],
    );
  }
}

/// A white card of rows ([UmoCard] + [DividedRows]); rows clip to its corners.
class UmoGroupedCard extends StatelessWidget {
  const UmoGroupedCard({super.key, required this.children, this.semanticLabel});

  final List<Widget> children;

  /// Reads before the rows ("By payment method: Cash 46%, MoMo 39%").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final card = UmoCard(child: DividedRows(children: children));
    if (semanticLabel == null) return card;
    return Semantics(container: true, label: semanticLabel, child: card);
  }
}

/// A radio row for short single-choice sheets (Language, Switch business):
/// title 600 when selected (or always, with [titleWeight]), a blue 24 pt check
/// shown only on the selected row. Put rows in [DividedRows] and the list in
/// a Semantics group labelled with the sheet's title.
class UmoChoiceRow extends StatelessWidget {
  const UmoChoiceRow({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.leading,
    this.subtitle,
    this.minHeight = 56,
    this.gap = 14,
    this.titleWeight,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;
  final String? subtitle;

  /// 56 for Language, 68 for businesses.
  final double minHeight;

  /// 14 for Language, 12 for businesses.
  final double gap;
  final FontWeight? titleWeight;

  @override
  Widget build(BuildContext context) {
    final weight =
        titleWeight ?? (selected ? FontWeight.w600 : FontWeight.w400);
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      haptic: UmoHaptic.selection,
      button: false,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      semanticLabel: subtitle == null ? title : '$title, $subtitle',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
          child: Row(
            spacing: gap,
            children: [
              ?leading,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      title,
                      style: UmoType.body.copyWith(fontWeight: weight),
                    ),
                    if (subtitle != null) Text(subtitle!, style: UmoType.meta),
                  ],
                ),
              ),
              Opacity(
                opacity: selected ? 1 : 0,
                child: const Icon(
                  Symbols.check_rounded,
                  size: 24,
                  color: UmoColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small section header (".sech"): 13/18 600 #52525B, padding 0 16, 8 pt above
/// its card ("Business", "Security"). [caps] draws 12 pt capitals with 0.06 em
/// tracking for sheet blocks ("CUSTOM RANGE"; pass padding 0 4) while screen
/// readers get the mixed-case text.
class UmoSectionHeader extends StatelessWidget {
  const UmoSectionHeader(
    this.text, {
    super.key,
    this.caps = false,
    this.trailing,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final String text;
  final bool caps;
  final Widget? trailing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: 12,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              label: text,
              excludeSemantics: true,
              child: Text(
                caps ? text.toUpperCase() : text,
                style: caps ? UmoType.sectionHeaderCaps : UmoType.sectionHeader,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
