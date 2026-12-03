import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/ledger/ledger_groups_guide.dart';
import 'package:umo_bars_portal/core/ledger/ledger_writes.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/picker_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_alert.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/finance/accounts/application/accounts_list.dart';
import 'package:umo_bars_portal/features/finance/accounts/data/accounts_requests.dart';
import 'package:umo_bars_portal/features/finance/accounts/presentation/group_sheets.dart';

/// What a finished account flow did, for the list's toast and row fade.
enum AccountChange {
  added,
  updated,
  deleted,

  /// Update or delete found it already deleted elsewhere (404).
  gone,
}

typedef AccountFlowResult = ({AccountChange change, FinancialAccount account});

/// What the form keeps while the Group picker or the passcode replaces it.
typedef _Draft = ({String name, LedgerGroup? group, bool tried, String? taken});

sealed class _Step {
  const _Step(this.draft);

  final _Draft draft;
}

final class _FormStep extends _Step {
  const _FormStep(super.draft);
}

final class _GroupStep extends _Step {
  const _GroupStep(super.draft);
}

final class _PasscodeStep extends _Step {
  const _PasscodeStep(super.draft);
}

sealed class _FormOutcome {
  const _FormOutcome();
}

final class _Saved extends _FormOutcome {
  const _Saved(this.account);

  final FinancialAccount account;
}

final class _Gone extends _FormOutcome {
  const _Gone();
}

final class _PickGroup extends _FormOutcome {
  const _PickGroup(this.draft);

  final _Draft draft;
}

final class _AskDelete extends _FormOutcome {
  const _AskDelete(this.draft);

  final _Draft draft;
}

final class _OpenActivity extends _FormOutcome {
  const _OpenActivity();
}

enum _DeleteOutcome { deleted, gone }

/// New account ([account] null) or Edit account (Canvas 5 AccNew / AccEdit),
/// one sheet at a time: the form, the Group picker and the passcode delete
/// replace each other and keep the draft. Activity closes the sheet and
/// pushes the account's activity.
///
/// Edit needs UPDATE for an editable Name and Group and "Update account";
/// with only DELETE or VIEW_ACTIVITY_LOGS it opens read-only. Every success
/// reads the lookups and Financial accounts again ([accountsChanged]; a
/// delete reloads the lookups at once and leaves the list's reload to the
/// caller, after the row has faded). The caller shows the toast.
Future<AccountFlowResult?> runAccountFlow(
  BuildContext context,
  WidgetRef ref, {
  FinancialAccount? account,
}) {
  final container = ProviderScope.containerOf(context, listen: false);
  final canUpdate =
      account == null ||
      ref.read(allowsProvider(FinanceGates.accountUpdate)) == true;
  final canDelete =
      account != null &&
      ref.read(allowsProvider(FinanceGates.accountDelete)) == true;
  final canActivity =
      account != null &&
      ref.read(allowsProvider(FinanceGates.accountActivity)) == true;
  final _Draft initial = (
    name: account?.name ?? '',
    group: account?.group,
    tried: false,
    taken: null,
  );

  return runSheetFlow<_Step, AccountFlowResult>(
    context,
    initial: _FormStep(initial),
    step: (step) async {
      if (!context.mounted) return const SheetStep.done();
      final l10n = context.l10n;
      switch (step) {
        case _FormStep(:final draft):
          final sheetKey = GlobalKey<_AccountSheetState>();
          final outcome = await showWhileSameBusiness<_FormOutcome>(
            context,
            () => showUmoSheet<_FormOutcome>(
              context,
              title: account == null ? l10n.newAccount : l10n.finEditAccount,
              headerAction: canActivity
                  ? UmoSheetIconAction(
                      icon: Symbols.history_rounded,
                      label: l10n.activityTitle,
                      onPressed: () =>
                          unawaited(sheetKey.currentState?._openActivity()),
                    )
                  : null,
              builder: (context, controller) => _AccountSheet(
                key: sheetKey,
                scrollController: controller,
                container: container,
                account: account,
                draft: draft,
                canUpdate: canUpdate,
                canDelete: canDelete,
              ),
            ),
          );
          switch (outcome) {
            case _Saved(account: final saved):
              return SheetStep.done((
                change: account == null
                    ? AccountChange.added
                    : AccountChange.updated,
                account: saved,
              ));
            case _Gone():
              return SheetStep.done((
                change: AccountChange.gone,
                account: account!,
              ));
            case _PickGroup(:final draft):
              return SheetStep.next(_GroupStep(draft));
            case _AskDelete(:final draft):
              return SheetStep.next(_PasscodeStep(draft));
            case _OpenActivity():
              await umoSheetsClosed();
              if (context.mounted) {
                unawaited(
                  context.push(
                    Routes.accountActivity(account!.id),
                    extra: account.name,
                  ),
                );
              }
              return const SheetStep.done();
            case null:
              return const SheetStep.done();
          }
        case _GroupStep(:final draft):
          final picked = await showWhileSameBusiness<LedgerGroup>(
            context,
            () => showGroupPickerSheet(context, selected: draft.group),
          );
          if (!context.mounted) return const SheetStep.done();
          return SheetStep.next(
            _FormStep(
              picked == null
                  ? draft
                  : (
                      name: draft.name,
                      group: picked,
                      tried: draft.tried,
                      taken: draft.taken,
                    ),
            ),
          );
        case _PasscodeStep(:final draft):
          final outcome = await _confirmDelete(
            context,
            ref,
            container,
            account!,
          );
          return switch (outcome) {
            _DeleteOutcome.deleted => SheetStep.done((
              change: AccountChange.deleted,
              account: account,
            )),
            _DeleteOutcome.gone => SheetStep.done((
              change: AccountChange.gone,
              account: account,
            )),
            // Cancel: back to Edit account with the same draft.
            null => SheetStep.next(_FormStep(draft)),
          };
      }
    },
  );
}

