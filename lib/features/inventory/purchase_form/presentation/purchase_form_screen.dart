import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/attachments.dart';
import 'package:umo_bars_portal/core/widgets/barcode_scanner.dart';
import 'package:umo_bars_portal/core/widgets/fields/picker_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/text_area.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/purchase_form/application/purchase_form_controller.dart';
import 'package:umo_bars_portal/features/inventory/purchase_form/presentation/draft_notice.dart';
import 'package:umo_bars_portal/features/inventory/purchase_form/presentation/purchase_form_states.dart';
import 'package:umo_bars_portal/features/inventory/purchase_form/presentation/purchase_line_card.dart';
import 'package:umo_bars_portal/features/inventory/purchase_form/presentation/purchase_pickers.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/draft_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_selection.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/purchase_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/product_selection_picker.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/variant_sheet.dart';

/// New, Complete (a pending draft) or Edit purchase (Canvas 4 PurchaseForm),
/// full screen over the tab bar.
///
/// Saving closes the form back to whatever opened it, with "Purchase
/// created / completed / updated successfully." The route's `push` then
/// completes with the saved purchase's id (a String; null when the answer
/// carried none), so Purchases can glow its new row.
class PurchaseFormScreen extends ConsumerStatefulWidget {
  const PurchaseFormScreen({
    super.key,
    this.purchaseId,
    this.draftId,
    this.productId,
    this.productVariantId,
  });

  /// Edit purchase: the voucher id.
  final String? purchaseId;

  /// Complete purchase: the pending draft's id (`?draftId=`).
  final String? draftId;

  /// New purchase for one product (`?productId=`), e.g. from Home.
  final String? productId;

  /// With [productId]: that variant (`?productVariantId=`).
  final String? productVariantId;

  @override
  ConsumerState<PurchaseFormScreen> createState() => _PurchaseFormScreenState();
}

typedef _AmountField = ({int line});

class _PurchaseFormScreenState extends ConsumerState<PurchaseFormScreen> {
  late final _args = PurchaseFormArgs(
    purchaseId: widget.purchaseId,
    draftId: widget.draftId,
    productId: widget.productId,
    productVariantId: widget.productVariantId,
    opening: Object(),
  );
  final _narration = TextEditingController();
  final _errors = FormErrors<Object>(PurchaseFormField.values);
  bool _narrationFilled = false;
  bool _variantPicked = false;
  String? _opener;

  PurchaseFormController get _form =>
      ref.read(purchaseFormProvider(_args).notifier);

  @override
  void initState() {
    super.initState();
    ref.listenManual(purchaseFormProvider(_args), (_, next) {
      final value = next.value;
      if (_narrationFilled || value == null || next.hasError) return;
      _narrationFilled = true;
      _narration.text = value.narration;
    }, fireImmediately: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _opener ??= _openerLocation(context) ?? '';
  }

  @override
  void dispose() {
    _narration.dispose();
    super.dispose();
  }

  _AmountField _amountField(int line) => (line: line);

  String _title(BuildContext context) {
    final l10n = context.l10n;
    return switch (_args.mode) {
      PurchaseFormMode.create => l10n.titleNewPurchase,
      PurchaseFormMode.complete => l10n.purchaseFormCompleteTitle,
      PurchaseFormMode.edit => l10n.purchaseFormEditTitle,
    };
  }

  String _backLabel(BuildContext context) => _opener == Routes.purchases
      ? context.l10n.purchaseBackToPurchases
      : context.l10n.close;

  Map<Object, String> _messages(PurchaseFormState s) {
    final l10n = context.l10n;
    return {
      if (s.supplier == null) PurchaseFormField.supplier: l10n.supplierRequired,
      if (s.account == null)
        PurchaseFormField.account: l10n.accountRequired
      else
        PurchaseFormField.account: ?s.accountRefusal,
      if (s.lines.isEmpty) PurchaseFormField.lines: l10n.atLeastOneItem,
      for (final id in s.blankAmounts)
        _amountField(id): l10n.amountPaidRequired,
    };
  }

  void _close() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
  }

  void _toast(String message, {bool error = false}) {
    if (!mounted) return;
    showUmoToast(context, message, error: error);
  }

