import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/finance/finance_changed.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/router/opener.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/attachments.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/voucher_date.dart';
import 'package:umo_bars_portal/core/widgets/fields/money_hero_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/picker_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/text_area.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/message_sheet.dart';
import 'package:umo_bars_portal/core/widgets/record_issue.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_models.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';
import 'package:umo_bars_portal/features/finance/shared/presentation/ledger_pickers.dart';
import 'package:umo_bars_portal/features/finance/voucher_form/application/voucher_form_controller.dart';
import 'package:umo_bars_portal/features/finance/voucher_form/domain/balance_rules.dart';
import 'package:umo_bars_portal/features/finance/voucher_form/domain/voucher_validation.dart';
import 'package:umo_bars_portal/features/finance/voucher_form/presentation/particulars_section.dart';
import 'package:umo_bars_portal/features/finance/voucher_form/presentation/voucher_form_bar.dart';
import 'package:umo_bars_portal/features/finance/voucher_form/presentation/voucher_form_fields.dart';

/// New or edit ([voucherId]) voucher of [kind] (Canvas 5 VoucherForm), full
/// screen over the tab bar: payment made, payment received or money
/// transfer. [seed] is the route's `extra` on edit (the details' [Voucher]),
/// used as the prefill when it is complete.
///
/// Saving closes the form back to whatever opened it with the kind's toast
/// ("Transfer added · RWF 200,000 to Bank of Kigali"); the route's `push`
/// completes with the saved voucher's id (null when the answer had none),
/// so a list can glow its new row.
class VoucherFormScreen extends ConsumerStatefulWidget {
  const VoucherFormScreen({
    super.key,
    required this.kind,
    this.voucherId,
    this.seed,
  });

  final VoucherKind kind;
  final String? voucherId;
  final Object? seed;

  @override
  ConsumerState<VoucherFormScreen> createState() => _VoucherFormScreenState();
}

class _VoucherFormScreenState extends ConsumerState<VoucherFormScreen> {
  late final _args = VoucherFormArgs(
    kind: widget.kind,
    voucherId: widget.voucherId,
    seed: switch (widget.seed) {
      final Voucher v => v,
      _ => null,
    },
    opening: Object(),
  );
  final _amount = TextEditingController();
  final _narration = TextEditingController();
  final _errors = FormErrors<Object>(VoucherField.values);
  bool _filled = false;
  int? _addedId;
  String? _opener;

  VoucherKind get _kind => widget.kind;
  bool get _editing => widget.voucherId != null;

  VoucherFormController get _form =>
      ref.read(voucherFormProvider(_args).notifier);

  @override
  void initState() {
    super.initState();
    ref.listenManual(voucherFormProvider(_args), (_, next) {
      final value = next.value;
      if (_filled || value == null || next.hasError) return;
      _filled = true;
      _amount.text = value.amount == null ? '' : groupDigits(value.amount!);
      _narration.text = value.narration;
    }, fireImmediately: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _opener ??= openerLocation(context) ?? '';
  }

  @override
  void dispose() {
    _amount.dispose();
    _narration.dispose();
    super.dispose();
  }

  /// "Back to Payments made", "Back to Finance", "Back to Home", "Back to
  /// PV-26" (edit from the details); "Close" otherwise.
  String _backLabel(VoucherFormState? s) {
    final l10n = context.l10n;
    final opener = _opener;
    if (opener == _kind.route) return l10n.backTo(_kind.listTitle(l10n));
    if (opener == Routes.finance) return l10n.backTo(l10n.tabFinance);
    if (opener == Routes.home) return l10n.backTo(l10n.tabHome);
    final id = widget.voucherId;
    if (id != null && opener == Routes.voucher(_kind, id)) {
      final no = (s?.voucher ?? _args.seed)?.no ?? '';
      if (no.isNotEmpty) return l10n.backTo(no);
    }
    return l10n.close;
  }

  VoucherField get _checkedField => checkedSlot(_kind) == VoucherSlot.ledger
      ? VoucherField.ledger
      : VoucherField.account;

  /// Every message Save would show, in screen order. With [refusal] the
  /// server's insufficient-balance answer is under the checked account too
  /// (shown, but it doesn't block another try).
  Map<Object, String> _messages(
    VoucherFormState s,
    String currency, {
    bool refusal = true,
  }) {
    final l10n = context.l10n;
    String money(num value) => formatMoney(value, currency: currency);
    String text(Object field, VoucherIssue issue) => switch (issue) {
      IssueRequired() when field == VoucherField.ledger => _kind.ledgerRequired(
        l10n,
      ),
      IssueRequired() when field == VoucherField.account =>
        _kind.accountRequired(l10n),
      IssueRequired() when field is ParticularField && !field.amount =>
        l10n.finNameRequired,
      IssueRequired() => l10n.finAmountRequired,
      IssueAboveZero() => l10n.finAmountAboveZero,
      IssueSameAccount() => l10n.finFromToSame,
      IssueShort(:final shortfall) => l10n.finInsufficientBalance(
        shortfall.accountName,
        money(shortfall.available),
        money(shortfall.requested),
      ),
    };
    final messages = {
      for (final MapEntry(:key, :value) in s.issues.entries)
        key: text(key, value),
    };
    if (refusal && s.sourceRefusal != null) {
      messages.putIfAbsent(_checkedField, () => s.sourceRefusal!);
    }
    return messages;
  }

  void _close() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
  }

