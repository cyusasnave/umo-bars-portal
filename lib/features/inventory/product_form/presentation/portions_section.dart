import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/controls/remove_button.dart';
import 'package:umo_bars_portal/core/widgets/controls/stepper.dart';
import 'package:umo_bars_portal/core/widgets/fields/inline_fields.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/inventory/product_form/application/product_form_controller.dart';
import 'package:umo_bars_portal/features/inventory/product_form/presentation/variants_section.dart';

/// Portion pricing's "Portions": "Portion sizes" at the right of the title;
/// a card of rows (name, price, remove; Full bottle keeps a blank instead)
/// with a count hint, or a stepper for a portion typed by hand; the error
/// line; then "Add from your portion sizes:" chips and "+ Add portion".
class PortionsSection extends StatelessWidget {
  const PortionsSection({
    super.key,
    required this.form,
    required this.errors,
    required this.problems,
    required this.onPortionSizes,
    required this.onRetrySizes,
  });

  final ProductFormController form;
  final FormErrors<PfField> errors;
  final Map<PfField, String> problems;
  final VoidCallback onPortionSizes;
  final VoidCallback onRetrySizes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final addable = form.addableSizes;
    return Semantics(
      container: true,
      label: l10n.pfPortions,
      child: KeyedSubtree(
        key: errors.fieldKey(PfField.portions),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            sectionHeaderWithLink(
              context,
              title: l10n.pfPortions,
              linkLabel: l10n.portionSizesTitle,
              onPressed: onPortionSizes,
            ),
            if (!form.portionsReady)
              Semantics(
                label: l10n.pfLoadingA11y,
                child: const UmoCard(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    spacing: 12,
                    children: [
                      Skeleton(height: 44, radius: 12),
                      Skeleton(height: 44, radius: 12),
                    ],
                  ),
                ),
              )
            else
              LineList<PortionLine>(
                items: form.portions,
                keyOf: (line) => line.key,
                inCard: true,
                itemBuilder: (context, line, _) =>
                    _PortionRow(form: form, line: line, tried: errors.tried),
              ),
            ?errors.shown(PfField.portions, problems[PfField.portions]),
            if (form.sizesFailed)
              InlineRetry(
                message: l10n.portionSizesErrorTitle,
                retryLabel: l10n.tryAgain,
                onRetry: onRetrySizes,
              ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4),
              child: Wrap(
                spacing: 8,
                runSpacing: 0,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (addable.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(l10n.pfAddFromSizes, style: UmoType.hint),
                    ),
                    for (final size in addable)
                      OptionChip.action(
                        label: size.name,
                        icon: Symbols.add_rounded,
                        onTap: () => form.addPortionFromSize(size),
                      ),
                  ],
                  AddLink(
                    label: l10n.pfAddPortion,
                    onPressed: form.addFreePortion,
                    inline: true,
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

class _PortionRow extends StatelessWidget {
  const _PortionRow({
    required this.form,
    required this.line,
    required this.tried,
  });

  final ProductFormController form;
  final PortionLine line;
  final bool tried;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final info = form.portionInfo(line);
    final named = line.name.text.trim();
    final flagFields = tried;
    final stacked = stackRowFields(context);

    final nameField = InlineTextField(
      controller: line.name,
      placeholder: l10n.pfPortionName,
      autofocus: form.justAdded == line.key,
      textCapitalization: TextCapitalization.words,
      hasError: flagFields && form.portionNameBad(line),
    );
    final priceField = InlinePriceField(
      controller: line.price,
      width: stacked ? null : 128,
      semanticLabel: named.isEmpty
          ? l10n.pfPriceOfPortion
          : l10n.pfPriceOf(named),
      hasError: flagFields && form.portionPriceBad(line),
    );
    final trailing = info.isWhole
        ? const SizedBox(width: 40)
        : RemoveButton(
            semanticLabel: named.isEmpty
                ? l10n.pfRemovePortion
                : l10n.removeNameA11y(named),
            onTap: () => form.removePortion(line),
          );

    final first = stacked
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              nameField,
              Row(
                spacing: 8,
                children: [
                  Expanded(child: priceField),
                  trailing,
                ],
              ),
            ],
          )
        : Row(
            spacing: 8,
            children: [
              Expanded(child: nameField),
              priceField,
              trailing,
            ],
          );

    final Widget second;
    if (info.isFree) {
      second = Row(
        spacing: 10,
        children: [
          UmoStepper(
            value: line.count,
            min: 1,
            onChanged: (v) => form.setPortionCount(line, v),
            decreaseLabel: l10n.pfFewerPerBottle,
            increaseLabel: l10n.pfMorePerBottle,
          ),
          Flexible(
            child: Text(
              l10n.pfInOne(
                form.name.text.trim().isEmpty
                    ? l10n.pfBottleWord
                    : form.name.text.trim(),
              ),
              style: UmoType.hint,
            ),
          ),
        ],
      );
    } else if (info.hint == PortionHint.loading) {
      second = const Skeleton(width: 180, height: 14);
    } else {
      second = _Hint(info: info, flagged: tried && info.blocks);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          first,
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: second,
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.info, required this.flagged});

  final PortionRowInfo info;
  final bool flagged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = '${info.count ?? ''}';
    final (text, icon) = switch (info.hint) {
      PortionHint.whole => (l10n.pfFullBottleHint, Symbols.liquor_rounded),
      PortionHint.share => (
        l10n.pfPortionCountHint(count),
        Symbols.link_rounded,
      ),
      PortionHint.fixedMl => (
        l10n.pfPortionCountMlHint(count, formatCount(info.size?.sizeMl ?? 0)),
        Symbols.link_rounded,
      ),
      PortionHint.pickBottle => (
        l10n.pfPickBottleSize,
        Symbols.warning_rounded,
      ),
      PortionHint.bigger => (l10n.pfBiggerThanBottle, Symbols.warning_rounded),
      PortionHint.unsized => (l10n.pfSetSizeFirst, Symbols.warning_rounded),
      PortionHint.free || PortionHint.loading => ('', Symbols.link_rounded),
    };
    final warn = info.blocks;
    final color = flagged
        ? UmoColors.danger
        : warn
        ? UmoColors.glyphAmber
        : UmoColors.textSecondary;
    return Semantics(
      container: true,
      liveRegion: flagged,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1.5),
            child: ExcludeSemantics(
              child: Icon(
                flagged ? Symbols.error_rounded : icon,
                size: 16,
                color: color,
              ),
            ),
          ),
          Flexible(
            child: Text(
              text,
              style: UmoType.hint.copyWith(
                color: color,
                fontWeight: flagged ? FontWeight.w500 : null,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
