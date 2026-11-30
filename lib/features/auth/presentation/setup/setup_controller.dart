import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:umo_bars_portal/core/api/config/environment.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_models.dart';
import 'package:umo_bars_portal/features/auth/data/onboarding_repository.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/phone_rules.dart';

enum SetupStep { business, contact, list, plan, review }

enum SetupPhase { loading, loadFailed, form, pending, failed }

enum SetupOutcome { trial, paid }

enum SetupBusy { none, trial, pay }

enum IremboResult { success, failed }

enum ActivationError {
  /// PATCH /process/{id}/complete failed; Try again repeats only that call.
  complete,

  /// The business never became active; Try again polls again.
  notReady,
}

const _unset = Object();
final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

String _norm(String value) => value.trim().toLowerCase();

/// One business: the draft on the form, or one already in the list. [key]
/// stays the same while it is edited, so a logo upload lands on the right one.
class SetupEntry {
  const SetupEntry({
    required this.key,
    this.data = const BusinessDraft(),
    this.preview,
    this.file,
    this.uploading = false,
    this.uploadFailed = false,
  });

  final int key;
  final BusinessDraft data;

  /// The picked image, shown before (and instead of) the uploaded URL.
  final Uint8List? preview;
  final XFile? file;
  final bool uploading;
  final bool uploadFailed;

  bool get hasLogo => !uploading && !uploadFailed && data.logo != null;

  SetupEntry copyWith({
    BusinessDraft? data,
    Object? preview = _unset,
    Object? file = _unset,
    bool? uploading,
    bool? uploadFailed,
  }) => SetupEntry(
    key: key,
    data: data ?? this.data,
    preview: preview == _unset ? this.preview : preview as Uint8List?,
    file: file == _unset ? this.file : file as XFile?,
    uploading: uploading ?? this.uploading,
    uploadFailed: uploadFailed ?? this.uploadFailed,
  );
}

class SetupRemoved {
  const SetupRemoved(this.entry, this.at);

  final SetupEntry entry;
  final int at;
}

class SetupActivation {
  const SetupActivation({
    this.act = 0,
    this.error,
    this.failure,
    this.done = false,
  });

  /// 0–5: rows before [act] are done, row [act] is running.
  final int act;
  final ActivationError? error;

  /// Why [ActivationError.complete] happened; a server refusal shows its
  /// own message instead of "Check your connection".
  final AuthFailure? failure;

  /// Home can open: show the toast and call enterApp().
  final bool done;
}

class SetupState {
  const SetupState({
    required this.draft,
    this.phase = SetupPhase.loading,
    this.loadFailure,
    this.step = SetupStep.business,
    this.businesses = const [],
    this.cur = 0,
    this.draftVersion = 0,
    this.copied = false,
    this.removed,
    this.currencies,
    this.currenciesFailed = false,
    this.process,
    this.saving = false,
    this.saveFailure,
    this.plans,
    this.plansFailure,
    this.balances = const {},
    this.balanceFailures = const {},
    this.balanceQty = 0,
    this.planId,
    this.busy = SetupBusy.none,
    this.startFailure,
    this.invoiceNumber,
    this.invoicePlanId,
    this.payInvoice = false,
    this.paymentNotConfirmed = false,
    this.outcome,
    this.activation,
  });

  final SetupPhase phase;
  final AuthFailure? loadFailure;
  final SetupStep step;
  final List<SetupEntry> businesses;

  /// Index of [draft] in [businesses]; equal to its length for a new one.
  final int cur;
  final SetupEntry draft;

  /// Bumped whenever the form fields must be reloaded from [draft].
  final int draftVersion;
  final bool copied;
  final SetupRemoved? removed;
  final List<CurrencyOption>? currencies;
  final bool currenciesFailed;
  final OnboardingProcess? process;
  final bool saving;
  final AuthFailure? saveFailure;

  /// Visible plans; null while loading or after [plansFailure].
  final List<Plan>? plans;
  final AuthFailure? plansFailure;
  final Map<String, PlanBalance> balances;
  final Set<String> balanceFailures;
  final int balanceQty;
  final String? planId;
  final SetupBusy busy;
  final AuthFailure? startFailure;
  final String? invoiceNumber;

