import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/utils/text.dart';
import 'package:umo_bars_portal/core/widgets/attachments.dart';
import 'package:umo_bars_portal/features/inventory/purchase_form/data/purchase_form_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/draft_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_selection.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/purchase_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/unit_cost.dart';

enum PurchaseFormMode { create, complete, edit }

/// The route's parameters: [purchaseId] edits, [draftId] completes a
/// pending purchase, [productId] (and [productVariantId]) starts a new one
/// with that product on it.
@immutable
class PurchaseFormArgs {
  const PurchaseFormArgs({
    this.purchaseId,
    this.draftId,
    this.productId,
    this.productVariantId,
    this.opening,
  });

  final String? purchaseId;
  final String? draftId;
  final String? productId;
  final String? productVariantId;

  /// One per screen: a form reopened while an earlier one still saves gets
  /// its own provider, never the closing form's.
  final Object? opening;

  PurchaseFormMode get mode => purchaseId != null
      ? PurchaseFormMode.edit
      : draftId != null
      ? PurchaseFormMode.complete
      : PurchaseFormMode.create;

  @override
  bool operator ==(Object other) =>
      other is PurchaseFormArgs &&
      other.purchaseId == purchaseId &&
      other.draftId == draftId &&
      other.productId == productId &&
      other.productVariantId == productVariantId &&
      identical(other.opening, opening);

  @override
  int get hashCode => Object.hash(
    purchaseId,
    draftId,
    productId,
    productVariantId,
    identityHashCode(opening),
  );
}

/// One line card: a whole [quantity] (≥ 1) and the total paid for it
/// ([amount], null while the field is blank).
@immutable
class PurchaseLine {
  const PurchaseLine({
    required this.id,
    required this.productId,
    required this.productName,
    required this.unit,
    this.variantId,
    this.variantName,
    this.isPortion = false,
    this.currentUnitCost = 0,
    this.quantity = 1,
    this.recordQuantity,
    this.amount,
    this.updateUnitCost = false,
  });

  /// The card's identity in this form (lines can share a product on Edit).
  final int id;
  final String productId;
  final String productName;
  final String? variantId;
  final String? variantName;
  final String unit;

  /// Counted in full bottles; bought on the product, never a variant.
  final bool isPortion;
  final num currentUnitCost;
  final int quantity;

  /// A purchase or draft's fractional quantity (typed on the portal), kept
  /// and sent as it is until the user changes this line's quantity, so an
  /// unrelated edit moves no stock (owner, 2/12).
  final num? recordQuantity;
  final int? amount;

  /// The No / Yes choice; sent only while the cost differs.
  final bool updateUnitCost;

  /// The product picker's key for this line.
  String get key => selectionKey(productId, variantId);

  num get sentQuantity => recordQuantity ?? quantity;

  num get newUnitCost => unitCostOf(amount ?? 0, sentQuantity);

  /// A whole-RWF amount equal to what the cost now rounds to is unchanged
  /// (a cost with cents, e.g. 833.33); otherwise the portal's 0.001 rule.
  bool get costChanged {
    final paid = amount ?? 0;
    if (paid == (currentUnitCost * sentQuantity).round()) return false;
    return unitCostChanged(newUnitCost, currentUnitCost);
  }

  bool get sendsUpdate => costChanged && updateUnitCost;

  PurchaseLine copyWith({
    int? quantity,
    int? amount,
    bool clearAmount = false,
  }) {
    final next = PurchaseLine(
      id: id,
      productId: productId,
      productName: productName,
      unit: unit,
      variantId: variantId,
      variantName: variantName,
      isPortion: isPortion,
      currentUnitCost: currentUnitCost,
      quantity: quantity ?? this.quantity,
      recordQuantity: quantity == null ? recordQuantity : null,
      amount: clearAmount ? null : (amount ?? this.amount),
      updateUnitCost: updateUnitCost,
    );
    // No / Yes goes back to No once the costs agree again.
    return next.costChanged ? next : next._withUpdate(false);
  }

