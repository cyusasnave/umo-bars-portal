import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/finance/finance_changed.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/ledger/ledger_groups_guide.dart';
import 'package:umo_bars_portal/core/ledger/ledger_writes.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_alert.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

/// "New account" from a picker (Canvas 5 FormNewAccount): Name, the GROUP
/// chips of [scope] (the six money groups for Payment mode, From and To and
/// the purchase form's Paid from; the non-account groups for Payment for and
/// Payment from, inventory groups left out), the "Ledger groups" guide and
/// "Add account". [preferredGroups] go first, in that order (the voucher
/// kind's likeliest groups); the rest keep the lookup's order. No group is
/// preselected.
///
/// Resolves to the created ledger (balance 0) for the picker's slot, or null
/// when closed. On success it shows "Financial account created
/// successfully.", the money and ledger lookups read again and Financial
/// accounts reloads. A 409 puts "{name} already exists. Use another name."
/// under Name. Never retried automatically; a business switch closes it.
Future<LedgerAccount?> showNewAccountSheet(
  BuildContext context, {
  required LedgerGroupScope scope,
  List<String> preferredGroups = const [],
}) async {
  final l10n = context.l10n;
  final created = await showWhileSameBusiness<LedgerAccount>(
    context,
    () => showUmoSheet<LedgerAccount>(
      context,
      title: l10n.newAccount,
      builder: (context, controller) => NewAccountSheet(
        scope: scope,
        preferredGroups: preferredGroups,
        scrollController: controller,
      ),
    ),
  );
  // The pickers open from full-screen forms: the toast clears their sticky
  // button.
  if (created != null && context.mounted) {
    showUmoToast(context, l10n.finAccountCreatedToast);
  }
  return created;
}

enum _Field { name, group }

typedef _Notice = ({String? lead, String body});

class NewAccountSheet extends ConsumerStatefulWidget {
  const NewAccountSheet({
    super.key,
    required this.scope,
    required this.scrollController,
    this.preferredGroups = const [],
  });

  final LedgerGroupScope scope;
  final List<String> preferredGroups;
  final ScrollController scrollController;

  @override
  ConsumerState<NewAccountSheet> createState() => _NewAccountSheetState();
}

class _NewAccountSheetState extends ConsumerState<NewAccountSheet> {
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  final _errors = FormErrors<_Field>(_Field.values);

  // Read while mounted: a create that lands after the sheet closed still
  // refreshes the lookups.
  late final ProviderContainer _container;

  LedgerGroup? _group;

