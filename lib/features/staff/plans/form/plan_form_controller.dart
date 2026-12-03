import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/fields/money_field.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_requests.dart';

/// What the form needs before it shows anything: the five lookups and, on
/// Update plan, the plan read again (never the details screen's copy).
@immutable
class PlanFormSource {
  const PlanFormSource({
    required this.types,
    required this.cycles,
    required this.currencies,
    required this.statuses,
    required this.featureTypes,
    this.plan,
  });

  final List<StaffLookup> types;
  final List<StaffLookup> cycles;
  final List<StaffLookup> currencies;
  final List<StaffLookup> statuses;
  final List<StaffLookup> featureTypes;
  final StaffPlan? plan;
}

/// The lookups (and the plan for [planId]) loaded together; it fails when
/// any of them fails, so the form never opens half-filled.
final planFormSourceProvider = FutureProvider.autoDispose
    .family<PlanFormSource, String?>((ref, planId) async {
      final types = ref.watch(staffPlanTypesProvider.future);
      final cycles = ref.watch(staffBillingCyclesProvider.future);
      final currencies = ref.watch(staffCurrenciesProvider.future);
      final statuses = ref.watch(staffPlanStatusesProvider.future);
      final featureTypes = ref.watch(staffPlanFeatureTypesProvider.future);
      final scope = ref.watch(staffScopeProvider);
      Future<StaffPlan?> plan = Future.value();
      if (planId != null) {
        if (scope == null) return Completer<PlanFormSource>().future;
        final cancel = CancelToken();
        ref.onDispose(cancel.cancel);
        plan = ref
            .read(staffSubscriptionRepositoryProvider)
            .plan(planId, cancelToken: cancel);
      }
      final lookups = await Future.wait([
        types,
        cycles,
        currencies,
        statuses,
        featureTypes,
      ]);
      return PlanFormSource(
        types: lookups[0],
        cycles: lookups[1],
        currencies: lookups[2],
        statuses: lookups[3],
        featureTypes: lookups[4],
        plan: await plan,
      );
    }, retry: noProviderRetry);

/// Reloads the form's lookups and plan (Try again).
void retryPlanFormSource(WidgetRef ref, String? planId) {
  ref
    ..invalidate(staffPlanTypesProvider)
    ..invalidate(staffBillingCyclesProvider)
    ..invalidate(staffCurrenciesProvider)
    ..invalidate(staffPlanStatusesProvider)
    ..invalidate(staffPlanFeatureTypesProvider)
    ..invalidate(planFormSourceProvider(planId));
}

/// The four segments, in the order a failed save looks through them.
enum PlanPart { details, features, tiers, addons }

/// The Details fields that can fail, top to bottom.
enum PlanField { name, type, cycle, currency, base, description }

/// The card fields that can fail.
enum PlanRowField {
  featureName,
  featureType,
  featureValue,
  tierMin,
  tierPrice,
  addOnName,
  addOnPrice;

  PlanPart get part => switch (this) {
    featureName || featureType || featureValue => PlanPart.features,
    tierMin || tierPrice => PlanPart.tiers,
    addOnName || addOnPrice => PlanPart.addons,
  };
}

/// One card field: the row's key with the field.
typedef PlanRowKey = ({int row, PlanRowField field});

/// The part a failing field (a [PlanField] or a [PlanRowKey]) sits in.
PlanPart planPartOf(Object field) =>
    field is PlanRowKey ? field.field.part : PlanPart.details;

/// The lookup whose name (or currency code) matches [raw], ignoring case
/// (the plan answer carries names, not ids).
StaffLookup? matchLookup(List<StaffLookup> items, String? raw) {
  final wanted = raw?.trim().toLowerCase();
  if (wanted == null || wanted.isEmpty) return null;
  for (final item in items) {
    if (item.name.trim().toLowerCase() == wanted ||
        item.code?.trim().toLowerCase() == wanted) {
      return item;
    }
  }
  return null;
}

/// An amount as the money fields show it: '30,000', '9.99'; '' for null.
String formatPlanAmount(num? value) {
  if (value == null) return '';
  if (value == value.truncate()) return groupDigits(value.toInt());
  final fixed = value.abs().toStringAsFixed(2).split('.');
  final whole = groupDigits(int.parse(fixed[0]));
  return '${value < 0 ? '-' : ''}$whole.${fixed[1]}';
}

String _wholeOrBlank(num? value) =>
    value == null || value == 0 ? '' : value.toInt().toString();