  PurchaseLine _withUpdate(bool value) => PurchaseLine(
    id: id,
    productId: productId,
    productName: productName,
    unit: unit,
    variantId: variantId,
    variantName: variantName,
    isPortion: isPortion,
    currentUnitCost: currentUnitCost,
    quantity: quantity,
    recordQuantity: recordQuantity,
    amount: amount,
    updateUnitCost: value,
  );
}

/// "Heineken 33 cl · Bottle"; the variant's own name when it already holds
/// the product's; the product's name alone without a variant.
String purchaseLineName(AppLocalizations l10n, PurchaseLine line) =>
    lineDisplayName(l10n, line.productName, line.variantName);

String lineDisplayName(
  AppLocalizations l10n,
  String productName,
  String? variantName,
) {
  final variant = variantName?.trim() ?? '';
  if (variant.isEmpty) return productName;
  if (productName.trim().isEmpty ||
      variant.toLowerCase().contains(productName.trim().toLowerCase())) {
    return variant;
  }
  return l10n.variantLineName(productName, variant);
}

enum PurchaseFormField { supplier, account, lines }

/// A Complete form opened for a draft that was completed meanwhile.
typedef CompletedDraft = ({String? voucherId, String voucherNo});

@immutable
class PurchaseFormState {
  const PurchaseFormState({
    required this.mode,
    this.date,
    this.draft,
    this.purchase,
    this.completed,
    this.supplier,
    this.account,
    this.lines = const [],
    this.narration = '',
    this.files = const [],
    this.dirty = false,
    this.saving = false,
    this.accountRefusal,
    this.variantPickFor,
  });

  final PurchaseFormMode mode;

  /// `purchaseNewFor` on a variable product without a matching variant:
  /// the screen opens its variant picker once, then clears this.
  final Product? variantPickFor;

  /// The voucher date; null means the business date T.
  final DateTime? date;

  /// Complete: the pending purchase (its reference and who recorded it).
  final PurchaseDraft? draft;

  /// Edit: the purchase as loaded.
  final Purchase? purchase;

  /// Complete: the draft was already completed; no form is shown.
  final CompletedDraft? completed;
  final Supplier? supplier;
  final LedgerAccount? account;
  final List<PurchaseLine> lines;
  final String narration;
  final List<AttachmentItem> files;
  final bool dirty;
  final bool saving;

  /// The server's insufficient-balance message, shown under Paid from.
  final String? accountRefusal;

  int get total => lines.fold(0, (sum, line) => sum + (line.amount ?? 0));

  Set<String> get lineKeys => {for (final line in lines) line.key};

  /// What Save would refuse (shown once a Save was tried).
  Set<PurchaseFormField> get missing => {
    if (supplier == null) PurchaseFormField.supplier,
    if (account == null) PurchaseFormField.account,
    if (lines.isEmpty) PurchaseFormField.lines,
  };

  /// Lines whose amount field is blank (0 is allowed).
  Set<int> get blankAmounts => {
    for (final line in lines)
      if (line.amount == null) line.id,
  };

  bool get valid => missing.isEmpty && blankAmounts.isEmpty;

  PurchaseFormState copyWith({
    DateTime? date,
    Supplier? supplier,
    LedgerAccount? account,
    List<PurchaseLine>? lines,
    String? narration,
    List<AttachmentItem>? files,
    bool? dirty,
    bool? saving,
    String? accountRefusal,
    bool clearAccountRefusal = false,
    bool clearVariantPick = false,
  }) => PurchaseFormState(
    mode: mode,
    date: date ?? this.date,
    draft: draft,
    purchase: purchase,
    completed: completed,
    supplier: supplier ?? this.supplier,
    account: account ?? this.account,
    lines: lines ?? this.lines,
    narration: narration ?? this.narration,
    files: files ?? this.files,
    dirty: dirty ?? this.dirty,
    saving: saving ?? this.saving,
    accountRefusal: clearAccountRefusal
        ? null
        : (accountRefusal ?? this.accountRefusal),
    variantPickFor: clearVariantPick ? null : variantPickFor,
  );
}

