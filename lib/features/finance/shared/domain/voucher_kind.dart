import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/finance/finance_changed.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';

/// The three voucher lists, one screen each for list, details and form.
/// A voucher's `ledger` is the [ledgerLabel] slot and its `account` the
/// [accountLabel] slot (portal transactionDetailsFields).
enum VoucherKind {
  /// Payments made: Payment for (a ledger) and Payment mode (money leaves).
  payment('payment', 'PAYMENT', 'payments-made'),

  /// Payments received: Payment from (a ledger) and Payment mode (money
  /// enters).
  receipt('receipt', 'RECEIPT', 'payments-received'),

  /// Money transfers: From account (the voucher's ledger, money leaves) and
  /// To account (its account, money enters).
  contra('contra', 'CONTRA', 'money-transfers');

  const VoucherKind(this.apiType, this.wireType, this.segment);

  /// The API path segment: `/core/voucher/{apiType}`.
  final String apiType;

  /// `VoucherResponse.type`.
  final String wireType;

  /// The route segment under /finance, also the portal alias's last part.
  final String segment;

  /// The list route and portal alias, e.g. `/finance/payments-made`.
  String get route => '/finance/$segment';

  static VoucherKind? fromWire(Object? type) {
    final wire = '${type ?? ''}'.trim().toUpperCase();
    for (final kind in values) {
      if (kind.wireType == wire) return kind;
    }
    return null;
  }

  /// The kind whose list route is [segment] (`payments-made`…), or null.
  static VoucherKind? fromSegment(String? segment) {
    for (final kind in values) {
      if (kind.segment == segment) return kind;
    }
    return null;
  }

  /// READ, CREATE, UPDATE, DELETE, EXPORT, VIEW_ACTIVITY_LOGS on [route].
  FullAliasGates get gates => FinanceGates.on(route);

  /// READ + CREATE: the hub action, the list's +, first-use buttons (and
  /// Home's Payment made).
  CreateGates get createGates => switch (this) {
    payment => FinanceGates.paymentMadeCreate,
    receipt => FinanceGates.paymentReceivedCreate,
    contra => FinanceGates.moneyTransferCreate,
  };

  FinanceTopic get topic => switch (this) {
    payment => FinanceTopic.paymentsMade,
    receipt => FinanceTopic.paymentsReceived,
    contra => FinanceTopic.moneyTransfers,
  };

  PeriodScope get period => switch (this) {
    payment => FinancePeriods.paymentsMade,
    receipt => FinancePeriods.paymentsReceived,
    contra => FinancePeriods.moneyTransfers,
  };

  IconData get icon => switch (this) {
    payment => Symbols.call_made_rounded,
    receipt => Symbols.call_received_rounded,
    contra => Symbols.sync_alt_rounded,
  };

  /// Payments made carry particulars and no amount field.
  bool get hasParticulars => this == payment;

  /// Received and transfers start with the 36 pt amount.
  bool get hasAmountHero => this != payment;

  /// The ledger slot lists money accounts (/core/ledger/accounts) only for
  /// transfers; otherwise ledgers (/core/ledger/list).
  bool get ledgerIsMoneyAccount => this == contra;

  bool get isTransfer => this == contra;

  String listTitle(AppLocalizations l10n) => switch (this) {
    payment => l10n.finPaymentsMade,
    receipt => l10n.finPaymentsReceived,
    contra => l10n.finMoneyTransfers,
  };

  String newTitle(AppLocalizations l10n) => switch (this) {
    payment => l10n.finNewPaymentMade,
    receipt => l10n.finNewPaymentReceived,
    contra => l10n.finNewTransfer,
  };

  String editTitle(AppLocalizations l10n) => switch (this) {
    payment => l10n.finEditPaymentMade,
    receipt => l10n.finEditPaymentReceived,
    contra => l10n.finEditTransfer,
  };

  /// The + button's and the hub action's screen-reader label.
  String newA11y(AppLocalizations l10n) => switch (this) {
    payment => l10n.finNewPaymentMadeA11y,
    receipt => l10n.finNewPaymentReceivedA11y,
    contra => l10n.finNewMoneyTransferA11y,
  };

  String searchPlaceholder(AppLocalizations l10n) =>
      this == contra ? l10n.finSearchTransfers : l10n.finSearchPayments;

  String exportTitle(AppLocalizations l10n) => switch (this) {
    payment => l10n.finExportPaymentsMade,
    receipt => l10n.finExportPaymentsReceived,
    contra => l10n.finExportMoneyTransfers,
  };

  String filterTitle(AppLocalizations l10n) => switch (this) {
    payment => l10n.finFilterPaymentsMade,
    receipt => l10n.finFilterPaymentsReceived,
    contra => l10n.finFilterMoneyTransfers,
  };

  String emptyTitle(AppLocalizations l10n) => switch (this) {
    payment => l10n.finEmptyPaymentsMade,
    receipt => l10n.finEmptyPaymentsReceived,
    contra => l10n.finEmptyMoneyTransfers,
  };

