import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/count.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';

/// Financial accounts: GET /core/ledger (system ledgers excluded).
const accountsPath = '/core/ledger';

String? _text(Object? value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? null : text;
}

/// A row of Financial accounts. The whole embedded business, the balance
/// (always 0 here) and the audit fields are ignored.
@immutable
class FinancialAccount {
  const FinancialAccount({
    required this.id,
    required this.name,
    this.code,
    this.group,
    this.systemGenerated = false,
  });

  factory FinancialAccount.fromJson(JsonMap json) {
    final group = asJsonMap(json['ledgerGroup']);
    final groupId = _text(group['id']);
    final groupName = _text(group['name']);
    return FinancialAccount(
      id: _text(json['id']) ?? '',
      name: _text(json['ledgerName']) ?? '',
      code: _text(json['ledgerCode']),
      group: groupId == null || groupName == null
          ? null
          : LedgerGroup.fromJson(group),
      systemGenerated:
          json['systemGenerated'] == true || json['isSystemGenerated'] == true,
    );
  }

  /// What the account sheet's save answered, with what was sent as the
  /// fallback.
  factory FinancialAccount.saved(
    LedgerAccount saved, {
    required String name,
    required LedgerGroup group,
    FinancialAccount? editing,
  }) => FinancialAccount(
    id: saved.id.isEmpty ? editing?.id ?? '' : saved.id,
    name: saved.name.isEmpty ? name : saved.name,
    code: saved.code ?? editing?.code,
    group: saved.groupId == null || saved.groupName == null
        ? group
        : LedgerGroup(
            id: saved.groupId!,
            name: saved.groupName!,
            type: saved.groupType ?? group.type,
          ),
  );

  final String id;
  final String name;

  /// The server's 3-digit code ("015"), kept as text.
  final String? code;
  final LedgerGroup? group;

  /// Never true on this list (the server leaves system ledgers out); such a
  /// row never opens the sheet.
  final bool systemGenerated;

  @override
  bool operator ==(Object other) =>
      other is FinancialAccount &&
      other.id == id &&
      other.name == name &&
      other.code == code &&
      other.group == group &&
      other.systemGenerated == systemGenerated;

  @override
  int get hashCode => Object.hash(id, name, code, group, systemGenerated);
}

/// Page and size below 1 are a 500, and without either the server answers
/// every ledger unpaged: both are always sent.
ListParams _safe(ListParams params) => params.copyWith(
  page: params.page < 1 ? 1 : params.page,
  size: params.size < 1 ? 1 : params.size,
);

/// GET /core/ledger?page&size[&search][&ledgerGroupName][&startDate&endDate]:
/// newest first. The search covers name and code; the group name is a
/// contains match on the server (portal parity); the dates are the created
/// day range.
class AccountsPageRequest extends ApiRequest<Paged<FinancialAccount>> {
  AccountsPageRequest(ListParams params, {super.cancelToken})
    : super(
        path: accountsPath,
        method: HttpMethod.get,
        queryParameters: _safe(params).toQuery(),
        decoder: (body) => Paged.fromJson(body, FinancialAccount.fromJson),
      );
}

final accountsRepositoryProvider = Provider<AccountsRepository>(
  (ref) => AccountsRepository(ref.watch(apiClientProvider)),
);

/// Financial accounts' reads (connection errors retried). Writes go through
/// `ledgerWritesProvider`.
class AccountsRepository {
  const AccountsRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<Paged<FinancialAccount>> page(
    ListParams params, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => AccountsPageRequest(params, cancelToken: cancelToken),
  );

  /// `totalElements` for [params] (size=1): the filter sheet's "Show N".
  Future<int> count(ListParams params, {CancelToken? cancelToken}) =>
      _api.runRetrying(
        () => CountRequest(accountsPath, params, cancelToken: cancelToken),
      );
}
