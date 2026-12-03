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
import 'package:umo_bars_portal/features/staff/apps/application/apps_providers.dart';
import 'package:umo_bars_portal/features/staff/apps/versions/version_row.dart';
import 'package:umo_bars_portal/features/staff/apps/versions/versions_controller.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_dates.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_error_text.dart';

enum _Action { edit, toggle, delete }

typedef _Picked = ({_Action action, VersionRule rule});

sealed class _Step {
  const _Step(this.rule);
  final VersionRule rule;
}

final class _Details extends _Step {
  const _Details(super.rule);
}

final class _Toggle extends _Step {
  const _Toggle(super.rule);
}

final class _Delete extends _Step {
  const _Delete(super.rule);
}

/// How the version flow ended.
sealed class VersionFlowEnd {
  const VersionFlowEnd();
}

/// Edit was chosen: push the edit form for [rule].
final class VersionFlowEdit extends VersionFlowEnd {
  const VersionFlowEdit(this.rule);
  final VersionRule rule;
}

/// [rule] is gone: deleted here ([deleted]) or already gone.
final class VersionFlowRemoved extends VersionFlowEnd {
  const VersionFlowRemoved(this.rule, {required this.deleted});
  final VersionRule rule;
  final bool deleted;
}

/// Version sheet → Activate / Deactivate or Delete behind the passcode, one
/// sheet at a time. Activate / Deactivate comes back to the sheet with the
/// status flipped ([onChanged] updates the row) and its toast; Cancel on
/// the passcode brings the sheet back.
Future<VersionFlowEnd?> runVersionFlow(
  BuildContext context,
  WidgetRef ref,
  VersionRule rule, {
  required String appId,
  required ValueChanged<VersionRule> onChanged,
}) {
  final l10n = context.l10n;
  final repository = ref.read(staffDeviceRepositoryProvider);
  // Read now: the flow's later steps run after awaits.
  final container = ProviderScope.containerOf(context, listen: false);
  final policy = rule.kind == VersionKind.policy;
  String label(VersionRule r) => policy
      ? l10n.staffVersionPolicyLabel(r.version)
      : l10n.staffVersionAllowanceLabel(r.version);
  final gone = policy
      ? l10n.staffVersionPolicyGone
      : l10n.staffVersionAllowanceGone;

  return runSheetFlow<_Step, VersionFlowEnd>(
    context,
    initial: _Details(rule),
    step: (step) async {
      if (!context.mounted) return const SheetStep.done();
      switch (step) {
        case _Details(:final rule):
          final picked = await _showVersionSheet(context, appId, rule);
          return switch (picked) {
            (action: _Action.edit, :final rule) => SheetStep.done(
              VersionFlowEdit(rule),
            ),
            (action: _Action.toggle, :final rule) => SheetStep.next(
              _Toggle(rule),
            ),
            (action: _Action.delete, :final rule) => SheetStep.next(
              _Delete(rule),
            ),
            null => const SheetStep.done(),
          };
        case _Toggle(:final rule):
          final activate = !rule.isActive;
          final run = await runWithPasscode<VersionRule?>(
            context,
            ref,
            title: activate
                ? l10n.staffVersionActivateTitle(label(rule))
                : l10n.staffVersionDeactivateTitle(label(rule)),
            message: activate
                ? l10n.staffVersionActivateBody
                : l10n.staffVersionDeactivateBody,
            busyLabel: activate
                ? l10n.staffVersionActivating
                : l10n.staffVersionDeactivating,
            offlineMessage: l10n.staffOfflineNothingChanged,
            goneMessage: gone,
            errorText: (e) => staffErrorText(l10n, e),
            action: () => goneAs404(
              () => repository.setActive(rule.kind, rule.id, active: activate),
            ),
          );
          switch (run) {
            case PasscodeRunDone(:final value):
              final updated = value ?? withActive(rule, activate);
              onChanged(updated);
              appsChanged(container, AppsTopic.versions);
              if (context.mounted) {
                showUmoToast(context, switch ((policy, activate)) {
                  (true, true) => l10n.staffVersionPolicyActivatedToast,
                  (true, false) => l10n.staffVersionPolicyDeactivatedToast,
                  (false, true) => l10n.staffVersionAllowanceActivatedToast,
                  (false, false) => l10n.staffVersionAllowanceDeactivatedToast,
                });
              }
              return SheetStep.next(_Details(updated));
            case PasscodeRunGone():
              return SheetStep.done(VersionFlowRemoved(rule, deleted: false));
            case null:
              return SheetStep.next(_Details(rule));
          }
        case _Delete(:final rule):
          final run = await runWithPasscode<void>(
            context,
            ref,
            title: l10n.deleteNameTitle(label(rule)),
            message: l10n.staffPasscodeCantUndo,
            busyLabel: l10n.deleting,
            offlineMessage: l10n.staffOfflineNothingDeleted,
            goneMessage: gone,
            errorText: (e) => staffErrorText(l10n, e),
            action: () =>
                goneAs404(() => repository.deleteVersion(rule.kind, rule.id)),
          );
          return switch (run) {
            PasscodeRunDone() => SheetStep.done(
              VersionFlowRemoved(rule, deleted: true),
            ),
            PasscodeRunGone() => SheetStep.done(
              VersionFlowRemoved(rule, deleted: false),
            ),
            null => SheetStep.next(_Details(rule)),
          };
      }
    },
  );
}

