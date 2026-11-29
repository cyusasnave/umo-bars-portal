import 'package:intl/intl.dart';

/// Query-string lists, as most portal pages send them.
class ListParams {
  const ListParams({
    this.page = 1,
    this.size = 20,
    this.search,
    this.startDate,
    this.endDate,
    this.businessDateFrom,
    this.businessDateTo,
    this.filters = const {},
  });

  final int page;
  final int size;
  final String? search;
  final DateTime? startDate;
  final DateTime? endDate;

  /// Sales and drafts filter by business date instead of calendar date.
  final DateTime? businessDateFrom;
  final DateTime? businessDateTo;

  /// Plain keys; a list value repeats the key (`?seller=a&seller=b`).
  final Map<String, Object?> filters;

  static final _date = DateFormat('yyyy-MM-dd');

  /// The count-only request behind figures and "Show N results".
  ListParams countOnly() => copyWith(page: 1, size: 1);

  ListParams nextPage() => copyWith(page: page + 1);

  ListParams copyWith({int? page, int? size}) => ListParams(
    page: page ?? this.page,
    size: size ?? this.size,
    search: search,
    startDate: startDate,
    endDate: endDate,
    businessDateFrom: businessDateFrom,
    businessDateTo: businessDateTo,
    filters: filters,
  );

  Map<String, dynamic> toQuery() {
    final query = <String, dynamic>{'page': page, 'size': size};
    final term = search?.trim();
    if (term != null && term.isNotEmpty) query['search'] = term;
    if (startDate != null) query['startDate'] = _date.format(startDate!);
    if (endDate != null) query['endDate'] = _date.format(endDate!);
    if (businessDateFrom != null) {
      query['businessDateFrom'] = _date.format(businessDateFrom!);
    }
    if (businessDateTo != null) {
      query['businessDateTo'] = _date.format(businessDateTo!);
    }
    for (final entry in filters.entries) {
      final value = entry.value;
      if (value == null) continue;
      if (value is Iterable && value.isEmpty) continue;
      query[entry.key] = value is Iterable
          ? value.map((v) => '$v').toList()
          : '$value';
    }
    return query;
  }
}
