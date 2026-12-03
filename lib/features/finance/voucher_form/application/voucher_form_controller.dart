import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/finance/finance_changed.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/utils/text.dart';
import 'package:umo_bars_portal/core/widgets/attachments.dart';
import 'package:umo_bars_portal/features/finance/shared/application/voucher_detail.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_models.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_repository.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_requests.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';
import 'package:umo_bars_portal/features/finance/voucher_form/domain/balance_rules.dart';
import 'package:umo_bars_portal/features/finance/voucher_form/domain/voucher_validation.dart';

/// The route's parameters: [voucherId] edits, [seed] is the details'
/// voucher (used as the prefill when complete).
@immutable
class VoucherFormArgs {
  const VoucherFormArgs({
    required this.kind,
    this.voucherId,
    this.seed,
    this.opening,
  });

  final VoucherKind kind;
  final String? voucherId;
  final Voucher? seed;

  /// One per screen: a form reopened while an earlier one still saves gets
  /// its own provider.
  final Object? opening;

  bool get editing => voucherId != null;

  @override
  bool operator ==(Object other) =>
      other is VoucherFormArgs &&
      other.kind == kind &&
      other.voucherId == voucherId &&
      identical(other.opening, opening);

  @override
  int get hashCode => Object.hash(kind, voucherId, identityHashCode(opening));
}

/// One particular card of a payment made: [amount] is what the field shows
/// (whole RWF, null while blank); [recordAmount] a saved decimal amount,
/// sent unchanged until this card's amount is edited (critic 25).
@immutable
class ParticularDraft {
  const ParticularDraft({
    required this.id,
    this.name = '',
    this.amount,
    this.recordAmount,
    this.description = '',
  });

  final int id;
  final String name;
  final int? amount;
  final num? recordAmount;
  final String description;

  num? get sentAmount => recordAmount ?? amount;

  ParticularDraft copyWith({
    String? name,
    int? amount,
    bool amountEdited = false,
    String? description,
  }) => ParticularDraft(
    id: id,
    name: name ?? this.name,
    amount: amountEdited ? amount : this.amount,
    recordAmount: amountEdited ? null : recordAmount,
    description: description ?? this.description,
  );
}

@immutable
class VoucherFormState {
  const VoucherFormState({
    required this.kind,
    this.voucher,
    this.saved,
    this.date,
    this.ledger,
    this.account,
    this.amount,
    this.recordAmount,
    this.particulars = const [],
    this.narration = '',
    this.files = const [],
    this.dirty = false,
    this.saving = false,
    this.lookupsFailed = false,
    this.sourceRefusal,
    this.gone = false,
  });

  final VoucherKind kind;

  /// Edit: the voucher as loaded.
  final Voucher? voucher;

  /// Edit: what the saved voucher does to money (matched ids), for the
  /// balance lines and the shortfall.
  final VoucherMoney? saved;

  /// Null means the business date T.
  final DateTime? date;

  /// Payment for / Payment from / From account.
  final LedgerAccount? ledger;

  /// Payment mode / To account.
  final LedgerAccount? account;

  /// The hero's whole amount (received, transfer), null while blank.
  final int? amount;

  /// A saved decimal hero amount, sent unchanged until the hero is edited.
  final num? recordAmount;
  final List<ParticularDraft> particulars;
  final String narration;
  final List<AttachmentItem> files;
  final bool dirty;
  final bool saving;

  /// Edit: the accounts or ledgers to match against couldn't be read; the
  /// pickers give way to an inline error with Try again.
  final bool lookupsFailed;

  /// The server's insufficient-balance message, under the checked account.
  final String? sourceRefusal;

  /// Edit: the voucher was deleted meanwhile (404 on save).
  final bool gone;

  bool get editing => voucher != null;

  num? get heroAmount => recordAmount ?? amount;

  /// What the voucher moves: a payment's particulars total, else the hero.
  num get total => kind.hasParticulars
      ? particulars.fold<num>(0, (sum, p) => sum + (p.sentAmount ?? 0))
      : (heroAmount ?? 0);

