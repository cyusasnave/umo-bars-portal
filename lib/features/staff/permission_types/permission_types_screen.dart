import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/staff/permission_types/permission_types_section.dart';
import 'package:umo_bars_portal/features/staff/resources/application/resources_providers.dart';
import 'package:umo_bars_portal/features/staff/shared/data/access_requests.dart';

/// A resource's permission types (Routes.staffResourcePermissionTypes),
/// pushed from the resource sheet's Permission types row with the tab bar
/// kept (owner decision 4): the large title "Permission types" over the
/// resource's name, then the "Only on {resource}" section with New and
/// Remove. Opened without [resourceName] (a deep link), the name comes from
/// the tree.
class PermissionTypesScreen extends ConsumerWidget {
  const PermissionTypesScreen({
    super.key,
    required this.resourceId,
    this.resourceName,
  });

  final String resourceId;
  final String? resourceName;

  Future<void> _refresh(WidgetRef ref) async {
    try {
      ref.invalidate(staffResourceScopesProvider(resourceId));
      await ref.read(staffResourceScopesProvider(resourceId).future);
    } catch (_) {
      // The error shows in place of the section.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final known = resourceName?.trim() ?? '';
    final AsyncValue<ResourceNode?> node = known.isNotEmpty
        ? const AsyncData(null)
        : ref.watch(staffResourceNodeProvider(resourceId));
    final name = known.isNotEmpty ? known : node.value?.name;
    final scopes = ref.watch(staffResourceScopesProvider(resourceId));

    final Widget body;
    if (known.isEmpty && node is AsyncData<ResourceNode?> && name == null) {
      body = StateCard(
        variant: StateCardVariant.compact,
        icon: Symbols.search_off_rounded,
        title: l10n.staffResourceGone,
      );
    } else if (known.isEmpty && node.hasError && !node.isLoading) {
      body = ErrorStateView(
        error: node.error!,
        onRetry: () => ref.invalidate(staffResourceNodeProvider(resourceId)),
        errorTitle: l10n.staffPermTypesErrorTitle,
      );
    } else if (name == null) {
      body = _skeleton(l10n);
    } else {
      body = AsyncBody<List<StaffScope>>(
        value: scopes,
        onRetry: () => ref.invalidate(staffResourceScopesProvider(resourceId)),
        loading: _skeleton(l10n),
        error: (error, retry) => ErrorStateView(
          error: error,
          onRetry: retry,
          errorTitle: l10n.staffPermTypesErrorTitle,
        ),
        data: (_) =>
            PermissionTypesSection(resourceId: resourceId, resourceName: name),
      );
    }

    return PushedScaffold(
      title: l10n.staffPermTypesTitle,
      subtitle: name,
      subtitleGap: 4,
      backLabel: l10n.staffResourcesBack,
      spacing: 14,
      onRefresh: () => _refresh(ref),
      children: [body],
    );
  }

  Widget _skeleton(AppLocalizations l10n) => ListSkeleton(
    label: l10n.staffPermTypesLoadingA11y,
    rows: 2,
    trailing: false,
  );
}
