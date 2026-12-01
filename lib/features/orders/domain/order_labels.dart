import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/quantity.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';
import 'package:umo_bars_portal/features/orders/domain/settlement.dart';

export 'package:umo_bars_portal/features/orders/domain/settlement.dart'
    show sameName;

const _dot = ' · ';

/// "Jean" from "Jean Niyonzima"; null when there is no name (the part is
/// then left out).
String? firstName(String? fullName) {
  final name = fullName?.trim() ?? '';
  if (name.isEmpty) return null;
  return name.split(RegExp(r'\s+')).first;
}

/// The row belongs to a night before the business date [today]: the amber
/// Earlier day mark, on every tab. Never for a legacy draft without a
/// business date, nor before T is known.
bool isEarlier(DateTime? businessDate, DateTime? today) =>
    businessDate != null &&
    today != null &&
    compareDays(businessDate, today) < 0;

// ---- Open tabs and paid bills ----

/// The tab's name: nickname, else the terminal's name. Null when it has
/// neither; [draftRowTitle] then uses its number.
String? draftName(SaleDraft draft) => draft.nickname ?? draft.referenceName;

/// The row and details sheet title: [draftName], else "No. SD-1058".
String draftRowTitle(AppLocalizations l10n, SaleDraft draft) =>
    draftName(draft) ?? l10n.ordersTabNo(draft.referenceNo);

/// The Open row's "6 items" (critic 16): the sum of the quantities when
/// every line is in pieces (or has no unit) and the sum is whole; otherwise
/// the number of lines.
int draftItemCount(SaleDraft draft) {
  if (draft.items.every((i) => isPieceUnit(i.unit))) {
    final sum = draft.items.fold<num>(0, (t, i) => t + i.quantity);
    if (sum == sum.roundToDouble()) return sum.round();
  }
  return draft.items.length;
}

/// Open row line 2: "No. SD-1058 · Jean · 6 items". Without a tab name the
/// number is the title, so the line starts at the server.
String openRowMeta(AppLocalizations l10n, SaleDraft draft) => [
  if (draftName(draft) != null) l10n.ordersTabNo(draft.referenceNo),
  ?firstName(draft.creatorName),
  l10n.ordersItemCount(draftItemCount(draft)),
].join(_dot);

/// Paid row line 2: "No. SD-1053 · Jean · MoMo, Cash · Credit · + Loan
/// payment". Modes, Credit and the loan payment only once declared; an
/// empty modes part is skipped. [spoken] reads "+" as a word.
String paidRowMeta(
  AppLocalizations l10n,
  SaleDraft draft, {
  bool spoken = false,
}) {
  final s = settlementOf(draft);
  return [
    if (draftName(draft) != null) l10n.ordersTabNo(draft.referenceNo),
    ?firstName(draft.creatorName),
    if (s.declared) ...[
      if (s.methods.isNotEmpty) s.methods.join(', '),
      if (s.isCredit) l10n.ordersCredit,
      if (s.loan > 0)
        spoken ? l10n.ordersPlusLoanPaymentA11y : l10n.ordersPlusLoanPayment,
    ],
  ].join(_dot);
}

/// The details sheet's comment card; null when blank.
String? draftComment(SaleDraft draft) => draft.description;

/// The details sheet's chips, in order: Earlier day, Declared or Not
/// declared (paid bills only), Credit.
List<OrderChip> draftChips(SaleDraft draft, DateTime? today) => [
  if (isEarlier(draft.businessDate, today)) OrderChip.earlierDay,
  if (draft.isBilled) declaredChip(draft),
  if (draft.isCredit) OrderChip.credit,
];

/// The Paid row's chip.
OrderChip declaredChip(SaleDraft draft) =>
    draft.isDeclared ? OrderChip.declared : OrderChip.notDeclared;