  /// The plan [invoiceNumber] was created for.
  final String? invoicePlanId;

  /// Review shows "Review and pay" for the saved invoice even on a plan with
  /// a trial: on resume, and after IremboPay closed with no answer.
  final bool payInvoice;
  final bool paymentNotConfirmed;
  final SetupOutcome? outcome;
  final SetupActivation? activation;

  int get count => businesses.length;

  /// The plan quantity: every business added, never typed.
  int get quantity => math.max(1, count);

  bool get isNew => cur >= count;

  int get stepNo => step.index + 1;

  Iterable<SetupEntry> get _others sync* {
    for (var i = 0; i < count; i++) {
      if (i != cur) yield businesses[i];
    }
  }

  SetupEntry? get tinOwner {
    final tin = _norm(draft.data.registrationNumber);
    if (tin.isEmpty) return null;
    return _others
        .where((b) => _norm(b.data.registrationNumber) == tin)
        .firstOrNull;
  }

  SetupEntry? get emailOwner {
    final email = _norm(draft.data.contactEmail);
    if (email.isEmpty) return null;
    return _others
        .where((b) => _norm(b.data.contactEmail) == email)
        .firstOrNull;
  }

  bool get emailValid => _emailPattern.hasMatch(draft.data.contactEmail.trim());

  bool get businessValid {
    final d = draft.data;
    return d.name.trim().length >= 3 &&
        d.registrationNumber.trim().length >= 3 &&
        tinOwner == null &&
        !draft.uploading;
  }

  bool get contactValid {
    final d = draft.data;
    return d.address.trim().length >= 3 &&
        d.contactPhone.length == 10 &&
        emailValid &&
        emailOwner == null &&
        d.currencyId.isNotEmpty &&
        d.momoCode.trim().isNotEmpty &&
        d.momoName.trim().isNotEmpty;
  }

  Plan? get selectedPlan => plans?.where((p) => p.id == planId).firstOrNull;

  PlanBalance? get selectedBalance => planId == null ? null : balances[planId];

  bool get payingInvoice =>
      payInvoice && invoiceNumber != null && invoicePlanId == planId;

  bool get trialSelected => (selectedPlan?.hasTrial ?? false) && !payingInvoice;

  bool get plansLoading => plans == null && plansFailure == null;

  bool get canContinue => switch (step) {
    SetupStep.business => businessValid,
    SetupStep.contact => contactValid,
    SetupStep.list => count >= 1,
    SetupStep.plan => selectedPlan != null && selectedBalance != null,
    SetupStep.review => selectedPlan != null && selectedBalance != null,
  };

  CurrencyOption? currencyById(String id) =>
      currencies?.where((c) => c.id == id).firstOrNull;

