import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/controls/selection_card.dart';
import 'package:umo_bars_portal/core/widgets/controls/switch_row.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/keyboard_bar.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/application/portion_sizes_editor.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/presentation/portion_helper_sheet.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/open_bottle_counter.dart';

final _ml = NumberFormat('#,##0.##', 'en');

/// "25", "1,000", "12.5".
String mlFigure(num ml) => _ml.format(ml);

/// "25 ml", "1,000 ml".
String formatMl(num ml) => '${mlFigure(ml)} ml';

/// The row's description (Canvas 4 describe): "25 ml · added to new
/// bottles", "A quarter of the bottle", "The whole bottle. …".
String describePortion(AppLocalizations l10n, PortionRow r) {
  if (r.isWhole) return l10n.portionFullBottleHint;
  final how = switch (r.measure) {
    PortionMeasure.fixed =>
      r.sizeMl == null ? l10n.portionFixedNoSize : formatMl(r.sizeMl!),
    _ => switch (r.shareParts) {
      2 => l10n.portionHalf,
      3 => l10n.portionThird,
      4 => l10n.portionQuarter,
      _ => l10n.portionShare,
    },
  };
  return r.addToNew ? '$how · ${l10n.portionAddedToNew}' : how;
}

/// What the portion sheet flow did with its row.
sealed class PortionSheetResult {
  const PortionSheetResult();
}

/// Done: the draft for the row (no request yet).
final class PortionApplied extends PortionSheetResult {
  const PortionApplied(this.row);

  final PortionRow row;
}

/// Remove portion.
final class PortionRemoved extends PortionSheetResult {
  const PortionRemoved();
}

sealed class _Step {
  const _Step(this.draft);

  final PortionRow draft;
}

final class _EditStep extends _Step {
  const _EditStep(super.draft, {this.tried = false});

  final bool tried;
}

final class _HelperStep extends _Step {
  const _HelperStep(super.draft, {required this.tried});

  final bool tried;
}

/// Closing the edit sheet: done, removed, or "Not sure?" with the draft so
/// far.
sealed class _EditOutcome {
  const _EditOutcome();
}

final class _Done extends _EditOutcome {
  const _Done(this.row);

  final PortionRow row;
}

final class _Remove extends _EditOutcome {
  const _Remove();
}

final class _ToHelper extends _EditOutcome {
  const _ToHelper(this.draft, this.tried);

  final PortionRow draft;
  final bool tried;
}

/// The portion size sheet for [row], then "Not sure?" in its place and back
/// (one sheet at a time). [nameTaken] checks the name against the other
/// rows. Null when closed: the list stays as it was.
Future<PortionSheetResult?> runPortionSizeFlow(
  BuildContext context, {
  required PortionRow row,
  required bool Function(String name) nameTaken,
}) {
  final l10n = context.l10n;
  return runSheetFlow<_Step, PortionSheetResult>(
    context,
    initial: _EditStep(row),
    step: (step) async {
      switch (step) {
        case _EditStep(:final draft, :final tried):
          final outcome = await showWhileSameBusiness<_EditOutcome>(
            context,
            () => showUmoSheet<_EditOutcome>(
              context,
              // The edited name (Done since the last save, or typed before
              // "Not sure?"), else the saved one.
              title: row.isNew
                  ? l10n.portionNew
                  : (draft.name.trim().isNotEmpty
                        ? draft.name.trim()
                        : (row.original?.name ?? l10n.portionNew)),
              builder: (context, controller) => _PortionSheet(
                scrollController: controller,
                draft: draft,
                tried: tried,
                nameTaken: nameTaken,
              ),
            ),
          );
          return switch (outcome) {
            _Done(row: final done) => SheetStep.done(PortionApplied(done)),
            _Remove() => const SheetStep.done(PortionRemoved()),
            _ToHelper(:final draft, :final tried) => SheetStep.next(
              _HelperStep(draft, tried: tried),
            ),
            null => const SheetStep.done(),
          };
        case _HelperStep(:final draft, :final tried):
          if (!context.mounted) return const SheetStep.done();
          final size = await showWhileSameBusiness<int>(
            context,
            () => showPortionHelperSheet(context, portionName: draft.name),
          );
          return SheetStep.next(
            _EditStep(
              size == null
                  ? draft
                  : draft.copyWith(measure: PortionMeasure.fixed, sizeMl: size),
              tried: tried,
            ),
          );
      }
    },
  );
}

class _PortionSheet extends StatefulWidget {
  const _PortionSheet({
    required this.scrollController,
    required this.draft,
    required this.tried,
    required this.nameTaken,
  });

  final ScrollController scrollController;
  final PortionRow draft;
  final bool tried;
  final bool Function(String name) nameTaken;

  @override
  State<_PortionSheet> createState() => _PortionSheetState();
}