abstract class _PlanRow {
  _PlanRow(this.key, this.id);

  final int key;

  /// The saved row's id, sent back on update (critic 9); null when new.
  final String? id;

  List<TextEditingController> get texts;
  List<FocusNode> get nodes;
  String get signature;

  void listen(VoidCallback listener) {
    for (final t in texts) {
      t.addListener(listener);
    }
  }

  void dispose() {
    for (final t in texts) {
      t.dispose();
    }
    for (final n in nodes) {
      n.dispose();
    }
  }
}

class PlanFeatureRow extends _PlanRow {
  PlanFeatureRow({
    required int key,
    String? id,
    String name = '',
    this.typeId,
    String value = '',
    String order = '',
    this.highlighted = false,
  }) : name = TextEditingController(text: name),
       value = TextEditingController(text: value),
       order = TextEditingController(text: order),
       super(key, id);

  final TextEditingController name;
  final TextEditingController value;
  final TextEditingController order;
  final nameFocus = FocusNode();
  final valueFocus = FocusNode();
  final orderFocus = FocusNode();
  String? typeId;
  bool highlighted;

  @override
  List<TextEditingController> get texts => [name, value, order];
  @override
  List<FocusNode> get nodes => [nameFocus, valueFocus, orderFocus];
  @override
  String get signature => [
    id,
    name.text,
    typeId,
    value.text,
    order.text,
    highlighted,
  ].join('\u0001');
}

class PlanTierRow extends _PlanRow {
  PlanTierRow({
    required int key,
    String? id,
    String min = '',
    String max = '',
    String price = '',
    String description = '',
  }) : min = TextEditingController(text: min),
       max = TextEditingController(text: max),
       price = TextEditingController(text: price),
       description = TextEditingController(text: description),
       super(key, id);

  final TextEditingController min;
  final TextEditingController max;
  final TextEditingController price;
  final TextEditingController description;
  final minFocus = FocusNode();
  final maxFocus = FocusNode();
  final priceFocus = FocusNode();
  final descriptionFocus = FocusNode();

  @override
  List<TextEditingController> get texts => [min, max, price, description];
  @override
  List<FocusNode> get nodes => [
    minFocus,
    maxFocus,
    priceFocus,
    descriptionFocus,
  ];
  @override
  String get signature =>
      [id, min.text, max.text, price.text, description.text].join('\u0001');
}

class PlanAddOnRow extends _PlanRow {
  PlanAddOnRow({
    required int key,
    String? id,
    String name = '',
    String price = '',
    String description = '',
    this.recurring = true,
    this.active = true,
  }) : name = TextEditingController(text: name),
       price = TextEditingController(text: price),
       description = TextEditingController(text: description),
       super(key, id);

  final TextEditingController name;
  final TextEditingController price;
  final TextEditingController description;
  final nameFocus = FocusNode();
  final priceFocus = FocusNode();
  final descriptionFocus = FocusNode();
  bool recurring;
  bool active;

  @override
  List<TextEditingController> get texts => [name, price, description];
  @override
  List<FocusNode> get nodes => [nameFocus, priceFocus, descriptionFocus];
  @override
  String get signature => [
    id,
    name.text,
    price.text,
    description.text,
    recurring,
    active,
  ].join('\u0001');
}

/// A field in the visible part's keyboard order; [number] fields get the
/// keyboard bar's arrows.
typedef PlanFocusStop = ({FocusNode node, bool number});

/// The New / Update plan form's state, checks and request body. Owned by
/// the screen, which disposes it.
class PlanFormController extends ChangeNotifier {
  PlanFormController({this.planId}) {
    for (final c in _texts) {
      c.addListener(notifyListeners);
    }
  }

  final String? planId;

  final name = TextEditingController();
  final base = TextEditingController();
  final setup = TextEditingController();
  final trial = TextEditingController();
  final users = TextEditingController();
  final storage = TextEditingController();
  final ordering = TextEditingController();
  final description = TextEditingController();
  final terms = TextEditingController();

  final nameFocus = FocusNode();
  final baseFocus = FocusNode();
  final setupFocus = FocusNode();
  final trialFocus = FocusNode();
  final usersFocus = FocusNode();
  final storageFocus = FocusNode();
  final orderingFocus = FocusNode();
  final descriptionFocus = FocusNode();
  final termsFocus = FocusNode();

  String? typeId;
  String? cycleId;
  String? currencyId;
  String? statusId;
  bool isPublic = true;