  Future<void> _pickFirst(VoucherFormState s) async {
    final l10n = context.l10n;
    final picked = _kind.ledgerIsMoneyAccount
        ? await showMoneyAccountPicker(
            context,
            title: _kind.ledgerLabel(l10n),
            selected: s.ledger,
          )
        : await showLedgerPicker(context, kind: _kind, selected: s.ledger);
    if (picked != null && mounted) _form.setLedger(picked);
  }

  Future<void> _pickSecond(VoucherFormState s) async {
    final picked = await showMoneyAccountPicker(
      context,
      title: _kind.accountLabel(context.l10n),
      selected: s.account,
    );
    if (picked != null && mounted) _form.setAccount(picked);
  }

  Future<void> _pickDate(VoucherFormState s, DateTime today) async {
    final picked = await showVoucherDateSheet(
      context,
      date: s.date ?? today,
      today: today,
    );
    if (picked == null || !mounted) return;
    _form.setDate(picked, today: today);
  }

  void _addParticular() {
    final id = _form.addParticular();
    if (id != null) setState(() => _addedId = id);
  }

  Future<void> _save(VoucherFormState s, DateTime today) async {
    if (s.saving) return;
    final l10n = context.l10n;
    final currency = ref.read(currencyCodeProvider);
    FocusScope.of(context).unfocus();
    setState(() => _errors.tried = true);
    if (s.lookupsFailed) {
      // The notice is the message: it scrolls into view and is spoken, as no
      // error line is drawn to take the screen reader's focus.
      _errors.fail(context, {VoucherField.ledger: l10n.finLookupsFailed});
      if (SemanticsBinding.instance.semanticsEnabled &&
          (defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.android)) {
        unawaited(
          SemanticsService.sendAnnouncement(
            View.of(context),
            l10n.finLookupsFailed,
            Directionality.of(context),
          ),
        );
      }
      return;
    }
    final invalid = _messages(s, currency, refusal: false);
    if (invalid.isNotEmpty) {
      _errors.fail(context, invalid);
      return;
    }

    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final route = ModalRoute.of(context);
    final money = formatMoney(s.total, currency: currency);
    final accountName = s.account?.name ?? '';
    final no = s.voucher?.no ?? '';
    final outcome = await _form.save(today: today);
    if (outcome is VoucherNotSent) return;

    // The form may have been closed while saving: speak from the app. 104 pt
    // either way: above the form's sticky bar, or above the tab bar.
    final open = mounted && (route?.isActive ?? false);
    final speaker = open ? context : rootNavigator.context;
    void toast(String message, {bool error = false}) {
      if (!speaker.mounted) return;
      showUmoToast(speaker, message, error: error);
    }

    switch (outcome) {
      case VoucherSaved(:final id):
        unawaited(UmoHaptic.success.play());
        if (open && route != null) {
          final navigator = route.navigator!;
          navigator.popUntil((r) => r == route);
          navigator.pop<String>(id);
        }
        if (rootNavigator.mounted) {
          showUmoToast(
            rootNavigator.context,
            _kind.savedToast(l10n, money, accountName, editing: _editing),
          );
        }
      case VoucherBalanceRefused(:final message):
        if (mounted && open) {
          setState(() {});
          _errors.fail(context, {_checkedField: message});
        } else {
          toast(message, error: true);
        }
      case VoucherUploadFailed():
        unawaited(UmoHaptic.error.play());
        toast(l10n.attachUploadFailedNotice, error: true);
      case VoucherConflict(:final message):
        unawaited(UmoHaptic.error.play());
        if (mounted && open && _editing && no.isNotEmpty) {
          await showUmoMessageSheet<bool>(
            context,
            tone: MessageTone.blocked,
            title: l10n.finCantUpdateTitle(no),
            body: message ?? l10n.formCouldntSave,
            primary: (label: l10n.close, value: true),
          );
        } else {
          toast(message ?? l10n.formCouldntSave, error: true);
        }
      case VoucherRefused(:final message):
        unawaited(UmoHaptic.error.play());
        if (mounted && open) {
          // The form stays filled behind the sheet.
          await showUmoMessageSheet<bool>(
            context,
            tone: MessageTone.blocked,
            title: l10n.formCouldntSave,
            body: message ?? l10n.errorBody,
            primary: (label: l10n.close, value: true),
          );
        } else {
          toast(message ?? l10n.errorBody, error: true);
        }
      case VoucherGone():
        unawaited(UmoHaptic.error.play());
      case VoucherForbidden(:final message):
        unawaited(UmoHaptic.error.play());
        if (open) _close();
        if (rootNavigator.mounted) {
          showUmoToast(
            rootNavigator.context,
            message ?? l10n.errorBody,
            error: true,
          );
        }
      case VoucherUnknownOutcome():
        unawaited(UmoHaptic.error.play());
        toast(
          _editing
              ? l10n.formUnknownOutcome
              : l10n.finCreateTimeout(_kind.listTitle(l10n)),
          error: true,
        );
      case VoucherOffline():
        unawaited(UmoHaptic.error.play());
        toast(l10n.formOfflineNotSaved, error: true);
      case VoucherNotSent():
        return;
    }
  }

