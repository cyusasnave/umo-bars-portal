import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/count.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_models.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';

/// `/core/voucher/{payment | receipt | contra}`: the kind's list, count and
/// create path.
String voucherListPath(VoucherKind kind) => '/core/voucher/${kind.apiType}';

String _voucherPath(String id) => '/core/voucher/${Uri.encodeComponent(id)}';

/// Page and size below 1 are a 500 on core.
ListParams _safe(ListParams params) => params.copyWith(
  page: params.page < 1 ? 1 : params.page,
  size: params.size < 1 ? 1 : params.size,
);

String? _trimmed(String? value) {
  final text = value?.trim() ?? '';
  return text.isEmpty ? null : text;
}

/// A voucher list query as the portal sends it: page (1-based), size 20,
/// the search (trimmed by [ListParams]), the period's voucher dates
/// (inclusive, none for All) and the two filters as names: [ledger] is
/// Payment for / Payment from / From account, [account] is Payment mode /
/// To account. Both are contains-matches on the server.
ListParams voucherListParams({
  int page = 1,
  int size = 20,
  String? search,
  DateTime? from,
  DateTime? to,
  String? ledger,
  String? account,
}) => ListParams(
  page: page,
  size: size,
  search: search,
  startDate: from,
  endDate: to,
  filters: {'ledger': ?_trimmed(ledger), 'account': ?_trimmed(account)},
);

/// GET /core/voucher/{apiType}?page&size[&search][&startDate&endDate]
/// [&ledger][&account]: newest saved first (the only order). Build [params]
/// with [voucherListParams].
class VouchersRequest extends ApiRequest<Paged<Voucher>> {
  VouchersRequest(VoucherKind kind, ListParams params, {super.cancelToken})
    : super(
        path: voucherListPath(kind),
        method: HttpMethod.get,
        queryParameters: _safe(params).toQuery(),
        decoder: (body) => Paged.fromJson(body, Voucher.fromJson),
      );
}

/// The same list with size=1: `totalElements` ("Show 4 payments", first
/// use, the count line).
class VoucherCountRequest extends CountRequest {
  VoucherCountRequest(VoucherKind kind, ListParams params, {super.cancelToken})
    : super(voucherListPath(kind), params);
}

/// GET /core/voucher/{id}: one voucher of ANY type (check [Voucher.kind]).
/// 404 once deleted, 403 for another business's.
class VoucherRequest extends ApiRequest<Voucher> {
  VoucherRequest(String id, {super.cancelToken})
    : super(
        path: _voucherPath(id),
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, Voucher.fromJson),
      );
}

/// One `paymentParticulars[]` entry, in card order. No id: the server
/// recreates particulars on every save.
@immutable
class ParticularInput {
  const ParticularInput({
    required this.name,
    required this.amount,
    this.description,
  });

  final String name;

  /// Whole RWF, or the saved decimal value sent unchanged until edited.
  final num amount;
  final String? description;

  Map<String, Object?> toJson() => {
    'name': name.trim(),
    'amount': amount,
    'description': ?_trimmed(description),
  };
}

/// What a voucher form sends. POST and PUT take the same body; PUT replaces
/// everything, so every kept attachment URL is resent (an omitted list
/// deletes them all) and a blank narration is left out (cleared on edit).
sealed class VoucherInput {
  const VoucherInput({
    required this.voucherDate,
    this.description,
    this.attachmentUrls = const [],
  });

  final DateTime voucherDate;
  final String? description;

  /// Kept URLs first, then the new uploads.
  final List<String> attachmentUrls;

  VoucherKind get kind;

  Map<String, Object?> get _fields;

  Map<String, Object?> toJson() => {
    'voucherDate': isoDate(voucherDate),
    'description': ?_trimmed(description),
    ..._fields,
    'attachments': [
      for (final url in attachmentUrls) {'attachmentUrl': url},
    ],
  };
}

/// A payment made: Payment for ([ledgerId], from /core/ledger/list),
/// Payment mode ([accountId], money leaves it) and its particulars; the
/// server sums them into the amount.
final class PaymentInput extends VoucherInput {
  const PaymentInput({
    required super.voucherDate,
    required this.ledgerId,
    required this.accountId,
    required this.particulars,
    super.description,
    super.attachmentUrls,
  });

  final String ledgerId;
  final String accountId;
  final List<ParticularInput> particulars;

  @override
  VoucherKind get kind => VoucherKind.payment;

  @override
  Map<String, Object?> get _fields => {
    'ledgerId': ledgerId,
    'accountId': accountId,
    'paymentParticulars': [for (final p in particulars) p.toJson()],
  };
}

/// A payment received: Payment from ([ledgerId]), Payment mode
/// ([accountId], money enters it) and the [amount].
final class ReceiptInput extends VoucherInput {
  const ReceiptInput({
    required super.voucherDate,
    required this.ledgerId,
    required this.accountId,
    required this.amount,
    super.description,
    super.attachmentUrls,
  });

  final String ledgerId;
  final String accountId;
  final num amount;

  @override
  VoucherKind get kind => VoucherKind.receipt;

  @override
  Map<String, Object?> get _fields => {
    'amount': amount,
    'ledgerId': ledgerId,
    'accountId': accountId,
  };
}

/// A money transfer: [fromAccountId] is sent as creditAccountId (money
/// leaves it), [toAccountId] as debitAccountId, the amount as totalAmount.
final class ContraInput extends VoucherInput {
  const ContraInput({
    required super.voucherDate,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amount,
    super.description,
    super.attachmentUrls,
  });

  final String fromAccountId;
  final String toAccountId;
  final num amount;

  @override
  VoucherKind get kind => VoucherKind.contra;

  @override
  Map<String, Object?> get _fields => {
    'totalAmount': amount,
    'creditAccountId': fromAccountId,
    'debitAccountId': toAccountId,
  };
}

/// The saved voucher's id; the answer has no particulars or attachments
/// and its slip URL is new, so read the record again.
String? _decodeSavedId(Object? body) {
  final id = asJsonMap(envelopeData(body))['id'];
  final text = id == null ? '' : '$id'.trim();
  return text.isEmpty ? null : text;
}

/// POST /core/voucher/{apiType}. No client id, so never retried: a lost
/// answer plus a retry would record it twice.
class CreateVoucherRequest extends ApiRequest<String?> {
  CreateVoucherRequest(VoucherInput input)
    : super(
        path: voucherListPath(input.kind),
        method: HttpMethod.post,
        body: input.toJson(),
        decoder: _decodeSavedId,
      );
}

/// PUT /core/voucher/{id}/{apiType}: replaces the whole voucher.
class UpdateVoucherRequest extends ApiRequest<String?> {
  UpdateVoucherRequest(String id, VoucherInput input)
    : super(
        path: '${_voucherPath(id)}/${input.kind.apiType}',
        method: HttpMethod.put,
        body: input.toJson(),
        decoder: _decodeSavedId,
      );
}

/// DELETE /core/voucher/{id}: undoes the money effect. 409 when a loan
/// charge is active; 404 when already gone.
class DeleteVoucherRequest extends ApiRequest<String?> {
  DeleteVoucherRequest(String id)
    : super(
        path: _voucherPath(id),
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}
