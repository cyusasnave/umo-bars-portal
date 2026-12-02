import 'dart:async' hide TimeoutException;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/widgets/controls/switch_row.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/text_area.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/home/application/out_of_stock.dart';
import 'package:umo_bars_portal/features/inventory/product_form/application/product_form_controller.dart';
import 'package:umo_bars_portal/features/inventory/product_form/data/product_form_requests.dart';
import 'package:umo_bars_portal/features/inventory/product_form/presentation/bottle_section.dart';
import 'package:umo_bars_portal/features/inventory/product_form/presentation/category_step.dart';
import 'package:umo_bars_portal/features/inventory/product_form/presentation/opening_prompt.dart';
import 'package:umo_bars_portal/features/inventory/product_form/presentation/portions_section.dart';
import 'package:umo_bars_portal/features/inventory/product_form/presentation/pricing_section.dart';
import 'package:umo_bars_portal/features/inventory/product_form/presentation/promotion_picker.dart';
import 'package:umo_bars_portal/features/inventory/product_form/presentation/promotion_section.dart';
import 'package:umo_bars_portal/features/inventory/product_form/presentation/variants_section.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/base_units.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/portion_sizes.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_selection.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_repository.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';

typedef _Notice = ({String? lead, String body});

/// New product (no [productId]) or Edit product, full screen over the tab
/// bar (Canvas 4 ProductForm). New starts with the category toggles alone;
/// the rest appears after the first pick. An opener may pass the name of
/// the screen it returns to as the route's `extra` (a String: "Inventory",
/// "Products", the product's name) for the back button's label.
class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({super.key, this.productId});

  /// The product to edit; null for New product.
  final String? productId;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  late final _form = ProductFormController(productId: widget.productId);
  final _errors = FormErrors<PfField>(PfField.values);
  final _scroll = ScrollController();

  bool _saving = false;

  /// Saved: the form only waits for the opening-stock sheet or closes.
  bool _done = false;
  bool _prefilled = false;

  /// Edit prefills only from a read the form started (critic: a cached
  /// details value would PUT a stale record).
  bool _reread = false;
  bool _sizesWatched = false;
  _Notice? _notice;

  bool get _isEdit => widget.productId != null;

  @override
  void initState() {
    super.initState();
    _form.addListener(_changed);
    final id = widget.productId;
    if (id == null) {
      _watchSizes();
    } else {
      var first = true;
      ref.listenManual<AsyncValue<Product>>(productDetailProvider(id), (
        _,
        next,
      ) {
        if (first) {
          first = false;
          if (next.hasValue || next.hasError) {
            // Kept by Product details: read it again before prefilling.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _reread = true;
              ref.invalidate(productDetailProvider(id));
            });
            return;
          }
          _reread = true;
        }
        if (!_reread || _prefilled || next.isLoading || next.hasError) return;
        final product = next.value;
        if (product == null) return;
        _prefilled = true;
        _form.prefill(product);
        if (product.kind == ProductKind.stockItem) _watchSizes();
      }, fireImmediately: true);
    }
  }

  /// The portion sizes load with the form (a new product, or an edited
  /// stock item) and feed the portion rows.
  void _watchSizes() {
    if (_sizesWatched) return;
    _sizesWatched = true;
    ref.listenManual<AsyncValue<List<PortionSize>>>(
      portionSizesProvider,
      (_, next) => _form.sizesChanged(
        next.value,
        failed: next.hasError && !next.isLoading,
      ),
      fireImmediately: true,
    );
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _form
      ..removeListener(_changed)
      ..dispose();
    _scroll.dispose();
    super.dispose();
  }

  String? _backLabel(AppLocalizations l10n) {
    Object? extra;
    try {
      extra = GoRouterState.of(context).extra;
    } catch (_) {}
    if (extra is String && extra.trim().isNotEmpty) return l10n.backTo(extra);
    if (!_isEdit) return l10n.productBackToProducts;
    final name = _form.loaded?.name;
    return name == null ? null : l10n.backTo(name);
  }

  // ---- Links over the form ----

  Future<void> _openCategories() async {
    FocusScope.of(context).unfocus();
    await context.push(Routes.formCategories(productId: widget.productId));
    if (!mounted) return;
    ref.invalidate(productFormCategoriesProvider);
    try {
      final list = await ref.read(productFormCategoriesProvider.future);
      final id = _form.categoryId;
      if (!mounted || id == null || list.any((c) => c.id == id)) return;
      setState(() => _form.categoryId = null);
    } catch (_) {}
  }

  Future<void> _openPortionSizes() async {
    FocusScope.of(context).unfocus();
    await context.push(Routes.formPortionSizes(productId: widget.productId));
    if (mounted) ref.invalidate(portionSizesProvider);
  }

  Future<void> _addItem() async {
    FocusScope.of(context).unfocus();
    final pick = await pickPromotionItem(context, exclude: _form.itemKeys);
    if (pick == null || !mounted) return;
    _form.addItem(pick);
  }

  // ---- Saving ----

  Future<void> _save() async {
    if (_saving || _done) return;
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final problems = _form.errors(l10n);
    setState(() {
      _errors.tried = true;
      _notice = null;
    });
    if (problems.isNotEmpty) return _errors.fail(context, problems);

    final kind = _form.kind!;
    final container = ProviderScope.containerOf(context, listen: false);
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final typedName = _form.name.text.trim();
    setState(() => _saving = true);

    String? unitId;
    if (kind == ProductKind.stockItem) {
      try {
        if (ref.read(baseUnitsProvider).hasError) {
          ref.invalidate(baseUnitsProvider);
        }
        final units = await ref.read(baseUnitsProvider.future);
        unitId = pickBaseUnit(units, shortName: _form.loaded?.productUnit)?.id;
      } catch (error) {
        if (mounted) _failed(error, sent: false);
        return;
      }
      if (!mounted) return;
      if (unitId == null) {
        unawaited(UmoHaptic.error.play());
        setState(() {
          _saving = false;
          _notice = (lead: l10n.setupSaveFailedLead, body: l10n.errorBody);
        });
        return;
      }
    }

    final prompt = _form.openingPrompt();
    // Any edit can change Home's bell: pricing (stock reset), for sale, a
    // removed variant. A new product has no stock yet and isn't listed.
    final stockReset = _isEdit;
    final body = _form.body(productUnitId: unitId);
    final repository = container.read(productFormRepositoryProvider);
    try {
      final editId = widget.productId;
      final id = editId == null
          ? await repository.create(kind, body)
          : await repository.update(editId, kind, body) ?? editId;
      // The answer is incomplete (critic 14): read the record again.
      Product? saved;
      if (id != null) {
        try {
          saved = await container.read(productRepositoryProvider).product(id);
        } catch (_) {}
      }
      _bump(container, stockMoved: stockReset);
      final name = saved?.name ?? typedName;
      if (!mounted) {
        // Closed while saving: confirm from the screen behind.
        if (rootNavigator.mounted) {
          showUmoToast(
            rootNavigator.context,
            prompt != null && id != null
                ? l10n.openingPromptLaterToast(name)
                : l10n.pfSavedToast(name),
          );
        }
        return;
      }
      await _afterSave(id, name, prompt);
    } catch (error) {
      if (!mounted) {
        // Closed while saving: a save whose answer was lost may have landed.
        if (isOfflineError(error)) _bump(container);
        if (rootNavigator.mounted) {
          showUmoToast(
            rootNavigator.context,
            _closedFailure(l10n, error),
            error: true,
          );
        }
        return;
      }
      _failed(error, sent: true);
    }
  }

  String _closedFailure(AppLocalizations l10n, Object error) {
    if (_mayHaveLanded(error)) return l10n.formUnknownOutcome;
    if (isOfflineError(error)) return l10n.formOfflineNotSaved;
    final message = error is ApiException ? error.message?.trim() : null;
    if (error is ServerException || message == null || message.isEmpty) {
      return l10n.errorBody;
    }
    return message;
  }

  void _bump(ProviderContainer container, {bool stockMoved = false}) {
    if (mounted) {
      ref.inventoryChanged({InventoryTopic.products}, stockMoved: stockMoved);
    } else {
      container
          .read(inventoryChangedProvider(InventoryTopic.products).notifier)
          .bump();
      if (stockMoved && container.exists(outOfStockProvider)) {
        container.invalidate(outOfStockProvider);
      }
    }
  }

  /// The opener's `extra` (its name for the back label), passed on to
  /// Opening stock, which returns to the same screen.
  Object? _openerExtra() {
    try {
      return GoRouterState.of(context).extra;
    } catch (_) {
      return null;
    }
  }

  Future<void> _afterSave(
    String? id,
    String name,
    OpeningPromptKind? prompt,
  ) async {
    final l10n = context.l10n;
    setState(() {
      _saving = false;
      _done = true;
    });
    if (prompt != null && id != null) {
      final choice = await showOpeningPrompt(context, kind: prompt, name: name);
      await umoSheetsClosed();
      if (!mounted) return;
      if (choice == OpeningPromptChoice.setNow) {
        // Pop first so the opener's push completes (pushReplacement never
        // completes it), then open Opening stock over the opener.
        final extra = _openerExtra();
        final router = GoRouter.of(context)..pop();
        unawaited(
          router.push(
            Routes.openingStock(id),
            extra: extra is String ? extra : null,
          ),
        );
        return;
      }
      showUmoToast(context, l10n.openingPromptLaterToast(name));
    } else {
      showUmoToast(context, l10n.pfSavedToast(name));
    }
    context.pop();
  }

  /// A create that went out but got no answer may have been saved (critic
  /// 52); one that never left (no connection) was not.
  bool _outcomeUnknown(Object error) => !_isEdit && _mayHaveLanded(error);

  bool _mayHaveLanded(Object error) {
    if (error is! TimeoutException) return false;
    final cause = error.cause;
    return !(cause is DioException &&
        cause.type == DioExceptionType.connectionTimeout);
  }

  void _failed(Object error, {required bool sent}) {
    final l10n = context.l10n;
    unawaited(UmoHaptic.error.play());
    final lead = l10n.setupSaveFailedLead;
    _Notice? notice;
    var refresh = false;
    var weight = false;
    String? itemsError;
    if (sent && _outcomeUnknown(error)) {
      notice = (lead: null, body: l10n.formUnknownOutcome);
      refresh = true;
    } else if (isOfflineError(error)) {
      notice = (lead: lead, body: l10n.setupSaveFailedBody);
    } else {
      final message = error is ApiException ? error.message?.trim() : null;
      if (message != null &&
          message.toLowerCase().contains('must weigh less')) {
        weight = true;
      } else if (message != null &&
          _form.kind == ProductKind.promotion &&
          message.toLowerCase().contains('unit price must be greater than 0')) {
        itemsError = message;
      } else if (error is NotFoundException && _isEdit) {
        notice = (lead: lead, body: l10n.productNotFound);
      } else if (error is ServerException ||
          message == null ||
          message.isEmpty) {
        notice = (lead: lead, body: l10n.errorBody);
      } else {
        notice = (lead: lead, body: message);
      }
    }
    setState(() {
      _saving = false;
      _notice = notice;
      if (weight) _form.serverWeightError = true;
      if (itemsError != null) _form.serverItemsError = itemsError;
    });
    if (refresh) _bump(ProviderScope.containerOf(context, listen: false));
    if (weight || itemsError != null) {
      _errors.fail(context, _form.errors(l10n));
    }
  }

  // ---- Building ----

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = _form.kind;
    final categories = ref.watch(productFormCategoriesProvider);
    final units = kind == null || kind == ProductKind.stockItem
        ? ref.watch(baseUnitsProvider)
        : null;
    final comboItems = kind == ProductKind.promotion
        ? ref.watch(comboItemsProvider)
        : null;
    final id = widget.productId;
    final detail = id == null ? null : ref.watch(productDetailProvider(id));
    final ready = !_isEdit || _prefilled;
    final problems = _form.errors(l10n);

    final List<Widget> children;
    if (!ready) {
      children = [_editPlaceholder(l10n, detail!, id!)];
    } else {
      children = [
        if (_isEdit)
          ProductTypeCard(form: _form)
        else
          CategorySection(
            form: _form,
            categories: categories,
            errors: _errors,
            onManage: _openCategories,
            onRetry: () => ref.invalidate(productFormCategoriesProvider),
          ),
        FormReveal(
          visible: _form.showRest,
          child: _rest(l10n, problems, categories, units, comboItems),
        ),
      ];
    }

    return FullScreenFormScaffold(
      title: _isEdit ? l10n.productFormEditTitle : l10n.productFormNewTitle,
      backLabel: _backLabel(l10n),
      controller: _scroll,
      dirty: !_done && _form.dirty,
      saving: _saving,
      bottomBar: ready && _form.showRest ? _bottomBar(l10n) : null,
      children: children,
    );
  }

  Widget _editPlaceholder(
    AppLocalizations l10n,
    AsyncValue<Product> detail,
    String id,
  ) {
    if (_reread && detail.hasError && !detail.isLoading) {
      return switch (productIssueOf(detail.error)) {
        RecordIssue.notFound => StateCard(
          icon: Symbols.inventory_2_rounded,
          title: l10n.productNotFound,
          liveRegion: true,
        ),
        RecordIssue.leave => const SizedBox.shrink(),
        _ => ErrorStateView(
          error: detail.error!,
          onRetry: () => ref.invalidate(productDetailProvider(id)),
        ),
      };
    }
    return Semantics(
      label: l10n.pfLoadingA11y,
      child: const ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 24,
          children: [
            Skeleton(height: 60, radius: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Skeleton(height: 56, radius: 16),
                Skeleton(height: 56, radius: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _rest(
    AppLocalizations l10n,
    Map<PfField, String> problems,
    AsyncValue<List<InventoryCategory>> categories,
    AsyncValue<List<ProductUnit>>? units,
    AsyncValue<List<Product>>? comboItems,
  ) {
    final kind = _form.kind;
    final promotion = kind == ProductKind.promotion;
    final pricing = _form.pricing;
    final portion = _form.isPortionPricing;
    const gap = 24.0;

    Widget section(bool visible, Widget child) =>
        FormReveal(visible: visible, gapBefore: gap, child: child);

    final nameError = problems[PfField.name];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeyedSubtree(
          key: _errors.fieldKey(PfField.name),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              BigInputField(
                style: FieldStyle.solid,
                label: l10n.pfName,
                placeholder: l10n.pfNamePlaceholder,
                controller: _form.name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                hasError: _errors.tried && nameError != null,
              ),
              ?_errors.shown(PfField.name, nameError),
            ],
          ),
        ),
        section(
          promotion || _isEdit,
          CategoryChipsSection(
            form: _form,
            categories: categories,
            errors: _errors,
            onRetry: () => ref.invalidate(productFormCategoriesProvider),
          ),
        ),
        section(!promotion, PricingSection(form: _form, errors: _errors)),
        // One price field for fixed and promotion pricing: its error key
        // must never be mounted twice while a section fades.
        section(
          promotion || pricing == ProductPricing.fixed,
          PriceField(form: _form, errors: _errors, problems: problems),
        ),
        section(
          !promotion && pricing == ProductPricing.variable,
          VariantsSection(form: _form, errors: _errors, problems: problems),
        ),
        section(
          portion,
          BottleSizeSection(form: _form, errors: _errors, problems: problems),
        ),
        section(
          portion,
          PortionsSection(
            form: _form,
            errors: _errors,
            problems: problems,
            onPortionSizes: _openPortionSizes,
            onRetrySizes: () => ref.invalidate(portionSizesProvider),
          ),
        ),
        section(
          portion,
          BottleWeightSection(form: _form, errors: _errors, problems: problems),
        ),
        section(
          promotion,
          PromotionItemsSection(
            form: _form,
            errors: _errors,
            problems: problems,
            comboItems: comboItems ?? const AsyncLoading(),
            onAdd: _addItem,
            onRetry: () => ref.invalidate(comboItemsProvider),
          ),
        ),
        const SizedBox(height: gap),
        SwitchRow(
          title: l10n.pfAvailableForSale,
          value: _form.forSale,
          onChanged: _form.setForSale,
        ),
        const SizedBox(height: gap),
        UmoTextArea(
          label: l10n.pfDescriptionOptional,
          placeholder: l10n.pfDescriptionPlaceholder,
          controller: _form.description,
        ),
        if (kind == ProductKind.stockItem &&
            units != null &&
            units.hasError &&
            !units.isLoading) ...[
          const SizedBox(height: gap),
          InlineRetry(
            message: l10n.errorTitle,
            retryLabel: l10n.tryAgain,
            onRetry: () => ref.invalidate(baseUnitsProvider),
          ),
        ],
      ],
    );
  }

  Widget _bottomBar(AppLocalizations l10n) {
    final notice = _notice;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (notice != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InlineErrorReveal(
              key: ValueKey(notice),
              child: InlineNotice(lead: notice.lead, body: notice.body),
            ),
          ),
        UmoButton(
          label: _isEdit ? l10n.saveChanges : l10n.pfSave,
          loading: _saving,
          onPressed: _save,
        ),
      ],
    );
  }
}
