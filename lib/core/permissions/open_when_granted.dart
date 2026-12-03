import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/permissions/permissions_providers.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';

bool _opening = false;

/// Hub rows whose scopes failed to load ask again (call it once the hub
/// shows, and before waiting on a tap).
void retryFailedScopes(WidgetRef ref, Iterable<String> aliases) {
  for (final alias in aliases) {
    final scopes = routeScopesProvider(alias);
    if (ref.exists(scopes) && ref.read(scopes).hasError) {
      ref.invalidate(scopes);
    }
  }
}

/// Opens [location] once the router lets [gate] through, so a tap while the
/// scopes load waits instead of bouncing back to the hub (the Inventory
/// hub's behaviour). [granted] reads what the router reads now (e.g.
/// `ref.read(reportsAccessProvider).allows(gate)`). One open at a time; a
/// failed scope load shows the list refresh toast. [push] pushes instead of
/// `go`.
///
/// ```dart
/// onTap: () => unawaited(openWhenGranted(
///   context, ref,
///   gate: ReportsGates.clientLoans,
///   granted: () => ref.read(reportsAccessProvider).allows(
///     ReportsGates.clientLoans,
///   ),
///   location: Routes.clientLoans,
///   retryAliases: ReportsGates.stockAndLoansAliases,
/// )),
/// ```
Future<void> openWhenGranted(
  BuildContext context,
  WidgetRef ref, {
  required Gate gate,
  required bool Function() granted,
  required String location,
  bool push = false,
  Iterable<String> retryAliases = const [],
}) async {
  if (_opening) return;
  if (!granted()) {
    _opening = true;
    try {
      retryFailedScopes(ref, {...retryAliases, gate.route});
      await ref.read(routeScopesProvider(gate.route).future);
    } catch (error) {
      if (context.mounted) {
        final l10n = context.l10n;
        showUmoToast(
          context,
          isOfflineError(error)
              ? l10n.listRefreshOfflineLead
              : l10n.listRefreshFailedLead,
          error: true,
        );
      }
      return;
    } finally {
      _opening = false;
    }
    if (!context.mounted || !granted()) return;
  }
  if (push) {
    unawaited(context.push(location));
  } else {
    context.go(location);
  }
}
