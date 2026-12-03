import 'package:umo_bars_portal/features/finance/shared/data/voucher_models.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';

/// The server's narration on a receipt it records for a credit-sale payment
/// (POS, Orders' Receive payment, split bills at the till).
const creditSalePrefix = 'Payment for credit sale ';

final _saleNo = RegExp(r'^Payment for credit sale (\S+)');

String _key(String? text) => (text ?? '').trim().toLowerCase();

/// True for a receipt whose party differs from the ledger (trimmed,
/// case-insensitive): a credit-sale payment's client or an other-income
/// category. Receipts only: never for a payment made or a transfer.
bool showsParty(Voucher voucher, VoucherKind kind) {
  if (kind != VoucherKind.receipt) return false;
  final party = _key(voucher.partyName);
  return party.isNotEmpty && party != _key(voucher.ledger);
}

/// A receipt the server recorded for a credit sale (critic 9): its narration
/// still starts with "Payment for credit sale " and its party (the client)
/// differs from the ledger. After the narration is edited it reads as a
/// plain receipt. Edit and Delete stay (owner, 2/12); Delete adds
/// `finDeleteCreditSaleLine`.
bool isCreditSalePayment(Voucher voucher) =>
    voucher.kind == VoucherKind.receipt &&
    (voucher.description ?? '').startsWith(creditSalePrefix) &&
    showsParty(voucher, VoucherKind.receipt);

/// The credit sale's number from the narration ("CSV-118"), or null.
String? creditSaleNo(Voucher voucher) =>
    _saleNo.firstMatch(voucher.description ?? '')?.group(1);

/// Line 1 of a row and the details' "who": "{From} → {To}" for transfers
/// (current names), the party when [showsParty], otherwise the ledger.
String voucherTitle(Voucher voucher, VoucherKind kind) {
  if (kind == VoucherKind.contra) {
    return '${voucher.ledger} → ${voucher.account}';
  }
  final party = voucher.partyName?.trim();
  if (showsParty(voucher, kind) && party != null) return party;
  return voucher.ledger;
}

/// An attachment's name: its URL's last path segment, decoded, with no
/// query. The API has no name or size.
String attachmentDisplayName(String url) {
  final text = url.trim();
  try {
    // pathSegments are already decoded.
    final segments = Uri.parse(text).pathSegments.where((s) => s.isNotEmpty);
    if (segments.isNotEmpty) return segments.last;
  } on FormatException {
    // Not a valid URI: fall back to the raw text below.
  }
  final last = text
      .split('?')
      .first
      .split('/')
      .where((s) => s.isNotEmpty)
      .lastOrNull;
  return last ?? text;
}