/// A loan payment line's hint (critic 17): "Cash · Paid by Eric · for Sale
/// CSV-12 · Mugisha’s table". Each sale gets its own "for" and, when the
/// claim covers several, its amount; payers named like the claim's client
/// are left out.
String loanClaimHint(
  AppLocalizations l10n,
  LoanClaim claim, {
  String currency = 'RWF',
}) {
  final several = claim.items.length > 1;
  final sales = [
    for (final item in claim.items)
      [
        if (item.voucherNo != null) l10n.saleTitle(item.voucherNo!),
        ?item.tabName,
        if (several) formatMoney(item.amount, currency: currency),
      ].join(_dot),
  ].where((s) => s.isNotEmpty).map(l10n.ordersLoanPaymentFor).join(', ');
  final payer = claim.payerName;
  return [
    ?claim.accountName,
    if (payer != null && !sameName(payer, claim.clientName))
      l10n.ordersPaidByName(payer),
    if (sales.isNotEmpty) sales,
  ].join(_dot);
}

/// A PAID WITH part's hint: "Paid by Eric · Tip RWF 1,000". The payer is
/// left out when it is the bill's client ([clientName]).
String paymentPartHint(
  AppLocalizations l10n,
  SaleDraftPayment part, {
  String? clientName,
  String currency = 'RWF',
}) {
  final payer = part.payerName;
  return [
    if (payer != null && !sameName(payer, clientName))
      l10n.ordersPaidByName(payer),
    if (part.tipAmount > 0)
      l10n.ordersTipAmount(formatMoney(part.tipAmount, currency: currency)),
  ].join(_dot);
}

// ---- Closed sales ----

/// The Closed row title: the tab, else the description (legacy sales kept
/// the tab there). Null when neither; [saleRowTitle] then uses the number.
String? saleName(Sale sale) => sale.tabName ?? sale.description;

/// The Closed row title: [saleName], else "Sale SV-1047".
String saleRowTitle(AppLocalizations l10n, Sale sale) =>
    saleName(sale) ?? l10n.saleTitle(sale.no);

/// The payment modes: the split parts' distinct ledgers, else the sale's
/// account. A credit sale's account is the client's debtor ledger: say
/// Credit instead.
List<String> saleModes(Sale sale) {
  if (sale.payments.length > 1) {
    return sale.payments
        .map((p) => p.account)
        .whereType<String>()
        .toSet()
        .toList(growable: false);
  }
  return [?sale.account];
}

/// Closed row line 2: "Sale SV-1047 · Jean · Credit" or "… · MoMo, Cash".
/// Without a tab the number is the title, so the line starts at the server.
String closedRowMeta(AppLocalizations l10n, Sale sale) {
  final modes = saleModes(sale);
  return [
    if (saleName(sale) != null) l10n.saleTitle(sale.no),
    ?firstName(sale.creator),
    if (sale.isCredit)
      l10n.ordersCredit
    else if (modes.isNotEmpty)
      modes.join(', '),
  ].join(_dot);
}

/// What is left to pay (critic 14): `unpaidAmount`, else the whole amount
/// for a credit sale not marked Paid (old sales omit it), else 0.
num unpaidOf(Sale sale) {
  final unpaid = sale.unpaidAmount;
  if (unpaid != null) return unpaid;
  final paid = sale.status?.trim().toLowerCase() == 'paid';
  return sale.isCredit && !paid ? sale.amount : 0;
}

enum CreditStatus { paid, partiallyPaid, unpaid }

/// A credit sale's payment state; null for other sales (a split-paid credit
/// sale comes back as a plain sale). Without a status it follows
/// [unpaidOf].
CreditStatus? creditStatusOf(Sale sale) {
  if (!sale.isCredit) return null;
  final status = sale.status?.trim().toLowerCase();
  if (status == 'paid') return CreditStatus.paid;
  if (status == 'partially paid') return CreditStatus.partiallyPaid;
  if (status != null) return CreditStatus.unpaid;
  final unpaid = unpaidOf(sale);
  if (unpaid <= 0) return CreditStatus.paid;
  return unpaid < sale.amount
      ? CreditStatus.partiallyPaid
      : CreditStatus.unpaid;
}

enum ReturnState { partial, full }

/// Over the items (portal returnInfo): everything came back, or some of
/// it. Credit sales never report returns.
ReturnState? returnStateOf(Sale sale) {
  num total = 0;
  num returned = 0;
  for (final item in sale.items) {
    total += item.quantity;
    returned += item.returnedQuantity ?? 0;
  }
  if (total > 0 && returned >= total) return ReturnState.full;
  if (returned > 0) return ReturnState.partial;
  return null;
}