  final features = <PlanFeatureRow>[];
  final tiers = <PlanTierRow>[];
  final addOns = <PlanAddOnRow>[];

  /// Removed rows, disposed with the form (their cards still draw while
  /// they collapse).
  final _retired = <_PlanRow>[];

  PlanPart _part = PlanPart.details;
  PlanFormSource? _source;
  String? _initial;
  int _nextKey = 0;

  // The field takes whole numbers; a stored fraction (2.5 GB) goes back
  // as it was unless the field is edited.
  num? _storageOriginal;
  String _storagePrefill = '';

  bool get isEdit => planId != null;
  bool get ready => _source != null;
  PlanFormSource? get source => _source;

  List<TextEditingController> get _texts => [
    name,
    base,
    setup,
    trial,
    users,
    storage,
    ordering,
    description,
    terms,
  ];

  List<FocusNode> get _nodes => [
    nameFocus,
    baseFocus,
    setupFocus,
    trialFocus,
    usersFocus,
    storageFocus,
    orderingFocus,
    descriptionFocus,
    termsFocus,
  ];

  PlanPart get part => _part;
  set part(PlanPart value) {
    if (value == _part) return;
    _part = value;
    notifyListeners();
  }

  /// Anything different from the opening state (new: the defaults; edit:
  /// what was loaded).
  bool get dirty => _initial != null && _signature() != _initial;

  StaffLookup? get currency {
    final s = _source;
    if (s == null) return null;
    for (final c in s.currencies) {
      if (c.id == currencyId) return c;
    }
    return null;
  }

  /// The chosen currency's code for the money prefixes ('RWF').
  String get currencyCode {
    final c = currency;
    return c?.code ?? c?.name ?? '';
  }

  /// RWF stays whole; other currencies take cents (critic 25).
  int get decimals {
    final code = currencyCode.trim().toUpperCase();
    return code.isEmpty || code == 'RWF' ? 0 : 2;
  }

  /// Fills the form once, from [source] (defaults on New plan).
  void load(PlanFormSource source) {
    if (_source != null) return;
    _source = source;
    final plan = source.plan;
    if (plan == null) {
      currencyId =
          (matchLookup(source.currencies, 'RWF') ??
                  source.currencies.firstOrNull)
              ?.id;
      ordering.text = '0';
    } else {
      _prefill(source, plan);
    }
    _initial = _signature();
    notifyListeners();
  }

  void _prefill(PlanFormSource source, StaffPlan plan) {
    name.text = plan.name;
    description.text = plan.description ?? '';
    typeId = matchLookup(source.types, plan.planType)?.id;
    cycleId = matchLookup(source.cycles, plan.billingCycle)?.id;
    currencyId = matchLookup(source.currencies, plan.currency)?.id;
    statusId = matchLookup(source.statuses, plan.status)?.id;
    base.text = formatPlanAmount(plan.basePrice);
    setup.text = plan.setupFee == 0 ? '' : formatPlanAmount(plan.setupFee);
    trial.text = _wholeOrBlank(plan.trialPeriodDays);
    users.text = _wholeOrBlank(plan.maxUsers);
    _storageOriginal = plan.maxStorageGb;
    storage.text = _wholeOrBlank(plan.maxStorageGb);
    _storagePrefill = storage.text;
    ordering.text = plan.ordering.toString();
    isPublic = plan.isPublic;
    terms.text = plan.termsAndConditions ?? '';
    final typeIds = {for (final t in source.featureTypes) t.id};
    for (final f in plan.features) {
      final typeId = typeIds.contains(f.typeId)
          ? f.typeId
          : matchLookup(source.featureTypes, f.typeName)?.id;
      features.add(
        PlanFeatureRow(
          key: _nextKey++,
          id: _idOrNull(f.id),
          name: f.name,
          typeId: typeId,
          value: f.value,
          order: f.ordering.toString(),
          highlighted: f.isHighlighted,
        )..listen(notifyListeners),
      );
    }
    for (final t in plan.pricingTiers) {
      tiers.add(
        PlanTierRow(
          key: _nextKey++,
          id: _idOrNull(t.id),
          min: t.minQuantity.toString(),
          max: t.maxQuantity?.toString() ?? '',
          price: formatPlanAmount(t.unitPrice),
          description: t.description ?? '',
        )..listen(notifyListeners),
      );
    }
    for (final a in plan.addOns) {
      addOns.add(
        PlanAddOnRow(
          key: _nextKey++,
          id: _idOrNull(a.id),
          name: a.name,
          price: formatPlanAmount(a.price),
          description: a.description ?? '',
          recurring: a.isRecurring,
          active: a.isActive,
        )..listen(notifyListeners),
      );
    }
  }