  LedgerAccount? inSlot(VoucherSlot slot) =>
      slot == VoucherSlot.ledger ? ledger : account;

  /// The balance line of [slot] (null without a pick or a balance).
  ({num before, num? after})? balanceOf(VoucherSlot slot) {
    final picked = inSlot(slot);
    if (picked == null) return null;
    return balanceLine(
      kind: kind,
      slot: slot,
      accountId: picked.id,
      before: picked.balance,
      amount: total,
      saved: saved,
    );
  }

  Shortfall? get shortfall {
    final slot = checkedSlot(kind);
    final source = slot == null ? null : inSlot(slot);
    if (source == null) return null;
    return shortfallOf(
      kind: kind,
      amount: total,
      sourceId: source.id,
      sourceName: source.name,
      sourceBalance: source.balance,
      saved: saved,
    );
  }

  bool get sameAccounts => sameAccount(kind, ledger?.id, account?.id);

  /// What Save would refuse.
  Map<Object, VoucherIssue> get issues => validateVoucher(
    kind: kind,
    amount: heroAmount,
    ledgerId: ledger?.id,
    accountId: account?.id,
    particulars: [
      for (final p in particulars)
        (id: p.id, name: p.name, amount: p.sentAmount),
    ],
    shortfall: shortfall,
  );

  bool get valid => !lookupsFailed && issues.isEmpty;

  VoucherFormState copyWith({
    DateTime? date,
    bool clearDate = false,
    LedgerAccount? ledger,
    LedgerAccount? account,
    int? amount,
    bool amountEdited = false,
    List<ParticularDraft>? particulars,
    String? narration,
    List<AttachmentItem>? files,
    bool? dirty,
    bool? saving,
    bool? lookupsFailed,
    VoucherMoney? saved,
    String? sourceRefusal,
    bool clearSourceRefusal = false,
    bool? gone,
  }) => VoucherFormState(
    kind: kind,
    voucher: voucher,
    saved: saved ?? this.saved,
    date: clearDate ? null : (date ?? this.date),
    ledger: ledger ?? this.ledger,
    account: account ?? this.account,
    amount: amountEdited ? amount : this.amount,
    recordAmount: amountEdited ? null : recordAmount,
    particulars: particulars ?? this.particulars,
    narration: narration ?? this.narration,
    files: files ?? this.files,
    dirty: dirty ?? this.dirty,
    saving: saving ?? this.saving,
    lookupsFailed: lookupsFailed ?? this.lookupsFailed,
    sourceRefusal: clearSourceRefusal
        ? null
        : (sourceRefusal ?? this.sourceRefusal),
    gone: gone ?? this.gone,
  );
}

/// How a Save ended.
sealed class VoucherSaveOutcome {
  const VoucherSaveOutcome();
}

/// Saved; [id] is the voucher's (null when a create's answer had none).
final class VoucherSaved extends VoucherSaveOutcome {
  const VoucherSaved(this.id);

  final String? id;
}

/// Invalid, or a save already running: nothing was sent.
final class VoucherNotSent extends VoucherSaveOutcome {
  const VoucherNotSent();
}

/// A file couldn't be uploaded; it is marked and nothing was posted.
final class VoucherUploadFailed extends VoucherSaveOutcome {
  const VoucherUploadFailed();
}

/// Insufficient balance: [message] now shows under the checked account.
final class VoucherBalanceRefused extends VoucherSaveOutcome {
  const VoucherBalanceRefused(this.message);

  final String message;
}

/// The server refused with [message] (null: no usable message), e.g. the
/// 409 loan charge or a deleted account.
final class VoucherRefused extends VoucherSaveOutcome {
  const VoucherRefused(this.message);

  final String? message;
}

/// 409, e.g. an edit of a voucher behind an active loan charge: the
/// server's [message] (null when it had none) goes in an error sheet.
final class VoucherConflict extends VoucherSaveOutcome {
  const VoucherConflict(this.message);

  final String? message;
}