  SetupState copyWith({
    SetupPhase? phase,
    Object? loadFailure = _unset,
    SetupStep? step,
    List<SetupEntry>? businesses,
    int? cur,
    SetupEntry? draft,
    int? draftVersion,
    bool? copied,
    Object? removed = _unset,
    Object? currencies = _unset,
    bool? currenciesFailed,
    Object? process = _unset,
    bool? saving,
    Object? saveFailure = _unset,
    Object? plans = _unset,
    Object? plansFailure = _unset,
    Map<String, PlanBalance>? balances,
    Set<String>? balanceFailures,
    int? balanceQty,
    Object? planId = _unset,
    SetupBusy? busy,
    Object? startFailure = _unset,
    Object? invoiceNumber = _unset,
    Object? invoicePlanId = _unset,
    bool? payInvoice,
    bool? paymentNotConfirmed,
    Object? outcome = _unset,
    Object? activation = _unset,
  }) => SetupState(
    phase: phase ?? this.phase,
    loadFailure: loadFailure == _unset
        ? this.loadFailure
        : loadFailure as AuthFailure?,
    step: step ?? this.step,
    businesses: businesses ?? this.businesses,
    cur: cur ?? this.cur,
    draft: draft ?? this.draft,
    draftVersion: draftVersion ?? this.draftVersion,
    copied: copied ?? this.copied,
    removed: removed == _unset ? this.removed : removed as SetupRemoved?,
    currencies: currencies == _unset
        ? this.currencies
        : currencies as List<CurrencyOption>?,
    currenciesFailed: currenciesFailed ?? this.currenciesFailed,
    process: process == _unset ? this.process : process as OnboardingProcess?,
    saving: saving ?? this.saving,
    saveFailure: saveFailure == _unset
        ? this.saveFailure
        : saveFailure as AuthFailure?,
    plans: plans == _unset ? this.plans : plans as List<Plan>?,
    plansFailure: plansFailure == _unset
        ? this.plansFailure
        : plansFailure as AuthFailure?,
    balances: balances ?? this.balances,
    balanceFailures: balanceFailures ?? this.balanceFailures,
    balanceQty: balanceQty ?? this.balanceQty,
    planId: planId == _unset ? this.planId : planId as String?,
    busy: busy ?? this.busy,
    startFailure: startFailure == _unset
        ? this.startFailure
        : startFailure as AuthFailure?,
    invoiceNumber: invoiceNumber == _unset
        ? this.invoiceNumber
        : invoiceNumber as String?,
    invoicePlanId: invoicePlanId == _unset
        ? this.invoicePlanId
        : invoicePlanId as String?,
    payInvoice: payInvoice ?? this.payInvoice,
    paymentNotConfirmed: paymentNotConfirmed ?? this.paymentNotConfirmed,
    outcome: outcome == _unset ? this.outcome : outcome as SetupOutcome?,
    activation: activation == _unset
        ? this.activation
        : activation as SetupActivation?,
  );
}

final setupControllerProvider =
    NotifierProvider.autoDispose<SetupController, SetupState>(
      SetupController.new,
    );

class SetupController extends Notifier<SetupState> {
  static const _removedFor = Duration(seconds: 5);
  static const _firstStep = Duration(milliseconds: 1400);
  static const _stepPace = Duration(milliseconds: 1200);
  static const _homeDelay = Duration(milliseconds: 600);

  final _picker = ImagePicker();
  final _uploads = <int, CancelToken>{};
  Timer? _removedTimer;
  int _nextKey = 1;
  int _activationRun = 0;
  int _balanceRun = 0;
  bool _started = false;
  bool _plansInFlight = false;
  String _userId = '';
  String _rwfId = '';
  String? _savedJson;

  OnboardingRepository get _repo => ref.read(onboardingRepositoryProvider);

  @override
  SetupState build() {
    ref.onDispose(() {
      _removedTimer?.cancel();
      for (final token in _uploads.values) {
        token.cancel();
      }
      _uploads.clear();
      _activationRun++;
      _balanceRun++;
    });

    // GET /process needs the user id; never send it empty.
    ref.listen(sessionControllerProvider.select(_userIdOf), (_, id) {
      if (id.isNotEmpty) _begin(id);
    });
    final session = ref.read(sessionControllerProvider);
    final id = _userIdOf(session);
    if (id.isNotEmpty) Future.microtask(() => _begin(id));

    return SetupState(draft: _freshEntry(accountPhone: session.profile?.phone));
  }

  static String _userIdOf(SessionState session) {
    final cached = session.profile?.userId;
    if (cached != null && cached.isNotEmpty) return cached;
    return session.user?.id ?? '';
  }

  void _set(SetupState next) {
    if (ref.mounted) state = next;
  }

  SetupEntry _freshEntry({String? accountPhone}) {
    final digits = accountPhone == null
        ? ''
        : normalizePhoneDigits(accountPhone);
    return SetupEntry(
      key: _nextKey++,
      data: BusinessDraft(
        currencyId: _rwfId,
        contactPhone: digits.length == 10 ? digits : '',
      ),
    );
  }

  void _begin(String userId) {
    if (_started || !ref.mounted) return;
    _started = true;
    _userId = userId;
    unawaited(_load());
  }

