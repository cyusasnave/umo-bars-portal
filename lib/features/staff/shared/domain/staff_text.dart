/// An API enum or lookup name for display: 'SEMI_ANNUAL' → 'Semi annual',
/// 'PARTIALLY_PAID' → 'Partially paid'. Names already in mixed case ('Role
/// policy', 'iOS') are only trimmed. Empty for null.
String enumLabel(String? raw) {
  final text = raw?.trim() ?? '';
  if (text.isEmpty) return '';
  if (text.contains(RegExp('[a-z]')) && !text.contains('_')) return text;
  final words = text.replaceAll('_', ' ').replaceAll(RegExp(r'\s+'), ' ');
  final lower = words.toLowerCase();
  return lower[0].toUpperCase() + lower.substring(1);
}

/// The last [keep] characters behind dots: '•••• 4242'. Null when blank.
String? maskTail(String? raw, {int keep = 4, String dots = '•••• '}) {
  final text = raw?.replaceAll(RegExp(r'\s'), '') ?? '';
  if (text.isEmpty) return null;
  final tail = text.length <= keep ? text : text.substring(text.length - keep);
  return '$dots$tail';
}

/// A permission type name as it is saved (Canvas 8 PermissionTypes): upper
/// case, every run of characters outside A–Z and 0–9 turned into '_', '_'
/// trimmed at both ends. 'Complete pending purchases' →
/// 'COMPLETE_PENDING_PURCHASES'.
String normalizePermissionTypeName(String raw) => raw
    .toUpperCase()
    .replaceAll(RegExp('[^A-Z0-9]+'), '_')
    .replaceAll(RegExp(r'^_+|_+$'), '');

/// Longest saved permission type name (authz column).
const kPermissionTypeMaxLength = 45;