/// How a Save ended.
sealed class PurchaseSaveOutcome {
  const PurchaseSaveOutcome();
}

/// Saved; [id] is the voucher's (null when the answer carried none).
final class PurchaseSaved extends PurchaseSaveOutcome {
  const PurchaseSaved(this.id);

  final String? id;
}

/// Invalid, or a save already running: nothing was sent.
final class PurchaseNotSent extends PurchaseSaveOutcome {
  const PurchaseNotSent();
}

/// A file couldn't be uploaded; it is marked and nothing was posted.
final class PurchaseUploadFailed extends PurchaseSaveOutcome {
  const PurchaseUploadFailed();
}

/// Insufficient balance: the message now shows under Paid from.
final class PurchaseBalanceRefused extends PurchaseSaveOutcome {
  const PurchaseBalanceRefused(this.message);

  final String message;
}

/// The server refused with [message] (null: no usable message).
final class PurchaseRefused extends PurchaseSaveOutcome {
  const PurchaseRefused(this.message);

  final String? message;
}

/// The purchase was sent but no answer came back: it may be saved.
final class PurchaseUnknownOutcome extends PurchaseSaveOutcome {
  const PurchaseUnknownOutcome();
}

/// No connection; nothing was saved (or resending is safe).
final class PurchaseOffline extends PurchaseSaveOutcome {
  const PurchaseOffline();
}

/// The New / Complete / Edit purchase form. Loads what its mode needs
/// (the draft, the purchase with the supplier and account lists, the
/// product for `purchaseNewFor`) and keeps the product selection, the
/// suppliers and the accounts loaded while the form is open, so each is
/// read once per opening.
///
/// A draft or purchase that can't be read fails the provider: map it with
/// `draftIssueOf` / `purchaseIssueOf`.
final purchaseFormProvider = AsyncNotifierProvider.autoDispose
    .family<PurchaseFormController, PurchaseFormState, PurchaseFormArgs>(
      PurchaseFormController.new,
      retry: (_, _) => null,
    );

class PurchaseFormController extends AsyncNotifier<PurchaseFormState> {
  PurchaseFormController(this.args);

  final PurchaseFormArgs args;
  int _nextId = 0;

  @override
  Future<PurchaseFormState> build() async {
    _nextId = 0;
    ref
      ..listen(productSelectionProvider, (_, _) {})
      ..listen(suppliersProvider, (_, _) {})
      ..listen(ledgerAccountsProvider, (_, _) {});

    switch (args.mode) {
      case PurchaseFormMode.edit:
        return _loadEdit(args.purchaseId!);
      case PurchaseFormMode.complete:
        return _loadDraft(args.draftId!);
      case PurchaseFormMode.create:
        final productId = args.productId;
        if (productId == null) {
          return const PurchaseFormState(mode: PurchaseFormMode.create);
        }
        final products = await ref.read(productSelectionProvider.future);
        final line = _lineFor(products, productId, args.productVariantId);
        return PurchaseFormState(
          mode: PurchaseFormMode.create,
          lines: [?line],
          variantPickFor: line == null
              ? _variableProduct(products, productId)
              : null,
        );
    }
  }

  Future<List<Product>> _selectionOrEmpty() async {
    try {
      return await ref.read(productSelectionProvider.future);
    } catch (_) {
      return const [];
    }
  }

  Future<PurchaseFormState> _loadDraft(String id) async {
    // Kept alive only while it loads (autoDispose).
    final holdDraft = ref.listen(draftDetailProvider(id), (_, _) {});
    final PurchaseDraft draft;
    try {
      draft = await ref.read(draftDetailProvider(id).future);
    } finally {
      holdDraft.close();
    }
    if (draft.isCompleted) {
      return PurchaseFormState(
        mode: PurchaseFormMode.complete,
        draft: draft,
        completed: (
          voucherId: draft.voucherId,
          voucherNo: draft.voucherNo ?? draft.referenceNo,
        ),
      );
    }
    final products = await _selectionOrEmpty();
    return PurchaseFormState(
      mode: PurchaseFormMode.complete,
      draft: draft,
      date: draft.receivedDate,
      narration: draft.description ?? '',
      lines: [
        for (final item in draft.items)
          _lineFromRecord(
            products,
            productId: item.productId,
            variantId: item.productVariantId,
            productName: item.productName,
            variantName: item.variantName,
            unit: item.unit,
            quantity: item.quantity,
            amount: item.totalAmount,
            currentUnitCost: item.currentUnitCost ?? item.unitCost,
            preferRecordCost: item.currentUnitCost != null,
            updateUnitCost: item.updateProductUnitCost,
          ),
      ],
    );
  }

