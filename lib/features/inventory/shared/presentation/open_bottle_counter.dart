import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/controls/remove_button.dart';
import 'package:umo_bars_portal/core/widgets/controls/segmented_control.dart';
import 'package:umo_bars_portal/core/widgets/controls/stepper.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/stock_text.dart';

// ---------------------------------------------------------------------------
// Counting an open bottle (portal openContainerFraction, Canvas 4 Opening
// stock and New stock adjustment).
// ---------------------------------------------------------------------------

enum OpenBottleMode { weigh, count }

/// One open bottle as typed: weighed in grams, or counted in portions left
/// of one portion size (a DERIVED variant below a whole bottle).
@immutable
class OpenBottle {
  const OpenBottle({
    required this.mode,
    this.grams,
    this.portionId,
    this.left = 0,
  });

  /// A new open bottle for [product]: weighed when it can be, else counted
  /// in its smallest portion, with nothing typed yet.
  factory OpenBottle.start(Product product, {int left = 0}) {
    final portions = product.portionVariants;
    return OpenBottle(
      mode: product.canCountByWeight || portions.isEmpty
          ? OpenBottleMode.weigh
          : OpenBottleMode.count,
      portionId: portions.isEmpty ? null : portions.first.id,
      left: left,
    );
  }

  final OpenBottleMode mode;

  /// Whole grams on the scale; null while blank.
  final int? grams;

  /// The portion it is counted in.
  final String? portionId;
  final int left;

  /// Switching the way to count drops what was typed for the other way.
  OpenBottle withMode(OpenBottleMode next) => next == mode
      ? this
      : OpenBottle(mode: next, portionId: portionId, left: 0);

  OpenBottle withGrams(int? grams) =>
      OpenBottle(mode: mode, grams: grams, portionId: portionId, left: left);

  OpenBottle withLeft(int left) =>
      OpenBottle(mode: mode, grams: grams, portionId: portionId, left: left);

  OpenBottle withPortion(String portionId, int left) =>
      OpenBottle(mode: mode, grams: grams, portionId: portionId, left: left);

  /// One `count.openContainers[]` entry: `{weightG}` or
  /// `{productVariantId, portionsLeft}`. Send only valid bottles.
  Map<String, Object?> toJson() => mode == OpenBottleMode.weigh
      ? {'weightG': grams}
      : {'productVariantId': portionId, 'portionsLeft': left};

  @override
  bool operator ==(Object other) =>
      other is OpenBottle &&
      other.mode == mode &&
      other.grams == grams &&
      other.portionId == portionId &&
      other.left == left;

  @override
  int get hashCode => Object.hash(mode, grams, portionId, left);
}

enum OpenBottleStatus {
  /// No weight yet, or 0 portions left: "Fill this in, or remove the row."
  /// once a save was tried. Blocks saving.
  blank,
  valid,

  /// Heavier than a full bottle.
  tooHeavy,

  /// Lighter than an empty bottle.
  tooLight,

  /// More portions than one bottle holds.
  tooMany,
}

/// What an [OpenBottle] amounts to for its product.
@immutable
class OpenBottleReading {
  const OpenBottleReading({
    required this.status,
    this.share = 0,
    this.contentGrams = 0,
    this.portion,
  });

  final OpenBottleStatus status;

  /// The bottle's share of a full one, 0 unless [isValid].
  final num share;

  /// Grams of content (weighed bottles).
  final int contentGrams;

  /// The portion counted in (counted bottles).
  final ProductVariant? portion;

  bool get isValid => status == OpenBottleStatus.valid;

  /// "53" in "53% of a full one".
  int get percent => (share * 100).round();
}

/// The portion [bottle] is counted in: its own, else the product's smallest.
ProductVariant? portionOf(Product product, OpenBottle bottle) {
  final portions = product.portionVariants;
  for (final v in portions) {
    if (v.id == bottle.portionId) return v;
  }
  return portions.isEmpty ? null : portions.first;
}

