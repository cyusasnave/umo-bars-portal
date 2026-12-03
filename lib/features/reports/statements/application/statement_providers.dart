import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_repository.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_period.dart';
import 'package:umo_bars_portal/features/reports/statements/data/statement_data.dart';
import 'package:umo_bars_portal/features/reports/statements/data/trial_balance_data.dart';

/// The Year and Category filters of the statements and the trial balance.
/// The category keeps its name for the chip ("Category: Bar"); the query
/// sends only its id.
@immutable
class StatementFilters {
  const StatementFilters({this.year, this.categoryId, this.categoryName});

  static const none = StatementFilters();

  final int? year;
  final String? categoryId;
  final String? categoryName;

  bool get isEmpty => year == null && categoryId == null;

  /// What the filter button's badge counts (the period isn't one).
  int get count => (year == null ? 0 : 1) + (categoryId == null ? 0 : 1);

  StatementFilters withYear(int? year) => StatementFilters(
    year: year,
    categoryId: categoryId,
    categoryName: categoryName,
  );

  StatementFilters withCategory(String? id, String? name) =>
      StatementFilters(year: year, categoryId: id, categoryName: name);

  @override
  bool operator ==(Object other) =>
      other is StatementFilters &&
      other.year == year &&
      other.categoryId == categoryId;

  @override
  int get hashCode => Object.hash(year, categoryId);
}

/// What a statement or trial balance request sends (critic 15, 16):
/// the balance sheet `endDate` / `year` by [asOfQuery]; the others the
/// period's `startDate` / `endDate` (nothing for All time) and `year`; all
/// `categoryId`.
@immutable
class StatementQuery {
  const StatementQuery({
    required this.period,
    this.filters = StatementFilters.none,
    this.asOf = false,
  });

  final Period period;
  final StatementFilters filters;
  final bool asOf;

  Map<String, String> toQuery() => {
    if (asOf)
      ...asOfQuery(period, year: filters.year)
    else ...{
      ...period.dateQuery,
      if (filters.year != null) 'year': '${filters.year}',
    },
    if (filters.categoryId != null) 'categoryId': filters.categoryId!,
  };

  @override
  bool operator ==(Object other) =>
      other is StatementQuery &&
      other.period == period &&
      other.filters == filters &&
      other.asOf == asOf;

  @override
  int get hashCode => Object.hash(period, filters, asOf);
}

/// One statement for the active business. Loading while there is none (a
/// switch is running) and fetched again for a new one; dropped (and its call
/// cancelled) when nobody watches it. GETs retry connection errors only.
final statementProvider = FutureProvider.autoDispose
    .family<StatementData, ({StatementKind kind, StatementQuery query})>((
      ref,
      key,
    ) {
      final businessId = ref.watch(activeBusinessIdProvider);
      if (businessId == null) return Completer<StatementData>().future;
      final currency = ref.watch(currencyCodeProvider);
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      return ref
          .read(reportsRepositoryProvider)
          .get(
            () => StatementRequest(
              kind: key.kind,
              query: key.query.toQuery(),
              businessId: businessId,
              fallbackCurrency: currency,
              cancelToken: cancel,
            ),
          );
    }, retry: noProviderRetry);

/// The trial balance for the active business (as [statementProvider]).
final trialBalanceProvider = FutureProvider.autoDispose
    .family<TrialBalanceData, StatementQuery>((ref, query) {
      final businessId = ref.watch(activeBusinessIdProvider);
      if (businessId == null) return Completer<TrialBalanceData>().future;
      final currency = ref.watch(currencyCodeProvider);
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      return ref
          .read(reportsRepositoryProvider)
          .get(
            () => TrialBalanceRequest(
              query: query.toQuery(),
              businessId: businessId,
              fallbackCurrency: currency,
              cancelToken: cancel,
            ),
          );
    }, retry: noProviderRetry);

/// A deleted category (404 "Product category … does not exist") or another
/// business's (403): the server checks `categoryId` before anything else.
bool isStaleCategoryError(Object? error) =>
    error is NotFoundException || error is ForbiddenException;

/// What a figures screen draws for its current request.
@immutable
class ShownFigures<T> {
  const ShownFigures({
    this.data,
    this.dimmed = false,
    this.error,
    this.refreshError,
  });

  /// Null with no [error]: the skeleton.
  final T? data;

  /// Older figures (another period or filter, or a reload) stay at 70% until
  /// the new ones land (Canvas 9 "Figures change").
  final bool dimmed;

  /// Nothing to show: the error card.
  final Object? error;

  /// A reload failed over figures that stay.
  final Object? refreshError;
}

/// Keeps the last figures a screen showed, so a new period or filter (a new
/// provider) dims them instead of flashing the skeleton. Figures of another
/// business are never shown: a business switch brings the skeleton back.
class FiguresKeeper<T> {
  FiguresKeeper(this.businessOf);

  final String Function(T data) businessOf;
  T? _last;

  /// [handled] errors (a stale category the screen is already dropping)
  /// count as loading.
  ShownFigures<T> resolve(
    AsyncValue<T> value,
    String? businessId, {
    bool Function(Object error)? handled,
  }) {
    final error = value.hasError && !value.isLoading ? value.error : null;
    final failed = error != null && !(handled?.call(error) ?? false);
    final current = value.value;
    if (current != null && businessOf(current) == businessId) {
      _last = current;
      return ShownFigures(
        data: current,
        dimmed: value.isLoading,
        refreshError: failed ? error : null,
      );
    }
    if (failed) return ShownFigures(error: error);
    final last = _last;
    if (last != null && businessOf(last) == businessId) {
      return ShownFigures(data: last, dimmed: true);
    }
    return const ShownFigures();
  }
}
