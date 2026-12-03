import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/passcode/confirm_action.dart';
import 'package:umo_bars_portal/core/widgets/record_sheet.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/staff/resources/application/resources_providers.dart';
import 'package:umo_bars_portal/features/staff/resources/presentation/resource_form_sheet.dart';
import 'package:umo_bars_portal/features/staff/shared/data/access_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_error_text.dart';

/// How the resource flow ended, for the tree (null: closed, or edited).
sealed class ResourceFlowEnd {
  const ResourceFlowEnd();
}

/// A child was added under [parentId]: its top-level ancestor opens.
final class ResourceChildAdded extends ResourceFlowEnd {
  const ResourceChildAdded(this.parentId);

  final String parentId;
}

/// [id] was deleted (or was already gone): its row leaves.
final class ResourceDeleted extends ResourceFlowEnd {
  const ResourceDeleted(this.id);

  final String id;
}

/// Switch policy type was picked: push it for [node].
final class ResourceOpenPolicy extends ResourceFlowEnd {
  const ResourceOpenPolicy(this.node);

  final ResourceNode node;
}

/// The Permission types row was picked: push them for [node].
final class ResourceOpenPermissionTypes extends ResourceFlowEnd {
  const ResourceOpenPermissionTypes(this.node);

  final ResourceNode node;
}

enum _Action { edit, addChild, switchPolicy, permissionTypes, delete }

sealed class _Step {
  const _Step(this.node);

  final ResourceNode node;
}

final class _Details extends _Step {
  const _Details(super.node);
}

final class _Edit extends _Step {
  const _Edit(super.node);
}

final class _AddChild extends _Step {
  const _AddChild(super.node);
}

final class _Delete extends _Step {
  const _Delete(super.node);
}

/// The resource details sheet and what it leads to, one sheet at a time
/// (Canvas 8 ResSheet): Edit resource and Add child resource open the form
/// in its place and come back to it when closed (Edit with the new values
/// and its toast); Delete resource asks for the passcode in its place
/// (Cancel comes back). Switch policy type and Permission types end the
/// flow so the caller pushes them. [index] is the tree on screen; while
/// [filtered], the parent, children and ordering come from the whole tree
/// (a matching child may show at the top level), and nothing opens when it
/// can't load.
Future<ResourceFlowEnd?> runResourceFlow(
  BuildContext context,
  WidgetRef ref, {
  required ResourceNode node,
  required ResourceIndex index,
  required bool filtered,
}) async {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  var whole = index;
  var start = node;
  if (filtered) {
    final keep = container.listen(staffResourceIndexProvider, (_, _) {});
    try {
      whole = await container.read(staffResourceIndexProvider.future);
    } catch (error) {
      // The next tap asks again.
      container.invalidate(staffResourceIndexProvider);
      if (context.mounted) {
        showUmoToast(context, staffErrorText(l10n, error), error: true);
      }
      return null;
    } finally {
      keep.close();
    }
    // The branch stays mounted on another tab; don't open over it.
    if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) {
      return null;
    }
    final found = whole[node.id];
    if (found == null) {
      showUmoToast(context, l10n.staffResourceGone, error: true);
      return ResourceDeleted(node.id);
    }
    start = found;
  }
  return runSheetFlow<_Step, ResourceFlowEnd>(
    context,
    initial: _Details(start),
    step: (step) async {
      switch (step) {
        case _Details(:final node):
          final action = await _showDetails(
            context,
            node: node,
            parent: whole.parentOf(node.id),
            canCreate:
                container.read(allowsProvider(StaffGates.resourceCreate)) ==
                true,
            canUpdate:
                container.read(allowsProvider(StaffGates.resourceUpdate)) ==
                true,
            canDelete:
                container.read(allowsProvider(StaffGates.resourceDelete)) ==
                true,
          );
          return switch (action) {
            null => const SheetStep.done(),
            _Action.edit => SheetStep.next(_Edit(node)),
            _Action.addChild => SheetStep.next(_AddChild(node)),
            _Action.delete => SheetStep.next(_Delete(node)),
            _Action.switchPolicy => SheetStep.done(ResourceOpenPolicy(node)),
            _Action.permissionTypes => SheetStep.done(
              ResourceOpenPermissionTypes(node),
            ),
          };
        case _Edit(:final node):
          final saved = await showResourceFormSheet(
            context,
            mode: ResourceFormMode.update,
            node: node,
          );
          if (saved == null) return SheetStep.next(_Details(node));
          if (context.mounted) {
            showUmoToast(context, l10n.staffResourceUpdatedToast);
          }
          return SheetStep.next(_Details(saved));
        case _AddChild(:final node):
          final saved = await showResourceFormSheet(
            context,
            mode: ResourceFormMode.child,
            parent: node,
          );
          if (saved == null) return SheetStep.next(_Details(node));
          if (context.mounted) {
            showUmoToast(context, l10n.staffResourceAddedToast);
          }
          return SheetStep.done(ResourceChildAdded(node.id));
        case _Delete(:final node):
          final run = await deleteResourceWithPasscode(context, ref, node);
          return switch (run) {
            null => SheetStep.next(_Details(node)),
            PasscodeRunDone() => SheetStep.done(ResourceDeleted(node.id)),
            PasscodeRunGone() => SheetStep.done(ResourceDeleted(node.id)),
          };
      }
    },
  );
}

