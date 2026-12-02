import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/application/opening_stock_controller.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/presentation/opening_stock_parts.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/open_bottle_counter.dart';

/// The most open bottles one opening stock takes (the server's limit).
const _maxOpen = 50;

/// Opening stock for one product (Canvas 4), full screen over the tab bar:
/// the product card, then by pricing the sealed and open bottles, one
/// opening quantity, or every variant still without opening stock, each
/// with its cost; "Set opening stock" in the sticky bar. Once set, the done
/// card replaces the form in place.
class OpeningStockScreen extends ConsumerWidget {
  const OpeningStockScreen({super.key, required this.productId});

  /// The product (loaded again each time).
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final backLabel = _backLabel(context, l10n);
    final product = ref.watch(openingStockProductProvider(productId));
    switch (product) {
      // A loaded form stays up through a later refresh, even a failed one.
      case AsyncValue(:final value?, hasValue: true):
        return _OpeningStockForm(
          key: ValueKey(value.id),
          product: value,
          backLabel: backLabel,
        );
      case AsyncError(:final error):
        return FullScreenFormScaffold(
          title: l10n.openingTitle,
          subtitle: l10n.openingSubtitle,
          backLabel: backLabel,
          spacing: 22,
          children: [
            if (error is NotFoundException)
              StateCard(
                variant: StateCardVariant.compact,
                liveRegion: true,
                icon: Symbols.inventory_2_rounded,
                title: l10n.productNotFound,
              )
            else
              ErrorStateView(
                error: error,
                onRetry: () =>
                    ref.invalidate(openingStockProductProvider(productId)),
              ),
          ],
        );
      default:
        return FullScreenFormScaffold(
          title: l10n.openingTitle,
          subtitle: l10n.openingSubtitle,
          backLabel: backLabel,
          spacing: 22,
          children: const [OpeningProductSkeleton()],
        );
    }
  }
}

/// "Back to {name}" when opened from a product's details (its name as the
/// route's extra), otherwise "Back to Products".
String _backLabel(BuildContext context, AppLocalizations l10n) {
  Object? extra;
  try {
    extra = GoRouterState.of(context).extra;
  } catch (_) {}
  if (extra is String && extra.trim().isNotEmpty) return l10n.backTo(extra);
  return l10n.productBackToProducts;
}

enum _Field { quantity, open, cost }

class _OpenLine {
  _OpenLine(this.key, this.value);

  final int key;
  OpenBottle value;
}

typedef _Notice = ({String? lead, String body});

class _OpeningStockForm extends ConsumerStatefulWidget {
  const _OpeningStockForm({
    super.key,
    required this.product,
    required this.backLabel,
  });

  final Product product;
  final String backLabel;

  @override
  ConsumerState<_OpeningStockForm> createState() => _OpeningStockFormState();
}

class _OpeningStockFormState extends ConsumerState<_OpeningStockForm> {
  final _scroll = ScrollController();
  final _errors = FormErrors<Object>(const []);

  late final OpeningStockPhase _phase = openingStockPhaseOf(widget.product);
  late final List<ProductVariant> _variants = variantsWithoutOpening(
    widget.product,
  );

  /// Fixed and portion products: one cost; variable: one per variant.
  late final OpeningCostFields _main = OpeningCostFields();
  late final TextEditingController _quantity = TextEditingController();
  late final Map<String, OpeningCostFields> _variantFields = {
    for (final v in _variants) v.id: OpeningCostFields(withQuantity: true),
  };

  int _sealed = 0;
  final List<_OpenLine> _open = [];
  int _nextKey = 0;
  int? _justAdded;

  bool _saving = false;
  bool _done = false;
  bool _alreadySet = false;
  _Notice? _notice;

  /// Server refusals naming one open bottle, by its line key.
  final Map<int, String> _bottleErrors = {};

  Product get _product => widget.product;