  Future<void> retryLoad() => _load();

  Future<void> _load() async {
    _set(state.copyWith(phase: SetupPhase.loading, loadFailure: null));
    if (state.currencies == null) unawaited(_loadCurrencies());
    try {
      final process = await _repo.findOnboardingProcess(_userId);
      if (!ref.mounted) return;
      _resume(process);
    } on AuthFailure catch (failure) {
      if (!ref.mounted) return;
      _set(state.copyWith(phase: SetupPhase.loadFailed, loadFailure: failure));
    }
  }

  void _resume(OnboardingProcess? process) {
    final saved = process?.savedBusinesses ?? const <BusinessDraft>[];
    final completed = process?.isCompleted ?? false;
    final next = state.copyWith(phase: SetupPhase.form, process: process);
    if (saved.isEmpty && !completed) {
      _set(next.copyWith(step: SetupStep.business));
      return;
    }

    final entries = [
      for (final b in saved) SetupEntry(key: _nextKey++, data: b),
    ];
    _savedJson = _payloadJson(entries);
    final sub = process?.savedSubscription;
    _set(
      next.copyWith(
        businesses: entries,
        cur: entries.length,
        draft: _freshEntry(),
        draftVersion: state.draftVersion + 1,
        step: SetupStep.plan,
        planId: sub?.planId,
      ),
    );
    unawaited(_loadPlans());

    if (completed) {
      unawaited(_activate(needsComplete: false));
    } else if (sub != null && sub.isFreeTrial) {
      _set(state.copyWith(outcome: SetupOutcome.trial));
      unawaited(_activate(needsComplete: true));
    } else if (sub?.invoiceNumber != null && sub?.planId != null) {
      // Review and pay with the saved invoice; Pay opens it, never by itself.
      _set(
        state.copyWith(
          step: SetupStep.review,
          invoiceNumber: sub!.invoiceNumber,
          invoicePlanId: sub.planId,
          payInvoice: true,
        ),
      );
    }
  }

  Future<void> retryCurrencies() => _loadCurrencies();

  Future<void> _loadCurrencies() async {
    _set(state.copyWith(currenciesFailed: false));
    try {
      final list = await _repo.currencies();
      if (!ref.mounted) return;
      final rwf =
          list.where((c) => c.code.toUpperCase() == 'RWF').firstOrNull ??
          list.firstOrNull;
      _rwfId = rwf?.id ?? '';
      var draft = state.draft;
      if (draft.data.currencyId.isEmpty && _rwfId.isNotEmpty) {
        draft = draft.copyWith(data: draft.data.copyWith(currencyId: _rwfId));
      }
      _set(state.copyWith(currencies: list, draft: draft));
    } on AuthFailure {
      if (!ref.mounted) return;
      _set(state.copyWith(currenciesFailed: true));
    }
  }

  Future<void> retryPlans() => _loadPlans();

  Future<void> _loadPlans() async {
    if (_plansInFlight) return;
    _plansInFlight = true;
    _set(state.copyWith(plans: null, plansFailure: null));
    try {
      final plans = await _repo.plans();
      if (!ref.mounted) return;
      var next = state.copyWith(plans: plans);
      if (next.planId != null && next.selectedPlan == null) {
        next = next.copyWith(
          planId: null,
          invoiceNumber: null,
          invoicePlanId: null,
          step: next.step == SetupStep.review ? SetupStep.plan : next.step,
        );
      }
      _set(next);
      unawaited(_loadBalances());
    } on AuthFailure catch (failure) {
      if (!ref.mounted) return;
      _set(state.copyWith(plansFailure: failure));
    } finally {
      _plansInFlight = false;
    }
  }

  /// Every visible plan's total for this many businesses, in parallel.
  Future<void> _loadBalances() async {
    final plans = state.plans;
    if (plans == null) return;
    final qty = state.quantity;
    final run = ++_balanceRun;
    _set(
      state.copyWith(
        balances: const {},
        balanceFailures: const {},
        balanceQty: qty,
      ),
    );
    await Future.wait([for (final p in plans) _loadBalance(p.id, qty, run)]);
  }