/// Edit: the voucher is gone (404).
final class VoucherGone extends VoucherSaveOutcome {
  const VoucherGone();
}

/// 403: no longer allowed here; the form closes with the server's
/// [message] (null when it had none).
final class VoucherForbidden extends VoucherSaveOutcome {
  const VoucherForbidden(this.message);

  final String? message;
}

/// Sent, but no answer came back: it may be saved.
final class VoucherUnknownOutcome extends VoucherSaveOutcome {
  const VoucherUnknownOutcome();
}

/// No connection; nothing was saved.
final class VoucherOffline extends VoucherSaveOutcome {
  const VoucherOffline();
}

/// The New / Edit voucher form of one kind. Edit reads the voucher (the
/// complete details seed, else GET /core/voucher/{id}) and the lookups it
/// matches names against, once; a failed voucher read fails the provider
/// (map it with `recordIssueOf`), a failed lookup sets
/// [VoucherFormState.lookupsFailed].
final voucherFormProvider = AsyncNotifierProvider.autoDispose
    .family<VoucherFormController, VoucherFormState, VoucherFormArgs>(
      VoucherFormController.new,
      retry: (_, _) => null,
    );

typedef _Snapshot = ({String? ledger, String? account, String rest});

class VoucherFormController extends AsyncNotifier<VoucherFormState> {
  VoucherFormController(this.args);

  final VoucherFormArgs args;
  int _nextId = 0;

  /// What the form held once loaded (after matching names): Back asks only
  /// when the form differs from it.
  _Snapshot? _baseline;
  DateTime? _newDay;

  VoucherKind get _kind => args.kind;

  @override
  Future<VoucherFormState> build() async {
    _nextId = 0;
    _newDay = null;
    // The lookups load with the form (critic 43: once on open); the pickers
    // read them again on each opening.
    ref.listen(ledgerAccountsProvider, (_, _) {});
    if (!_kind.ledgerIsMoneyAccount) ref.listen(ledgersProvider, (_, _) {});
    final id = args.voucherId;
    final VoucherFormState loaded;
    if (id == null) {
      loaded = VoucherFormState(
        kind: _kind,
        particulars: _kind.hasParticulars
            ? [ParticularDraft(id: _nextId++)]
            : const [],
      );
    } else {
      final voucher = await _voucher(id);
      loaded = await _match(_prefill(voucher));
    }
    _baseline = _snapshotOf(loaded);
    return loaded;
  }

  _Snapshot _snapshotOf(VoucherFormState s) {
    final picked = s.date;
    final newDay = _newDay;
    // On a new voucher, picking the business date again isn't a change.
    final date =
        picked != null &&
            newDay != null &&
            picked.year == newDay.year &&
            picked.month == newDay.month &&
            picked.day == newDay.day
        ? null
        : picked;
    return (
      ledger: s.ledger?.id,
      account: s.account?.id,
      rest: jsonEncode([
        date == null ? null : [date.year, date.month, date.day],
        s.heroAmount,
        [
          for (final p in s.particulars) [p.name, p.sentAmount, p.description],
        ],
        s.narration,
        [for (final f in s.files) f.url ?? f.file?.path ?? f.name],
      ]),
    );
  }

  Future<Voucher> _voucher(String id) async {
    final seed = args.seed;
    if (seed != null && seed.isComplete && seed.id == id) {
      if (seed.kind != _kind) throw const NotThisVoucherKind();
      return seed;
    }
    final key = (kind: _kind, id: id);
    final hold = ref.listen(voucherDetailProvider(key), (_, _) {});
    try {
      return await ref.read(voucherDetailProvider(key).future);
    } finally {
      hold.close();
    }
  }