  void _onFormChanged(
    AsyncValue<VoucherFormState>? previous,
    AsyncValue<VoucherFormState> next,
  ) {
    if (next.isLoading || !next.hasError) return;
    // Gone: whatever is behind the form drops its stale record.
    if (voucherFormIssueOf(next.error) == RecordIssue.notFound) {
      ref.financeChanged({_kind.topic});
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(voucherFormProvider(_args), _onFormChanged);
    // Keeps the route's scopes loaded, so the pickers' New account row reads
    // a settled answer on their first open.
    ref.watch(allowsCreateProvider(FinanceGates.newAccount));
    final async = ref.watch(voucherFormProvider(_args));
    final today = ref.watch(businessDateProvider);
    final value = async.value;
    final l10n = context.l10n;
    final title = _editing ? _kind.editTitle(l10n) : _kind.newTitle(l10n);
    final backLabel = _backLabel(value);

    if (value == null || async.hasError || today == null) {
      final failed = async.hasError && !async.isLoading;
      return FullScreenFormScaffold(
        title: title,
        backLabel: backLabel,
        spacing: 20,
        children: [
          if (failed)
            VoucherFormFailure(
              kind: _kind,
              error: async.error!,
              onRetry: _form.retry,
              onClose: _close,
            )
          else if (_editing)
            VoucherFormSkeleton(kind: _kind),
        ],
      );
    }

    if (value.gone) {
      return FullScreenFormScaffold(
        title: title,
        backLabel: backLabel,
        spacing: 20,
        children: [VoucherGoneCard(kind: _kind, onClose: _close)],
      );
    }
    return _buildForm(context, value, today, title, backLabel);
  }

  Widget _buildForm(
    BuildContext context,
    VoucherFormState s,
    DateTime today,
    String title,
    String backLabel,
  ) {
    final l10n = context.l10n;
    final currency = ref.watch(currencyCodeProvider);
    final saving = s.saving;
    final f = UmoDateFormat(l10n, currentYear: today.year);

    final messages = _errors.tried
        ? _messages(s, currency)
        : <Object, String>{
            // From = To shows as soon as it happens (app-only rule).
            if (s.sameAccounts) VoucherField.account: l10n.finFromToSame,
          };
    Widget? errorOf(Object field) => _errors.tried
        ? _errors.shown(field, messages[field])
        : switch (messages[field]) {
            final message? => InlineError(message),
            null => null,
          };

    BalanceDetail? balance(VoucherSlot slot) {
      final line = s.balanceOf(slot);
      if (line == null) return null;
      return BalanceDetail(
        before: line.before,
        after: line.after,
        currency: currency,
      );
    }

    final first = KeyedSubtree(
      key: _errors.fieldKey(VoucherField.ledger),
      child: PickerField(
        icon: _kind.isTransfer
            ? Symbols.account_balance_wallet_rounded
            : Symbols.account_tree_rounded,
        label: _kind.ledgerLabel(l10n),
        value: s.ledger?.name,
        placeholder: _kind.ledgerPlaceholder(l10n),
        balance: balance(VoucherSlot.ledger),
        hasError: messages.containsKey(VoucherField.ledger),
        onTap: saving ? null : () => _pickFirst(s),
      ),
    );
    final second = KeyedSubtree(
      key: _errors.fieldKey(VoucherField.account),
      child: PickerField(
        icon: _kind.isTransfer
            ? Symbols.account_balance_rounded
            : Symbols.account_balance_wallet_rounded,
        label: _kind.accountLabel(l10n),
        value: s.account?.name,
        placeholder: l10n.selectAccount,
        balance: balance(VoucherSlot.account),
        hasError: messages.containsKey(VoucherField.account),
        onTap: saving ? null : () => _pickSecond(s),
      ),
    );
    final date = s.date ?? today;
    final dateField = PickerField(
      icon: Symbols.calendar_today_rounded,
      label: l10n.voucherDate,
      value: voucherDateText(f, date, today),
      semanticLabel: l10n.fieldA11y(
        l10n.voucherDate,
        voucherDateName(f, date, today) ?? f.day(date),
      ),
      onTap: saving ? null : () => _pickDate(s, today),
    );

    final Widget pickers = s.lookupsFailed
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              KeyedSubtree(
                key: _errors.fieldKey(VoucherField.ledger),
                child: VoucherLookupsFailed(onRetry: _form.retryLookups),
              ),
              dateField,
            ],
          )
        : VoucherPickerGroup(
            kind: _kind,
            first: first,
            firstError: errorOf(VoucherField.ledger),
            second: second,
            secondError: errorOf(VoucherField.account),
            date: dateField,
          );