  Future<PurchaseFormState> _loadEdit(String id) async {
    final holdPurchase = ref.listen(purchaseDetailProvider(id), (_, _) {});
    final Purchase purchase;
    try {
      purchase = await ref.read(purchaseDetailProvider(id).future);
    } finally {
      holdPurchase.close();
    }
    // All three started loading with the form; awaited one by one so a
    // failure keeps its own error (offline or not).
    final suppliers = await ref.read(suppliersProvider.future);
    final accounts = await ref.read(ledgerAccountsProvider.future);
    final products = await _selectionOrEmpty();
    Supplier? supplier;
    for (final s in suppliers) {
      if (sameName(s.name, purchase.partyName)) {
        supplier = s;
        break;
      }
    }
    LedgerAccount? account;
    for (final a in accounts) {
      if (sameName(a.name, purchase.account)) {
        account = a;
        break;
      }
    }
    return PurchaseFormState(
      mode: PurchaseFormMode.edit,
      purchase: purchase,
      date: purchase.date,
      supplier: supplier,
      account: account,
      narration: purchase.description ?? '',
      files: [
        for (final a in purchase.attachments)
          if (a.url.isNotEmpty) AttachmentItem.existing(a.url),
      ],
      lines: [
        for (final item in purchase.items)
          if (item.productId case final productId? when productId.isNotEmpty)
            _lineFromRecord(
              products,
              productId: productId,
              variantId: item.productVariantId,
              productName: item.name,
              variantName: item.variantName,
              unit: item.unit,
              quantity: item.quantity,
              amount: item.totalPrice,
              currentUnitCost: item.unitCost,
              preferRecordCost: false,
              recordNameIsVariant: item.productVariantId != null,
            ),
      ],
    );
  }

  /// A draft or purchase line, completed from the selection where the
  /// product is in it (its name, unit, portion pricing and cost now).
  PurchaseLine _lineFromRecord(
    List<Product> products, {
    required String productId,
    required String? variantId,
    required String productName,
    required String? variantName,
    required String? unit,
    required num quantity,
    required num amount,
    required num currentUnitCost,
    required bool preferRecordCost,
    bool updateUnitCost = false,
    bool recordNameIsVariant = false,
  }) {
    Product? product;
    for (final p in products) {
      if (p.id == productId) {
        product = p;
        break;
      }
    }
    ProductVariant? variant;
    if (product != null && variantId != null) {
      for (final v in product.variants) {
        if (v.id == variantId) {
          variant = v;
          break;
        }
      }
    }
    final cost = preferRecordCost || product == null
        ? currentUnitCost
        : currentUnitCostOf(product, variant);
    final line = PurchaseLine(
      id: _nextId++,
      productId: productId,
      variantId: variantId,
      productName: product?.name ?? (recordNameIsVariant ? '' : productName),
      variantName:
          variant?.name ??
          variantName ??
          (recordNameIsVariant ? productName : null),
      unit: product?.unit ?? (unit == null || unit.isEmpty ? 'pc' : unit),
      isPortion: product?.isPortion ?? false,
      currentUnitCost: cost,
      quantity: quantity.round() < 1 ? 1 : quantity.round(),
      recordQuantity: quantity == quantity.roundToDouble() ? null : quantity,
      amount: amount.round() < 0 ? 0 : amount.round(),
    );
    return line.costChanged ? line._withUpdate(updateUnitCost) : line;
  }

