import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/list_count_footer.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/features/admin/roles/presentation/role_form_sheet.dart';
import 'package:umo_bars_portal/features/admin/roles/presentation/role_rows.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_providers.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';

/// Role permissions (Canvas 7), pushed from the Employees list's row (tab
/// bar kept): every role from GET /administration/user/role in API order
/// (by name), each opening its details; "+" (CREATE employees) opens New
/// role. Roles are global, so a business switch keeps the screen and
/// reloads it. Every create, update and delete reloads it.
class RolesScreen extends ConsumerStatefulWidget {
  const RolesScreen({super.key});

  @override
  ConsumerState<RolesScreen> createState() => _RolesScreenState();
}

class _RolesScreenState extends ConsumerState<RolesScreen> {
  bool _inFlow = false;

  Future<void> _newRole() async {
    if (_inFlow) return;
    _inFlow = true;
    try {
      final saved = await showRoleFormSheet(context);
      if (saved == null || !mounted) return;
      showUmoToast(context, context.l10n.roleAdded);
    } finally {
      _inFlow = false;
    }
  }

  void _open(AdminRole role) =>
      unawaited(context.push(Routes.adminRole(role.id), extra: role));

  Future<void> _refresh() async {
    try {
      ref.invalidate(adminRolesProvider);
      await ref.read(adminRolesProvider.future);
    } catch (_) {
      // The state card or the notice says what went wrong.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(adminRolesProvider);
    final canCreate =
        ref.watch(allowsCreateProvider(AdminGates.newRole)) == true;

    return PushedScaffold(
      title: l10n.empRolePermissions,
      backLabel: l10n.backTo(l10n.admEmployees),
      spacing: 14,
      collapsingTitle: true,
      onRefresh: _refresh,
      actions: [
        if (canCreate)
          UmoCircleButton.compact(
            icon: Symbols.add_rounded,
            label: l10n.roleNew,
            onTap: () => unawaited(_newRole()),
          ),
      ],
      children: _body(async),
    );
  }

  List<Widget> _body(AsyncValue<List<AdminRole>> async) {
    final l10n = context.l10n;
    void retry() => ref.invalidate(adminRolesProvider);
    final roles = async.value;
    if (roles == null) {
      if (async.hasError && !async.isLoading) {
        return [
          ErrorStateView(
            error: async.error!,
            onRetry: retry,
            errorTitle: l10n.roleLoadError,
          ),
        ];
      }
      return [ListSkeleton(label: l10n.listLoadingA11y, trailing: false)];
    }
    return [
      if (async.hasError && !async.isLoading)
        InlineNotice(
          lead: isOfflineError(async.error)
              ? l10n.listRefreshOfflineLead
              : l10n.listRefreshFailedLead,
          body: l10n.listRefreshStaleBody,
          actionLabel: l10n.tryAgain,
          onAction: retry,
        ),
      if (roles.isEmpty)
        StateCard(
          variant: StateCardVariant.list,
          icon: Symbols.shield_person_rounded,
          title: l10n.roleEmpty,
        )
      else
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RolesCard(roles: roles, onOpen: _open),
            ListCountFooter(l10n.roleCount(roles.length)),
          ],
        ),
    ];
  }
}