  static String? _idOrNull(String id) => id.isEmpty ? null : id;

  String _signature() => [
    for (final t in _texts) t.text,
    typeId,
    cycleId,
    currencyId,
    statusId,
    isPublic,
    '[',
    for (final r in features) r.signature,
    '|',
    for (final r in tiers) r.signature,
    '|',
    for (final r in addOns) r.signature,
  ].join('\u0002');

  // ---- Edits ----

  void pickType(String id) => _set(() => typeId = id);
  void pickCycle(String id) => _set(() => cycleId = id);

  /// A switch to a whole-number currency (RWF) rounds the amounts already
  /// typed with cents, so none is sent with decimals.
  void pickCurrency(String id) => _set(() {
    final before = decimals;
    currencyId = id;
    if (before == 0 || decimals > 0) return;
    for (final c in [
      base,
      setup,
      for (final r in tiers) r.price,
      for (final r in addOns) r.price,
    ]) {
      final v = parseTypedAmount(c.text);
      if (v != null && v != v.truncate()) c.text = groupDigits(v.round());
    }
  });
  void pickStatus(String? id) => _set(() => statusId = id);
  void setPublic(bool value) => _set(() => isPublic = value);
  void setFeatureType(PlanFeatureRow row, String id) =>
      _set(() => row.typeId = id);
  void setHighlighted(PlanFeatureRow row, bool value) =>
      _set(() => row.highlighted = value);
  void setRecurring(PlanAddOnRow row, bool value) =>
      _set(() => row.recurring = value);
  void setActive(PlanAddOnRow row, bool value) =>
      _set(() => row.active = value);

  void _set(VoidCallback change) {
    change();
    notifyListeners();
  }

  /// A blank feature ordered after the others (portal: count + 1).
  PlanFeatureRow addFeature() {
    final row = PlanFeatureRow(key: _nextKey++, order: '${features.length + 1}')
      ..listen(notifyListeners);
    _set(() => features.add(row));
    return row;
  }

  /// A tier starting one past the last one's max (or min), else at 1.
  PlanTierRow addTier() {
    final last = tiers.lastOrNull;
    final from = last == null
        ? 1
        : (parseDigits(last.max.text) ?? parseDigits(last.min.text) ?? 0) + 1;
    final row = PlanTierRow(key: _nextKey++, min: '$from')
      ..listen(notifyListeners);
    _set(() => tiers.add(row));
    return row;
  }

  PlanAddOnRow addAddOn() {
    final row = PlanAddOnRow(key: _nextKey++)..listen(notifyListeners);
    _set(() => addOns.add(row));
    return row;
  }

  void removeFeature(PlanFeatureRow row) => _retire(features, row);
  void removeTier(PlanTierRow row) => _retire(tiers, row);
  void removeAddOn(PlanAddOnRow row) => _retire(addOns, row);

  void _retire<R extends _PlanRow>(List<R> rows, R row) {
    for (final n in row.nodes) {
      n.unfocus();
    }
    _set(() => rows.remove(row));
    _retired.add(row);
  }

  // ---- Keyboard order ----

  /// The visible part's fields in order, for the keyboard bar's arrows.
  List<PlanFocusStop> focusOrder() => switch (_part) {
    PlanPart.details => [
      (node: nameFocus, number: false),
      (node: baseFocus, number: true),
      (node: setupFocus, number: true),
      (node: trialFocus, number: true),
      (node: usersFocus, number: true),
      (node: storageFocus, number: true),
      (node: orderingFocus, number: true),
      (node: descriptionFocus, number: false),
      (node: termsFocus, number: false),
    ],
    PlanPart.features => [
      for (final r in features) ...[
        (node: r.nameFocus, number: false),
        (node: r.valueFocus, number: false),
        (node: r.orderFocus, number: true),
      ],
    ],
    PlanPart.tiers => [
      for (final r in tiers) ...[
        (node: r.minFocus, number: true),
        (node: r.maxFocus, number: true),
        (node: r.priceFocus, number: true),
        (node: r.descriptionFocus, number: false),
      ],
    ],
    PlanPart.addons => [
      for (final r in addOns) ...[
        (node: r.nameFocus, number: false),
        (node: r.priceFocus, number: true),
        (node: r.descriptionFocus, number: false),
      ],
    ],
  };

