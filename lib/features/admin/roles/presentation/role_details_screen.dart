import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/admin/roles/presentation/permission_tree_card.dart';
import 'package:umo_bars_portal/features/admin/roles/presentation/role_actions_sheet.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_providers.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_signals.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/admin_errors.dart';

/// A role's permissions (Canvas 7), pushed from Role permissions with the
/// row as `extra` (tab bar kept). The header (name, description) shows at
/// once from the row, or from GET /auth/role/{id} on a deep link; the tree
/// is GET /access/resource/role/{id}, one card per top-level menu, view
/// only. ⋯ offers Edit role, Change permissions and Delete role. A 404
/// says the role no longer exists and hides ⋯. After a permission change
/// elsewhere the tree reloads when this screen shows again.
class RoleDetailsScreen extends ConsumerStatefulWidget {
  const RoleDetailsScreen({super.key, required this.roleId, this.seed});

  final String roleId;

  /// The list row (an [AdminRole]); null on a deep link, and after the
  /// router refreshes (go_router drops object extras).
  final Object? seed;

  @override
  ConsumerState<RoleDetailsScreen> createState() => _RoleDetailsScreenState();
}

class _RoleDetailsScreenState extends ConsumerState<RoleDetailsScreen> {
  AdminRole? _seed;

  /// The role as last saved from Update role.
  AdminRole? _edited;

  /// A permission changed while another screen covered this one.
  bool _treeStale = false;
  bool _reloadScheduled = false;
  bool _goneReported = false;
  bool _inFlow = false;

  /// After a delete: the page slides away showing the role as it was.
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _takeSeed(widget.seed);
  }

  @override
  void didUpdateWidget(RoleDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _takeSeed(widget.seed);
  }

  void _takeSeed(Object? seed) {
    if (_seed == null && seed is AdminRole && seed.id == widget.roleId) {
      _seed = seed;
    }
  }

  AdminRole? get _known => _edited ?? _seed;

  Future<void> _refresh() async {
    if (_known == null) ref.invalidate(roleProvider(widget.roleId));
    try {
      ref.invalidate(roleTreeProvider(widget.roleId));
      await ref.read(roleTreeProvider(widget.roleId).future);
    } catch (_) {
      // The state card or the notice says what went wrong.
    }
  }

  void _retry() {
    if (_known == null) ref.invalidate(roleProvider(widget.roleId));
    ref.invalidate(roleTreeProvider(widget.roleId));
  }

  void _reloadWhenShown(bool onstage) {
    if (!_treeStale || !onstage || _reloadScheduled) return;
    _reloadScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _reloadScheduled = false;
      if (!mounted || !_treeStale) return;
      _treeStale = false;
      ref.invalidate(roleTreeProvider(widget.roleId));
    });
  }

  /// A 404: the list underneath reloads once, so the row is gone on back.
  void _reportGone() {
    if (_goneReported) return;
    _goneReported = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.afterRoleChange();
    });
  }

  Future<void> _actions(AdminRole role, RoleActionGates gates) async {
    if (_inFlow) return;
    _inFlow = true;
    try {
      final result = await runRoleActions(context, ref, role, gates);
      if (!mounted || result == null) return;
      final l10n = context.l10n;
      switch (result) {
        case RoleEdited(role: final saved):
          setState(() {
            _edited = AdminRole(
              id: role.id,
              name: saved.name,
              description: saved.description,
            );
          });
          showUmoToast(context, l10n.roleUpdated);
        case RoleChangePermissions():
          unawaited(context.push(Routes.adminPermissions, extra: role.name));
        case RoleRemoved(:final gone):
          await umoSheetsClosed();
          if (!mounted) return;
          final messenger = context;
          setState(() => _leaving = true);
          Navigator.of(context).pop();
          if (messenger.mounted) {
            showUmoToast(
              messenger,
              gone ? l10n.roleGone : l10n.roleDeleted,
              error: gone,
            );
          }
      }
    } finally {
      _inFlow = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = widget.roleId;
    ref.listen(permissionsChangedProvider, (_, _) {
      _treeStale = true;
      if (mounted) {
        _reloadWhenShown(TickerMode.getValuesNotifier(context).value.enabled);
      }
    });
    _reloadWhenShown(TickerMode.valuesOf(context).enabled);

    final known = _known;
    final header = known == null ? ref.watch(roleProvider(id)) : null;
    final role = known ?? header?.value;
    final tree = ref.watch(roleTreeProvider(id));
    final gates = watchRoleActionGates(ref);

    final treeSettled = !tree.isLoading;
    final gone =
        (tree.hasError && treeSettled && isAdminGone(tree.error)) ||
        (header != null &&
            header.hasError &&
            !header.isLoading &&
            isAdminGone(header.error));
    if (gone && !_leaving) _reportGone();

    final List<Widget> body;
    if (_leaving) {
      body = [?_treeCards(tree.value)];
    } else if (gone) {
      body = [
        StateCard(
          variant: StateCardVariant.compact,
          liveRegion: true,
          icon: Symbols.shield_person_rounded,
          title: l10n.roleGone,
          actionLabel: l10n.back,
          onAction: () => Navigator.of(context).maybePop(),
        ),
      ];
    } else if (header != null &&
        header.hasError &&
        !header.isLoading &&
        role == null) {
      body = [ErrorStateView(error: header.error!, onRetry: _retry)];
    } else {
      body = _treeBody(tree);
    }

    return PushedScaffold(
      title: role?.name ?? '',
      subtitle: role?.description,
      subtitleGap: 4,
      backLabel: l10n.backTo(l10n.empRolePermissions),
      spacing: 14,
      collapsingTitle: true,
      onRefresh: gone || _leaving ? null : _refresh,
      actions: [
        if (role != null && gates.any && !gone && !_leaving)
          UmoCircleButton.compact(
            icon: Symbols.more_horiz_rounded,
            label: l10n.moreActionsA11y,
            onTap: () => unawaited(_actions(role, gates)),
          ),
      ],
      children: body,
    );
  }

  List<Widget> _treeBody(AsyncValue<List<AccessResource>> tree) {
    final l10n = context.l10n;
    final roots = tree.value;
    if (roots == null) {
      if (tree.hasError && !tree.isLoading) {
        return [ErrorStateView(error: tree.error!, onRetry: _retry)];
      }
      return const [PermissionTreeSkeleton()];
    }
    return [
      if (tree.hasError && !tree.isLoading)
        InlineNotice(
          lead: isOfflineError(tree.error)
              ? l10n.listRefreshOfflineLead
              : l10n.listRefreshFailedLead,
          body: l10n.listRefreshStaleBody,
          actionLabel: l10n.tryAgain,
          onAction: _retry,
        ),
      if (roots.isEmpty)
        StateCard(
          variant: StateCardVariant.list,
          icon: Symbols.admin_panel_settings_rounded,
          title: l10n.roleTreeEmpty,
        )
      else
        ?_treeCards(roots),
    ];
  }

  Widget? _treeCards(List<AccessResource>? roots) {
    if (roots == null || roots.isEmpty) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        for (final root in roots)
          PermissionTreeCard(key: ValueKey(root.id), root: root),
      ],
    );
  }
}