  @override
  void initState() {
    super.initState();
    _main.addListener(_edited);
    _quantity.addListener(_edited);
    for (final f in _variantFields.values) {
      f.addListener(_edited);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _main.dispose();
    _quantity.dispose();
    for (final f in _variantFields.values) {
      f.dispose();
    }
    super.dispose();
  }

  void _edited() {
    if (!mounted) return;
    setState(() => _notice = null);
  }

  bool get _dirty =>
      !_done &&
      !_alreadySet &&
      _phase == OpeningStockPhase.form &&
      (_sealed > 0 ||
          _open.isNotEmpty ||
          _main.typed ||
          _quantity.text.isNotEmpty ||
          _variantFields.values.any((f) => f.typed));

  num? get _fixedQuantity => parseQuantity(_quantity.text);

  bool get _valid => switch (_product.pricing) {
    ProductPricing.portion =>
      _bottleErrors.isEmpty &&
          openBottlesValid(_product, _open.map((l) => l.value)) &&
          _main.cost.isValid,
    ProductPricing.fixed => (_fixedQuantity ?? -1) >= 0 && _main.cost.isValid,
    ProductPricing.variable =>
      _variantFields.isNotEmpty &&
          _variantFields.values.every((f) => f.isValid),
  };

  OpeningStockEntry _entry() => switch (_product.pricing) {
    ProductPricing.portion => PortionOpening(
      sealed: _sealed,
      open: [for (final l in _open) l.value],
      cost: _main.cost,
    ),
    ProductPricing.fixed => FixedOpening(
      quantity: _fixedQuantity!,
      cost: _main.cost,
    ),
    ProductPricing.variable => VariantsOpening(
      firstTime: firstVariantsOpening(_product),
      variants: [
        for (final v in _variants)
          (
            variantId: v.id,
            quantity: _variantFields[v.id]!.quantityValue!,
            cost: _variantFields[v.id]!.cost,
          ),
      ],
    ),
  };

  /// What still blocks saving, top to bottom, for the first failed press.
  Map<Object, String> _problems(AppLocalizations l10n) {
    final problems = <Object, String>{};
    switch (_product.pricing) {
      case ProductPricing.portion:
        for (final l in _open) {
          if (!readOpenBottle(_product, l.value).isValid ||
              _bottleErrors.containsKey(l.key)) {
            problems[(_Field.open, l.key)] = l10n.fillOrRemove;
          }
        }
        if (!_main.cost.isValid) problems[_Field.cost] = l10n.openingCostHelp;
      case ProductPricing.fixed:
        if ((_fixedQuantity ?? -1) < 0) {
          problems[_Field.quantity] = l10n.openingQuantityRequired;
        }
        if (!_main.cost.isValid) problems[_Field.cost] = l10n.openingCostHelp;
      case ProductPricing.variable:
        for (final v in _variants) {
          final f = _variantFields[v.id]!;
          if ((f.quantityValue ?? -1) < 0) {
            problems[(_Field.quantity, v.id)] = l10n.openingEveryVariant;
          } else if (!f.cost.isValid) {
            // One key per variant: its section scrolls into view.
            problems[(_Field.quantity, v.id)] = l10n.openingCostHelp;
          }
        }
    }
    return problems;
  }

  void _showProblems() {
    FocusScope.of(context).unfocus();
    setState(() => _errors.tried = true);
    _errors.fail(context, _problems(context.l10n));
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_valid) return _showProblems();
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final container = ProviderScope.containerOf(context, listen: false);
    final product = _product;
    setState(() {
      _saving = true;
      _notice = null;
    });
    try {
      await submitOpeningStock(container, product, _entry());
      if (!mounted) return;
      unawaited(UmoHaptic.success.play());
      setState(() {
        _saving = false;
        _done = true;
      });
      showUmoToast(context, l10n.openingSetToast(product.name));
      _toTop();
    } catch (error) {
      final failure = openingFailureOf(error);
      // It may have gone through: refresh the list behind the form, which
      // stays as typed (a retry then lands on the already-set card).
      if (failure is OpeningUnknownOutcome) openingStockChanged(container);
      if (!mounted) return;
      unawaited(UmoHaptic.error.play());
      _failed(failure, l10n);
    }
  }

