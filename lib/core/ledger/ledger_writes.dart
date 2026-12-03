import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/finance/finance_changed.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';

/// POST /core/ledger and PUT /core/ledger/{id} take the same body. The name
/// is trimmed here: the server compares names exactly, so "Cash " would be a
/// new account.
Map<String, Object?> _ledgerBody(String name, String groupId) => {
  'ledgerName': name.trim(),
  'ledgerGroupId': groupId,
};

/// POST /core/ledger: the created ledger (balance 0). Never retried.
class CreateLedgerRequest extends ApiRequest<LedgerAccount> {
  CreateLedgerRequest({required String name, required String groupId})
    : super(
        path: '/core/ledger',
        method: HttpMethod.post,
        body: _ledgerBody(name, groupId),
        decoder: (body) => decodeObject(body, LedgerAccount.fromJson),
      );
}

/// PUT /core/ledger/{id}: name and group (the group may change).
class UpdateLedgerRequest extends ApiRequest<LedgerAccount> {
  UpdateLedgerRequest(
    String id, {
    required String name,
    required String groupId,
  }) : super(
         path: '/core/ledger/${Uri.encodeComponent(id)}',
         method: HttpMethod.put,
         body: _ledgerBody(name, groupId),
         decoder: (body) => decodeObject(body, LedgerAccount.fromJson),
       );
}

/// DELETE /core/ledger/{id}: a soft delete with no usage check.
class DeleteLedgerRequest extends ApiRequest<String?> {
  DeleteLedgerRequest(String id)
    : super(
        path: '/core/ledger/${Uri.encodeComponent(id)}',
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}

/// A 409 on create or update: another live ledger of the business already
/// has this exact name (system ledgers such as Cash included). Show
/// `l10n.finAccountNameTaken(name)` under Name.
class LedgerNameTaken implements Exception {
  const LedgerNameTaken(this.name, {this.message});

  /// The trimmed name that was sent.
  final String name;

  /// The server's own text.
  final String? message;
}

final ledgerWritesProvider = Provider<LedgerWrites>(
  (ref) => LedgerWrites(ref.watch(apiClientProvider)),
);

/// Ledger writes for Financial accounts and every "New account" sheet. Each
/// call is sent once (creates are never retried automatically) and throws
/// [LedgerNameTaken] for a 409, otherwise the [ApiException]. After a
/// success call `ref.ledgersChanged()`.
class LedgerWrites {
  const LedgerWrites(this._api);

  final ApiClient<ApiException> _api;

  Future<LedgerAccount> create({
    required String name,
    required String groupId,
  }) => _taken(
    name,
    () => _api.run(CreateLedgerRequest(name: name, groupId: groupId)),
  );

  Future<LedgerAccount> update(
    String id, {
    required String name,
    required String groupId,
  }) => _taken(
    name,
    () => _api.run(UpdateLedgerRequest(id, name: name, groupId: groupId)),
  );

  Future<void> delete(String id) => _api.run(DeleteLedgerRequest(id));

  Future<T> _taken<T>(String name, Future<T> Function() call) async {
    try {
      return await call();
    } on ConflictException catch (error) {
      throw LedgerNameTaken(name.trim(), message: error.message);
    }
  }
}

/// After a ledger is created, updated or deleted (Financial accounts, a
/// voucher picker's or the purchase form's New account): the money and
/// ledger lookups read again and Financial accounts reloads.
extension LedgersChangedRefX on Ref {
  void ledgersChanged() {
    invalidate(ledgerAccountsProvider);
    invalidate(ledgersProvider);
    financeChanged(const {FinanceTopic.accounts});
  }
}

extension LedgersChangedWidgetRefX on WidgetRef {
  void ledgersChanged() {
    invalidate(ledgerAccountsProvider);
    invalidate(ledgersProvider);
    financeChanged(const {FinanceTopic.accounts});
  }
}