  VoucherFormState _prefill(Voucher v) {
    final amount = v.amount;
    final fractional = amount != amount.roundToDouble();
    return VoucherFormState(
      kind: _kind,
      voucher: v,
      saved: VoucherMoney(kind: _kind, amount: amount),
      date: v.date,
      amount: _kind.hasAmountHero ? amount.round() : null,
      recordAmount: _kind.hasAmountHero && fractional ? amount : null,
      narration: v.description ?? '',
      files: [for (final a in v.attachments) AttachmentItem.existing(a.url)],
      particulars: !_kind.hasParticulars
          ? const []
          : v.particulars.isEmpty
          ? [ParticularDraft(id: _nextId++)]
          : [
              for (final p in v.particulars)
                ParticularDraft(
                  id: _nextId++,
                  name: p.name,
                  amount: p.amount.round(),
                  recordAmount: p.amount == p.amount.roundToDouble()
                      ? null
                      : p.amount,
                  description: p.description ?? '',
                ),
            ],
    );
  }

  /// Finds the voucher's ledger and account names in the lookups, once
  /// (critic 8): Payment for / from in /core/ledger/list, Payment mode and
  /// both transfer accounts in /core/ledger/accounts (a transfer's From is
  /// the voucher's `ledger`, To its `account`). A name not found leaves its
  /// picker empty. Later lookup refreshes never touch the form.
  Future<VoucherFormState> _match(VoucherFormState s) async {
    final v = s.voucher!;
    final List<LedgerAccount> accounts;
    final List<LedgerAccount> ledgers;
    try {
      accounts = await ref.read(ledgerAccountsProvider.future);
      ledgers = _kind.ledgerIsMoneyAccount
          ? accounts
          : await ref.read(ledgersProvider.future);
    } catch (_) {
      return s.copyWith(lookupsFailed: true);
    }
    // Names are unique per business but case-sensitive ("Cash" and "cash"
    // can both exist): the exact name wins over a looser match.
    LedgerAccount? find(List<LedgerAccount> list, String name) =>
        list.where((a) => a.name == name).firstOrNull ??
        list.where((a) => sameName(a.name, name)).firstOrNull;

    final ledger = find(ledgers, v.ledger);
    final account = find(accounts, v.account);
    return VoucherFormState(
      kind: s.kind,
      voucher: v,
      saved: VoucherMoney(
        kind: _kind,
        amount: v.amount,
        ledgerId: ledger?.id,
        accountId: account?.id,
      ),
      date: s.date,
      ledger: ledger,
      account: account,
      amount: s.amount,
      recordAmount: s.recordAmount,
      particulars: s.particulars,
      narration: s.narration,
      files: s.files,
      dirty: s.dirty,
    );
  }

  void _edit(VoucherFormState Function(VoucherFormState s) change) {
    final current = state.value;
    if (current == null || current.saving) return;
    final next = change(current);
    state = AsyncData(next.copyWith(dirty: _snapshotOf(next) != _baseline));
  }

