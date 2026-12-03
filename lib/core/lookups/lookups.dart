import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/lookups/lookup_requests.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';

export 'package:umo_bars_portal/core/lookups/lookup_requests.dart'
    show
        PaymentMode,
        ProductCategory,
        Seller,
        ProductOption,
        ProductVariantOption,
        ProductPick,
        Supplier,
        LedgerAccount,
        CurrencyOption,
        CurrenciesRequest;

final lookupRepositoryProvider = Provider<LookupRepository>(
  (ref) => LookupRepository(ref.watch(apiClientProvider)),
);

/// Option lists shared by filters and forms. Every method throws
/// [ApiException]; connection errors are retried twice ([ApiRun.runRetrying]).
class LookupRepository {
  const LookupRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<List<PaymentMode>> paymentModes({CancelToken? cancelToken}) =>
      _api.runRetrying(() => SalesAccountsRequest(cancelToken: cancelToken));

  Future<List<ProductCategory>> productCategories({CancelToken? cancelToken}) =>
      _api.runRetrying(
        () => ProductCategoriesRequest(cancelToken: cancelToken),
      );

  Future<List<Seller>> sellers({CancelToken? cancelToken}) =>
      _api.runRetrying(() => SellersRequest(cancelToken: cancelToken));

  Future<List<Supplier>> suppliers({CancelToken? cancelToken}) =>
      _api.runRetrying(() => SuppliersRequest(cancelToken: cancelToken));

  Future<List<LedgerAccount>> ledgerAccounts({CancelToken? cancelToken}) =>
      _api.runRetrying(() => LedgerAccountsRequest(cancelToken: cancelToken));

  Future<Paged<ProductOption>> products({
    String? search,
    required int page,
    int size = 20,
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => ProductsRequest(
      search: search,
      page: page,
      size: size,
      cancelToken: cancelToken,
    ),
  );

  /// A page of products as picker rows (one per variant), for
  /// `showPickerSheet(fetch: ref.read(lookupRepositoryProvider).productPicks)`.
  /// The pagination is the products'.
  Future<Paged<ProductPick>> productPicks(
    String search,
    int page,
    CancelToken cancelToken,
  ) async {
    final products = await this.products(
      search: search,
      page: page,
      cancelToken: cancelToken,
    );
    return Paged(
      items: [for (final p in products.items) ...p.picks],
      pagination: products.pagination,
    );
  }
}

/// A lookup for the active business: loading while there is none (a switch
/// is running), fetched again for a new business, dropped when nobody
/// watches it (load once per sheet opening).
FutureProvider<List<T>> _lookup<T>(
  Future<List<T>> Function(LookupRepository repo, CancelToken cancel) load,
) => FutureProvider.autoDispose<List<T>>((ref) {
  final businessId = ref.watch(activeBusinessIdProvider);
  if (businessId == null) return Completer<List<T>>().future;
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return load(ref.read(lookupRepositoryProvider), cancel);
}, retry: noProviderRetry);

/// The Closed filter's Payment mode options (ledger names, server order).
final paymentModesProvider = _lookup<PaymentMode>(
  (repo, cancel) => repo.paymentModes(cancelToken: cancel),
);

/// Every product category of the business, in server order.
final productCategoriesProvider = _lookup<ProductCategory>(
  (repo, cancel) => repo.productCategories(cancelToken: cancel),
);

/// The Server filter's options: every user assigned to the business.
final sellersProvider = _lookup<Seller>(
  (repo, cancel) => repo.sellers(cancelToken: cancel),
);

/// Every supplier of the business, A–Z: the purchase form's Supplier picker
/// (filtered on the phone, matched by name on Edit) and the Purchases
/// filter. Invalidate it after a supplier is added, edited or deleted.
final suppliersProvider = _lookup<Supplier>(
  (repo, cancel) => repo.suppliers(cancelToken: cancel),
);

/// The accounts a purchase is paid from and a supplier return is refunded
/// to, with their current balance. Watched once per picker opening.
final ledgerAccountsProvider = _lookup<LedgerAccount>(
  (repo, cancel) => repo.ledgerAccounts(cancelToken: cancel),
);

/// Every currency (GET /core/lookup/currency), in server order. Global, so
/// not keyed by the active business; dropped when nobody watches it. The
/// business form's Operation currency chips.
final currenciesProvider = FutureProvider.autoDispose<List<CurrencyOption>>((
  ref,
) {
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return ref
      .read(apiClientProvider)
      .runRetrying(() => CurrenciesRequest(cancelToken: cancel));
}, retry: noProviderRetry);