class _PortionSheetState extends State<_PortionSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.draft.name,
  );
  late final String _initialSize = _sizeText(widget.draft.sizeMl);
  late final TextEditingController _size = TextEditingController(
    text: _initialSize,
  );
  final _sizeFocus = FocusNode();
  late PortionMeasure _measure = widget.draft.measure;
  late int? _parts = widget.draft.shareParts;
  late bool _addToNew = widget.draft.addToNew;
  late bool _tried = widget.tried;

  static String _sizeText(num? ml) => ml == null ? '' : _ml.format(ml);

  PortionRow get _row => widget.draft;

  @override
  void initState() {
    super.initState();
    _name.addListener(_changed);
    _size.addListener(_changed);
  }

  @override
  void dispose() {
    _name.dispose();
    _size.dispose();
    _sizeFocus.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  /// The typed size; an untouched field keeps the saved value (which may
  /// carry decimals the field doesn't take).
  num? get _sizeMl {
    if (_size.text == _initialSize) return _row.sizeMl;
    return parseDigits(_size.text);
  }

  PortionRow get _draft => _row.copyWith(
    name: _name.text,
    measure: _measure,
    sizeMl: _sizeMl,
    clearSize: _sizeMl == null,
    shareParts: _parts,
    clearShare: _parts == null,
    addToNew: _addToNew,
  );

  String? _nameError(AppLocalizations l10n) {
    final name = _name.text.trim();
    if (name.isEmpty) return l10n.portionNameRequired;
    if (widget.nameTaken(name)) return l10n.portionNameTaken;
    return null;
  }

  String? _sizeError(AppLocalizations l10n) {
    if (_measure != PortionMeasure.fixed) return null;
    final size = _sizeMl;
    if (_row.linked > 0 && (size == null || size <= 0)) {
      return l10n.portionSizeNeeded;
    }
    if (_size.text.isNotEmpty && (size ?? 0) <= 0) {
      return l10n.portionSizeAboveZero;
    }
    return null;
  }

  String? _shareError(AppLocalizations l10n) =>
      _measure == PortionMeasure.share && _parts == null
      ? l10n.portionShareRequired
      : null;

  void _done() {
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final invalid =
        _nameError(l10n) != null ||
        (!_row.isWhole &&
            (_sizeError(l10n) != null || _shareError(l10n) != null));
    if (invalid) {
      unawaited(UmoHaptic.error.play());
      setState(() => _tried = true);
      return;
    }
    Navigator.of(context).pop<_EditOutcome>(_Done(_draft));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final nameError = _tried ? _nameError(l10n) : null;
    final sizeError = _tried ? _sizeError(l10n) : null;
    final shareError = _tried ? _shareError(l10n) : null;
    final whole = _row.isWhole;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            BigInputField(
              style: FieldStyle.solid,
              label: l10n.portionName,
              controller: _name,
              placeholder: l10n.portionNamePlaceholder,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              autofocus: _row.isNew && _row.unnamed,
              maxLength: 100,
              hasError: nameError != null,
            ),
            if (nameError != null) InlineError(nameError),
          ],
        ),
        if (whole)
          InventoryHelpLine(
            text: l10n.portionFullBottleHint,
            icon: Symbols.liquor_rounded,
          )
        else ...[
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.portionHowMeasured,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                FormSectionHeader(title: l10n.portionHowMeasured),
                SelectionCardGroup(
                  semanticLabel: l10n.portionHowMeasured,
                  children: [
                    for (final (m, label) in [
                      (PortionMeasure.fixed, l10n.portionFixedAmount),
                      (PortionMeasure.share, l10n.portionShare),
                    ])
                      SelectionCard(
                        title: label,
                        selected: _measure == m,
                        onTap: () => setState(() => _measure = m),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (_measure == PortionMeasure.fixed)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: BigInputField(
                        style: FieldStyle.solid,
                        label: l10n.portionSizeMl,
                        controller: _size,
                        focusNode: _sizeFocus,
                        placeholder: l10n.portionSizePlaceholder,
                        keyboardType: TextInputType.number,
                        inputFormatters: digitsOnlyFormatters(maxDigits: 5),
                        tabularFigures: true,
                        hasError: sizeError != null,
                      ),
                    ),
                    UmoTextButton(
                      label: l10n.portionNotSure,
                      fontSize: 15,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      onPressed: () =>
                          Navigator.of(context)
                              .pop<_EditOutcome>(_ToHelper(_draft, _tried)),
                    ),
                  ],
                ),
                if (sizeError != null) InlineError(sizeError),
              ],
            )
          else
            Semantics(
              container: true,
              explicitChildNodes: true,
              label: l10n.portionShareOfBottle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  FormSectionHeader(title: l10n.portionShareOfBottle),
                  OptionChipWrap(
                    children: [
                      for (final (parts, label) in [
                        (2, l10n.portionShareHalf),
                        (3, l10n.portionShareThird),
                        (4, l10n.portionShareQuarter),
                      ])
                        OptionChip(
                          label: label,
                          selected: _parts == parts,
                          onTap: () => setState(() => _parts = parts),
                        ),
                    ],
                  ),
                  if (shareError != null) InlineError(shareError),
                ],
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: UmoColors.surface,
              borderRadius: BorderRadius.circular(UmoRadius.card),
              border: Border.all(color: UmoColors.hairline),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(UmoRadius.card),
              child: SwitchRow(
                card: false,
                title: l10n.portionAddToNew,
                subtitle: l10n.portionAddToNewHint,
                value: _addToNew,
                onChanged: (v) => setState(() => _addToNew = v),
              ),
            ),
          ),
          if (_row.linked > 0)
            InventoryHelpLine(
              text: l10n.portionUsedByHint(_row.linked),
              icon: Symbols.link_rounded,
            ),
        ],
      ],
    );

    final footer = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        UmoButton(label: l10n.done, onPressed: _done),
        if (!whole)
          UmoDestructiveLink(
            label: l10n.portionRemove,
            icon: Symbols.delete_rounded,
            onPressed: () =>
                Navigator.of(context).pop<_EditOutcome>(const _Remove()),
          ),
      ],
    );

    return KeyboardBarHost.sheet(
      bars: {_sizeFocus: const KeyboardBar()},
      child: UmoSheetBody(
        controller: widget.scrollController,
        footer: footer,
        child: body,
      ),
    );
  }
}