  /// "Add payment" / "Add transfer": first use, and Save before an amount.
  String addLabel(AppLocalizations l10n) =>
      this == contra ? l10n.finAddTransfer : l10n.finAddPayment;

  String updateLabel(AppLocalizations l10n) =>
      this == contra ? l10n.finUpdateTransfer : l10n.finUpdatePayment;

  /// The sticky button with its figure: "Add payment · RWF 20,000".
  String cta(AppLocalizations l10n, String amount, {required bool editing}) =>
      switch ((this == contra, editing)) {
        (true, false) => l10n.finCtaAddTransfer(amount),
        (true, true) => l10n.finCtaUpdateTransfer(amount),
        (false, false) => l10n.finCtaAddPayment(amount),
        (false, true) => l10n.finCtaUpdatePayment(amount),
      };

  /// The save toast naming the result, e.g. "Transfer added · RWF 200,000
  /// to Bank of Kigali": [account] is the Payment mode for payments and
  /// receipts, the To account for transfers.
  String savedToast(
    AppLocalizations l10n,
    String amount,
    String account, {
    required bool editing,
  }) => switch ((this, editing)) {
    (payment, false) => l10n.finToastPaymentAddedFrom(amount, account),
    (payment, true) => l10n.finToastPaymentUpdatedFrom(amount, account),
    (receipt, false) => l10n.finToastPaymentAddedInto(amount, account),
    (receipt, true) => l10n.finToastPaymentUpdatedInto(amount, account),
    (contra, false) => l10n.finToastTransferAdded(amount, account),
    (contra, true) => l10n.finToastTransferUpdated(amount, account),
  };

  /// The count line: "5 payments" / "3 transfers".
  String count(AppLocalizations l10n, int n) =>
      this == contra ? l10n.finTransfersCount(n) : l10n.finPaymentsCount(n);

  /// The filter sheet's button: "Show 4 payments".
  String showCount(AppLocalizations l10n, int n) =>
      this == contra ? l10n.finShowTransfers(n) : l10n.finShowPayments(n);

  String showNoCount(AppLocalizations l10n) => this == contra
      ? l10n.finShowTransfersNoCount
      : l10n.finShowPaymentsNoCount;

  /// The voucher's `ledger` slot: Payment for, Payment from, From account.
  String ledgerLabel(AppLocalizations l10n) => switch (this) {
    payment => l10n.finPaymentFor,
    receipt => l10n.finPaymentFrom,
    contra => l10n.finFromAccount,
  };

  /// The voucher's `account` slot: Payment mode, or To account.
  String accountLabel(AppLocalizations l10n) =>
      this == contra ? l10n.finToAccount : l10n.finPaymentMode;

  String ledgerPlaceholder(AppLocalizations l10n) => switch (this) {
    payment => l10n.finSelectPaymentFor,
    receipt => l10n.finSelectPaymentFrom,
    contra => l10n.selectAccount,
  };

  String ledgerRequired(AppLocalizations l10n) => switch (this) {
    payment => l10n.finPaymentForRequired,
    receipt => l10n.finPaymentFromRequired,
    contra => l10n.finFromAccountRequired,
  };

  String accountRequired(AppLocalizations l10n) =>
      this == contra ? l10n.finToAccountRequired : l10n.finPaymentModeRequired;

  /// ⋯ › "Delete payment" / "Delete transfer".
  String deleteLabel(AppLocalizations l10n) =>
      this == contra ? l10n.finDeleteTransfer : l10n.finDeletePayment;

  /// The portal's delete toast, with a full stop.
  String deletedToast(AppLocalizations l10n) => this == contra
      ? l10n.finDeletedTransferToast
      : l10n.finDeletedTransactionToast;

  String notFound(AppLocalizations l10n) =>
      this == contra ? l10n.finTransferNotFound : l10n.finPaymentNotFound;

  String loadingA11y(AppLocalizations l10n) =>
      this == contra ? l10n.finTransferLoadingA11y : l10n.finPaymentLoadingA11y;

  /// The server slip's own name (English, like the PDF).
  String slipName(AppLocalizations l10n) => switch (this) {
    payment => l10n.finSlipPaymentReceipt,
    receipt => l10n.finSlipReceipt,
    contra => l10n.finSlipTransfer,
  };

  /// The shared PDF's name without ".pdf": "Payment-PV-26".
  String slipFileTitle(String no) => switch (this) {
    payment => 'Payment-$no',
    receipt => 'Receipt-$no',
    contra => 'Transfer-$no',
  };

  /// The portal table's columns, as export headers: No, Date, the ledger
  /// slot, the account slot, Amount.
  List<String> exportHeaders(AppLocalizations l10n) => [
    l10n.exportColNo,
    l10n.exportColDate,
    switch (this) {
      payment => l10n.finExportColPaymentFor,
      receipt => l10n.finExportColPaymentFrom,
      contra => l10n.finExportColFromAccount,
    },
    this == contra ? l10n.finExportColToAccount : l10n.exportColPaymentMode,
    l10n.finExportColAmount,
  ];
}