  Future<void> _loadBalance(String planId, int qty, int run) async {
    try {
      final balance = await _repo.planBalance(planId, qty);
      if (!ref.mounted || run != _balanceRun) return;
      _set(
        state.copyWith(
          balances: {...state.balances, planId: balance},
          balanceFailures: {...state.balanceFailures}..remove(planId),
        ),
      );
    } on AuthFailure {
      if (!ref.mounted || run != _balanceRun) return;
      _set(state.copyWith(balanceFailures: {...state.balanceFailures, planId}));
    }
  }

  void retryBalance(String planId) {
    _set(
      state.copyWith(
        balanceFailures: {...state.balanceFailures}..remove(planId),
      ),
    );
    unawaited(_loadBalance(planId, state.quantity, _balanceRun));
  }

  // ── Business and contact ─────────────────────────────────────────────

  void updateDraft(BusinessDraft Function(BusinessDraft data) change) {
    final draft = state.draft;
    _set(state.copyWith(draft: draft.copyWith(data: change(draft.data))));
  }

  void selectCurrency(String id) =>
      updateDraft((d) => d.copyWith(currencyId: id));

  Future<void> pickLogo(ImageSource source) async {
    final XFile? file;
    try {
      file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
    } catch (_) {
      // Permission refused or no camera: nothing changes.
      return;
    }
    if (file == null || !ref.mounted) return;
    final bytes = await file.readAsBytes();
    if (!ref.mounted) return;
    final key = state.draft.key;
    _updateDraftEntry(
      key,
      (e) => e.copyWith(
        preview: bytes,
        file: file,
        uploading: true,
        uploadFailed: false,
        data: e.data.copyWith(logo: () => null),
      ),
    );
    await _upload(key, file);
  }

  Future<void> retryLogo() async {
    final draft = state.draft;
    final file = draft.file;
    if (file == null || draft.uploading) return;
    _updateDraftEntry(
      draft.key,
      (e) => e.copyWith(uploading: true, uploadFailed: false),
    );
    await _upload(draft.key, file);
  }

  Future<void> _upload(int key, XFile file) async {
    _uploads.remove(key)?.cancel();
    final token = CancelToken();
    _uploads[key] = token;
    try {
      final url = await _repo.uploadLogo(file, cancelToken: token);
      if (!ref.mounted || token.isCancelled) return;
      _updateDraftEntry(
        key,
        (e) => e.copyWith(
          uploading: false,
          uploadFailed: false,
          data: e.data.copyWith(logo: () => url),
        ),
      );
    } on AuthFailure {
      if (!ref.mounted || token.isCancelled) return;
      _updateDraftEntry(
        key,
        (e) => e.copyWith(uploading: false, uploadFailed: true),
      );
    } finally {
      if (identical(_uploads[key], token)) _uploads.remove(key);
    }
  }

  void removeLogo() {
    final key = state.draft.key;
    _uploads.remove(key)?.cancel();
    _updateDraftEntry(
      key,
      (e) => e.copyWith(
        preview: null,
        file: null,
        uploading: false,
        uploadFailed: false,
        data: e.data.copyWith(logo: () => null),
      ),
    );
  }

  /// Uploads only touch the draft; leaving the draft cancels its upload.
  void _updateDraftEntry(int key, SetupEntry Function(SetupEntry) change) {
    if (state.draft.key != key) return;
    _set(state.copyWith(draft: change(state.draft)));
  }

  void continueBusiness() {
    if (!state.businessValid) return;
    _set(state.copyWith(step: SetupStep.contact, copied: false));
  }

  /// "Save business": writes the draft into the list (nothing is sent yet).
  void commitDraft() {
    if (!state.contactValid) return;
    final list = [...state.businesses];
    if (state.isNew) {
      list.add(state.draft);
    } else {
      list[state.cur] = state.draft;
    }
    _set(
      state.copyWith(
        businesses: list,
        step: SetupStep.list,
        copied: false,
        removed: null,
        saveFailure: null,
      ),
    );
  }

