import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';

enum FilterOperator {
  contains('CONTAINS'),
  equals('EQUALS'),
  inList('IN'),
  atLeast('GREATER_THAN_OR_EQUAL'),
  atMost('LESS_THAN_OR_EQUAL'),
  below('LESS_THAN');

  const FilterOperator(this.wire);
  final String wire;
}

@immutable
class ListFilter {
  const ListFilter(this.field, this.operator, this.value);

  /// IN as the services read it: ONE entry whose value is the ids joined
  /// with commas (several IN entries AND together and match nothing).
  factory ListFilter.inList(String field, Iterable<Object> values) =>
      ListFilter(field, FilterOperator.inList, values.join(','));

  final String field;
  final FilterOperator operator;
  final Object value;

  String get _wireValue => value is Iterable
      ? (value as Iterable).join(',')
      : value is DateTime
      ? isoDate(value as DateTime)
      : '$value';

  @override
  bool operator ==(Object other) =>
      other is ListFilter &&
      other.field == field &&
      other.operator == operator &&
      other._wireValue == _wireValue;

  @override
  int get hashCode => Object.hash(field, operator, _wireValue);
}

/// The JSON `query` header used by /subscription/*, /device/* and /process
/// (portal: data-table-v2). Every value is sent as a string, IN as one
/// comma-joined entry, `filters` left out when empty, and characters past
/// 0x7E escaped (header values aren't UTF-8 safe). Pass a [sortField]:
/// without one the services return rows in database order.
@immutable
class ListQuery {
  const ListQuery({
    this.page = 1,
    this.size = 20,
    this.sortField,
    this.descending = true,
    this.filters = const [],
  });

  final int page;
  final int size;
  final String? sortField;
  final bool descending;
  final List<ListFilter> filters;

  ListQuery countOnly() => copyWith(page: 1, size: 1);

  ListQuery copyWith({
    int? page,
    int? size,
    String? sortField,
    bool? descending,
    List<ListFilter>? filters,
  }) => ListQuery(
    page: page ?? this.page,
    size: size ?? this.size,
    sortField: sortField ?? this.sortField,
    descending: descending ?? this.descending,
    filters: filters ?? this.filters,
  );

  ListQuery nextPage() => copyWith(page: page + 1);

  /// The same query on page [page].
  ListQuery onPage(int page) => copyWith(page: page);

  /// One CONTAINS per field with the same trimmed [term] (the services OR
  /// filters whose values are all equal); none when blank.
  static List<ListFilter> search(String? term, List<String> fields) {
    final value = term?.trim() ?? '';
    if (value.isEmpty) return const [];
    return [
      for (final field in fields)
        ListFilter(field, FilterOperator.contains, value),
    ];
  }

  /// `field ≥ from` and `field < to + 1 day`, both 'yyyy-MM-dd': the values
  /// always differ, so they AND, and the end day is fully included. Empty
  /// when either end is missing.
  static List<ListFilter> dateRange(
    String field,
    DateTime? from,
    DateTime? to,
  ) {
    if (from == null || to == null) return const [];
    return [
      ListFilter(field, FilterOperator.atLeast, isoDate(from)),
      ListFilter(field, FilterOperator.below, isoDate(addDays(to, 1))),
    ];
  }

  Map<String, String> toHeaders() => {'query': _asciiJson(_json())};

  Map<String, Object?> _json() => {
    'page': page,
    'size': size,
    if (sortField != null)
      'sort': {'field': sortField, 'direction': descending ? 'DESC' : 'ASC'},
    if (filters.isNotEmpty)
      'filters': [
        for (final f in filters)
          {
            'field': f.field,
            'operator': f.operator.wire,
            'value': f._wireValue,
          },
      ],
  };

  static String _asciiJson(Object? value) {
    final json = jsonEncode(value);
    final out = StringBuffer();
    for (final unit in json.codeUnits) {
      if (unit > 0x7E) {
        out.write('\\u${unit.toRadixString(16).padLeft(4, '0')}');
      } else {
        out.writeCharCode(unit);
      }
    }
    return out.toString();
  }

  @override
  bool operator ==(Object other) =>
      other is ListQuery &&
      other.page == page &&
      other.size == size &&
      other.sortField == sortField &&
      other.descending == descending &&
      listEquals(other.filters, filters);

  @override
  int get hashCode =>
      Object.hash(page, size, sortField, descending, Object.hashAll(filters));
}
