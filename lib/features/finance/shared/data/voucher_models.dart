import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_rules.dart';

// Core omits null fields (NON_NULL). Money is a BigDecimal: num.

String? _text(Object? value) {
  final text = value == null ? '' : '$value'.trim();
  return text.isEmpty ? null : text;
}

String _id(Object? value) => value == null ? '' : '$value';

List<T> _list<T>(Object? value, T Function(JsonMap json) fromJson) =>
    value is List
    ? value.map((item) => fromJson(asJsonMap(item))).toList(growable: false)
    : const [];

/// One `particulars[]` entry of a payment made. Ids change on every edit
/// (the server recreates them), so none is ever sent back.
@immutable
class VoucherParticular {
  const VoucherParticular({
    required this.id,
    required this.name,
    required this.amount,
    this.description,
  });

  factory VoucherParticular.fromJson(JsonMap json) => VoucherParticular(
    id: _id(json['id']),
    name: _text(json['name']) ?? '',
    amount: parseAmount(json['amount']),
    description: _text(json['description']),
  );

  final String id;
  final String name;

  /// As saved: may carry decimals the portal let through.
  final num amount;
  final String? description;

  @override
  bool operator ==(Object other) =>
      other is VoucherParticular &&
      other.id == id &&
      other.name == name &&
      other.amount == amount &&
      other.description == description;

  @override
  int get hashCode => Object.hash(id, name, amount, description);
}

/// One `attachments[]` entry. Ids change on every edit; a PUT resends the
/// kept URLs.
@immutable
class VoucherAttachment {
  const VoucherAttachment({required this.id, required this.url});

  factory VoucherAttachment.fromJson(JsonMap json) =>
      VoucherAttachment(id: _id(json['id']), url: _text(json['url']) ?? '');

  final String id;
  final String url;

  /// The URL's last path segment (no name or size in the API).
  String get name => attachmentDisplayName(url);

  @override
  bool operator ==(Object other) =>
      other is VoucherAttachment && other.id == id && other.url == url;

  @override
  int get hashCode => Object.hash(id, url);
}

/// A payment, receipt or contra voucher (VoucherResponse): a list row,
/// GET /core/voucher/{id}, or a create / update answer (which has no
/// particulars or attachments: read the record again, [isComplete] false).
///
/// There are no ledger or account ids: [ledger] and [account] are the
/// ledgers' current names (the edit form matches them by name once).
@immutable
class Voucher {
  const Voucher({
    required this.id,
    required this.no,
    required this.ledger,
    required this.account,
    required this.amount,
    this.type,
    this.date,
    this.partyName,
    this.description,
    this.preview,
    this.currency,
    this.particulars = const [],
    this.attachments = const [],
    this.isComplete = true,
  });

  factory Voucher.fromJson(JsonMap json) {
    final type = _text(json['type']);
    final kind = VoucherKind.fromWire(type);
    return Voucher(
      id: _id(json['id']),
      no: _text(json['no']) ?? '',
      type: type,
      date: parseIsoDate(json['date']),
      partyName: _text(json['partyName']),
      ledger: _text(json['ledger']) ?? '',
      account: _text(json['account']) ?? '',
      amount: parseAmount(json['amount']),
      description: _text(json['description']),
      preview: _text(json['preview']),
      currency: _text(json['currency']),
      particulars: _list(json['particulars'], VoucherParticular.fromJson),
      attachments: _list(
        json['attachments'],
        VoucherAttachment.fromJson,
      ).where((a) => a.url.isNotEmpty).toList(growable: false),
      isComplete:
          json['attachments'] is List &&
          (kind != VoucherKind.payment || json['particulars'] is List),
    );
  }

  final String id;

  /// "PV-26", "RV-41", "CV-9": shown as the server sends it.
  final String no;

  /// PAYMENT, RECEIPT or CONTRA; see [kind].
  final String? type;

  /// The voucher (business) date.
  final DateTime? date;

  /// A snapshot taken at save: the ledger's name then, a credit-sale
  /// payment's client, an other-income category, or "From -> To".
  final String? partyName;

  /// Payment for, Payment from, or a transfer's From account (current name).
  final String ledger;

  /// Payment mode, or a transfer's To account (current name).
  final String account;

  /// A payment's is the sum of its particulars.
  final num amount;

  /// The narration.
  final String? description;

  /// The server's A4 slip PDF; a new URL after every edit.
  final String? preview;
  final String? currency;
  final List<VoucherParticular> particulars;
  final List<VoucherAttachment> attachments;

  /// False for a create / update answer, which leaves out particulars and
  /// attachments: GET /core/voucher/{id} before showing or editing it.
  final bool isComplete;

  VoucherKind? get kind => VoucherKind.fromWire(type);

  @override
  bool operator ==(Object other) =>
      other is Voucher &&
      other.id == id &&
      other.no == no &&
      other.type == type &&
      other.date == date &&
      other.partyName == partyName &&
      other.ledger == ledger &&
      other.account == account &&
      other.amount == amount &&
      other.description == description &&
      other.preview == preview &&
      other.currency == currency &&
      listEquals(other.particulars, particulars) &&
      listEquals(other.attachments, attachments) &&
      other.isComplete == isComplete;

  @override
  int get hashCode => Object.hash(
    id,
    no,
    type,
    date,
    partyName,
    ledger,
    account,
    amount,
    description,
    preview,
    currency,
    Object.hashAll(particulars),
    Object.hashAll(attachments),
    isComplete,
  );
}
