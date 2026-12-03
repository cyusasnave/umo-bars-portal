import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_models.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_requests.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';

final voucherRepositoryProvider = Provider<VoucherRepository>(
  (ref) => VoucherRepository(ref.watch(apiClientProvider)),
);

/// Every voucher call of the three Finance lists. Each method throws
/// [ApiException]. Reads retry only after a connection error (twice); a
/// create, update or delete is sent once, never retried automatically (a
/// create's [TimeoutException] means "check the list before trying again").
class VoucherRepository {
  const VoucherRepository(this._api);

  final ApiClient<ApiException> _api;

  /// One page; build [params] with `voucherListParams`.
  Future<Paged<Voucher>> list(
    VoucherKind kind,
    ListParams params, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => VouchersRequest(kind, params, cancelToken: cancelToken),
  );

  /// `totalElements` for [params] (size=1).
  Future<int> count(
    VoucherKind kind,
    ListParams params, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => VoucherCountRequest(kind, params, cancelToken: cancelToken),
  );

  Future<Voucher> byId(String id, {CancelToken? cancelToken}) =>
      _api.runRetrying(() => VoucherRequest(id, cancelToken: cancelToken));

  /// The new voucher's id (null if the answer had none).
  Future<String?> create(VoucherInput input) =>
      _api.run(CreateVoucherRequest(input));

  Future<String?> update(String id, VoucherInput input) =>
      _api.run(UpdateVoucherRequest(id, input));

  Future<void> delete(String id) => _api.run(DeleteVoucherRequest(id));
}