  /// Brings the line card into view (a scan of a product already on it, or
  /// a line just added).
  void _reveal(int line) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _errors.fieldKey(_amountField(line)).currentContext;
      if (target == null || !target.mounted) return;
      Scrollable.ensureVisible(
        target,
        alignment: 0.5,
        duration: UmoMotion.reduced(target) ? Duration.zero : UmoMotion.push,
        curve: UmoMotion.ease,
      );
    });
  }

  void _add(SelectedProduct pick, {required bool scanned}) {
    final existing = _form.addProduct(pick);
    if (existing != null) {
      if (scanned) {
        final s = ref.read(purchaseFormProvider(_args)).value;
        final line = s?.lines.where((l) => l.id == existing).firstOrNull;
        _toast(
          context.l10n.scanAlreadyOnPurchase(
            line == null
                ? pick.label(context.l10n)
                : purchaseLineName(context.l10n, line),
          ),
          error: true,
        );
      }
      _reveal(existing);
      return;
    }
    final lines = ref.read(purchaseFormProvider(_args)).value?.lines;
    if (lines != null && lines.isNotEmpty) _reveal(lines.last.id);
  }

  Future<void> _pickDate(PurchaseFormState s, DateTime today) async {
    final picked = await showVoucherDateSheet(
      context,
      date: s.date ?? today,
      today: today,
    );
    if (picked != null && mounted) _form.setDate(picked);
  }

  Future<void> _pickSupplier(PurchaseFormState s, bool canCreate) async {
    final picked = await showSupplierPicker(
      context,
      selected: s.supplier,
      canCreate: canCreate,
    );
    if (picked != null && mounted) _form.setSupplier(picked);
  }

  Future<void> _pickAccount(PurchaseFormState s) async {
    final picked = await showAccountPicker(context, selected: s.account);
    if (picked != null && mounted) _form.setAccount(picked);
  }

  Future<void> _pickProduct(PurchaseFormState s) async {
    final picked = await showProductSelectionPicker(
      context,
      purpose: ProductPickerPurpose.purchase,
      exclude: s.lineKeys,
    );
    if (picked != null && mounted) _add(picked, scanned: false);
  }

  Future<void> _scan(PurchaseFormState s) async {
    final l10n = context.l10n;
    final picked = await pickProductByScan(
      context,
      scan: () => showBarcodeScanner(context, title: l10n.scannerTitle),
      exclude: s.lineKeys,
    );
    if (picked != null && mounted) _add(picked, scanned: true);
  }

  Future<void> _save(PurchaseFormState s, DateTime today) async {
    if (s.saving) return;
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    setState(() => _errors.tried = true);
    final invalid = _messages(s)
      ..remove(PurchaseFormField.account)
      ..addAll({
        if (s.account == null) PurchaseFormField.account: l10n.accountRequired,
      });
    if (invalid.isNotEmpty) {
      _errors.fail(context, invalid);
      return;
    }

    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final route = ModalRoute.of(context);
    final mode = _args.mode;
    final outcome = await _form.save(today: today);
    if (outcome is PurchaseNotSent) return;

    // The form may have been closed while saving: speak from the app. 104 pt
    // either way: above the form's sticky bar, or above the tab bar.
    final open = mounted && (route?.isActive ?? false);
    final speaker = open ? context : rootNavigator.context;
    void toast(String message, {bool error = false}) {
      if (!speaker.mounted) return;
      showUmoToast(speaker, message, error: error);
    }

    switch (outcome) {
      case PurchaseSaved(:final id):
        unawaited(UmoHaptic.success.play());
        final message = switch (mode) {
          PurchaseFormMode.create => l10n.purchaseCreatedToast,
          PurchaseFormMode.complete => l10n.purchaseCompletedToast,
          PurchaseFormMode.edit => l10n.purchaseUpdatedToast,
        };
        if (open && route != null) {
          final navigator = route.navigator!;
          navigator.popUntil((r) => r == route);
          navigator.pop<String>(id);
        }
        if (rootNavigator.mounted) {
          showUmoToast(rootNavigator.context, message);
        }
      case PurchaseBalanceRefused(:final message):
        if (mounted && open) {
          setState(() {});
          _errors.fail(context, {PurchaseFormField.account: message});
        } else {
          toast(message, error: true);
        }
      case PurchaseUploadFailed():
        unawaited(UmoHaptic.error.play());
        toast(l10n.attachUploadFailedNotice, error: true);
      case PurchaseRefused(:final message):
        unawaited(UmoHaptic.error.play());
        toast(message ?? l10n.errorBody, error: true);
      case PurchaseUnknownOutcome():
        unawaited(UmoHaptic.error.play());
        toast(l10n.formUnknownOutcome, error: true);
      case PurchaseOffline():
        unawaited(UmoHaptic.error.play());
        toast(l10n.formOfflineNotSaved, error: true);
      case PurchaseNotSent():
        return;
    }
  }

  /// `purchaseNewFor` on a variable product: its variant picker, once.
  Future<void> _pickVariant(Product product) async {
    await umoSheetsClosed();
    if (!mounted) return;
    final picked = await showVariantSheet(
      context,
      product: product,
      purpose: ProductPickerPurpose.purchase,
      exclude: ref.read(purchaseFormProvider(_args)).value?.lineKeys ?? {},
    );
    if (picked != null && mounted) _add(picked, scanned: false);
  }

  void _onFormChanged(
    AsyncValue<PurchaseFormState>? previous,
    AsyncValue<PurchaseFormState> next,
  ) {
    if (next.isLoading) return;
    if (next.hasError) {
      final issue = switch (_args.mode) {
        PurchaseFormMode.complete => draftIssueOf(next.error),
        PurchaseFormMode.edit => purchaseIssueOf(next.error),
        PurchaseFormMode.create => null,
      };
      // Gone: the list behind the form drops its stale row.
      if (issue == RecordIssue.notFound) {
        ref.inventoryChanged({
          _args.mode == PurchaseFormMode.complete
              ? InventoryTopic.drafts
              : InventoryTopic.purchases,
        });
      }
      return;
    }
    final value = next.value;
    if (value == null) return;
    if (value.completed != null && previous?.value?.completed == null) {
      ref.inventoryChanged({InventoryTopic.drafts, InventoryTopic.purchases});
    }
    if (value.variantPickFor case final product? when !_variantPicked) {
      _variantPicked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _form.clearVariantPick();
        unawaited(_pickVariant(product));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(purchaseFormProvider(_args), _onFormChanged);
    final async = ref.watch(purchaseFormProvider(_args));
    final today = ref.watch(businessDateProvider);
    final value = async.value;
    final title = _title(context);
    final backLabel = _backLabel(context);

    if (value == null || async.hasError || today == null) {
      final failed = async.hasError && !async.isLoading;
      return FullScreenFormScaffold(
        title: title,
        backLabel: backLabel,
        spacing: 20,
        children: [
          if (failed)
            PurchaseFormFailure(
              mode: _args.mode,
              error: async.error!,
              onRetry: _form.retry,
              onClose: _close,
            )
          else
            const PurchaseFormSkeleton(),
        ],
      );
    }

    if (value.completed case final completed?) {
      return FullScreenFormScaffold(
        title: title,
        backLabel: backLabel,
        spacing: 20,
        children: [
          CompletedDraftView(
            voucherNo: completed.voucherNo,
            voucherId: completed.voucherId,
          ),
        ],
      );
    }
    return _buildForm(context, value, today, title, backLabel);
  }

  Widget _buildForm(
    BuildContext context,
    PurchaseFormState s,
    DateTime today,
    String title,
    String backLabel,
  ) {
    final l10n = context.l10n;
    final currency = ref.watch(currencyCodeProvider);
    final canCreateSupplier =
        ref.watch(allowsProvider(InventoryGates.supplierCreate)) == true;
    final messages = _errors.tried ? _messages(s) : const <Object, String>{};
    final f = UmoDateFormat(l10n, currentYear: today.year);
    final saving = s.saving;
    String money(num value) => formatMoney(value, currency: currency);

    final date = s.date ?? today;
    final draft = s.draft;
    final receivedTime =
        draft?.receivedDate != null && isSameDay(draft!.receivedDate!, date)
        ? draft.createdTime
        : null;
    final dateName = voucherDateName(f, date, today);

    final total = s.total;
    final cta = switch (s.mode) {
      PurchaseFormMode.create =>
        total > 0
            ? l10n.purchaseCtaAdd(money(total))
            : l10n.purchaseCtaAddPlain,
      PurchaseFormMode.complete =>
        total > 0 ? l10n.purchaseCtaComplete(money(total)) : l10n.draftComplete,
      PurchaseFormMode.edit =>
        total > 0
            ? l10n.purchaseCtaUpdate(money(total))
            : l10n.purchaseCtaUpdatePlain,
    };

    final pickers = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        PickerField(
          icon: Symbols.calendar_today_rounded,
          label: l10n.voucherDate,
          value: voucherDateText(f, date, today, receivedTime: receivedTime),
          semanticLabel: l10n.fieldA11y(
            l10n.voucherDate,
            dateName ?? f.day(date),
          ),
          onTap: saving ? null : () => _pickDate(s, today),
        ),
        KeyedSubtree(
          key: _errors.fieldKey(PurchaseFormField.supplier),
          child: PickerField(
            icon: Symbols.local_shipping_rounded,
            label: l10n.supplierField,
            value: s.supplier?.name,
            placeholder: l10n.selectSupplier,
            hasError: messages.containsKey(PurchaseFormField.supplier),
            onTap: saving ? null : () => _pickSupplier(s, canCreateSupplier),
          ),
        ),
        ?_errors.shown(
          PurchaseFormField.supplier,
          messages[PurchaseFormField.supplier],
        ),
        KeyedSubtree(
          key: _errors.fieldKey(PurchaseFormField.account),
          child: PickerField(
            icon: Symbols.account_balance_wallet_rounded,
            label: l10n.purchasePaidFrom,
            value: s.account?.label,
            placeholder: l10n.selectAccount,
            detail: s.account == null
                ? null
                : l10n.currentBalance(money(s.account!.balance)),
            hasError:
                messages.containsKey(PurchaseFormField.account) ||
                s.accountRefusal != null,
            onTap: saving ? null : () => _pickAccount(s),
          ),
        ),
        ?_errors.shown(
          PurchaseFormField.account,
          messages[PurchaseFormField.account] ?? s.accountRefusal,
        ),
      ],
    );

    final linesError = _errors.shown(
      PurchaseFormField.lines,
      messages[PurchaseFormField.lines],
    );
    final items = Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.purchaseItemsSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormSectionHeader(
            title: l10n.purchaseItemsSection,
            action: FormSectionHeader.link(
              label: l10n.scan,
              icon: Symbols.barcode_scanner_rounded,
              onPressed: saving ? null : () => _scan(s),
            ),
          ),
          const SizedBox(height: 10),
          LineList<PurchaseLine>(
            items: s.lines,
            keyOf: (line) => line.id,
            gap: 0,
            itemBuilder: (context, line, _) {
              final field = _amountField(line.id);
              final name = purchaseLineName(l10n, line);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: KeyedSubtree(
                  key: _errors.fieldKey(field),
                  child: PurchaseLineCard(
                    key: ValueKey(line.id),
                    line: line,
                    name: name,
                    currency: currency,
                    enabled: !saving,
                    amountError: messages.containsKey(field),
                    error: _errors.shown(field, messages[field]),
                    onQuantity: (q) => _form.setQuantity(line.id, q),
                    onAmount: (a) => _form.setAmount(line.id, a),
                    onUpdateUnitCost: (v) =>
                        _form.setUpdateUnitCost(line.id, v),
                    onRemove: () => _form.removeLine(line.id),
                  ),
                ),
              );
            },
          ),
          if (linesError != null) ...[linesError, const SizedBox(height: 10)],
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: UmoTextButton(
              label: l10n.addProduct,
              icon: Symbols.add_rounded,
              fontSize: 15,
              padding: const EdgeInsets.only(left: 4, right: 8),
              onPressed: saving ? null : () => _pickProduct(s),
            ),
          ),
          const SizedBox(height: 10),
          MergeSemantics(
            child: UmoCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(l10n.overallAmountPaid, style: UmoType.bodySemibold),
                  Text(
                    money(total),
                    style: UmoType.cardTitle.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    return FullScreenFormScaffold(
      title: title,
      backLabel: backLabel,
      spacing: 20,
      dirty: s.dirty,
      saving: saving,
      bottomBar: UmoButton(
        label: cta,
        loading: saving,
        onPressed: () => _save(s, today),
      ),
      children: [
        if (draft != null) DraftNotice(draft: draft),
        pickers,
        items,
        UmoTextArea(
          label: l10n.narrationOptional,
          semanticLabel: l10n.narration,
          placeholder: l10n.narrationPlaceholder,
          controller: _narration,
          enabled: !saving,
          onChanged: _form.setNarration,
        ),
        AttachmentsField(
          items: s.files,
          hint: l10n.attachmentsHint,
          enabled: !saving,
          onAdd: (files) => _form.addFiles(files),
          onRemove: (index) => _form.removeFile(index),
        ),
      ],
    );
  }
}

/// Where the form was pushed from ("/inventory/purchases" for Purchases'
/// +), for the back chevron's label; null when it can't be told.
String? _openerLocation(BuildContext context) {
  try {
    final matches = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .matches;
    if (matches.length < 2 || matches.last is! ImperativeRouteMatch) {
      return null;
    }
    return _leafLocation(matches[matches.length - 2]);
  } catch (_) {
    return null;
  }
}

String _leafLocation(RouteMatchBase match) => switch (match) {
  ImperativeRouteMatch() => match.matchedLocation,
  ShellRouteMatch(:final matches) when matches.isNotEmpty => _leafLocation(
    matches.last,
  ),
  _ => match.matchedLocation,
};