/// One line on the sale screen: Returned, or "2 returned" for
/// [ReturnState.partial].
ReturnState? itemReturnState(SaleItem item) {
  final returned = item.returnedQuantity ?? 0;
  if (returned <= 0) return null;
  return returned >= item.quantity ? ReturnState.full : ReturnState.partial;
}

OrderChip? creditStatusChip(Sale sale) => switch (creditStatusOf(sale)) {
  null => null,
  CreditStatus.paid => OrderChip.paid,
  CreditStatus.partiallyPaid => OrderChip.partiallyPaid,
  CreditStatus.unpaid => OrderChip.unpaid,
};

OrderChip? returnChip(Sale sale) => switch (returnStateOf(sale)) {
  null => null,
  ReturnState.full => OrderChip.returned,
  ReturnState.partial => OrderChip.partiallyReturned,
};

/// The Closed row's single chip: the credit status, else the return state.
OrderChip? closedRowChip(Sale sale) =>
    creditStatusChip(sale) ?? returnChip(sale);

/// The sale screen's chips, in order: Credit, the status, the return state.
List<OrderChip> saleChips(Sale sale) => [
  if (sale.isCredit) OrderChip.credit,
  ?creditStatusChip(sale),
  ?returnChip(sale),
];

/// "Items (2) · 5 units": the units only when every line is in pieces and
/// they add up to a whole number; null otherwise (leave "· N units" out).
int? saleUnitCount(Sale sale) {
  if (!sale.items.every((i) => isPieceUnit(i.unit))) return null;
  final sum = sale.items.fold<num>(0, (t, i) => t + i.quantity);
  return sum == sum.roundToDouble() ? sum.round() : null;
}

final _legacyTabLabel = RegExp(r'^TAB-\S+$');

/// The sale screen's Tab row: the tab, else a legacy "TAB-…" description
/// (bars app tabLabel); null leaves the row out.
String? saleTabLabel(Sale sale) {
  final description = sale.description;
  if (sale.tabName != null) return sale.tabName;
  return description != null && _legacyTabLabel.hasMatch(description)
      ? description
      : null;
}

/// The Comment row: the description, unless it is a legacy tab label or the
/// tab's own name.
String? saleComment(Sale sale) {
  final description = sale.description;
  if (description == null || _legacyTabLabel.hasMatch(description)) {
    return null;
  }
  return sameName(description, sale.tabName) ? null : description;
}

/// Paid by: the payer, unless it is who the loan is registered to.
String? salePaidBy(Sale sale) =>
    sameName(sale.payerName, sale.partyName) ? null : sale.payerName;

/// The tip's "Received by {name}" (first name), unless the server took it
/// or there is no tip.
String? saleTipReceiver(Sale sale) {
  if (sale.tipAmount <= 0 || sameName(sale.tipRecipient, sale.creator)) {
    return null;
  }
  return firstName(sale.tipRecipient);
}

// ---- Chips ----

/// Map to the chip widget's tones: success #166534 on #F0FDF4, caution
/// #92400E on #FFFBEB, danger #B91C1C on #FEF2F2, info #1D4ED8 on #EFF6FF.
enum OrderChipTone { success, caution, danger, info }

enum OrderChip {
  earlierDay(OrderChipTone.caution),
  declared(OrderChipTone.success),
  notDeclared(OrderChipTone.danger),
  credit(OrderChipTone.info),
  paid(OrderChipTone.success),
  partiallyPaid(OrderChipTone.caution),
  unpaid(OrderChipTone.danger),
  returned(OrderChipTone.danger),
  partiallyReturned(OrderChipTone.caution);

  const OrderChip(this.tone);

  final OrderChipTone tone;

  String label(AppLocalizations l10n) => switch (this) {
    earlierDay => l10n.ordersEarlierDay,
    declared => l10n.ordersDeclared,
    notDeclared => l10n.ordersNotDeclared,
    credit => l10n.ordersCredit,
    paid => l10n.salePaid,
    partiallyPaid => l10n.salePartiallyPaid,
    unpaid => l10n.saleUnpaid,
    returned => l10n.saleReturned,
    partiallyReturned => l10n.salePartiallyReturned,
  };
}