  /// The name the server refused (409), until Name is edited.
  String? _takenName;
  _Notice? _notice;
  bool _saving = false;
  Animation<double>? _openAnimation;
  bool _focusArranged = false;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_focusArranged) return;
    _focusArranged = true;
    // The keyboard opens on Name once the sheet has risen.
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusName());
    } else {
      _openAnimation = animation..addStatusListener(_onOpenStatus);
    }
  }

  void _onOpenStatus(AnimationStatus status) {
    if (!status.isCompleted) return;
    _openAnimation?.removeStatusListener(_onOpenStatus);
    _openAnimation = null;
    _focusName();
  }

  void _focusName() {
    if (mounted && !_saving) _nameFocus.requestFocus();
  }

  @override
  void dispose() {
    _openAnimation?.removeStatusListener(_onOpenStatus);
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  bool get _dirty => _name.text.trim().isNotEmpty || _group != null;

  Map<_Field, String> _validate(AppLocalizations l10n) => {
    if (_takenName case final taken?)
      _Field.name: l10n.finAccountNameTaken(taken)
    else if (_name.text.trim().isEmpty)
      _Field.name: l10n.finNameRequired,
    if (_group == null) _Field.group: l10n.finGroupRequired,
  };

  /// [groups] with [NewAccountSheet.preferredGroups] first.
  List<LedgerGroup> _ordered(List<LedgerGroup> groups) {
    final preferred = widget.preferredGroups;
    if (preferred.isEmpty) return groups;
    int rank(LedgerGroup g) {
      final i = preferred.indexOf(g.name);
      return i < 0 ? preferred.length : i;
    }

    final indexed = groups.indexed.toList()
      ..sort((a, b) {
        final byRank = rank(a.$2) - rank(b.$2);
        return byRank != 0 ? byRank : a.$1 - b.$1;
      });
    return [for (final (_, g) in indexed) g];
  }

  void _nameEdited(String _) {
    if (_takenName == null && _notice == null) {
      if (_errors.tried) setState(() {});
      return;
    }
    setState(() {
      _takenName = null;
      _notice = null;
    });
  }

  ModalRoute<Object?>? get _openRoute {
    if (!mounted) return null;
    final route = ModalRoute.of(context);
    return route != null && route.isActive ? route : null;
  }

  void _lookupsChanged() {
    _container
      ..invalidate(ledgerAccountsProvider)
      ..invalidate(ledgersProvider)
      ..read(financeChangedProvider(FinanceTopic.accounts).notifier).bump();
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final errors = _validate(l10n);
    setState(() {
      _errors.tried = true;
      _notice = null;
    });
    if (errors.isNotEmpty) {
      _errors.fail(context, errors);
      return;
    }

    final group = _group!;
    final name = _name.text.trim();
    setState(() => _saving = true);
    try {
      final saved = await ref
          .read(ledgerWritesProvider)
          .create(name: name, groupId: group.id);
      _lookupsChanged();
      final created = LedgerAccount(
        id: saved.id,
        name: saved.name.isEmpty ? name : saved.name,
        code: saved.code,
        groupName: saved.groupName ?? group.name,
        groupId: saved.groupId ?? group.id,
        groupType: saved.groupType ?? group.type,
        balance: 0,
      );
      final route = _openRoute;
      if (route == null) return;
      if (!route.isCurrent) {
        setState(() => _saving = false);
        return;
      }
      route.navigator?.pop<LedgerAccount>(created);
    } catch (error) {
      if (_openRoute == null) {
        if (isOfflineError(error)) _lookupsChanged();
        return;
      }
      _failed(error, l10n);
    }
  }

  void _failed(Object error, AppLocalizations l10n) {
    setState(() {
      _saving = false;
      switch (error) {
        case LedgerNameTaken(:final name):
          _takenName = name;
        case _ when isOfflineError(error):
          // The create may have landed with its answer lost.
          _notice = (lead: null, body: l10n.formUnknownOutcome);
          _lookupsChanged();
        case ServerException():
          _notice = (lead: null, body: l10n.formCouldntSave);
        case ApiException(:final message?) when message.trim().isNotEmpty:
          _notice = (lead: null, body: message.trim());
        default:
          _notice = (lead: null, body: l10n.errorBody);
      }
    });
    final errors = _validate(l10n);
    if (errors.isNotEmpty) {
      _errors.fail(context, errors);
    } else {
      UmoHaptic.error.play();
    }
  }

  Future<void> _onPopInvoked(bool didPop, Object? _) async {
    if (didPop) return;
    FocusScope.of(context).unfocus();
    final discard = await showUmoDiscardPrompt(context);
    if (discard && mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final errors = _validate(l10n);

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
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.words,
            hasError: _errors.tried && errors[_Field.name] != null,
            readOnly: _saving,
            onChanged: _nameEdited,
            onSubmitted: (_) => _nameFocus.unfocus(),
          ),
        ),
        ?_errors.shown(_Field.name, errors[_Field.name]),
      ],
    );

    final groups = KeyedSubtree(
      key: _errors.fieldKey(_Field.group),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            children: [
              Expanded(
                child: UmoSectionHeader(
                  l10n.finGroup,
                  caps: true,
                  padding: const EdgeInsets.only(left: 4),
                ),
              ),
              FormSectionHeader.link(
                label: l10n.finLedgerGroupsLink,
                icon: Symbols.info_rounded,
                onPressed: () => showLedgerGroupsGuide(context),
              ),
            ],
          ),
          _groupChips(l10n),
          ?_errors.shown(_Field.group, errors[_Field.group]),
        ],
      ),
    );

    return PopScope<Object?>(
      canPop: _saving || !_dirty,
      onPopInvokedWithResult: _onPopInvoked,
      child: UmoSheetBody(
        controller: widget.scrollController,
        footer: UmoButton(
          label: l10n.finAddAccount,
          loading: _saving,
          onPressed: _save,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [
            name,
            groups,
            if (_notice case final notice?)
              InlineErrorReveal(
                key: ValueKey(notice),
                child: Semantics(
                  liveRegion: true,
                  child: InlineNotice(lead: notice.lead, body: notice.body),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _groupChips(AppLocalizations l10n) {
    final provider = ledgerGroupsProvider(widget.scope);
    final async = ref.watch(provider);
    final list = async.value;
    if (list == null) {
      if (async.hasError) {
        return InlineNotice(
          lead: isOfflineError(async.error)
              ? l10n.noConnectionTitle
              : l10n.errorTitle,
          actionLabel: l10n.tryAgain,
          onAction: () => ref.invalidate(provider),
        );
      }
      return Semantics(
        label: l10n.listLoadingA11y,
        child: const OptionChipPlaceholders(widths: [112, 96, 136, 88]),
      );
    }
    final groups = _ordered(list);
    return ChipScroller<String>(
      tone: OptionChipTone.sheet,
      semanticLabel: l10n.finGroup,
      options: [
        for (final g in groups) (value: g.id, label: g.name, icon: null),
      ],
      value: _group?.id,
      onChanged: _saving
          ? null
          : (id) =>
                setState(() => _group = groups.firstWhere((g) => g.id == id)),
    );
  }
}