  void _failed(OpeningStockFailure failure, AppLocalizations l10n) {
    setState(() {
      _saving = false;
      switch (failure) {
        case OpeningAlreadySet():
          _alreadySet = true;
          _toTop();
        case OpeningBottleRefused(:final index, :final message):
          if (index >= 0 && index < _open.length) {
            _bottleErrors[_open[index].key] = message;
          } else {
            _notice = (lead: null, body: l10n.formNothingSaved(message));
          }
        case OpeningOffline():
          _notice = (
            lead: l10n.setupSaveFailedLead,
            body: l10n.setupSaveFailedBody,
          );
        case OpeningUnknownOutcome():
          _notice = (lead: null, body: l10n.formUnknownOutcome);
        case OpeningRefused(:final message):
          _notice = (
            lead: null,
            body: message == null
                ? l10n.formCouldntSave
                : l10n.formNothingSaved(message),
          );
      }
    });
  }

  void _toTop() {
    if (!_scroll.hasClients) return;
    final reduced = UmoMotion.reduced(context);
    if (reduced) {
      _scroll.jumpTo(0);
    } else {
      unawaited(
        _scroll.animateTo(0, duration: UmoMotion.push, curve: UmoMotion.ease),
      );
    }
  }

  void _close() => unawaited(Navigator.of(context).maybePop());

  void _addOpen() {
    if (_open.length >= _maxOpen) return;
    setState(() {
      final key = _nextKey++;
      _open.add(_OpenLine(key, OpenBottle.start(_product)));
      _justAdded = key;
      _notice = null;
    });
  }

  void _removeOpen(int key) {
    setState(() {
      _open.removeWhere((l) => l.key == key);
      // "Open 2" becomes "Open 1": the server's numbers no longer match.
      _bottleErrors.clear();
      _notice = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final finished = _done || _alreadySet || _phase != OpeningStockPhase.form;
    final showForm = !finished;

    final children = <Widget>[
      OpeningProductCard(product: _product),
      if (_phase == OpeningStockPhase.notStockItem)
        StateCard(
          variant: StateCardVariant.compact,
          icon: Symbols.info_rounded,
          title: l10n.openingOnlyStockItems,
        )
      else if (finished)
        OpeningDoneCard(
          title: _done ? l10n.openingDoneTitle : l10n.openingAlreadyTitle,
          onBack: _close,
        ),
      if (showForm) ..._form(l10n),
    ];

    Widget? bar;
    if (showForm) {
      final notice = _notice;
      final valid = _valid;
      final button = UmoButton(
        label: l10n.productSetOpening,
        loading: _saving,
        loadingLabel: l10n.saving,
        onPressed: valid ? _save : null,
      );
      bar = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (notice != null)
            InlineErrorReveal(
              key: ValueKey(notice),
              child: InlineNotice(lead: notice.lead, body: notice.body),
            ),
          if (valid || _saving)
            button
          else
            // Looks off, as drawn, yet stays a button that says why and
            // points to what is missing.
            Semantics(
              button: true,
              enabled: false,
              label: l10n.productSetOpening,
              hint: l10n.openingCtaHint,
              onTap: _showProblems,
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _showProblems,
                child: button,
              ),
            ),
        ],
      );
    }