/// The most of [portion] an open bottle can have left: fewer than a whole
/// bottle (24 for a quarter-litre … 29 shots of 30).
int maxPortionsLeft(ProductVariant portion) {
  final size = portion.conversionQuantity ?? 0;
  if (size <= 0) return 0;
  // 1e-4 absorbs the API's 6-decimal portions (0.033333 × 30 < 1).
  return ((1 - 1e-4) / size).floor();
}

/// Weighed: share = (g − empty) ÷ content, refused above the full weight or
/// below the empty one. Counted: share = left × the portion's share.
OpenBottleReading readOpenBottle(Product product, OpenBottle bottle) {
  if (bottle.mode == OpenBottleMode.weigh) {
    final grams = bottle.grams ?? 0;
    final full = product.fullWeightG, empty = product.emptyWeightForCount;
    final liquid = product.liquidWeightG;
    if (grams <= 0 || full == null || empty == null || liquid == null) {
      return const OpenBottleReading(status: OpenBottleStatus.blank);
    }
    if (grams > full) {
      return const OpenBottleReading(status: OpenBottleStatus.tooHeavy);
    }
    if (grams < empty) {
      return const OpenBottleReading(status: OpenBottleStatus.tooLight);
    }
    return OpenBottleReading(
      status: OpenBottleStatus.valid,
      share: (grams - empty) / liquid,
      contentGrams: (grams - empty).round(),
    );
  }
  final portion = portionOf(product, bottle);
  final size = portion?.conversionQuantity ?? 0;
  if (portion == null || size <= 0 || bottle.left <= 0) {
    return OpenBottleReading(status: OpenBottleStatus.blank, portion: portion);
  }
  final share = bottle.left * size;
  if (share > 1 + stockEpsilon) {
    return OpenBottleReading(
      status: OpenBottleStatus.tooMany,
      portion: portion,
    );
  }
  return OpenBottleReading(
    status: OpenBottleStatus.valid,
    share: share,
    portion: portion,
  );
}

/// Sealed bottles plus every valid open one's share ("Counted 1.53 pc").
num countedBottles(Product product, int sealed, Iterable<OpenBottle> open) =>
    open.fold<num>(
      sealed,
      (total, b) => total + readOpenBottle(product, b).share,
    );

/// Every open bottle is filled in and within bounds.
bool openBottlesValid(Product product, Iterable<OpenBottle> open) =>
    open.every((b) => readOpenBottle(product, b).isValid);

/// The `count` body of a portion product's opening stock or stock count:
/// `{fullUnits, openContainers}`.
Map<String, Object?> bottleCountJson(int sealed, Iterable<OpenBottle> open) => {
  'fullUnits': sealed,
  'openContainers': [for (final b in open) b.toJson()],
};

/// Where a stock count of [product] starts: its sealed bottles, and an open
/// one when the system expects one (blank weight, or the portions it should
/// still hold when it can only be counted).
(int sealed, OpenBottle? open) startingBottleCount(Product product) {
  final (whole, rest) = splitBottles(
    (product.stockQuantity ?? 0) < 0 ? 0 : product.stockQuantity!,
  );
  if (rest < openShareMin) return (whole, null);
  final start = OpenBottle.start(product);
  if (start.mode == OpenBottleMode.weigh) return (whole, start);
  final portion = portionOf(product, start);
  final size = portion?.conversionQuantity ?? 0;
  final left = size > 0 ? ((rest + stockEpsilon) / size).floor() : 0;
  return (
    whole,
    start.withLeft(
      portion == null ? 0 : left.clamp(0, maxPortionsLeft(portion)),
    ),
  );
}

// ---------------------------------------------------------------------------
// Widgets
// ---------------------------------------------------------------------------

enum InventoryHelpTone {
  /// 13/18 #52525B.
  hint,

  /// #166534 500 (check_circle).
  ok,