  void _patch(VoucherFormState Function(VoucherFormState s) change) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    state = AsyncData(change(current));
  }

  /// Reads the voucher again (it failed to load).
  void retry() {
    if (args.voucherId case final id?) {
      ref.invalidate(voucherDetailProvider((kind: _kind, id: id)));
    }
    ref.invalidateSelf();
  }

  /// Reads the failed lookups again and matches the voucher's names.
  Future<void> retryLookups() async {
    final current = state.value;
    if (current == null || !current.lookupsFailed) return;
    for (final provider in [ledgerAccountsProvider, ledgersProvider]) {
      if (ref.read(provider).hasError) ref.invalidate(provider);
    }
    _patch((s) => s.copyWith(lookupsFailed: false));
    final matched = await _match(current);
    _patch((s) {
      if (matched.lookupsFailed) return s.copyWith(lookupsFailed: true);
      // The matched names join the baseline: matching isn't a change.
      if (_baseline case final base?) {
        _baseline = (
          ledger: matched.ledger?.id,
          account: matched.account?.id,
          rest: base.rest,
        );
      }
      final next = s.copyWith(
        ledger: matched.ledger,
        account: matched.account,
        saved: matched.saved,
      );
      return next.copyWith(dirty: _snapshotOf(next) != _baseline);
    });
  }

  /// Null means the business date T.
  /// [today] is the business date when the user picked: a new voucher
  /// keeps the picked day even if the business day rolls over.
  void setDate(DateTime date, {required DateTime today}) {
    if (args.voucherId == null) _newDay ??= today;
    _edit((s) => s.copyWith(date: date));
  }

  void setLedger(LedgerAccount ledger) => _edit(
    (s) => s.copyWith(
      ledger: ledger,
      clearSourceRefusal:
          checkedSlot(_kind) == VoucherSlot.ledger && s.ledger?.id != ledger.id,
    ),
  );

  void setAccount(LedgerAccount account) => _edit(
    (s) => s.copyWith(
      account: account,
      clearSourceRefusal:
          checkedSlot(_kind) == VoucherSlot.account &&
          s.account?.id != account.id,
    ),
  );

  void setAmount(int? amount) => _edit(
    (s) => s.copyWith(
      amount: amount,
      amountEdited: true,
      clearSourceRefusal: true,
    ),
  );

  void setNarration(String text) => _edit((s) => s.copyWith(narration: text));

  /// Adds a blank card at the end; returns its id.
  int? addParticular() {
    final current = state.value;
    if (current == null || current.saving) return null;
    final id = _nextId++;
    _edit(
      (s) => s.copyWith(
        particulars: [
          ...s.particulars,
          ParticularDraft(id: id),
        ],
      ),
    );
    return id;
  }

  /// The last card stays.
  void removeParticular(int id) => _edit(
    (s) => s.particulars.length < 2
        ? s
        : s.copyWith(
            particulars: [
              for (final p in s.particulars)
                if (p.id != id) p,
            ],
            clearSourceRefusal: true,
          ),
  );

  void _particular(
    int id,
    ParticularDraft Function(ParticularDraft p) change, {
    bool amountChanged = false,
  }) => _edit(
    (s) => s.copyWith(
      particulars: [for (final p in s.particulars) p.id == id ? change(p) : p],
      clearSourceRefusal: amountChanged,
    ),
  );

  void setParticularName(int id, String name) =>
      _particular(id, (p) => p.copyWith(name: name));

  void setParticularAmount(int id, int? amount) => _particular(
    id,
    (p) => p.copyWith(amount: amount, amountEdited: true),
    amountChanged: true,
  );

  void setParticularDescription(int id, String text) =>
      _particular(id, (p) => p.copyWith(description: text));

  void addFiles(List<AttachmentItem> files) =>
      _edit((s) => s.copyWith(files: [...s.files, ...files]));

  void removeFile(int index) => _edit(
    (s) => s.copyWith(
      files: [
        for (final (i, f) in s.files.indexed)
          if (i != index) f,
      ],
    ),
  );

  /// Uploads the new files one at a time, then posts (or puts) the whole
  /// voucher with the kept and new attachment URLs. Never retried: a create
  /// has no client id. On success the kind's list, count and details reload
  /// (`financeChanged`), and so do the balances. The provider stays alive
  /// until it ends, even if the form closed.
  Future<VoucherSaveOutcome> save({required DateTime today}) async {
    final current = state.value;
    if (current == null || current.saving || !current.valid) {
      return const VoucherNotSent();
    }
    final link = ref.keepAlive();
    try {
      return await _save(current, today);
    } finally {
      link.close();
    }
  }

  Future<VoucherSaveOutcome> _save(VoucherFormState s, DateTime today) async {
    state = AsyncData(s.copyWith(saving: true, clearSourceRefusal: true));
    final upload = await uploadAttachments(
      ref.read(apiClientProvider),
      s.files,
      onChanged: (items) => _patch((x) => x.copyWith(files: items)),
    );
    if (upload.error != null) {
      _patch((x) => x.copyWith(saving: false, files: upload.items));
      return const VoucherUploadFailed();
    }

    final input = _input(s, today, attachmentUrls(upload.items));
    final repo = ref.read(voucherRepositoryProvider);
    try {
      final id = switch (args.voucherId) {
        final id? => await repo.update(id, input) ?? id,
        null => await repo.create(input),
      };
      _changed();
      return VoucherSaved(id);
    } catch (error) {
      return _failed(error);
    }
  }

  VoucherInput _input(VoucherFormState s, DateTime today, List<String> urls) {
    final date = s.date ?? today;
    final description = optionalText(s.narration);
    return switch (_kind) {
      VoucherKind.payment => PaymentInput(
        voucherDate: date,
        ledgerId: s.ledger!.id,
        accountId: s.account!.id,
        description: description,
        attachmentUrls: urls,
        particulars: [
          for (final p in s.particulars)
            ParticularInput(
              name: p.name,
              amount: p.sentAmount ?? 0,
              description: p.description,
            ),
        ],
      ),
      VoucherKind.receipt => ReceiptInput(
        voucherDate: date,
        ledgerId: s.ledger!.id,
        accountId: s.account!.id,
        amount: s.heroAmount ?? 0,
        description: description,
        attachmentUrls: urls,
      ),
      VoucherKind.contra => ContraInput(
        voucherDate: date,
        fromAccountId: s.ledger!.id,
        toAccountId: s.account!.id,
        amount: s.heroAmount ?? 0,
        description: description,
        attachmentUrls: urls,
      ),
    };
  }

  /// The kind's list, count and details read again; balances too.
  void _changed() {
    ref.financeChanged({_kind.topic});
    ref.invalidate(ledgerAccountsProvider);
  }

  /// Saving stays on until the outcome is settled, so Save can't be sent
  /// again meanwhile (critic 36).
  Future<VoucherSaveOutcome> _failed(Object error) async {
    final message = error is ApiException
        ? optionalText(error.message ?? '')
        : null;
    if (error is BadRequestException && isInsufficientBalanceMessage(message)) {
      final shown = withFullStop(message!);
      await _refreshBalances();
      _patch((x) => x.copyWith(saving: false, sourceRefusal: shown));
      return VoucherBalanceRefused(shown);
    }
    _patch((x) => x.copyWith(saving: false));
    if (isOfflineError(error)) {
      if (_mayHaveLanded(error)) {
        // Whatever is behind the form reloads and shows it if it landed.
        _changed();
        return const VoucherUnknownOutcome();
      }
      return const VoucherOffline();
    }
    if (error is NotFoundException) {
      final text = (message ?? '').toLowerCase();
      if (args.editing && text.startsWith('voucher')) {
        _patch((x) => x.copyWith(gone: true));
        ref.financeChanged({_kind.topic});
        return const VoucherGone();
      }
      // An account deleted meanwhile: the pickers stop listing it.
      ref
        ..invalidate(ledgerAccountsProvider)
        ..invalidate(ledgersProvider);
      return VoucherRefused(message);
    }
    if (error is ConflictException) return VoucherConflict(message);
    if (error is ForbiddenException) {
      // Whatever is behind the form reads its record again and, refused
      // too, leaves for the list.
      ref.financeChanged({_kind.topic});
      return VoucherForbidden(message);
    }
    if (error is ServerException) return const VoucherRefused(null);
    return VoucherRefused(message);
  }

  /// The balances changed since they were read: the picked accounts take
  /// the server's figures again.
  Future<void> _refreshBalances() async {
    ref.invalidate(ledgerAccountsProvider);
    final List<LedgerAccount> fresh;
    try {
      fresh = await ref.read(lookupRepositoryProvider).ledgerAccounts();
    } catch (_) {
      return;
    }
    LedgerAccount? again(LedgerAccount? picked) {
      if (picked == null) return null;
      for (final a in fresh) {
        if (a.id == picked.id) return a;
      }
      return null;
    }

    _patch(
      (x) => x.copyWith(
        ledger: _kind.ledgerIsMoneyAccount ? again(x.ledger) : null,
        account: again(x.account),
      ),
    );
  }

  /// The request may have reached the server: anything but a connection
  /// that never opened.
  static bool _mayHaveLanded(Object error) {
    final cause = error is ApiException ? error.cause : error;
    if (cause is DioException) {
      return cause.type != DioExceptionType.connectionTimeout &&
          cause.type != DioExceptionType.connectionError;
    }
    return true;
  }
}