  void copyFromFirst() {
    final first = state.businesses.firstOrNull;
    if (first == null) return;
    final from = first.data;
    _set(
      state.copyWith(
        draft: state.draft.copyWith(
          data: state.draft.data.copyWith(
            contactPhone: from.contactPhone,
            currencyId: from.currencyId,
            momoCode: from.momoCode,
            momoName: from.momoName,
          ),
        ),
        copied: true,
        draftVersion: state.draftVersion + 1,
      ),
    );
  }

  void editBusiness(int index) {
    if (state.saving || index < 0 || index >= state.count) return;
    _clearRemoved();
    _set(
      state.copyWith(
        draft: state.businesses[index],
        cur: index,
        step: SetupStep.business,
        draftVersion: state.draftVersion + 1,
        copied: false,
        saveFailure: null,
      ),
    );
  }

  void addBusiness() {
    if (state.saving) return;
    _clearRemoved();
    _set(
      state.copyWith(
        draft: _freshEntry(),
        cur: state.count,
        step: SetupStep.business,
        draftVersion: state.draftVersion + 1,
        copied: false,
        saveFailure: null,
      ),
    );
  }

  void removeBusiness() {
    if (state.saving || state.isNew || state.count < 2) return;
    final at = state.cur;
    final entry = state.businesses[at];
    _uploads.remove(entry.key)?.cancel();
    _set(
      state.copyWith(
        businesses: [...state.businesses]..removeAt(at),
        step: SetupStep.list,
        copied: false,
        removed: SetupRemoved(entry, at),
      ),
    );
    _removedTimer?.cancel();
    _removedTimer = Timer(_removedFor, _clearRemoved);
  }

  void undoRemove() {
    final removed = state.removed;
    if (removed == null) return;
    _removedTimer?.cancel();
    final list = [...state.businesses];
    list.insert(math.min(removed.at, list.length), removed.entry);
    _set(state.copyWith(businesses: list, removed: null));
  }

  void _clearRemoved() {
    _removedTimer?.cancel();
    if (state.removed != null) _set(state.copyWith(removed: null));
  }

  void back() {
    if (state.activation != null ||
        state.busy != SetupBusy.none ||
        state.saving) {
      return;
    }
    switch (state.step) {
      case SetupStep.business:
        if (state.count == 0) return;
        _uploads.remove(state.draft.key)?.cancel();
        _set(state.copyWith(step: SetupStep.list, copied: false));
      case SetupStep.contact:
        _set(state.copyWith(step: SetupStep.business));
      case SetupStep.list:
        if (state.count == 0) return;
        _clearRemoved();
        final last = state.count - 1;
        _set(
          state.copyWith(
            draft: state.businesses[last],
            cur: last,
            step: SetupStep.contact,
            draftVersion: state.draftVersion + 1,
            copied: false,
            saveFailure: null,
          ),
        );
      case SetupStep.plan:
        _set(state.copyWith(step: SetupStep.list));
      case SetupStep.review:
        _set(
          state.copyWith(
            step: SetupStep.plan,
            startFailure: null,
            payInvoice: false,
            paymentNotConfirmed: false,
          ),
        );
    }
  }

  // ── Save, plans and checkout ─────────────────────────────────────────

  static String _payloadJson(List<SetupEntry> entries) =>
      jsonEncode([for (final e in entries) e.data.toJson()]);

  /// "Choose a plan": the one save of the BUSINESS_DETAILS step.
  Future<void> choosePlan() async {
    if (state.count == 0 || state.saving) return;
    _clearRemoved();
    final json = _payloadJson(state.businesses);
    if (json == _savedJson && state.process != null) {
      _toPlan();
      return;
    }

    _set(state.copyWith(saving: true, saveFailure: null));
    try {
      final process = await _repo.saveBusinessStep(
        userId: _userId,
        businesses: [for (final e in state.businesses) e.data],
        existing: state.process,
      );
      if (!ref.mounted) return;
      if (process == null) throw const OtherFailure();
      _savedJson = json;
      // A new list means a new quantity: an older invoice no longer fits.
      _set(
        state.copyWith(
          process: process,
          saving: false,
          invoiceNumber: null,
          invoicePlanId: null,
        ),
      );
      // Navigation is blocked while saving; never pull the user off another
      // step if something got through anyway.
      if (state.step == SetupStep.list) _toPlan();
    } on AuthFailure catch (failure) {
      if (!ref.mounted) return;
      _set(state.copyWith(saving: false, saveFailure: failure));
    }
  }