  /// #B91C1C 500 (error), announced.
  error,
}

/// The Canvas 4 help line (.help): a 16 pt icon 6 pt before 13/18 text,
/// padding 0 4 ([inset] false drops it, as inside the open-bottle panel).
/// ok and error lines are 500; [live] lines are announced when they change.
class InventoryHelpLine extends StatelessWidget {
  const InventoryHelpLine({
    super.key,
    required this.text,
    this.tone = InventoryHelpTone.hint,
    this.icon,
    this.live = false,
    this.inset = true,
  });

  final String text;
  final InventoryHelpTone tone;
  final IconData? icon;
  final bool live;
  final bool inset;

  @override
  Widget build(BuildContext context) {
    final color = switch (tone) {
      InventoryHelpTone.hint => UmoColors.textSecondary,
      InventoryHelpTone.ok => UmoColors.success,
      InventoryHelpTone.error => UmoColors.danger,
    };
    final glyph =
        icon ??
        switch (tone) {
          InventoryHelpTone.ok => Symbols.check_circle_rounded,
          InventoryHelpTone.error => Symbols.error_rounded,
          InventoryHelpTone.hint => null,
        };
    return Semantics(
      container: true,
      liveRegion: live || tone == InventoryHelpTone.error,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: inset ? 4 : 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            if (glyph != null)
              ExcludeSemantics(
                child: SizedBox(
                  height: 18,
                  child: Icon(glyph, size: 16, color: color),
                ),
              ),
            Expanded(
              child: Text(
                text,
                style: UmoType.hint.copyWith(
                  fontSize: 13,
                  height: 18 / 13,
                  color: color,
                  fontWeight: tone == InventoryHelpTone.hint
                      ? FontWeight.w400
                      : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Full pc (sealed)" with its stepper (min 0). [subtitle] ("Bottles nobody
/// has opened.") gives the Opening stock row: a 500 title over the 14/19
/// line; without it, the stock count card's plain 17/22 label. Place it in
/// a card row (.trow padding) or a card's column.
class SealedBottlesRow extends StatelessWidget {
  const SealedBottlesRow({
    super.key,
    required this.unit,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String unit;
  final int value;
  final ValueChanged<int> onChanged;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = l10n.openingFullSealed(unit);
    final subtitle = this.subtitle;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        WholeWordsText(
          title,
          style: subtitle == null ? UmoType.body : UmoType.bodyStrong,
        ),
        if (subtitle != null) Text(subtitle, style: UmoType.hint),
      ],
    );
    final stepper = UmoStepper(
      value: value,
      onChanged: onChanged,
      decreaseLabel: l10n.openingFewerSealed,
      increaseLabel: l10n.openingMoreSealed,
      valueLabel: title,
    );
    // Largest text sizes: the stepper drops under the words so they wrap
    // between words, never inside one.
    if (umoLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [words, stepper],
      );
    }
    return Row(
      spacing: 12,
      children: [
        Expanded(child: words),
        stepper,
      ],
    );
  }
}

enum OpenBottleStyle {
  /// Opening stock: a card per open bottle (padding 12), "Open 1" 17/22
  /// 600 with the 40 pt remove square, the portion chips and "How many are
  /// left" when counting, and a help line from the start.
  card,

  /// New stock adjustment: the grey panel (radius 14, padding 10) inside the
  /// entry card, "Open 1" 15/20 600 with the 36 pt close square, the
  /// smallest portion's "{portion} left" stepper on white, and a help line
  /// only once there is something to say.
  inset,
}

/// One open bottle: "Weigh it | Count portions left" (only when the product
/// can be weighed), the scale field "Open 1: weight on the scale (g)" or the
/// portions left, and the live help line: "53% of a full one · 380 g of
/// content", "16 Shot left", "Heavier than a full one (1,240 g). Check the
/// number.", "Lighter than an empty one (520 g). …", and once a save was
/// tried ([showErrors]) "Fill this in, or remove the row." for a blank one.
/// [errorText] (a server refusal for this bottle) replaces the line in red.
///
/// [weightFocusNode] lets the form put the field in its KeyboardBar.
class OpenBottleEditor extends StatefulWidget {
  const OpenBottleEditor({
    super.key,
    required this.product,
    required this.index,
    required this.value,
    required this.onChanged,
    required this.onRemove,
    this.style = OpenBottleStyle.card,
    this.showErrors = false,
    this.errorText,
    this.weightFocusNode,
    this.autofocus = false,
  });

  final Product product;

  /// 1-based: "Open 1".
  final int index;
  final OpenBottle value;
  final ValueChanged<OpenBottle> onChanged;
  final VoidCallback onRemove;
  final OpenBottleStyle style;
  final bool showErrors;
  final String? errorText;
  final FocusNode? weightFocusNode;

  /// Focus the weight field when it first shows (a bottle just added).
  final bool autofocus;

  @override
  State<OpenBottleEditor> createState() => _OpenBottleEditorState();
}

class _OpenBottleEditorState extends State<OpenBottleEditor> {
  late final TextEditingController _grams = TextEditingController(
    text: _gramsText(widget.value.grams),
  );

  static String _gramsText(int? grams) =>
      grams == null || grams <= 0 ? '' : groupDigits(grams);

  @override
  void didUpdateWidget(OpenBottleEditor old) {
    super.didUpdateWidget(old);
    final grams = widget.value.grams;
    if (parseDigits(_grams.text) != grams) {
      _grams.text = _gramsText(grams);
    }
  }

  @override
  void dispose() {
    _grams.dispose();
    super.dispose();
  }

  ({String text, InventoryHelpTone tone, IconData? icon})? _help(
    AppLocalizations l10n,
    OpenBottleReading reading,
  ) {
    final product = widget.product;
    final error = widget.errorText;
    if (error != null) {
      return (text: error, tone: InventoryHelpTone.error, icon: null);
    }
    final weigh = widget.value.mode == OpenBottleMode.weigh;
    switch (reading.status) {
      case OpenBottleStatus.valid:
        return (
          text: weigh
              ? l10n.bottlePercent(
                  reading.percent,
                  groupDigits(reading.contentGrams),
                )
              : l10n.bottlePortionsLeft(
                  widget.value.left,
                  reading.portion?.name ?? '',
                ),
          tone: InventoryHelpTone.ok,
          icon: null,
        );
      case OpenBottleStatus.tooHeavy:
        return (
          text: l10n.bottleTooHeavy(
            groupDigits((product.fullWeightG ?? 0).round()),
          ),
          tone: InventoryHelpTone.error,
          icon: null,
        );
      case OpenBottleStatus.tooLight:
        return (
          text: l10n.bottleTooLight(
            groupDigits((product.emptyWeightForCount ?? 0).round()),
          ),
          tone: InventoryHelpTone.error,
          icon: null,
        );
      case OpenBottleStatus.tooMany:
        return (
          text: l10n.bottleTooManyPortions,
          tone: InventoryHelpTone.error,
          icon: null,
        );
      case OpenBottleStatus.blank:
        final card = widget.style == OpenBottleStyle.card;
        if (widget.showErrors || (card && !weigh)) {
          return (
            text: l10n.fillOrRemove,
            tone: InventoryHelpTone.error,
            icon: null,
          );
        }
        if (card) {
          return (
            text: l10n.openingWeighWithCap,
            tone: InventoryHelpTone.hint,
            icon: Symbols.scale_rounded,
          );
        }
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final product = widget.product;
    final value = widget.value;
    final n = widget.index;
    final card = widget.style == OpenBottleStyle.card;
    final reading = readOpenBottle(product, value);
    final weigh = value.mode == OpenBottleMode.weigh;
    final help = _help(l10n, reading);
    final fieldError =
        widget.errorText != null ||
        reading.status == OpenBottleStatus.tooHeavy ||
        reading.status == OpenBottleStatus.tooLight ||
        (widget.showErrors && reading.status == OpenBottleStatus.blank);
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.expand;

    final header = Row(
      spacing: 8,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              l10n.openingOpenN(n),
              style: card
                  ? UmoType.bodySemibold
                  : UmoType.body.copyWith(
                      fontSize: 15,
                      height: 20 / 15,
                      fontWeight: FontWeight.w600,
                    ),
            ),
          ),
        ),
        RemoveButton(
          semanticLabel: l10n.openingRemoveOpenN(n),
          onTap: widget.onRemove,
          icon: card ? Symbols.delete_rounded : Symbols.close_rounded,
          compact: !card,
        ),
      ],
    );

    final body = <Widget>[
      if (product.canCountByWeight && product.portionVariants.isNotEmpty)
        UmoSegmentedControl<OpenBottleMode>(
          segments: [
            (OpenBottleMode.weigh, l10n.weighIt),
            (OpenBottleMode.count, l10n.countPortionsLeft),
          ],
          value: value.mode,
          onChanged: (mode) => widget.onChanged(value.withMode(mode)),
          semanticLabel: l10n.openingHowToCount(n),
        ),
      AnimatedSize(
        duration: duration,
        curve: UmoMotion.ease,
        alignment: Alignment.topCenter,
        child: weigh
            ? BigInputField(
                key: const ValueKey('weigh'),
                style: FieldStyle.solid,
                label: l10n.openingWeightLabel(n),
                controller: _grams,
                focusNode: widget.weightFocusNode,
                autofocus: widget.autofocus,
                icon: Symbols.scale_rounded,
                placeholder: l10n.openingWeightPlaceholder,
                keyboardType: TextInputType.number,
                inputFormatters: const <TextInputFormatter>[
                  GroupedDigitsFormatter(maxDigits: 8),
                ],
                tabularFigures: true,
                hasError: fieldError,
                onChanged: (text) =>
                    widget.onChanged(value.withGrams(parseDigits(text))),
              )
            : _countBody(context, l10n, card, reading),
      ),
      if (help != null)
        AnimatedSwitcher(
          duration: UmoMotion.reduced(context)
              ? Duration.zero
              : UmoMotion.select,
          child: InventoryHelpLine(
            key: ValueKey(help.text),
            text: help.text,
            tone: help.tone,
            icon: help.icon,
            live: true,
            inset: card,
          ),
        ),
    ];

    if (card) {
      return UmoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
              child: header,
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: body,
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: UmoColors.tile,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [header, ...body],
      ),
    );
  }

