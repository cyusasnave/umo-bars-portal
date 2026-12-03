import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/permissions/permissions_providers.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';

/// The Admin tab root (`Routes.admin`, Canvas 7 Main): navigation only.
/// New employee (+ badge) and Edit business open their full-screen forms;
/// one flat card of the four portal menus, each shown with READ on its alias
/// and every menu above it. A row opens once the router's scopes grant it.
class AdminHubScreen extends ConsumerStatefulWidget {
  const AdminHubScreen({super.key});

  @override
  ConsumerState<AdminHubScreen> createState() => _AdminHubScreenState();
}

class _AdminHubScreenState extends ConsumerState<AdminHubScreen> {
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _retryFailedScopes();
    });
  }

  void _retryFailedScopes() {
    for (final alias in AdminGates.hubRoutes) {
      final scopes = routeScopesProvider(alias);
      if (ref.exists(scopes) && ref.read(scopes).hasError) {
        ref.invalidate(scopes);
      }
    }
  }

  /// Opens a screen once the router lets [gate] through, so it never
  /// redirects back here.
  Future<void> _open(Gate gate, String location) async {
    if (_opening) return;
    bool granted() => ref.read(adminAccessProvider).allows(gate);
    if (!granted()) {
      _opening = true;
      try {
        _retryFailedScopes();
        await ref.read(routeScopesProvider(gate.route).future);
      } catch (error) {
        if (mounted) {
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
      if (!mounted || !granted()) return;
    }
    context.go(location);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    bool? reads(String alias) => ref.watch(menuCanReadPathProvider(alias));
    bool can(CreateGates gates) =>
        ref.watch(allowsCreateProvider(gates)) == true;

    // A scopes request that failed (not one being asked again) hides the
    // actions it gates; the notice offers to ask again (critic 45). Only
    // aliases that gate something here count: the two quick actions', and
    // the others once their row is shown.
    Object? scopesError;
    for (final alias in AdminGates.hubRoutes) {
      final gatesAction =
          alias == AdminGates.employeesRoute ||
          alias == AdminGates.businessProfileRoute;
      if (!gatesAction && reads(alias) != true) continue;
      final scopes = ref.watch(routeScopesProvider(alias));
      if (scopes.hasError && !scopes.isLoading) {
        scopesError ??= scopes.error;
      }
    }

    final actions = [
      if (can(AdminGates.newEmployee))
        QuickAction(
          icon: Symbols.person_rounded,
          first: l10n.admNewEmployeeFirst,
          second: l10n.admNewEmployeeSecond,
          semanticLabel: l10n.admNewEmployeeA11y,
          adds: true,
          onTap: () => unawaited(
            context.push(
              Routes.adminEmployeeNew,
              extra: l10n.titleAdministration,
            ),
          ),
        ),
      if (can(AdminGates.editBusiness))
        QuickAction(
          icon: Symbols.storefront_rounded,
          first: l10n.admEditBusinessFirst,
          second: l10n.admEditBusinessSecond,
          semanticLabel: l10n.admEditBusinessA11y,
          onTap: () => unawaited(context.push(Routes.adminBusinessEdit)),
        ),
    ];

    final rows = <(bool?, HubItem)>[
      for (final (gate, location, icon, title) in [
        (
          AdminGates.businessProfile,
          Routes.adminBusinessProfile,
          Symbols.storefront_rounded,
          l10n.admBusinessProfile,
        ),
        (
          AdminGates.employees,
          Routes.adminEmployees,
          Symbols.group_rounded,
          l10n.admEmployees,
        ),
        (
          AdminGates.permissions,
          Routes.adminPermissions,
          Symbols.admin_panel_settings_rounded,
          l10n.admPermissions,
        ),
        (
          AdminGates.activityLogs,
          Routes.adminActivityLogs,
          Symbols.history_rounded,
          l10n.admActivityLogs,
        ),
      ])
        (
          reads(gate.route),
          HubItem(
            icon: icon,
            title: title,
            onTap: () => unawaited(_open(gate, location)),
          ),
        ),
    ];
    final items = [
      for (final (readable, item) in rows)
        if (readable == true) item,
    ];
    // Only once the menu has answered for every row, so the card never
    // flashes while it loads.
    final noAccess =
        items.isEmpty &&
        actions.isEmpty &&
        rows.every((row) => row.$1 == false);

    return TabRootScaffold(
      title: l10n.titleAdministration,
      children: [
        if (scopesError != null) ...[
          InlineNotice(
            lead: isOfflineError(scopesError)
                ? l10n.listRefreshOfflineLead
                : l10n.listRefreshFailedLead,
            actionLabel: l10n.tryAgain,
            onAction: _retryFailedScopes,
          ),
          const SizedBox(height: 20),
        ],
        if (actions.isNotEmpty)
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.homeQuickActionsA11y,
            child: QuickActionsRow(actions: actions),
          ),
        if (items.isNotEmpty) ...[
          if (actions.isNotEmpty) const SizedBox(height: 32),
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.titleAdministration,
            child: HubList(items: items),
          ),
        ],
        if (noAccess)
          StateCard(
            variant: StateCardVariant.compact,
            icon: Symbols.shield_person_rounded,
            title: l10n.admNoAccessTitle,
            body: l10n.admNoAccessBody,
          ),
      ],
    );
  }
}