    return FullScreenFormScaffold(
      title: l10n.openingTitle,
      subtitle: l10n.openingSubtitle,
      backLabel: widget.backLabel,
      spacing: 22,
      dirty: _dirty,
      saving: _saving,
      controller: _scroll,
      bottomBar: bar,
      children: children,
    );
  }

  List<Widget> _form(AppLocalizations l10n) {
    final p = _product;
    final unit = p.unit;
    final tried = _errors.tried;
    final problems = tried ? _problems(l10n) : const <Object, String>{};

    switch (p.pricing) {
      case ProductPricing.portion:
        return [
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.openingTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                UmoCard(
                  padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: SealedBottlesRow(
                      unit: unit,
                      value: _sealed,
                      subtitle: l10n.openingFullSealedHint,
                      onChanged: (v) => setState(() {
                        _sealed = v;
                        _notice = null;
                      }),
                    ),
                  ),
                ),
                FormSectionHeader(
                  title: l10n.openingOpenUnit(unit),
                  subtitle: l10n.openingOpenHint,
                ),
                if (!p.canCountByWeight)
                  InventoryHelpLine(
                    text: l10n.openingNoFullWeight,
                    icon: Symbols.info_rounded,
                  ),
                LineList<_OpenLine>(
                  items: List.of(_open),
                  keyOf: (l) => l.key,
                  gap: 12,
                  itemBuilder: (context, line, index) => KeyedSubtree(
                    key: _errors.fieldKey((_Field.open, line.key)),
                    child: OpenBottleEditor(
                      product: p,
                      index: index + 1,
                      value: line.value,
                      autofocus: line.key == _justAdded,
                      showErrors: tried,
                      errorText: _bottleErrors[line.key],
                      onChanged: (value) => setState(() {
                        line.value = value;
                        _bottleErrors.remove(line.key);
                        _notice = null;
                      }),
                      onRemove: () => _removeOpen(line.key),
                    ),
                  ),
                ),
                if (_open.length < _maxOpen)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: UmoTextButton(
                      label: _open.isEmpty
                          ? l10n.addOpenUnit(unit)
                          : l10n.addAnotherOpenUnit(unit),
                      icon: Symbols.add_rounded,
                      fontSize: 15,
                      padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 8, 0),
                      onPressed: _addOpen,
                    ),
                  ),
                OpeningCountedCard(
                  product: p,
                  sealed: _sealed,
                  open: [for (final l in _open) l.value],
                ),
              ],
            ),
          ),
          KeyedSubtree(
            key: _errors.fieldKey(_Field.cost),
            child: OpeningCostSection(
              title: l10n.openingCostInfo,
              subtitle: l10n.openingCostHintBottle,
              fields: _main,
              unit: unit,
              showErrors: problems.containsKey(_Field.cost),
            ),
          ),
        ];
      case ProductPricing.fixed:
        return [
          KeyedSubtree(
            key: _errors.fieldKey(_Field.quantity),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                OpeningQuantityField(
                  unit: unit,
                  controller: _quantity,
                  hasError: problems.containsKey(_Field.quantity),
                ),
                ?_errors.shown(_Field.quantity, problems[_Field.quantity]),
              ],
            ),
          ),
          KeyedSubtree(
            key: _errors.fieldKey(_Field.cost),
            child: OpeningCostSection(
              title: l10n.openingCostInfo,
              subtitle: l10n.openingCostHint,
              fields: _main,
              unit: unit,
              showErrors: problems.containsKey(_Field.cost),
            ),
          ),
        ];
      case ProductPricing.variable:
        return [
          FormSectionHeader(
            title: l10n.openingVariantsWithout,
            subtitle: l10n.openingVariantsHint,
          ),
          for (final v in _variants)
            KeyedSubtree(
              key: _errors.fieldKey((_Field.quantity, v.id)),
              child: OpeningCostSection(
                title: v.name,
                fields: _variantFields[v.id]!,
                unit: unit,
                showErrors: problems.containsKey((_Field.quantity, v.id)),
                quantityError: (_variantFields[v.id]!.quantityValue ?? -1) < 0
                    ? _errors.shown((
                        _Field.quantity,
                        v.id,
                      ), problems[(_Field.quantity, v.id)])
                    : null,
              ),
            ),
        ];
    }
  }
}