  Widget _countBody(
    BuildContext context,
    AppLocalizations l10n,
    bool card,
    OpenBottleReading reading,
  ) {
    final product = widget.product;
    final value = widget.value;
    final portion = reading.portion;
    if (portion == null) return const SizedBox(key: ValueKey('none'));
    final max = maxPortionsLeft(portion);
    final stepper = UmoStepper(
      value: value.left,
      onChanged: (left) => widget.onChanged(value.withLeft(left)),
      decreaseLabel: l10n.openingFewerLeft,
      increaseLabel: l10n.openingMoreLeft,
      max: max,
      onGrey: !card,
      valueLabel: card
          ? l10n.openingHowManyLeft
          : l10n.bottlePortionLeftLabel(portion.name),
    );
    if (!card) {
      return Row(
        key: const ValueKey('count'),
        spacing: 12,
        children: [
          Expanded(
            child: Text(
              l10n.bottlePortionLeftLabel(portion.name),
              style: UmoType.body.copyWith(fontSize: 15, height: 20 / 15),
            ),
          ),
          stepper,
        ],
      );
    }
    final portions = product.portionVariants;
    return Column(
      key: const ValueKey('count'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text(
          l10n.openingCountedIn(widget.index),
          style: UmoType.hint.copyWith(
            fontSize: 13,
            height: 18 / 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        Semantics(
          container: true,
          explicitChildNodes: true,
          role: SemanticsRole.radioGroup,
          label: l10n.openingPortion,
          child: OptionChipWrap(
            children: [
              for (final v in portions)
                OptionChip(
                  label: v.name,
                  selected: v.id == portion.id,
                  tone: OptionChipTone.page,
                  onTap: () => widget.onChanged(
                    value.withPortion(
                      v.id,
                      value.left.clamp(0, maxPortionsLeft(v)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(child: Text(l10n.openingHowManyLeft, style: UmoType.body)),
            stepper,
          ],
        ),
      ],
    );
  }
}

/// A portion product in a stock count card: "Full pc (sealed)" and its
/// stepper, then the one open bottle in the grey panel ([OpenBottleEditor],
/// inset style) or, without one, the amber note when the system expects an
/// open bottle ("The system expects an open one with 18 Shot left. …") and
/// "+ Add an open pc". The panel and the note swap with a 200 ms size and
/// fade (Reduce Motion: a quick fade).
///
/// Start from [startingBottleCount]; the counted total is
/// [countedBottles]; the body is [bottleCountJson].
class OpenBottleCounter extends StatelessWidget {
  const OpenBottleCounter({
    super.key,
    required this.product,
    required this.sealed,
    required this.onSealedChanged,
    required this.open,
    required this.onOpenChanged,
    this.showErrors = false,
    this.errorText,
    this.weightFocusNode,
  });

  final Product product;
  final int sealed;
  final ValueChanged<int> onSealedChanged;

  /// Null while no open bottle is counted.
  final OpenBottle? open;
  final ValueChanged<OpenBottle?> onOpenChanged;
  final bool showErrors;
  final String? errorText;
  final FocusNode? weightFocusNode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final open = this.open;
    final (_, rest) = splitBottles(
      (product.stockQuantity ?? 0) < 0 ? 0 : product.stockQuantity!,
    );
    final remainder = remainderText(rest, product.portionVariants);
    final reduced = UmoMotion.reduced(context);

    final Widget lower;
    if (open != null) {
      lower = OpenBottleEditor(
        key: const ValueKey('open'),
        product: product,
        index: 1,
        value: open,
        onChanged: onOpenChanged,
        onRemove: () => onOpenChanged(null),
        style: OpenBottleStyle.inset,
        showErrors: showErrors,
        errorText: errorText,
        weightFocusNode: weightFocusNode,
      );
    } else {
      lower = Column(
        key: const ValueKey('none'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          if (remainder != null) _MissingOpenNote(remainder: remainder),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: UmoTextButton(
              label: l10n.addOpenUnit(product.unit),
              icon: Symbols.add_rounded,
              fontSize: 15,
              padding: const EdgeInsetsDirectional.only(end: 8),
              onPressed: () => onOpenChanged(OpenBottle.start(product)),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        SealedBottlesRow(
          unit: product.unit,
          value: sealed,
          onChanged: onSealedChanged,
        ),
        AnimatedSize(
          duration: reduced ? Duration.zero : UmoMotion.expand,
          curve: UmoMotion.ease,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: reduced ? UmoMotion.reducedFade : UmoMotion.expand,
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, ?current],
            ),
            child: lower,
          ),
        ),
      ],
    );
  }
}

class _MissingOpenNote extends StatelessWidget {
  const _MissingOpenNote({required this.remainder});

  final String remainder;

  static const _text = Color(0xFF78350F);

  @override
  Widget build(BuildContext context) {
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
            const ExcludeSemantics(
              child: Icon(
                Symbols.warning_rounded,
                size: 18,
                color: UmoColors.glyphAmber,
              ),
            ),
            Expanded(
              child: Text(
                context.l10n.countMissingOpen(remainder),
                style: UmoType.hint.copyWith(color: _text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
