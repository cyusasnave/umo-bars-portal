import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';

// Fixed English words the reports API sends as data (Accept-Language is
// ignored), shown in the app's language with the raw value as the fallback
// for anything new (critic 12, 18, 22). User data (ledger, group, category,
// product and client names) is never translated.

String _key(String? raw) => (raw ?? '').trim().toUpperCase();

/// A voucher type in words (Ledger transactions): PAYMENT "Payment made",
/// RECEIPT "Payment received", CONTRA "Money transfer", SALES "Sale",
/// CREDIT_SALES "Credit sale", PURCHASE "Purchase", JOURNAL "Journal"; any
/// other value as sent; '' for none.
String voucherTypeLabel(AppLocalizations l10n, String? raw) =>
    switch (_key(raw)) {
      'PAYMENT' => l10n.repVoucherPayment,
      'RECEIPT' => l10n.repVoucherReceipt,
      'CONTRA' => l10n.repVoucherContra,
      'SALES' => l10n.repVoucherSale,
      'CREDIT_SALES' => l10n.repVoucherCreditSale,
      'PURCHASE' => l10n.repVoucherPurchase,
      'JOURNAL' => l10n.repVoucherJournal,
      _ => raw?.trim() ?? '',
    };

/// A transaction's side: DEBIT "Debit", CREDIT "Credit", else as sent.
String entrySideLabel(AppLocalizations l10n, String? raw) =>
    switch (_key(raw)) {
      'DEBIT' => l10n.repDebit,
      'CREDIT' => l10n.repCredit,
      _ => raw?.trim() ?? '',
    };

/// True for a DEBIT side (the transaction chip's tone).
bool isDebitSide(String? raw) => _key(raw) == 'DEBIT';

/// An inventory movement's direction: IN "In", OUT "Out", else as sent.
String movementDirectionLabel(AppLocalizations l10n, String? raw) =>
    switch (_key(raw)) {
      'IN' => l10n.repIn,
      'OUT' => l10n.repOut,
      _ => raw?.trim() ?? '',
    };

/// True for an OUT movement (the "−" sign and the Out chip).
bool isOutMovement(String? raw) => _key(raw) == 'OUT';

/// An inventory report operation ("Sold", "Opening Stock", "Stock Count
/// (In)", …) in the app's language; an unknown one as sent.
String inventoryOperationLabel(AppLocalizations l10n, String? raw) =>
    switch (_key(raw)) {
      'SOLD' => l10n.repOpSold,
      'PURCHASED' => l10n.repOpPurchased,
      'CORRECTION' => l10n.repOpCorrection,
      'CONSUMPTION' => l10n.repOpConsumption,
      'DAMAGED' => l10n.repOpDamaged,
      'SAMPLE' => l10n.repOpSample,
      'LOST' => l10n.repOpLost,
      'STOCK COUNT (IN)' => l10n.repOpStockCountIn,
      'STOCK COUNT (OUT)' => l10n.repOpStockCountOut,
      'STOCK RETURN' => l10n.repOpStockReturn,
      'OPENING STOCK' => l10n.repOpOpeningStock,
      _ => raw?.trim() ?? '',
    };

/// A fixed statement word from the server: the categories (Assets … Cash
/// Outflows), the result rows with the sign the API chose ("Gross Profit" →
/// "Gross profit", "Net Decrease in Cash"), the fixed lines and groups
/// (Retained Earnings, Accumulated Profit/Loss, Profit / Loss A/C,
/// Uncategorized) and the trial balance's Total. Anything else, including
/// every ledger, group and sub-category name, as sent.
String statementLabel(AppLocalizations l10n, String? raw) =>
    switch (_key(raw)) {
      'ASSETS' => l10n.repCatAssets,
      'LIABILITIES' => l10n.repCatLiabilities,
      'EQUITY' => l10n.repCatEquity,
      'INCOME' => l10n.repCatIncome,
      'EXPENSE' => l10n.repCatExpense,
      'CASH INFLOWS' => l10n.repCatInflows,
      'CASH OUTFLOWS' => l10n.repCatOutflows,
      'GROSS PROFIT' => l10n.repGrossProfit,
      'GROSS LOSS' => l10n.repGrossLoss,
      'OPERATING PROFIT' => l10n.repOperatingProfit,
      'OPERATING LOSS' => l10n.repOperatingLoss,
      'NET PROFIT' => l10n.repNetProfit,
      'NET LOSS' => l10n.repNetLoss,
      'NET INCREASE IN CASH' => l10n.repNetIncrease,
      'NET DECREASE IN CASH' => l10n.repNetDecrease,
      'RETAINED EARNINGS' => l10n.repRetainedEarnings,
      'ACCUMULATED PROFIT' => l10n.repAccumulatedProfit,
      'ACCUMULATED LOSS' => l10n.repAccumulatedLoss,
      'PROFIT / LOSS A/C' => l10n.repProfitLossAccount,
      'UNCATEGORIZED' => l10n.repUncategorized,
      'TOTAL' => l10n.repTotal,
      _ => raw?.trim() ?? '',
    };

/// A transaction row's item line is left out when the server has none: a
/// blank, "N/A", or the voucher type echoed back ("JOURNAL").
bool isNoItemName(String? itemName, String? voucherType) {
  final item = _key(itemName);
  return item.isEmpty || item == 'N/A' || item == _key(voucherType);
}
