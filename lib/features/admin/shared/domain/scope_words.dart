import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/menu_resource.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_models.dart';

/// The fixed order of scopes everywhere (role details' chips, the subject
/// switches), since the server sends them in no defined order (critic 10).
/// Codes not listed follow, A–Z.
const scopeOrder = [
  Scope.read,
  Scope.create,
  Scope.update,
  Scope.delete,
  Scope.export,
  Scope.viewActivityLogs,
  Scope.lockAndUnlock,
];

int compareScopeCodes(String a, String b) {
  final x = a.toUpperCase();
  final y = b.toUpperCase();
  final i = scopeOrder.indexOf(x);
  final j = scopeOrder.indexOf(y);
  if (i >= 0 && j >= 0) return i.compareTo(j);
  if (i >= 0) return -1;
  if (j >= 0) return 1;
  return x.compareTo(y);
}

List<String> sortScopeCodes(Iterable<String> codes) =>
    codes.toList()..sort(compareScopeCodes);

List<AccessScope> sortScopes(Iterable<AccessScope> scopes) =>
    scopes.toList()..sort((a, b) => compareScopeCodes(a.code, b.code));

/// Role details' chips: every granted scope but READ, in [scopeOrder].
List<String> chipScopeCodes(AccessResource node) =>
    sortScopeCodes(node.grantedScopes.where((c) => c != Scope.read));

/// `VIEW_ACTIVITY_LOGS` → "View activity logs".
String sentenceCaseScope(String code) {
  final words = code.trim().toLowerCase().replaceAll('_', ' ');
  final text = words.replaceAll(RegExp(r'\s+'), ' ');
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}

/// A scope's name in words: the ARB name for the known codes, otherwise
/// [sentenceCaseScope] (resource-specific scopes are data).
String scopeWord(AppLocalizations l10n, String code) =>
    switch (code.toUpperCase()) {
      Scope.read => l10n.permScopeRead,
      Scope.create => l10n.permScopeCreate,
      Scope.update => l10n.permScopeUpdate,
      Scope.delete => l10n.permScopeDelete,
      Scope.export => l10n.permScopeExport,
      Scope.viewActivityLogs => l10n.permScopeViewActivityLogs,
      Scope.lockAndUnlock => l10n.permScopeLockAndUnlock,
      Scope.addPermission => l10n.permScopeAddPermission,
      Scope.removePermission => l10n.permScopeRemovePermission,
      'MANAGE_UI_ELEMENTS' => l10n.permScopeManageUiElements,
      _ => sentenceCaseScope(code),
    };

/// What Assign grants: the scope named READ, else the first whose name
/// contains "read", else the first (the portal's rule); null when the
/// resource has no scopes (permNoScopesAssign, nothing is sent).
AccessScope? assignScope(List<AccessScope> scopes) {
  if (scopes.isEmpty) return null;
  for (final scope in scopes) {
    if (scope.code == Scope.read) return scope;
  }
  for (final scope in scopes) {
    if (scope.code.toLowerCase().contains('read')) return scope;
  }
  return scopes.first;
}
