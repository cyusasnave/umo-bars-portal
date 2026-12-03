import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/list_query.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/staff/shared/data/admin_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/owner_rows.dart';

/// What the Customers list asks for: the search and the two filters. No
/// period (owner decision 2: the subscription service can't filter by
/// date).
@immutable
class CustomersQuery {
  const CustomersQuery({this.search = '', this.status, this.currency});

  /// Trimmed.
  final String search;

  /// An account status name as the lookup returns it ('ACTIVE').
  final String? status;

  /// A currency code ('RWF').
  final String? currency;

  static const _searchFields = [
    'customerCode',
    'accountId',
    'notes',
    'currency.code',
    'billingAddress',
  ];

  int get filterCount => (status == null ? 0 : 1) + (currency == null ? 0 : 1);

  bool get isPlain => search.isEmpty && filterCount == 0;

  CustomersQuery withSearch(String value) =>
      CustomersQuery(search: value.trim(), status: status, currency: currency);

  CustomersQuery withFilters({String? status, String? currency}) =>
      CustomersQuery(search: search, status: status, currency: currency);

  /// The services OR filters only when every value is the same (critic 4):
  /// the five search fields alone, or the code only next to a filter.
  List<ListFilter> get filters => [
    ...ListQuery.search(
      search,
      filterCount == 0 ? _searchFields : const ['customerCode'],
    ),
    if (status case final status?)
      ListFilter('accountStatus.name', FilterOperator.equals, status),
    if (currency case final currency?)
      ListFilter('currency.code', FilterOperator.equals, currency),
  ];

  /// Newest records first, as the portal sorts them.
  ListQuery listQuery({int page = 1, int size = 20}) => ListQuery(
    page: page,
    size: size,
    sortField: 'createdOn',
    filters: filters,
  );

  @override
  bool operator ==(Object other) =>
      other is CustomersQuery &&
      other.search == search &&
      other.status == status &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(search, status, currency);
}

/// The Customers tab's record pages (20 a page). Rows are owners: group
/// [PagedState.items] with [customerRowsOf].
final staffCustomersListProvider =
    NotifierProvider<
      CustomersController,
      PagedState<CustomerRecord, CustomersQuery>
    >(CustomersController.new);

class CustomersController
    extends PagedController<CustomerRecord, CustomersQuery> {
  @override
  CustomersQuery get initialQuery => const CustomersQuery();

  @override
  Gate? get gate => StaffGates.customers;

  @override
  String? watchScope() => ref.watch(staffScopeProvider);

  @override
  Object? idOf(CustomerRecord item) => item.id.isEmpty ? null : item.id;

  @override
  Future<Paged<CustomerRecord>> fetch(
    CustomersQuery query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(staffSubscriptionRepositoryProvider)
      .customers(query.listQuery(page: page), cancelToken: cancelToken);

  void search(String value) => updateQuery((q) => q.withSearch(value));

  void applyFilters({String? status, String? currency}) =>
      updateQuery((q) => q.withFilters(status: status, currency: currency));

  void clearAll() => setQuery(const CustomersQuery());

  /// Records matching [draft] with the current search (the filter sheet's
  /// button).
  Future<int> count(CustomersQuery draft, CancelToken cancelToken) => ref
      .read(staffSubscriptionRepositoryProvider)
      .count(
        SubscriptionPaths.customers,
        draft.listQuery(size: 1),
        cancelToken: cancelToken,
      );

  /// Page 1 again with every owner's businesses read again.
  Future<void> reload() {
    ref.invalidate(staffOwnerBusinessesProvider);
    return refresh();
  }
}

/// Owner rows from the records loaded so far, cached per records list so
/// the card sees the same list until a page lands.
List<OwnerRow> customerRowsOf(List<CustomerRecord> records) {
  final cached = _rowsCache;
  if (cached != null && identical(cached.$1, records)) return cached.$2;
  final rows = groupCustomers(records);
  _rowsCache = (records, rows);
  return rows;
}

(List<CustomerRecord>, List<OwnerRow>)? _rowsCache;

/// An owner's businesses (GET /administration/business/user/{accountId},
/// deleted ones dropped, a 404 read as none), at most four calls at a time,
/// kept for the session and read again on pull to refresh (invalidate the
/// family). Shared by the Customers rows and the details.
final staffOwnerBusinessesProvider =
    FutureProvider.family<List<Business>, String>((ref, accountId) {
      final scope = ref.watch(staffScopeProvider);
      if (scope == null || accountId.isEmpty) {
        return Completer<List<Business>>().future;
      }
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      return ref
          .read(_businessSlotsProvider)
          .run(
            () => ref
                .read(staffAdminRepositoryProvider)
                .ownerBusinesses(accountId, cancelToken: cancel),
          );
    }, retry: noProviderRetry);

final _businessSlotsProvider = Provider<_Slots>((ref) {
  ref.watch(staffScopeProvider);
  return _Slots(4);
});

/// At most [size] calls running; the rest wait their turn in order.
class _Slots {
  _Slots(this.size);

  final int size;
  int _running = 0;
  final _waiting = Queue<Completer<void>>();

  Future<T> run<T>(Future<T> Function() call) async {
    if (_running >= size) {
      final turn = Completer<void>();
      _waiting.add(turn);
      await turn.future;
    } else {
      _running++;
    }
    try {
      // A call cancelled while it waited fails at once without a request.
      return await call();
    } finally {
      if (_waiting.isNotEmpty) {
        _waiting.removeFirst().complete();
      } else {
        _running--;
      }
    }
  }
}