  void _toPlan() {
    _set(state.copyWith(step: SetupStep.plan, saveFailure: null));
    if (state.plans == null) {
      unawaited(_loadPlans());
    } else if (state.balanceQty != state.quantity) {
      unawaited(_loadBalances());
    } else {
      for (final id in [...state.balanceFailures]) {
        retryBalance(id);
      }
    }
  }

  /// Plan step "Edit": back to the list.
  void toList() {
    if (state.saving) return;
    _set(state.copyWith(step: SetupStep.list));
  }

  void selectPlan(String id) => _set(state.copyWith(planId: id));

  void continueWithPlan() {
    if (!state.canContinue) return;
    _set(
      state.copyWith(
        step: SetupStep.review,
        startFailure: null,
        paymentNotConfirmed: false,
      ),
    );
  }

  /// Starts the trial or the payment. Returns the invoice to open in
  /// IremboPay, or null (trial running, failed, or no key to pay with).
  Future<String?> checkout({required bool trial}) async {
    final plan = state.selectedPlan;
    final process = state.process;
    if (plan == null || process == null || state.busy != SetupBusy.none) {
      return null;
    }
    final saved = state.invoiceNumber;
    if (!trial && saved != null && state.invoicePlanId == plan.id) {
      return _payWith(saved);
    }

    _set(
      state.copyWith(
        busy: trial ? SetupBusy.trial : SetupBusy.pay,
        startFailure: null,
        paymentNotConfirmed: false,
      ),
    );
    try {
      final result = await _repo.initiate(
        processId: process.id,
        planId: plan.id,
        isFreeTrial: trial,
        quantity: state.quantity,
      );
      if (!ref.mounted) return null;
      if (!result.continueToPayment) {
        _set(
          state.copyWith(
            busy: SetupBusy.none,
            outcome: trial ? SetupOutcome.trial : SetupOutcome.paid,
          ),
        );
        unawaited(_activate(needsComplete: true));
        return null;
      }
      final invoice = result.invoiceNumber;
      if (invoice == null) throw const OtherFailure();
      _set(
        state.copyWith(
          busy: SetupBusy.none,
          invoiceNumber: invoice,
          invoicePlanId: plan.id,
        ),
      );
      return _payWith(invoice);
    } on AuthFailure catch (failure) {
      if (!ref.mounted) return null;
      _set(state.copyWith(busy: SetupBusy.none, startFailure: failure));
      return null;
    }
  }

  String? _payWith(String invoice) {
    if (Environment.iremboPayPublicKey.isEmpty) {
      _set(state.copyWith(phase: SetupPhase.failed));
      return null;
    }
    _set(state.copyWith(paymentNotConfirmed: false));
    return invoice;
  }

  /// The IremboPay sheet closed; null means closed with no answer.
  void paymentClosed(IremboResult? result) {
    switch (result) {
      case null:
        _set(
          state.copyWith(
            phase: SetupPhase.form,
            step: SetupStep.review,
            payInvoice: true,
            paymentNotConfirmed: true,
          ),
        );
      case IremboResult.failed:
        _set(state.copyWith(phase: SetupPhase.failed));
      case IremboResult.success:
        _set(state.copyWith(outcome: SetupOutcome.paid));
        unawaited(_activate(needsComplete: true, confirming: true));
    }
  }

