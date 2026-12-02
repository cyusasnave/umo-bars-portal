/// Null for an empty or blank field (sent as null, read as "Not added").
String? optionalText(String raw) {
  final value = raw.trim();
  return value.isEmpty ? null : value;
}

/// The same name written twice (trimmed, case-insensitive), e.g. a picker's
/// selected row or Edit's prefill matched by name. False when either is
/// missing.
bool sameName(String? a, String? b) =>
    a != null &&
    b != null &&
    a.trim().isNotEmpty &&
    a.trim().toLowerCase() == b.trim().toLowerCase();

/// A search on the phone (unpaged pickers): true when any of [fields]
/// contains [query], trimmed and ignoring case. An empty query matches.
bool matchesSearch(String query, Iterable<String?> fields) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  return fields.any((f) => f != null && f.toLowerCase().contains(q));
}

/// A file's name from its URL's last path segment, decoded
/// ("…/uploads/invoice%2012.pdf" → "invoice 12.pdf"); the whole URL when it
/// has none.
String fileNameFromUrl(String url) {
  final uri = Uri.tryParse(url.trim());
  final segments = uri?.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments == null || segments.isEmpty) return url.trim();
  return segments.last;
}

/// A file name's extension in lower case ("pdf"), or '' without one.
String fileExtension(String name) {
  final dot = name.lastIndexOf('.');
  if (dot < 0 || dot == name.length - 1) return '';
  return name.substring(dot + 1).toLowerCase();
}