  // ---- Checks and body ----

  /// Every problem, in the order a failed save looks through them:
  /// Details top to bottom, then each feature, tier and add-on.
  Map<Object, String> problems(AppLocalizations l10n) {
    bool blank(TextEditingController c) => c.text.trim().isEmpty;
    final out = <Object, String>{
      if (blank(name)) PlanField.name: l10n.staffPlanNameRequired,
      if (typeId == null) PlanField.type: l10n.staffPlanTypeRequired,
      if (cycleId == null) PlanField.cycle: l10n.staffPlanCycleRequired,
      if (currency == null) PlanField.currency: l10n.staffPlanCurrencyRequired,
      if (parseTypedAmount(base.text) == null)
        PlanField.base: l10n.staffPlanBasePriceRequired,
      if (blank(description))
        PlanField.description: l10n.staffPlanDescriptionRequired,
    };
    void add(int row, PlanRowField field, bool failed, String message) {
      if (failed) out[(row: row, field: field)] = message;
    }

    for (final r in features) {
      add(
        r.key,
        PlanRowField.featureName,
        blank(r.name),
        l10n.staffPlanFeatureNameRequired,
      );
      add(
        r.key,
        PlanRowField.featureType,
        !_hasFeatureType(r.typeId),
        l10n.staffPlanFeatureTypeRequired,
      );
      add(
        r.key,
        PlanRowField.featureValue,
        blank(r.value),
        l10n.staffPlanFeatureValueRequired,
      );
    }
    for (final r in tiers) {
      add(
        r.key,
        PlanRowField.tierMin,
        (parseDigits(r.min.text) ?? 0) < 1,
        l10n.staffPlanTierMinError,
      );
      add(
        r.key,
        PlanRowField.tierPrice,
        parseTypedAmount(r.price.text) == null,
        l10n.staffPlanTierUnitPriceRequired,
      );
    }
    for (final r in addOns) {
      add(
        r.key,
        PlanRowField.addOnName,
        blank(r.name),
        l10n.staffPlanAddOnNameRequired,
      );
      add(
        r.key,
        PlanRowField.addOnPrice,
        parseTypedAmount(r.price.text) == null,
        l10n.staffPlanAddOnPriceRequired,
      );
    }
    return out;
  }

  bool _hasFeatureType(String? id) =>
      id != null && (_source?.featureTypes.any((t) => t.id == id) ?? false);

  /// The create / update body (call it only when [problems] is empty).
  PlanInput input() => PlanInput(
    name: name.text.trim(),
    description: description.text.trim(),
    planTypeId: typeId!,
    billingCycleId: cycleId!,
    currencyId: currencyId!,
    basePrice: parseTypedAmount(base.text) ?? 0,
    setupFee: parseTypedAmount(setup.text) ?? 0,
    trialPeriodDays: parseDigits(trial.text) ?? 0,
    maxUsers: parseDigits(users.text),
    maxStorageGb:
        storage.text == _storagePrefill &&
            _storageOriginal != null &&
            _storageOriginal != 0
        ? _storageOriginal
        : parseDigits(storage.text),
    statusId: statusId,
    isPublic: isPublic,
    ordering: parseDigits(ordering.text) ?? 0,
    termsAndConditions: terms.text.trim(),
    features: [
      for (final r in features)
        PlanFeatureInput(
          id: r.id,
          name: r.name.text.trim(),
          typeId: r.typeId!,
          value: r.value.text.trim(),
          ordering: parseDigits(r.order.text) ?? 0,
          isHighlighted: r.highlighted,
        ),
    ],
    pricingTiers: [
      for (final r in tiers)
        PlanTierInput(
          id: r.id,
          minQuantity: parseDigits(r.min.text) ?? 1,
          maxQuantity: parseDigits(r.max.text),
          unitPrice: parseTypedAmount(r.price.text) ?? 0,
          description: r.description.text.trim(),
        ),
    ],
    addOns: [
      for (final r in addOns)
        PlanAddOnInput(
          id: r.id,
          name: r.name.text.trim(),
          price: parseTypedAmount(r.price.text) ?? 0,
          description: r.description.text.trim(),
          isRecurring: r.recurring,
          isActive: r.active,
        ),
    ],
  );

  @override
  void dispose() {
    for (final c in _texts) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    for (final r in [...features, ...tiers, ...addOns, ..._retired]) {
      r.dispose();
    }
    super.dispose();
  }
}