/// Delete resource behind the passcode. Its direct children move to the
/// top level (the server deletes this resource only, critic 26). Shows the
/// toast; the caller lets the row leave, then calls `resourcesChanged`.
Future<PasscodeRun<void>?> deleteResourceWithPasscode(
  BuildContext context,
  WidgetRef ref,
  ResourceNode node,
) async {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  final kids = node.children.length;
  final run = await runWithPasscode<void>(
    context,
    ref,
    title: l10n.deleteNameTitle(node.name),
    message: kids == 0
        ? l10n.staffPasscodeCantUndo
        : '${l10n.staffResourceDeleteChildren(kids)} '
              '${l10n.staffPasscodeCantUndo}',
    busyLabel: l10n.deleting,
    offlineMessage: l10n.staffOfflineNothingDeleted,
    goneMessage: l10n.staffResourceGone,
    errorText: (e) => staffErrorText(l10n, e),
    action: () =>
        container.read(staffAccessRepositoryProvider).deleteResource(node.id),
  );
  if (run is PasscodeRunDone<void> && context.mounted) {
    showUmoToast(context, l10n.staffResourceDeletedToast);
  }
  return run;
}

/// The grey details sheet: every field of the resource, then the actions
/// the viewer may take (hidden, never dimmed) and the red Delete link.
Future<_Action?> _showDetails(
  BuildContext context, {
  required ResourceNode node,
  required ResourceNode? parent,
  required bool canCreate,
  required bool canUpdate,
  required bool canDelete,
}) {
  final l10n = context.l10n;
  final description = node.description?.trim() ?? '';
  final ordering = node.ordering;
  return showRecordSheet<_Action>(
    context,
    title: node.name,
    destructive: canDelete
        ? RecordDeleteLink<_Action>(
            label: l10n.staffResourceDelete,
            value: _Action.delete,
          )
        : null,
    children: [
      DetailCard(
        children: [
          KeyValueRow(label: l10n.staffResourceName, value: node.name),
          if (parent != null)
            KeyValueRow(label: l10n.staffResourceParent, value: parent.name),
          KeyValueRow(
            label: l10n.staffResourceType,
            value: _orDash(typeLabel(node)),
          ),
          KeyValueRow(
            label: l10n.staffResourceAlias,
            value: node.hasLink
                ? node.alias.trim()
                : l10n.staffResourceNoLinkHash,
          ),
          KeyValueRow(
            label: l10n.staffResourcePolicyType,
            value: _orDash(policyLabel(node)),
          ),
          KeyValueRow(
            label: l10n.staffResourceIcon,
            value: _orDash(node.iconUri?.trim() ?? ''),
          ),
          KeyValueRow(
            label: l10n.staffResourceOrdering,
            value: ordering == null ? _dash : '$ordering',
          ),
          if (description.isNotEmpty)
            KeyValueRow(
              label: l10n.staffResourceDescription,
              value: description,
            ),
        ],
      ),
      UmoGroupedCard(
        children: [
          if (canUpdate)
            RecordActionRow<_Action>(
              icon: Symbols.edit_rounded,
              label: l10n.staffResourceEdit,
              value: _Action.edit,
            ),
          if (canCreate)
            RecordActionRow<_Action>(
              icon: Symbols.subdirectory_arrow_right_rounded,
              label: l10n.staffResourceAddChild,
              value: _Action.addChild,
            ),
          if (canUpdate)
            RecordActionRow<_Action>(
              icon: Symbols.swap_horiz_rounded,
              label: l10n.staffResourceSwitchPolicy,
              value: _Action.switchPolicy,
            ),
          // Owner decision 4: a resource's permission types open from here.
          RecordActionRow<_Action>(
            icon: Symbols.key_rounded,
            label: l10n.staffResourcePermissionTypes,
            value: _Action.permissionTypes,
          ),
        ],
      ),
    ],
  );
}

const _dash = '–';

String _orDash(String value) => value.isEmpty ? _dash : value;
