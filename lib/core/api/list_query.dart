import 'dart:convert';

enum FilterOperator {
  contains('CONTAINS'),
  equals('EQUALS'),
  inList('IN'),
  atLeast('GREATER_THAN_OR_EQUAL'),
  atMost('LESS_THAN_OR_EQUAL');

  const FilterOperator(this.wire);
  final String wire;
}

class ListFilter {
  const ListFilter(this.field, this.operator, this.value);

  final String field;
  final FilterOperator operator;
  final Object value;
}

/// The JSON `query` header used by /subscription/plan, /subscription/customer,
/// /device/application* and /process (portal: data-table-v2).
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

  ListQuery countOnly() => ListQuery(
    page: 1,
    size: 1,
    sortField: sortField,
    descending: descending,
    filters: filters,
  );

  Map<String, String> toHeaders() => {'query': jsonEncode(_json())};

  Map<String, Object?> _json() => {
    'page': page,
    'size': size,
    if (sortField != null)
      'sort': {'field': sortField, 'direction': descending ? 'DESC' : 'ASC'},
    'filters': [
      for (final f in filters)
        // The portal sends one IN entry per value.
        if (f.operator == FilterOperator.inList && f.value is Iterable)
          for (final v in f.value as Iterable)
            {'field': f.field, 'operator': f.operator.wire, 'value': v}
        else
          {'field': f.field, 'operator': f.operator.wire, 'value': f.value},
    ],
  };
}
