import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/count.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/reports/shared/data/client_loans_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/loan_charges_data.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepository(ref.watch(apiClientProvider)),
);

/// The reports' calls. Every method throws [ApiException] (or a
/// [FormatException] for an unreadable body). GETs retry connection errors
/// only, twice ([ApiRun.runRetrying]): providers that use them pass
/// `retry: noProviderRetry`. The two POSTs are not idempotent and are never
/// retried ([ApiRun.run]); a lost answer is an unknown outcome.
///
/// Feature units with requests of their own read them through [get] (and
/// [send] for a write), so every reports call follows the same rules.
class ReportsRepository {
  const ReportsRepository(this._api);

  final ApiClient<ApiException> _api;

  /// Any reports GET; [request] builds a fresh request for each attempt.
  Future<T> get<T>(ApiRequest<T> Function() request) =>
      _api.runRetrying(request);

  /// Any reports write, sent once.
  Future<T> send<T>(ApiRequest<T> request) => _api.run(request);

  /// A page of clients with open loans; [params] carries page, size,
  /// search and the period (`startDate` / `endDate`).
  Future<Paged<ClientLoans>> clientLoans(
    ListParams params, {
    String? seller,
    CancelToken? cancelToken,
  }) => get(
    () => ClientLoansRequest(
      params: params,
      seller: seller,
      cancelToken: cancelToken,
    ),
  );

  /// `totalElements` (clients) for [params] and [seller] (size=1): the
  /// server filter's "Show N clients".
  Future<int> clientLoansCount(
    ListParams params, {
    String? seller,
    CancelToken? cancelToken,
  }) => get(
    () => CountRequest(
      ClientLoansRequest.clientLoansPath,
      ListParams(
        search: params.search,
        startDate: params.startDate,
        endDate: params.endDate,
        filters: {...params.filters, ...sellerFilter(seller)},
      ),
      cancelToken: cancelToken,
    ),
  );

  /// A page of charges in force ([reverted] false) or reverted.
  Future<Paged<LoanCharge>> loanCharges(
    ListParams params, {
    String? seller,
    required bool reverted,
    CancelToken? cancelToken,
  }) => get(
    () => LoanChargesRequest(
      params: params,
      seller: seller,
      reverted: reverted,
      cancelToken: cancelToken,
    ),
  );

  /// `totalElements` of one tab's charges for [params] and [seller].
  Future<int> loanChargesCount(
    ListParams params, {
    String? seller,
    required bool reverted,
    CancelToken? cancelToken,
  }) => get(
    () => CountRequest(
      '/core/loan-charge',
      ListParams(
        search: params.search,
        startDate: params.startDate,
        endDate: params.endDate,
        filters: {
          ...params.filters,
          ...sellerFilter(seller),
          'reverted': '$reverted',
        },
      ),
      cancelToken: cancelToken,
    ),
  );

  /// Charges the ticked loans ([voucherIds] never empty). Sent once.
  Future<LoanChargeResult> chargeLoans({
    required List<String> voucherIds,
    String? note,
  }) => send(ChargeLoansRequest(voucherIds: voucherIds, note: note));

  /// Reverts charges [ids] with an optional [reason]. Sent once.
  Future<void> revertCharges({required List<String> ids, String? reason}) =>
      send(RevertLoanChargesRequest(ids: ids, reason: reason));
}
