import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/controls/segmented_control.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/keyboard_bar.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

/// "Find the size of your {portion}" (Canvas 4): weigh one portion of water,
/// or count how many come from one bottle. Resolves to the size in whole ml
/// ("Use 30 ml"), or null when closed (back to the portion sheet as it was).
Future<int?> showPortionHelperSheet(
  BuildContext context, {
  required String portionName,
}) {
  final l10n = context.l10n;
  final name = portionName.trim().isEmpty
      ? l10n.helperPortionWord
      : portionName.trim();
  return showUmoSheet<int>(
    context,
    title: l10n.helperTitle(name),
    builder: (context, controller) =>
        _HelperSheet(scrollController: controller, portionName: name),
  );
}

/// Bottle sizes offered by "Count from one bottle".
const _bottles = [350, 500, 700, 750, 1000];

enum _Way { water, count }

/// Most portions are 15 to 100 ml; outside that the result carries a check.
const _usualMin = 15, _usualMax = 100;

class _HelperSheet extends StatefulWidget {
  const _HelperSheet({
    required this.scrollController,
    required this.portionName,
  });

  final ScrollController scrollController;
  final String portionName;

  @override
  State<_HelperSheet> createState() => _HelperSheetState();
}

class _HelperSheetState extends State<_HelperSheet> {
  final _grams = TextEditingController();
  final _count = TextEditingController();
  final _gramsFocus = FocusNode();
  final _countFocus = FocusNode();
  _Way _way = _Way.water;
  int _bottle = 750;

  @override
  void initState() {
    super.initState();
    _grams.addListener(_changed);
    _count.addListener(_changed);
  }

  @override
  void dispose() {
    _grams.dispose();
    _count.dispose();
    _gramsFocus.dispose();
    _countFocus.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  int get _size {
    if (_way == _Way.water) return parseDigits(_grams.text) ?? 0;
    final n = parseDigits(_count.text) ?? 0;
    return n <= 0 ? 0 : (_bottle / n).round();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = _size;
    final step = UmoType.body.copyWith(
      fontSize: 15,
      height: 21 / 15,
      color: UmoColors.tileIcon,
    );

    final Widget method;
    if (_way == _Way.water) {
      final steps = [
        l10n.helperStep1,
        l10n.helperStep2(widget.portionName.toLowerCase()),
        l10n.helperStep3,
      ];
      method = Column(
        key: const ValueKey(_Way.water),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                for (var i = 0; i < steps.length; i++)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 22,
                        child: Text('${i + 1}.', style: step),
                      ),
                      Expanded(child: Text(steps[i], style: step)),
                    ],
                  ),
              ],
            ),
          ),
          BigInputField(
            style: FieldStyle.solid,
            label: l10n.helperScale,
            controller: _grams,
            focusNode: _gramsFocus,
            icon: Symbols.scale_rounded,
            placeholder: l10n.helperScalePlaceholder,
            keyboardType: TextInputType.number,
            inputFormatters: digitsOnlyFormatters(maxDigits: 5),
            tabularFigures: true,
          ),
        ],
      );
    } else {
      method = Column(
        key: const ValueKey(_Way.count),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.helperBottle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                FormSectionHeader(title: l10n.helperBottle),
                OptionChipWrap(
                  children: [
                    for (final b in _bottles)
                      OptionChip(
                        label: '${formatCount(b)} ml',
                        selected: _bottle == b,
                        onTap: () => setState(() => _bottle = b),
                      ),
                  ],
                ),
              ],
            ),
          ),
          BigInputField(
            style: FieldStyle.solid,
            label: l10n.helperHowMany,
            controller: _count,
            focusNode: _countFocus,
            placeholder: l10n.helperScalePlaceholder,
            keyboardType: TextInputType.number,
            inputFormatters: digitsOnlyFormatters(maxDigits: 4),
            tabularFigures: true,
          ),
        ],
      );
    }

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        UmoSegmentedControl<_Way>(
          segments: [
            (_Way.water, l10n.helperWeigh),
            (_Way.count, l10n.helperCount),
          ],
          value: _way,
          onChanged: (way) => setState(() => _way = way),
          semanticLabel: l10n.helperHowTo,
        ),
        method,
        if (size > 0)
          _ResultCard(
            size: size,
            explanation: _way == _Way.water
                ? l10n.helperWaterNote(formatCount(size))
                : l10n.helperShareNote(
                    formatCount(_bottle),
                    parseDigits(_count.text) ?? 0,
                    formatCount(size),
                  ),
          ),
      ],
    );

    final footer = UmoButton(
      label: size > 0 ? l10n.helperUse(formatCount(size)) : l10n.helperUseThis,
      onPressed: size > 0 ? () => Navigator.of(context).pop<int>(size) : null,
    );

    return KeyboardBarHost.sheet(
      bars: {
        _gramsFocus: const KeyboardBar(),
        _countFocus: const KeyboardBar(),
      },
      child: UmoSheetBody(
        controller: widget.scrollController,
        footer: footer,
        child: body,
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.size, required this.explanation});

  final int size;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final odd = size < _usualMin || size > _usualMax;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: UmoColors.surface,
          borderRadius: BorderRadius.circular(UmoRadius.card),
          border: Border.all(color: UmoColors.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Text(
              l10n.helperResult(formatCount(size)),
              style: UmoType.cardTitle,
            ),
            Text(explanation, style: UmoType.hint),
            if (odd)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: AmberLine(text: l10n.helperOutOfRange),
              ),
          ],
        ),
      ),
    );
  }
}

/// The amber warning line (#92400E 500, a 16 pt `warning` glyph): the
/// helper's range check and Portion sizes' confirm line. Announced.
class AmberLine extends StatelessWidget {
  const AmberLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = UmoType.hint.copyWith(
      fontSize: 13,
      height: 18 / 13,
      color: UmoColors.warning,
      fontWeight: FontWeight.w500,
    );
    return Semantics(
      container: true,
      liveRegion: true,
      label: text,
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          const SizedBox(
            height: 18,
            child: Icon(
              Symbols.warning_rounded,
              size: 16,
              color: UmoColors.warning,
            ),
          ),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}