/// The grey version sheet (Canvas 8 VerSheet): 'Min version 2.4.0' /
/// 'Version >=2.2.0 <2.3.0', the rule's fields (Notes / Reason only when
/// set), Edit and Activate / Deactivate (UPDATE), Delete (DELETE). Opens on
/// [seed] and refreshes from the rule's GET without a spinner.
Future<_Picked?> _showVersionSheet(
  BuildContext context,
  String appId,
  VersionRule seed,
) => showUmoSheet<_Picked>(
  context,
  grey: true,
  semanticLabel: versionTitle(context.l10n, seed, sheet: true),
  builder: (context, controller) =>
      _VersionSheetBody(appId: appId, seed: seed, controller: controller),
);

class _VersionSheetBody extends ConsumerWidget {
  const _VersionSheetBody({
    required this.appId,
    required this.seed,
    required this.controller,
  });

  final String appId;
  final VersionRule seed;
  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final f = staffDateFormat(context);
    final detail = ref.watch(
      staffVersionRuleProvider((kind: seed.kind, id: seed.id)),
    );
    final rule = detail.isLoading ? seed : detail.value ?? seed;
    final canEdit = ref.watch(allowsProvider(StaffGates.appUpdate)) == true;
    final canDelete = ref.watch(allowsProvider(StaffGates.appDelete)) == true;
    final policy = rule.kind == VersionKind.policy;

    final rows = <(String, String)>[];
    if (rule case final VersionAllowance a) {
      final scopes = ref.watch(staffScopeTypesProvider).value;
      final names = ref.watch(staffAllowanceNamesProvider(appId));
      final scope =
          scopes
              ?.where((s) => s.id == a.scope)
              .map((s) => s.name)
              .firstOrNull ??
          a.scope;
      final user = a.scope == VersionScope.user;
      rows
        ..add((l10n.staffVersionExpression, a.versionExpression))
        ..add((l10n.staffVersionScope, scope))
        ..add((
          user ? l10n.staffVersionUser : l10n.staffVersionDevice,
          names[(scope: a.scope, id: a.scopeId)] ?? a.scopeId,
        ));
    } else {
      rows.add((l10n.staffVersionMinAcceptable, rule.version));
    }
    rows
      ..add((
        l10n.staffVersionEffectiveFrom,
        versionDate(f, rule.effectiveFrom),
      ))
      ..add((
        l10n.staffVersionEffectiveTo,
        rule.effectiveTo == null
            ? l10n.staffVersionNoEndDate
            : versionDate(f, rule.effectiveTo),
      ))
      ..add((
        l10n.staffVersionStatus,
        rule.isActive ? l10n.staffVersionActive : l10n.staffVersionInactive,
      ))
      ..add((l10n.staffVersionMandatory, rule.mandatory ? l10n.yes : l10n.no));
    final note = rule.note;
    if (note != null && note.trim().isNotEmpty) {
      rows.add((
        policy ? l10n.staffVersionNotes : l10n.staffVersionReason,
        note,
      ));
    }

    final body = RecordSheetLayout(
      children: [
        DetailCard(
          children: [
            for (final (label, value) in rows)
              KeyValueRow(label: label, value: value),
          ],
        ),
        if (canEdit)
          UmoGroupedCard(
            children: [
              RecordActionRow<_Picked>(
                icon: Symbols.edit_rounded,
                label: l10n.edit,
                value: (action: _Action.edit, rule: rule),
              ),
              RecordActionRow<_Picked>(
                icon: rule.isActive
                    ? Symbols.toggle_off_rounded
                    : Symbols.toggle_on_rounded,
                label: rule.isActive
                    ? l10n.staffVersionDeactivate
                    : l10n.staffVersionActivate,
                value: (action: _Action.toggle, rule: rule),
              ),
            ],
          ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UmoSheetHeader(title: versionTitle(l10n, rule, sheet: true)),
        Flexible(
          child: UmoSheetBody(
            controller: controller,
            footer: canDelete
                ? RecordDeleteLink<_Picked>(
                    label: policy
                        ? l10n.staffVersionDeletePolicy
                        : l10n.staffVersionDeleteAllowance,
                    value: (action: _Action.delete, rule: rule),
                  )
                : null,
            footerPadding: const EdgeInsets.fromLTRB(16, 0, 16, 34),
            child: body,
          ),
        ),
      ],
    );
  }
}