  /// `purchaseNewFor`: the product (and variant) from the selection at
  /// quantity 1 for its unit cost now; null when it isn't there (portal).
  PurchaseLine? _lineFor(
    List<Product> products,
    String productId,
    String? variantId,
  ) {
    for (final product in products) {
      if (product.id != productId) continue;
      if (product.isPortion) return _newLine(SelectedProduct(product));
      final variants = product.pickableVariants;
      if (variants.isEmpty) {
        return product.variants.isEmpty
            ? _newLine(SelectedProduct(product))
            : null;
      }
      for (final v in variants) {
        if (v.id == variantId) return _newLine(SelectedProduct(product, v));
      }
      return null;
    }
    return null;
  }

  /// The product when its variants are to be picked (variable, with
  /// variants that have opening stock).
  Product? _variableProduct(List<Product> products, String productId) {
    for (final product in products) {
      if (product.id != productId) continue;
      if (product.isPortion || product.pickableVariants.isEmpty) return null;
      return product;
    }
    return null;
  }

  PurchaseLine _newLine(SelectedProduct pick) {
    final cost = pick.currentUnitCost;
    return PurchaseLine(
      id: _nextId++,
      productId: pick.productId,
      variantId: pick.isPortion ? null : pick.variantId,
      productName: pick.product.name,
      variantName: pick.isPortion ? null : pick.variant?.name,
      unit: pick.unit,
      isPortion: pick.isPortion,
      currentUnitCost: cost,
      amount: cost.round() < 0 ? 0 : cost.round(),
    );
  }

  void _edit(PurchaseFormState Function(PurchaseFormState s) change) {
    final current = state.value;
    if (current == null || current.saving) return;
    state = AsyncData(change(current).copyWith(dirty: true));
  }

