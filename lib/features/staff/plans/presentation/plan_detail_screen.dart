import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/features/staff/plans/application/plan_format.dart';
import 'package:umo_bars_portal/features/staff/plans/application/plans_controller.dart';
import 'package:umo_bars_portal/features/staff/plans/presentation/plan_actions.dart';
import 'package:umo_bars_portal/features/staff/plans/presentation/plan_price_card.dart';
import 'package:umo_bars_portal/features/staff/plans/presentation/plan_row.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';

/// A plan's details (Routes.staffPlan, Canvas 8 PlanDetails), pushed in the
/// Plans branch with the tab bar kept. The tapped row's name shows at once
/// ([seed]), then GET /subscription/plan/{id}: status and visibility chips,
/// the price card, the key-value card, Description, Terms and conditions,
/// Features, Pricing tiers and Add-ons; blank rows and empty sections are
/// left out. ⋯ (UPDATE or DELETE) holds Edit plan and Delete plan. After a
/// delete, or when the plan is gone (404), it pops with [PlanRemoved].
class PlanDetailScreen extends ConsumerStatefulWidget {
  const PlanDetailScreen({super.key, required this.id, this.seed});

  final String id;

  /// The list's StaffPlan when opened from a row.
  final Object? seed;

  @override
  ConsumerState<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends ConsumerState<PlanDetailScreen> {
  StaffPlan? _seed;
  bool _inFlow = false;
  bool _goneHandled = false;
  bool _left = false;

  /// Set while a 404 waits for the details to be on screen again.
  GoRouterDelegate? _waitingOn;

  @override
  void initState() {
    super.initState();
    final seed = widget.seed;
    if (seed is StaffPlan && seed.id == widget.id) _seed = seed;
  }

  @override
  void dispose() {
    _waitingOn?.removeListener(_routeChanged);
    super.dispose();
  }

  void _retry() => ref.invalidate(staffPlanDetailProvider(widget.id));

  void _back() => Navigator.of(context).maybePop();

  /// Gone (404): back to Plans with the row removed and the toast, once
  /// nothing (the Update plan form, a sheet, another tab) is over the
  /// details; until then it waits for the route to change.
  void _gone(StaffPlan? plan) {
    if (_goneHandled || _left) return;
    _goneHandled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_onTop()) {
        _goneHandled = false;
        _waitForRoute();
        return;
      }
      _leave(PlanRemoved(plan ?? _placeholder(), deleted: false));
    });
  }

  /// The details are the top route of the shown branch, and nothing on the
  /// root navigator sits over the shell.
  bool _onTop() {
    if (ModalRoute.of(context)?.isCurrent != true) return false;
    final navigator = Navigator.of(context);
    if (ModalRoute.of(navigator.context)?.isCurrent == false) return false;
    final shell = StatefulNavigationShell.maybeOf(context);
    if (shell == null) return true;
    final branch = shell.route.branches[shell.currentIndex];
    return branch.navigatorKey.currentState == navigator;
  }

  void _waitForRoute() {
    if (_waitingOn != null) return;
    _waitingOn = GoRouter.of(context).routerDelegate
      ..addListener(_routeChanged);
  }

  void _routeChanged() {
    _waitingOn?.removeListener(_routeChanged);
    _waitingOn = null;
    // A frame later, once the route that left is off the history.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  StaffPlan _placeholder() =>
      StaffPlan(id: widget.id, name: '', basePrice: 0, currency: '');

  void _leave(PlanRemoved removed) {
    if (_left) return;
    _left = true;
    if (context.canPop()) {
      context.pop(removed);
      return;
    }
    // Opened without Plans under it: land there instead.
    final l10n = context.l10n;
    showUmoToast(
      context,
      removed.deleted ? l10n.staffPlanDeletedToast : l10n.staffPlanGone,
    );
    ref.staffPlansChanged();
    context.go(Routes.staffPlans);
  }

  Future<void> _actions(StaffPlan plan, PlanActionGates gates) async {
    if (_inFlow) return;
    _inFlow = true;
    try {
      final removed = await runPlanActions(context, ref, plan, gates);
      if (!mounted) return;
      if (removed != null) {
        _leave(removed);
      } else {
        // A 404 that came while a sheet was up is handled now.
        setState(() {});
      }
    } finally {
      _inFlow = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = ref.watch(staffPlanDetailProvider(widget.id));
    final error = value.hasError && !value.isLoading ? value.error : null;
    final plan = value.value ?? _seed;
    final loaded = value.hasValue;

    final canEdit = ref.watch(allowsProvider(StaffGates.planUpdate)) == true;
    final canDelete = ref.watch(allowsProvider(StaffGates.planDelete)) == true;
    final gates = (edit: canEdit, delete: canDelete);

    if (error is NotFoundException) _gone(plan);

    final Widget? footer;
    final List<Widget> children;
    if (error is NotFoundException) {
      footer = null;
      children = [
        StateCard(
          variant: StateCardVariant.compact,
          liveRegion: true,
          icon: Symbols.workspace_premium_rounded,
          title: l10n.staffPlanGone,
          actionLabel: l10n.back,
          onAction: _back,
        ),
      ];
    } else if (!loaded && error != null) {
      footer = null;
      children = [ErrorStateView(error: error, onRetry: _retry)];
    } else if (!loaded) {
      footer = const _ChipsSkeleton();
      children = [
        Semantics(
          label: l10n.staffPlanLoadingA11y,
          child: const ExcludeSemantics(child: _BodySkeleton()),
        ),
      ];
    } else {
      final shown = value.requireValue;
      footer = _Chips(plan: shown);
      children = [
        if (error != null)
          InlineNotice(
            lead: isOfflineError(error)
                ? l10n.listRefreshOfflineLead
                : l10n.listRefreshFailedLead,
            body: l10n.staffPlanRefreshStaleBody,
            actionLabel: l10n.tryAgain,
            onAction: _retry,
          ),
        ..._content(context, shown),
      ];
    }

    return PushedScaffold(
      title: plan?.name ?? '',
      backLabel: l10n.staffPlanBack,
      spacing: 14,
      titleFooter: footer,
      actions: [
        if (plan != null && loaded && (canEdit || canDelete))
          UmoCircleButton.compact(
            icon: Symbols.more_horiz_rounded,
            label: l10n.staffPlanActions,
            onTap: () => unawaited(_actions(value.requireValue, gates)),
          ),
      ],
      children: children,
    );
  }

  List<Widget> _content(BuildContext context, StaffPlan plan) {
    final l10n = context.l10n;
    final currencies = ref.watch(staffCurrenciesProvider).value;
    String currencyValue() {
      final code = plan.currency;
      final match = currencies?.where(
        (c) =>
            (c.code ?? '').toUpperCase() == code.toUpperCase() ||
            c.name.toUpperCase() == code.toUpperCase(),
      );
      final name = match == null || match.isEmpty ? null : match.first.name;
      if (name == null || name.toUpperCase() == code.toUpperCase()) {
        return code;
      }
      return l10n.staffDotJoin(code, name);
    }

    String? text(String? value) =>
        value == null || value.trim().isEmpty ? null : value.trim();
    String? count(num? value) =>
        value == null || value == 0 ? null : planNumber(value);

    final rows = <(String, String?)>[
      (l10n.staffPlanCode, text(plan.planCode)),
      (l10n.staffPlanType, text(enumLabel(plan.planType))),
      (l10n.staffPlanBillingCycle, text(enumLabel(plan.billingCycle))),
      (l10n.staffPlanCurrency, text(currencyValue())),
      (
        l10n.staffPlanTrialPeriod,
        plan.trialPeriodDays > 0
            ? l10n.staffDaysCount(plan.trialPeriodDays)
            : l10n.staffPlanNoTrial,
      ),
      (l10n.staffPlanMaxUsers, count(plan.maxUsers)),
      (
        l10n.staffPlanMaxStorage,
        plan.maxStorageGb == null || plan.maxStorageGb == 0
            ? null
            : l10n.staffPlanStorageGb(planNumber(plan.maxStorageGb!)),
      ),
      (l10n.staffPlanOrdering, count(plan.ordering)),
      (l10n.staffPlanPublicPlan, plan.isPublic ? l10n.yes : l10n.no),
    ];

    final description = text(plan.description);
    final terms = text(plan.termsAndConditions);
    return [
      PlanPriceCard(plan: plan),
      DetailCard(
        children: [
          for (final (label, value) in rows)
            if (value != null) KeyValueRow(label: label, value: value),
        ],
      ),
      if (description != null) ...[
        _Header(l10n.staffPlanDescription),
        _TextCard(description),
      ],
      if (terms != null) ...[_Header(l10n.staffPlanTerms), _TextCard(terms)],
      if (plan.features.isNotEmpty) ...[
        _Header(l10n.staffPlanFeaturesTitle(plan.features.length)),
        DetailCard(
          children: [for (final f in plan.features) _feature(l10n, f)],
        ),
      ],
      if (plan.pricingTiers.isNotEmpty) ...[
        _Header(l10n.staffPlanTiersTitle(plan.pricingTiers.length)),
        DetailCard(
          children: [
            for (final t in plan.pricingTiers) _tier(l10n, plan.currency, t),
          ],
        ),
      ],
      if (plan.addOns.isNotEmpty) ...[
        _Header(l10n.staffPlanAddOnsTitle(plan.addOns.length)),
        DetailCard(
          children: [
            for (final a in plan.addOns) _addOn(l10n, plan.currency, a),
          ],
        ),
      ],
    ];
  }

  Widget _feature(AppLocalizations l10n, StaffPlanFeature f) {
    final type = enumLabel(f.typeName);
    final meta = type.isEmpty
        ? null
        : l10n.staffPlanFeatureMeta(type, '${f.ordering}');
    return PlanLine(
      title: f.name,
      trailing: f.value.isEmpty ? null : f.value,
      trailingWraps: true,
      meta: meta,
      metaTabular: true,
      chips: [
        if (f.isHighlighted)
          IconTheme.merge(
            data: const IconThemeData(fill: 1),
            child: StatusChip(
              label: l10n.staffPlanHighlighted,
              icon: Symbols.star_rounded,
              tone: ChipTone.info,
            ),
          ),
      ],
      semanticLabel: [
        f.name,
        f.value,
        ?meta,
        if (f.isHighlighted) l10n.staffPlanHighlighted,
      ].where((t) => t.isNotEmpty).join(', '),
    );
  }

  Widget _tier(AppLocalizations l10n, String currency, StaffPlanTier t) {
    final min = planNumber(t.minQuantity);
    final max = t.maxQuantity;
    final range = max == null
        ? l10n.staffPlanTierFrom(min)
        : l10n.staffPlanTierRange(min, planNumber(max));
    final spoken = max == null
        ? l10n.staffPlanTierFromA11y(min)
        : l10n.staffPlanTierRangeA11y(min, planNumber(max));
    final price = planMoney(currency, t.unitPrice);
    final description = t.description;
    return PlanLine(
      title: range,
      titleTabular: true,
      trailing: price,
      meta: description,
      semanticLabel: [spoken, price, ?description].join(', '),
    );
  }

  Widget _addOn(AppLocalizations l10n, String currency, StaffPlanAddOn a) {
    final price = planMoney(currency, a.price);
    final recurring = a.isRecurring
        ? l10n.staffPlanRecurring
        : l10n.staffPlanOneTime;
    final active = a.isActive ? l10n.staffPlanActive : l10n.staffPlanNotActive;
    return PlanLine(
      title: a.name,
      trailing: price,
      meta: a.description,
      chips: [
        StatusChip(label: recurring, tone: ChipTone.muted),
        StatusChip(
          label: active,
          tone: a.isActive ? ChipTone.success : ChipTone.muted,
        ),
      ],
      semanticLabel: [
        a.name,
        price,
        ?a.description,
        recurring,
        active,
      ].join(', '),
    );
  }
}

/// The status and visibility chips under the title.
class _Chips extends StatelessWidget {
  const _Chips({required this.plan});

  final StaffPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        ?planStatusChip(plan.status),
        StatusChip(
          label: plan.isPublic ? l10n.staffPlanPublic : l10n.staffPlanNotPublic,
          tone: ChipTone.muted,
        ),
      ],
    );
  }
}

