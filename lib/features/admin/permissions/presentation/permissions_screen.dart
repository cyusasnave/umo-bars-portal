import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/admin/permissions/presentation/menu_structure_card.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_providers.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';

/// Permissions (Canvas 7 Permissions, menu): the whole resource catalog as
/// GET /access/resource returns it (portal parity), roots by ordering, every
/// parent collapsed. Opened from the hub ("Back to Administration") or from
/// a role's ⋯ › Change permissions ([backLabel] = the role's name). Global:
/// a business switch keeps it open and reads it again.
class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({super.key, this.backLabel});

  final String? backLabel;

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen> {
  final _expanded = <String>{};
  bool _opening = false;

  Future<void> _refresh() async {
    ref.invalidate(accessResourcesProvider);
    try {
      await ref.read(accessResourcesProvider.future);
    } catch (_) {
      // The notice above the card says it.
    }
  }

  void _retry() => ref.invalidate(accessResourcesProvider);

  void _toggle(AccessResource node) => setState(() {
    if (!_expanded.remove(node.id)) _expanded.add(node.id);
  });

  // Not tied to the push future: a router refresh never completes it.
  void _open(AccessResource node) {
    if (_opening || ModalRoute.of(context)?.isCurrent == false) return;
    _opening = true;
    unawaited(
      context.push<Object?>(
        Routes.adminPermissionResource(node.id),
        extra: node,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _opening = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = ref.watch(accessResourcesProvider);
    return PushedScaffold(
      title: l10n.admPermissions,
      backLabel: l10n.backTo(widget.backLabel ?? l10n.titleAdministration),
      spacing: 14,
      collapsingTitle: true,
      onRefresh: _refresh,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: UmoSectionHeader(
            l10n.permMenuStructure,
            caps: true,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
        ),
        AsyncBody<List<AccessResource>>(
          value: value,
          onRetry: _retry,
          gap: 14,
          loading: MenuStructureSkeleton(label: l10n.listLoadingA11y),
          error: (error, retry) => ErrorStateView(
            variant: StateCardVariant.list,
            error: error,
            onRetry: retry,
            errorTitle: l10n.permLoadError,
          ),
          data: (roots) => roots.isEmpty
              ? StateCard(
                  variant: StateCardVariant.list,
                  icon: Symbols.account_tree_rounded,
                  title: l10n.permMenusEmpty,
                )
              : MenuStructureCard(
                  roots: roots,
                  expanded: _expanded,
                  onToggle: _toggle,
                  onOpen: _open,
                ),
        ),
      ],
    );
  }
}