/// "Delete {name}?" · "Enter your 4-digit passcode to confirm." (neutral:
/// the server deletes accounts in use without a check), then DELETE in the
/// same sheet under "Deleting". A 404 means it is already gone.
Future<_DeleteOutcome?> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  ProviderContainer container,
  FinancialAccount account,
) {
  final l10n = context.l10n;
  final writes = container.read(ledgerWritesProvider);
  return showWhileSameBusiness<_DeleteOutcome>(
    context,
    () => showPasscodeSheet<_DeleteOutcome>(
      context,
      title: l10n.deleteNameTitle(account.name),
      subtitle: l10n.finConfirmPasscode,
      onSubmit: (passcode) => verifyPasscodeThen<_DeleteOutcome>(
        ref,
        passcode,
        busyLabel: l10n.deleting,
        () async {
          try {
            await writes.delete(account.id);
            accountLookupsChanged(container);
            return const PasscodeCheck.accepted(_DeleteOutcome.deleted);
          } catch (error) {
            if (isOfflineError(error)) {
              return PasscodeCheck.offline(l10n.finAccountDeleteOffline);
            }
            if (error is NotFoundException) {
              accountLookupsChanged(container);
              return const PasscodeCheck.accepted(_DeleteOutcome.gone);
            }
            final message = error is ApiException ? error.message : null;
            return PasscodeCheck.failed(
              error is ServerException ? null : message,
            );
          }
        },
      ),
    ),
  );
}

enum _Field { name, group }

class _AccountSheet extends StatefulWidget {
  const _AccountSheet({
    super.key,
    required this.scrollController,
    required this.container,
    required this.account,
    required this.draft,
    required this.canUpdate,
    required this.canDelete,
  });

  final ScrollController scrollController;
  final ProviderContainer container;
  final FinancialAccount? account;
  final _Draft draft;
  final bool canUpdate;
  final bool canDelete;

  @override
  State<_AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends State<_AccountSheet> {
  late final _name = TextEditingController(text: widget.draft.name);
  final _nameFocus = FocusNode();
  final _errors = FormErrors<_Field>(_Field.values);
  late final LedgerGroup? _group = widget.draft.group;

  /// The name the server refused (409), until Name is edited.
  late String? _taken = widget.draft.taken;
  bool _saving = false;

  /// A save that finished while another route was on top; closes the sheet
  /// once it is current again.
  _Saved? _pendingSaved;

  bool get _isNew => widget.account == null;
  bool get _editable => widget.canUpdate;

  @override
  void initState() {
    super.initState();
    _errors.tried = widget.draft.tried;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) ?? false) {
      final pending = _pendingSaved;
      if (pending == null) return;
      _pendingSaved = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _close(pending));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  _Draft get _draft =>
      (name: _name.text, group: _group, tried: _errors.tried, taken: _taken);

  bool get _dirty =>
      _name.text.trim() != (widget.account?.name ?? '').trim() ||
      _group?.id != widget.account?.group?.id;

  Map<_Field, String> _validate(AppLocalizations l10n) => {
    if (_taken case final taken?)
      _Field.name: l10n.finAccountNameTaken(taken)
    else if (_name.text.trim().isEmpty)
      _Field.name: l10n.finNameRequired,
    if (_group == null) _Field.group: l10n.finGroupRequired,
  };

  bool get _isCurrent =>
      mounted && (ModalRoute.of(context)?.isCurrent ?? false);

  void _close(_FormOutcome outcome) {
    if (_isCurrent) Navigator.of(context).pop<_FormOutcome>(outcome);
  }

  void _nameEdited(String _) {
    if (_taken == null) {
      if (_errors.tried) setState(() {});
      return;
    }
    setState(() => _taken = null);
  }

  void _pickGroup() {
    if (_saving || !_editable) return;
    _close(_PickGroup(_draft));
  }

  void _askDelete() {
    if (_saving) return;
    _close(_AskDelete(_draft));
  }

  Future<void> _openActivity() async {
    if (_saving || !_isCurrent) return;
    if (_dirty && _editable) {
      FocusScope.of(context).unfocus();
      final discard = await showUmoDiscardPrompt(context);
      if (!discard) return;
    }
    _close(const _OpenActivity());
  }