    return FullScreenFormScaffold(
      title: title,
      backLabel: backLabel,
      spacing: 20,
      dirty: s.dirty,
      saving: saving,
      bottomBar: VoucherFormBar(
        kind: _kind,
        editing: s.editing,
        total: s.total,
        currency: currency,
        saving: saving,
        retry: s.files.any((file) => file.failed),
        onPressed: () => _save(s, today),
      ),
      children: [
        if (_kind.hasAmountHero)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              KeyedSubtree(
                key: _errors.fieldKey(VoucherField.amount),
                child: MoneyHeroField(
                  label: l10n.finAmount,
                  controller: _amount,
                  currency: currency,
                  hasError: messages.containsKey(VoucherField.amount),
                  enabled: !saving,
                  autofocus: !_editing,
                  semanticLabel: l10n.finAmountInA11y(currency),
                  onChanged: _form.setAmount,
                ),
              ),
              ?errorOf(VoucherField.amount),
            ],
          ),
        pickers,
        if (_kind.hasParticulars)
          ParticularsSection(
            particulars: s.particulars,
            total: s.total,
            currency: currency,
            enabled: !saving,
            focusId: _addedId,
            errorOf: errorOf,
            hasError: messages.containsKey,
            keyOf: _errors.fieldKey,
            onAdd: _addParticular,
            onRemove: _form.removeParticular,
            onName: _form.setParticularName,
            onAmount: _form.setParticularAmount,
            onDescription: _form.setParticularDescription,
          ),
        UmoTextArea(
          label: l10n.narrationOptional,
          semanticLabel: l10n.narration,
          placeholder: l10n.narrationPlaceholder,
          controller: _narration,
          enabled: !saving,
          onChanged: _form.setNarration,
        ),
        AttachmentsField(
          items: s.files,
          enabled: !saving,
          onAdd: _form.addFiles,
          onRemove: _form.removeFile,
        ),
      ],
    );
  }
}
