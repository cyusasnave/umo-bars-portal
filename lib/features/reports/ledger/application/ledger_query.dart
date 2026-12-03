import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/utils/period.dart';

/// The general ledger's and the transactions' two filters (the portal's
/// only ones besides the dates): a calendar [year] and a product or
/// other-income category, sent as `year` and `categoryId`. The category's
/// [categoryName] is kept for its chip.
@immutable
class LedgerFilters {
  const LedgerFilters({this.year, this.categoryId, this.categoryName});

  static const none = LedgerFilters();

  final int? year;
  final String? categoryId;
  final String? categoryName;

  bool get isEmpty => year == null && categoryId == null;

  /// The filter button's badge: the period isn't counted.
  int get count => (year == null ? 0 : 1) + (categoryId == null ? 0 : 1);

  LedgerFilters withYear(int? year) => LedgerFilters(
    year: year,
    categoryId: categoryId,
    categoryName: categoryName,
  );

  LedgerFilters withCategory(String? id, String? name) => LedgerFilters(
    year: year,
    categoryId: id,
    categoryName: id == null ? null : name,
  );

  Map<String, Object?> toQuery() => {'year': year, 'categoryId': categoryId};

  @override
  bool operator ==(Object other) =>
      other is LedgerFilters &&
      other.year == year &&
      other.categoryId == categoryId &&
      other.categoryName == categoryName;

  @override
  int get hashCode => Object.hash(year, categoryId, categoryName);
}

/// What a ledger list shows: the screen's [period] (null until T is known),
/// the trimmed [search] and the [filters].
@immutable
class LedgerQuery {
  const LedgerQuery({
    this.period,
    this.search = '',
    this.filters = LedgerFilters.none,
  });

  final Period? period;
  final String search;
  final LedgerFilters filters;

  bool get allTime => period == null || (period!.preset?.isOpenEnded ?? false);

  /// Page [page] of [size] rows with everything the server filters on.
  ListParams params({int page = 1, int size = 20}) {
    final params = ListParams(
      page: page,
      size: size,
      search: search.isEmpty ? null : search,
      filters: filters.toQuery(),
    );
    return period?.applyTo(params) ?? params;
  }

  @override
  bool operator ==(Object other) =>
      other is LedgerQuery &&
      other.period == period &&
      other.search == search &&
      other.filters == filters;

  @override
  int get hashCode => Object.hash(period, search, filters);
}

/// A screen's typed search, trimmed; dropped when the screen closes.
class LedgerSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String text) {
    final trimmed = text.trim();
    if (trimmed != state) state = trimmed;
  }
}

/// A screen's applied filters; dropped when the screen closes.
class LedgerFiltersNotifier extends Notifier<LedgerFilters> {
  @override
  LedgerFilters build() => LedgerFilters.none;

  void apply(LedgerFilters filters) => state = filters;

  void clear() => state = LedgerFilters.none;
}

/// [LedgerSearch] for one ledger's transactions (family key: the ledger).
class LedgerSearchFor extends LedgerSearch {
  LedgerSearchFor(this.ledgerId);

  final String ledgerId;
}

/// [LedgerFiltersNotifier] for one ledger's transactions.
class LedgerFiltersFor extends LedgerFiltersNotifier {
  LedgerFiltersFor(this.ledgerId);

  final String ledgerId;
}