  Future<void> _save() async {
    if (_saving || !_editable) return;
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final errors = _validate(l10n);
    setState(() => _errors.tried = true);
    if (errors.isNotEmpty) {
      _errors.fail(context, errors);
      return;
    }

    final account = widget.account;
    final container = widget.container;
    final group = _group!;
    final name = _name.text.trim();
    setState(() => _saving = true);
    try {
      final writes = container.read(ledgerWritesProvider);
      final saved = account == null
          ? await writes.create(name: name, groupId: group.id)
          : await writes.update(account.id, name: name, groupId: group.id);
      accountsChanged(container);
      if (!mounted) return;
      final outcome = _Saved(
        FinancialAccount.saved(
          saved,
          name: name,
          group: group,
          editing: account,
        ),
      );
      if (!_isCurrent) {
        // Keep the spinner on; the sheet closes with it once on top again.
        _pendingSaved = outcome;
        return;
      }
      _close(outcome);
    } catch (error) {
      _failed(error, l10n);
    }
  }

  void _failed(Object error, AppLocalizations l10n) {
    final container = widget.container;
    final offline = isOfflineError(error);
    // A lost answer may still have saved it.
    if (offline) accountsChanged(container);
    if (error is NotFoundException && !_isNew) {
      // Deleted elsewhere: the list drops it.
      accountsChanged(container);
      if (mounted) _close(const _Gone());
      return;
    }
    if (error is NotFoundException) {
      // The group list is stale.
      container.invalidate(ledgerGroupsProvider(LedgerGroupScope.all));
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (error case LedgerNameTaken(:final name)) _taken = name;
    });
    final errors = _validate(l10n);
    if (error is LedgerNameTaken && errors.isNotEmpty) {
      _errors.fail(context, errors);
      _nameFocus.requestFocus();
      return;
    }
    final String message = switch (error) {
      _ when offline => l10n.formUnknownOutcome,
      ServerException() => l10n.formCouldntSave,
      ApiException(:final message?) when message.trim().isNotEmpty =>
        message.trim(),
      _ => l10n.errorBody,
    };
    unawaited(UmoHaptic.error.play());
    showUmoToast(context, message, error: true);
  }

  Future<void> _onPopInvoked(bool didPop, Object? _) async {
    if (didPop) return;
    FocusScope.of(context).unfocus();
    final discard = await showUmoDiscardPrompt(context);
    if (discard && mounted && _isCurrent) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final errors = _validate(l10n);
    final group = _group;
    final locked = _saving || !_editable;

    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        KeyedSubtree(
          key: _errors.fieldKey(_Field.name),
          child: BigInputField(
            style: FieldStyle.solid,
            label: l10n.finAccountName,
            controller: _name,
            focusNode: _nameFocus,
            placeholder: l10n.finAccountNamePlaceholder,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            autofocus: _isNew && widget.draft.name.isEmpty && group == null,
            enabled: _editable,
            readOnly: _saving,
            maxLength: 255,
            hasError: _errors.tried && errors[_Field.name] != null,
            onChanged: _nameEdited,
            onSubmitted: (_) => _nameFocus.unfocus(),
          ),
        ),
        ?_errors.shown(_Field.name, errors[_Field.name]),
      ],
    );

    final groupBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        KeyedSubtree(
          key: _errors.fieldKey(_Field.group),
          child: PickerField(
            icon: Symbols.account_tree_rounded,
            label: l10n.finGroup,
            value: group?.name,
            placeholder: l10n.finAccountGroupPlaceholder,
            hasError: _errors.tried && errors[_Field.group] != null,
            semanticLabel: l10n.finGroupFieldA11y(
              group?.name ?? l10n.noneSelected,
            ),
            onTap: locked ? null : _pickGroup,
          ),
        ),
        ?_errors.shown(_Field.group, errors[_Field.group]),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: UmoTextButton(
            label: l10n.finLedgerGroupsGuide,
            icon: Symbols.info_rounded,
            fontSize: 15,
            padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 8, 0),
            onPressed: _saving
                ? null
                : () => unawaited(showLedgerGroupsGuide(context)),
          ),
        ),
      ],
    );

    final canDelete = !_isNew && widget.canDelete;
    final footer = !_editable && !canDelete
        ? null
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              if (_editable)
                UmoButton(
                  label: _isNew ? l10n.finAddAccount : l10n.finUpdateAccount,
                  loading: _saving,
                  onPressed: _save,
                ),
              if (canDelete)
                UmoDestructiveLink(
                  label: l10n.finDeleteAccount,
                  icon: Symbols.delete_rounded,
                  onPressed: _askDelete,
                ),
            ],
          );

    return PopScope<Object?>(
      canPop: _saving || !_editable || !_dirty,
      onPopInvokedWithResult: _onPopInvoked,
      child: UmoSheetBody(
        controller: widget.scrollController,
        footer: footer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [name, groupBlock],
        ),
      ),
    );
  }
}