  /// "Try again · RWF …": back to review with the same invoice.
  Future<String?> retryPayment() async {
    _set(
      state.copyWith(
        phase: SetupPhase.form,
        step: SetupStep.review,
        payInvoice: true,
      ),
    );
    final invoice = state.invoiceNumber;
    if (invoice != null) return _payWith(invoice);
    return checkout(trial: false);
  }

  /// "Choose another plan": the next Pay creates a new invoice.
  void chooseAnotherPlan() {
    _set(
      state.copyWith(
        phase: SetupPhase.form,
        step: SetupStep.plan,
        outcome: null,
        invoiceNumber: null,
        invoicePlanId: null,
        payInvoice: false,
        paymentNotConfirmed: false,
        startFailure: null,
      ),
    );
  }

  // ── Activation ───────────────────────────────────────────────────────

  bool _stale(int run) => !ref.mounted || run != _activationRun;

  Future<void> _holdUntil(DateTime start, Duration length) async {
    final left = length - DateTime.now().difference(start);
    if (left > Duration.zero) await Future<void>.delayed(left);
  }

  Future<void> _activate({
    required bool needsComplete,
    bool confirming = false,
  }) async {
    final run = ++_activationRun;
    _set(
      state.copyWith(
        phase: confirming ? SetupPhase.pending : SetupPhase.form,
        activation: confirming ? null : const SetupActivation(),
      ),
    );
    final started = DateTime.now();
    if (needsComplete && !await _complete(run)) return;
    if (confirming) {
      await _holdUntil(started, _stepPace);
      if (_stale(run)) return;
      _set(
        state.copyWith(
          phase: SetupPhase.form,
          activation: const SetupActivation(),
        ),
      );
      await _holdUntil(DateTime.now(), _stepPace);
    } else {
      await _holdUntil(started, _firstStep);
    }
    if (_stale(run)) return;
    await _runSteps(run);
  }

  Future<bool> _complete(int run) async {
    final id = state.process?.id ?? '';
    try {
      if (id.isEmpty) throw const OtherFailure();
      await _repo.completeProcess(id);
      return !_stale(run);
    } on AuthFailure catch (failure) {
      if (!_stale(run)) {
        _set(
          state.copyWith(
            phase: SetupPhase.form,
            activation: SetupActivation(
              error: ActivationError.complete,
              failure: failure,
            ),
          ),
        );
      }
      return false;
    }
  }

  Future<void> _runSteps(int run) async {
    _set(state.copyWith(activation: const SetupActivation(act: 1)));
    final ready = ref
        .read(sessionControllerProvider.notifier)
        .awaitActiveBusiness();
    for (var act = 2; act <= 4; act++) {
      await Future<void>.delayed(_stepPace);
      if (_stale(run)) return;
      _set(state.copyWith(activation: SetupActivation(act: act)));
    }
    await _finish(run, ready);
  }

  Future<void> _finish(int run, Future<bool> ready) async {
    final started = DateTime.now();
    final ok = await ready;
    if (_stale(run)) return;
    if (!ok) {
      _set(
        state.copyWith(
          activation: const SetupActivation(
            act: 4,
            error: ActivationError.notReady,
          ),
        ),
      );
      return;
    }
    await _holdUntil(started, _stepPace);
    if (_stale(run)) return;
    _set(state.copyWith(activation: const SetupActivation(act: 5)));
    await Future<void>.delayed(_homeDelay);
    if (_stale(run)) return;
    _set(state.copyWith(activation: const SetupActivation(act: 5, done: true)));
  }

  Future<void> retryActivation() async {
    final error = state.activation?.error;
    if (error == null) return;
    final run = ++_activationRun;
    switch (error) {
      case ActivationError.complete:
        _set(state.copyWith(activation: const SetupActivation()));
        final started = DateTime.now();
        if (!await _complete(run)) return;
        await _holdUntil(started, _firstStep);
        if (_stale(run)) return;
        await _runSteps(run);
      case ActivationError.notReady:
        _set(state.copyWith(activation: const SetupActivation(act: 4)));
        await _finish(
          run,
          ref.read(sessionControllerProvider.notifier).awaitActiveBusiness(),
        );
    }
  }
}
