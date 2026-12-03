import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/finance/finance_changed.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/features/finance/accounts/data/accounts_requests.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

/// Rows per page (M3 convention).
const kAccountsPageSize = 20;

const Object _keep = Object();

/// The filter sheet's values: a ledger group and the created-date range
/// (owner, 2/12). A period of All, or none, sends no dates.
@immutable
class AccountsFilters {
  const AccountsFilters({this.group, this.created});

  static const none = AccountsFilters();

  final LedgerGroup? group;
  final Period? created;

  bool get hasDates => created != null && !created!.isOpenEnded;

  /// The filter button's badge.
  int get count => (group == null ? 0 : 1) + (hasDates ? 1 : 0);
  bool get isEmpty => count == 0;

  AccountsFilters copyWith({Object? group = _keep, Object? created = _keep}) =>
      AccountsFilters(
        group: identical(group, _keep) ? this.group : group as LedgerGroup?,
        created: identical(created, _keep) ? this.created : created as Period?,
      );

  @override
  bool operator ==(Object other) =>
      other is AccountsFilters &&
      other.group?.id == group?.id &&
      other.group?.name == group?.name &&
      other.created == created;

  @override
  int get hashCode => Object.hash(group?.id, group?.name, created);
}

/// What the list shows. Value equality, as [PagedController] needs.
@immutable
class AccountsQuery {
  const AccountsQuery({this.search = '', this.filters = AccountsFilters.none});

  final String search;
  final AccountsFilters filters;

  bool get isPlain => search.isEmpty && filters.isEmpty;

  AccountsQuery copyWith({String? search, AccountsFilters? filters}) =>
      AccountsQuery(
        search: search ?? this.search,
        filters: filters ?? this.filters,
      );

  ListParams params({int page = 1, int size = kAccountsPageSize}) {
    final created = filters.hasDates ? filters.created : null;
    return ListParams(
      page: page,
      size: size,
      search: search,
      startDate: created?.from,
      endDate: created?.to,
      filters: {'ledgerGroupName': ?filters.group?.name},
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AccountsQuery &&
      other.search == search &&
      other.filters == filters;

  @override
  int get hashCode => Object.hash(search, filters);
}

/// The trimmed search, set 300 ms after typing stops. Dropped when the
/// screen closes.
final accountsSearchProvider =
    NotifierProvider.autoDispose<AccountsSearch, String>(AccountsSearch.new);

class AccountsSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String text) {
    final trimmed = text.trim();
    if (trimmed != state) state = trimmed;
  }
}

/// The applied filters; a business switch clears them.
final accountsFiltersProvider =
    NotifierProvider.autoDispose<AccountsFiltersNotifier, AccountsFilters>(
      AccountsFiltersNotifier.new,
    );

class AccountsFiltersNotifier extends Notifier<AccountsFilters> {
  String? _businessId;

  @override
  AccountsFilters build() {
    final businessId = ref.watch(activeBusinessIdProvider);
    final kept = stateOrNull ?? AccountsFilters.none;
    if (businessId == null) return kept;
    final switched = _businessId != null && businessId != _businessId;
    _businessId = businessId;
    return switched ? AccountsFilters.none : kept;
  }

  void apply(AccountsFilters filters) {
    if (filters != state) state = filters;
  }

  void clear() => apply(AccountsFilters.none);
}

/// Financial accounts' rows: GET /core/ledger, 20 a page, newest first, for
/// the active business and READ on /finance/financial-accounts. A search or
/// filter change keeps the rows dimmed until page 1 lands. Every
/// `financeChanged(accounts)` bump (a save here, a quick add from a voucher
/// or purchase picker) reads page 1 again with the rows at full strength.
final accountsListProvider =
    NotifierProvider.autoDispose<
      AccountsListController,
      PagedState<FinancialAccount, AccountsQuery>
    >(AccountsListController.new);

class AccountsListController
    extends PagedController<FinancialAccount, AccountsQuery> {
  @override
  AccountsQuery get initialQuery => const AccountsQuery();

  @override
  Gate? get gate => FinanceGates.accounts;

  @override
  AccountsQuery watchQuery(AccountsQuery query) {
    ref.listen(financeChangedProvider(FinanceTopic.accounts), (_, _) {
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
    });
    return AccountsQuery(
      search: ref.watch(accountsSearchProvider),
      filters: ref.watch(accountsFiltersProvider),
    );
  }

  @override
  Future<Paged<FinancialAccount>> fetch(
    AccountsQuery query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(accountsRepositoryProvider)
      .page(query.params(page: page), cancelToken: cancelToken);

  @override
  Object? idOf(FinancialAccount item) => item.id.isEmpty ? null : item.id;

  /// The filter sheet's live "Show N accounts": [draft] with the current
  /// search (size=1), so the number matches what Show lists.
  Future<int> count(AccountsFilters draft, CancelToken cancelToken) => ref
      .read(accountsRepositoryProvider)
      .count(
        query.copyWith(filters: draft).params(size: 1),
        cancelToken: cancelToken,
      );
}

/// After an account is created or changed: the money and ledger lookups read
/// again and Financial accounts reads page 1. Takes the container so a save
/// that lands after its sheet closed still reaches them.
void accountsChanged(ProviderContainer container) {
  accountLookupsChanged(container);
  accountsListChanged(container);
}

/// The pickers' lookups only; a delete reloads them at once and the list
/// once its row has faded out.
void accountLookupsChanged(ProviderContainer container) => container
  ..invalidate(ledgerAccountsProvider)
  ..invalidate(ledgersProvider);

void accountsListChanged(ProviderContainer container) => container
    .read(financeChangedProvider(FinanceTopic.accounts).notifier)
    .bump();
