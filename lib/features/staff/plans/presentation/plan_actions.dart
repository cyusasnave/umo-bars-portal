import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/widgets/passcode/confirm_action.dart';
import 'package:umo_bars_portal/core/widgets/record_sheet.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/staff/plans/application/plans_controller.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_error_text.dart';

/// What the ⋯ sheet may offer (hidden, never dimmed).
typedef PlanActionGates = ({bool edit, bool delete});

enum _Pick { edit, delete }

enum _Step { menu, delete }

/// ⋯ Plan actions → Edit plan (the Update plan form rises once the sheet
/// is down) or Delete plan on the passcode sheet, one sheet at a time;
/// Cancel on the passcode brings the actions sheet back. Resolves to
/// [PlanRemoved] once the plan was deleted, or found gone here or by the
/// form, else null.
Future<PlanRemoved?> runPlanActions(
  BuildContext context,
  WidgetRef ref,
  StaffPlan plan,
  PlanActionGates gates,
) {
  return runSheetFlow<_Step, PlanRemoved>(
    context,
    initial: _Step.menu,
    step: (step) async {
      switch (step) {
        case _Step.menu:
          final pick = await _showActions(context, plan, gates);
          switch (pick) {
            case null:
              return const SheetStep.done();
            case _Pick.delete:
              return const SheetStep.next(_Step.delete);
            case _Pick.edit:
              await umoSheetsClosed();
              if (!context.mounted) return const SheetStep.done();
              final result = await openPlanForm(context, plan.id);
              return result is PlanFormGone
                  ? SheetStep.done(PlanRemoved(plan, deleted: false))
                  : const SheetStep.done();
          }
        case _Step.delete:
          final removed = await _confirmDelete(context, ref, plan);
          return removed == null
              ? const SheetStep.next(_Step.menu)
              : SheetStep.done(removed);
      }
    },
  );
}

/// New plan (no [planId]) or Update plan. The form refreshes Plans and
/// details itself and pops with `true` once saved, or with [PlanFormGone]
/// when the plan was not found.
Future<Object?> openPlanForm(BuildContext context, [String? planId]) =>
    context.push<Object?>(
      planId == null ? Routes.staffPlanNew : Routes.staffPlanEdit(planId),
    );

/// The grey sheet titled with the plan's name (it wraps): a card with
/// "Edit plan" (UPDATE), then the red "Delete plan" (DELETE).
Future<_Pick?> _showActions(
  BuildContext context,
  StaffPlan plan,
  PlanActionGates gates,
) {
  final l10n = context.l10n;
  return showRecordSheet<_Pick>(
    context,
    title: plan.name,
    children: [
      if (gates.edit)
        UmoGroupedCard(
          children: [
            RecordActionRow<_Pick>(
              icon: Symbols.edit_rounded,
              label: l10n.staffPlanEdit,
              value: _Pick.edit,
            ),
          ],
        ),
    ],
    destructive: gates.delete
        ? RecordDeleteLink<_Pick>(
            label: l10n.staffPlanDelete,
            value: _Pick.delete,
          )
        : null,
  );
}

/// "Delete {name}?" on the passcode sheet; DELETE /subscription/plan/{id}
/// runs in the same sheet under "Deleting". Null on Cancel.
Future<PlanRemoved?> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  StaffPlan plan,
) async {
  final l10n = context.l10n;
  final run = await runWithPasscode<void>(
    context,
    ref,
    title: l10n.deleteNameTitle(plan.name),
    message: l10n.staffPasscodeCantUndo,
    busyLabel: l10n.deleting,
    offlineMessage: l10n.staffOfflineNothingDeleted,
    goneMessage: l10n.staffPlanGone,
    errorText: (error) => staffErrorText(l10n, error),
    action: () => deleteStaffPlan(ref, plan.id),
  );
  return switch (run) {
    PasscodeRunDone() => PlanRemoved(plan, deleted: true),
    PasscodeRunGone() => PlanRemoved(plan, deleted: false),
    null => null,
  };
}