class _ChipsSkeleton extends StatelessWidget {
  const _ChipsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: Row(
        spacing: 6,
        children: [
          Skeleton(width: 56, height: 22, radius: 11),
          Skeleton(width: 56, height: 22, radius: 11),
        ],
      ),
    );
  }
}

/// The price card and a six-row key-value card while the plan loads.
class _BodySkeleton extends StatelessWidget {
  const _BodySkeleton();

  static const _widths = [0.30, 0.24, 0.28, 0.36, 0.22, 0.20];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        const PlanPriceCardSkeleton(),
        DetailCard(
          children: [
            for (final w in _widths)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 15,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Skeleton(width: constraints.maxWidth * w, height: 18),
                      Skeleton(width: constraints.maxWidth * 0.3, height: 18),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// A caps section header (".sech.caps", margin-top 6): 12 pt capitals,
/// read in its own case as a header.
class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 22),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Semantics(
              header: true,
              label: text,
              excludeSemantics: true,
              child: Text(
                text.toUpperCase(),
                style: UmoType.sectionHeaderCaps.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Description and Terms (".txt"): padding 13 16, 17/24 #3F3F46, line
/// breaks kept.
class _TextCard extends StatelessWidget {
  const _TextCard(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: SizedBox(
        width: double.infinity,
        child: Text(
          text,
          style: UmoType.bodyParagraph.copyWith(color: UmoColors.tileIcon),
        ),
      ),
    );
  }
}
