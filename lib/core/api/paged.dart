import 'envelope.dart';

class Pagination {
  const Pagination({
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.totalElements,
    required this.last,
  });

  /// `pageNumber` is 1-based. The out-of-stock report sends `number` instead.
  factory Pagination.fromJson(JsonMap json, {int fallbackSize = 0}) {
    final page = _int(json['pageNumber'] ?? json['number']) ?? 1;
    final totalPages = _int(json['totalPages']) ?? 0;
    return Pagination(
      pageNumber: page,
      pageSize: _int(json['pageSize']) ?? fallbackSize,
      totalPages: totalPages,
      totalElements: _int(json['totalElements']) ?? 0,
      last: json['last'] is bool ? json['last'] as bool : page >= totalPages,
    );
  }

  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final int totalElements;
  final bool last;
}

class Paged<T> {
  const Paged({
    required this.items,
    required this.pagination,
    this.metadata = const {},
    this.rawMetadata = const {},
  });

  factory Paged.fromJson(Object? body, T Function(JsonMap json) fromJson) {
    final json = asJsonMap(body);
    final items = decodeList(body, fromJson);
    return Paged(
      items: items,
      pagination: Pagination.fromJson(
        asJsonMap(json['pagination']),
        fallbackSize: items.length,
      ),
      metadata: _numbers(json['metadata']),
      rawMetadata: _raw(json['metadata']),
    );
  }

  final List<T> items;
  final Pagination pagination;

  /// Totals the server adds to some lists; shown only when present.
  final Map<String, num> metadata;

  /// [metadata] as sent, strings kept: the reports' totals arrive as
  /// formatted text ("RWF -50,000"), which [metadata] drops. Read it with
  /// [RawMetadata.metaNumber] / [RawMetadata.metaText].
  final Map<String, Object?> rawMetadata;

  bool get hasMore => !pagination.last;
  int get totalElements => pagination.totalElements;
}

int? _int(Object? value) => switch (value) {
  int v => v,
  num v => v.toInt(),
  String v => int.tryParse(v),
  _ => null,
};

Map<String, num> _numbers(Object? value) {
  if (value is! Map) return const {};
  final result = <String, num>{};
  for (final entry in value.entries) {
    final v = entry.value;
    final n = v is num ? v : (v is String ? num.tryParse(v) : null);
    if (n != null) result[entry.key.toString()] = n;
  }
  return result;
}

Map<String, Object?> _raw(Object? value) {
  if (value is! Map) return const {};
  return Map.unmodifiable({
    for (final entry in value.entries) entry.key.toString(): entry.value,
  });
}

/// Reading [Paged.rawMetadata] (and the copies lists keep of it).
extension RawMetadata on Map<String, Object?> {
  /// A number, or a plain numeric string ("1,200"); null when missing or
  /// not a plain number (a formatted amount such as "RWF 1,200" is text).
  num? metaNumber(String key) => switch (this[key]) {
    num v => v,
    String v => num.tryParse(v.replaceAll(',', '').trim()),
    _ => null,
  };

  /// The value as text, exactly as sent ("RWF -50,000"); a number as its
  /// digits; null when missing or blank.
  String? metaText(String key) {
    final value = this[key];
    if (value == null || value is Map || value is List) return null;
    final text = '$value'.trim();
    return text.isEmpty ? null : text;
  }
}