  void _patch(PurchaseFormState Function(PurchaseFormState s) change) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    state = AsyncData(change(current));
  }

  /// Re-reads what failed, then the form's own data.
  void retry() {
    for (final provider in [
      productSelectionProvider,
      suppliersProvider,
      ledgerAccountsProvider,
    ]) {
      if (ref.read(provider).hasError) ref.invalidate(provider);
    }
    if (args.purchaseId case final id?) {
      ref.invalidate(purchaseDetailProvider(id));
    }
    if (args.draftId case final id?) ref.invalidate(draftDetailProvider(id));
    ref.invalidateSelf();
  }

  /// The variant picker was opened; the form stays clean.
  void clearVariantPick() => _patch((s) => s.copyWith(clearVariantPick: true));

  void setDate(DateTime date) => _edit((s) => s.copyWith(date: date));

  void setSupplier(Supplier supplier) =>
      _edit((s) => s.copyWith(supplier: supplier));

  void setAccount(LedgerAccount account) => _edit(
    (s) => s.copyWith(
      account: account,
      clearAccountRefusal: s.account?.id != account.id,
    ),
  );

  void setNarration(String text) => _edit((s) => s.copyWith(narration: text));

  /// Adds [pick] as a line at quantity 1 for its unit cost now. When a line
  /// already holds it, nothing is added and that line's id is returned.
  int? addProduct(SelectedProduct pick) {
    final current = state.value;
    if (current == null || current.saving) return null;
    final key = selectionKey(
      pick.productId,
      pick.isPortion ? null : pick.variantId,
    );
    for (final line in current.lines) {
      if (line.key == key) return line.id;
    }
    _edit((s) => s.copyWith(lines: [...s.lines, _newLine(pick)]));
    return null;
  }

  void removeLine(int id) => _edit(
    (s) => s.copyWith(
      lines: [
        for (final l in s.lines)
          if (l.id != id) l,
      ],
    ),
  );

  void _line(int id, PurchaseLine Function(PurchaseLine line) change) => _edit(
    (s) => s.copyWith(
      lines: [for (final l in s.lines) l.id == id ? change(l) : l],
    ),
  );

  void setQuantity(int id, int quantity) =>
      _line(id, (l) => l.copyWith(quantity: quantity < 1 ? 1 : quantity));

  void setAmount(int id, int? amount) => _line(
    id,
    (l) => amount == null
        ? l.copyWith(clearAmount: true)
        : l.copyWith(amount: amount),
  );

  void setUpdateUnitCost(int id, bool value) =>
      _line(id, (l) => l.costChanged ? l._withUpdate(value) : l);

  void addFiles(List<AttachmentItem> files) =>
      _edit((s) => s.copyWith(files: [...s.files, ...files]));

  void removeFile(int index) => _edit(
    (s) => s.copyWith(
      files: [
        for (final (i, f) in s.files.indexed)
          if (i != index) f,
      ],
    ),
  );

  /// Uploads the new files, then posts (or puts) the whole purchase. Never
  /// retried: a plain create has no client id. On success the purchases,
  /// pending purchases and products lists reload, with Home's out-of-stock
  /// bell. The provider stays alive until it ends, even if the form closed.
  Future<PurchaseSaveOutcome> save({required DateTime today}) async {
    final current = state.value;
    if (current == null || current.saving || !current.valid) {
      return const PurchaseNotSent();
    }
    final link = ref.keepAlive();
    try {
      return await _save(current, today);
    } finally {
      link.close();
    }
  }

  Future<PurchaseSaveOutcome> _save(PurchaseFormState s, DateTime today) async {
    state = AsyncData(s.copyWith(saving: true, clearAccountRefusal: true));
    final api = ref.read(apiClientProvider);
    final upload = await uploadAttachments(
      api,
      s.files,
      onChanged: (items) => _patch((x) => x.copyWith(files: items)),
    );
    if (upload.error != null) {
      _patch((x) => x.copyWith(saving: false, files: upload.items));
      return const PurchaseUploadFailed();
    }

    final input = PurchaseInput(
      voucherDate: s.date ?? today,
      supplierId: s.supplier!.id,
      accountId: s.account!.id,
      description: optionalText(s.narration),
      attachmentUrls: attachmentUrls(upload.items),
      purchaseDraftId: s.mode == PurchaseFormMode.complete
          ? args.draftId
          : null,
      lines: [
        for (final line in s.lines)
          PurchaseLineInput(
            productId: line.productId,
            productVariantId: line.isPortion ? null : line.variantId,
            quantity: line.sentQuantity,
            amount: line.amount ?? 0,
            updateProductUnitCost: line.sendsUpdate,
          ),
      ],
    );

    try {
      final id = await api.run(
        s.mode == PurchaseFormMode.edit
            ? UpdatePurchaseRequest(args.purchaseId!, input)
            : CreatePurchaseRequest(input),
      );
      ref.inventoryChanged({
        InventoryTopic.purchases,
        InventoryTopic.drafts,
        InventoryTopic.products,
      }, stockMoved: true);
      return PurchaseSaved(id ?? args.purchaseId);
    } catch (error) {
      _patch((x) => x.copyWith(saving: false));
      return _failed(error);
    }
  }

  PurchaseSaveOutcome _failed(Object error) {
    if (isOfflineError(error)) {
      if (_mayHaveLanded(error)) {
        // Whatever is behind the form (a list, the details, Pending)
        // reloads and shows it if the server saved it.
        ref.inventoryChanged({
          InventoryTopic.purchases,
          InventoryTopic.drafts,
          InventoryTopic.products,
        }, stockMoved: true);
        return const PurchaseUnknownOutcome();
      }
      return const PurchaseOffline();
    }
    final message = error is ApiException
        ? optionalText(error.message ?? '')
        : null;
    if (error is BadRequestException &&
        message != null &&
        message.toLowerCase().contains('insufficient balance')) {
      _patch((x) => x.copyWith(accountRefusal: message));
      return PurchaseBalanceRefused(message);
    }
    if (error is ServerException) return const PurchaseRefused(null);
    return PurchaseRefused(message);
  }

  /// The request may have reached the server: anything but a connection
  /// that never opened.
  static bool _mayHaveLanded(Object error) {
    final cause = error is ApiException ? error.cause : error;
    if (cause is DioException) {
      return cause.type != DioExceptionType.connectionTimeout &&
          cause.type != DioExceptionType.connectionError;
    }
    return true;
  }
}
