import 'dart:async' hide TimeoutException;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/controls/segmented_control.dart';
import 'package:umo_bars_portal/core/widgets/fields/keyboard_bar.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/staff/plans/application/plans_controller.dart';
import 'package:umo_bars_portal/features/staff/plans/form/parts/addons_part.dart';
import 'package:umo_bars_portal/features/staff/plans/form/parts/details_part.dart';
import 'package:umo_bars_portal/features/staff/plans/form/parts/features_part.dart';
import 'package:umo_bars_portal/features/staff/plans/form/parts/tiers_part.dart';
import 'package:umo_bars_portal/features/staff/plans/form/plan_form_controller.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_error_text.dart';

/// New plan (Routes.staffPlanNew) or Update plan with [planId]
/// (Routes.staffPlanEdit), full screen over the tab bar (Canvas 8
/// PlanForm): the title, the Details · Features · Tiers · Add-ons segments
/// and the chosen part, with "Create plan" / "Update plan" at the foot.
///
/// A save bumps the plans revision (Plans reloads page 1 keeping the
/// search; open details refetch) and closes the form with "Plan created /
/// updated successfully." above the tab bar. On Update plan a 404 closes
/// the form with [PlanFormGone] (the details take it from there).
class PlanFormScreen extends ConsumerStatefulWidget {
  const PlanFormScreen({super.key, this.planId});

  final String? planId;

  @override
  ConsumerState<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends ConsumerState<PlanFormScreen> {
  late final _form = PlanFormController(planId: widget.planId);
  final _errors = FormErrors<Object>(PlanField.values);
  final _scroll = ScrollController();
  final _segmentsKey = GlobalKey();

  bool _saving = false;
  bool _closingGone = false;

  Future<bool> _planGone(String id) async {
    try {
      await ref.read(staffSubscriptionRepositoryProvider).plan(id);
      return false;
    } on NotFoundException {
      return true;
    } catch (_) {
      return false;
    }
  }

  /// The last save's failure, above the button until the next Save.
  String? _notice;

  @override
  void initState() {
    super.initState();
    ref.listenManual<AsyncValue<PlanFormSource>>(
      planFormSourceProvider(widget.planId),
      (_, next) {
        if (next.error is NotFoundException && !next.isLoading) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _closeGone());
          return;
        }
        final value = next.value;
        if (value == null || next.hasError || _form.ready) return;
        _form.load(value);
        // New plan starts with the keyboard on Plan name; edit keeps it down.
        if (!_form.isEdit) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _form.nameFocus.requestFocus();
          });
        }
      },
      fireImmediately: true,
    );
    _form.addListener(_changed);
  }

  /// Update plan on a plan that is gone: straight out (past the discard
  /// prompt), and the details refetch to find it gone too.
  void _closeGone() {
    final id = widget.planId;
    if (!mounted || id == null || _closingGone) return;
    _closingGone = true;
    ref.invalidate(staffPlanDetailProvider(id));
    Navigator.of(context).pop(const PlanFormGone());
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _form
      ..removeListener(_changed)
      ..dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ---- Parts ----

  void _pickPart(PlanPart part) {
    FocusScope.of(context).unfocus();
    _form.part = part;
    WidgetsBinding.instance.addPostFrameCallback((_) => _keepSegmentsInView());
  }

  /// When the segments have scrolled off, the column comes back so they sit
  /// just under the back button; otherwise nothing moves.
  void _keepSegmentsInView() {
    if (!mounted || !_scroll.hasClients) return;
    final box = _segmentsKey.currentContext?.findRenderObject();
    if (box == null || !box.attached) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) return;
    final band = MediaQuery.paddingOf(context).top + 60;
    final position = _scroll.position;
    final target = (viewport.getOffsetToReveal(box, 0).offset - band).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (position.pixels <= target + 0.5) return;
    if (UmoMotion.reduced(context)) {
      position.jumpTo(target);
    } else {
      unawaited(
        position.animateTo(
          target,
          duration: UmoMotion.push,
          curve: UmoMotion.ease,
        ),
      );
    }
  }

  void _focusLater(FocusNode node) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) node.requestFocus();
    });
  }

  void _addFeature() => _focusLater(_form.addFeature().nameFocus);
  void _addTier() => _focusLater(_form.addTier().priceFocus);
  void _addAddOn() => _focusLater(_form.addAddOn().nameFocus);

  /// Previous / next / Done over the number pads, through every field of
  /// the visible part.
  Map<FocusNode, KeyboardBar> _keyboardBars() {
    final stops = _form.focusOrder();
    return {
      for (final (i, stop) in stops.indexed)
        if (stop.number)
          stop.node: KeyboardBar(
            onPrevious: i > 0 ? stops[i - 1].node.requestFocus : null,
            onNext: i < stops.length - 1
                ? stops[i + 1].node.requestFocus
                : null,
          ),
    };
  }

  // ---- Saving ----

  Future<void> _save() async {
    if (_saving || !_form.ready) return;
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final problems = _form.problems(l10n);
    setState(() {
      _errors.tried = true;
      _notice = null;
    });
    if (problems.isNotEmpty) {
      _errors.failIn<PlanPart>(
        context,
        problems,
        partOf: planPartOf,
        current: _form.part,
        show: (part) => _form.part = part,
      );
      return;
    }

    final input = _form.input();
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = ref.read(staffSubscriptionRepositoryProvider);
    final id = widget.planId;
    setState(() => _saving = true);
    try {
      if (id == null) {
        await repository.createPlan(input);
      } else {
        await repository.updatePlan(id, input);
      }
    } catch (error) {
      // A create that may have landed shows up in Plans.
      if (id == null && _mayHaveLanded(error)) container.staffPlansChanged();
      if (!mounted) return;
      unawaited(UmoHaptic.error.play());
      // A missing lookup also answers 404; close only if the plan is gone.
      if (id != null && error is NotFoundException && await _planGone(id)) {
        if (mounted) _closeGone();
        return;
      }
      if (!mounted) return;
      setState(() {
        _saving = false;
        _notice = _failure(l10n, error);
      });
      return;
    }
    // Before the mounted check, so a save that ends after the form closed
    // still refreshes Plans, details and the plan names.
    container.staffPlansChanged();
    if (!mounted) return;
    unawaited(UmoHaptic.success.play());
    final message = id == null
        ? l10n.staffPlanCreatedToast
        : l10n.staffPlanUpdatedToast;
    // Into the root overlay, which outlives the form.
    showUmoToast(context, message);
    Navigator.of(context).pop(true);
  }

  /// A request that went out and got no answer may have landed.
  static bool _mayHaveLanded(Object error) {
    if (error is! TimeoutException) return false;
    final cause = error.cause;
    return !(cause is DioException &&
        cause.type == DioExceptionType.connectionTimeout);
  }

  String _failure(AppLocalizations l10n, Object error) {
    if (!_form.isEdit && _mayHaveLanded(error)) return l10n.formUnknownOutcome;
    return staffErrorText(l10n, error);
  }

  // ---- Building ----

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(planFormSourceProvider(widget.planId));
    final ready = _form.ready;
    final isEdit = _form.isEdit;
    final problems = _form.problems(l10n);
    final enabled = ready && !_saving;

    final planName = _form.source?.plan?.name.trim();
    final backLabel = !isEdit
        ? l10n.staffPlanBack
        : planName == null || planName.isEmpty
        ? null
        : l10n.backTo(planName);

    final features = _form.features.length;
    final tiers = _form.tiers.length;
    final addOns = _form.addOns.length;
    final segments = KeyedSubtree(
      key: _segmentsKey,
      child: UmoSegmentedControl<PlanPart>(
        compact: true,
        semanticLabel: l10n.staffPlanFormParts,
        value: _form.part,
        onChanged: enabled ? _pickPart : null,
        errorSegments: _errors.partsWithErrors(problems, planPartOf),
        segments: [
          (PlanPart.details, l10n.staffPlanPartDetails),
          (PlanPart.features, l10n.staffPlanPartFeatures(features)),
          (PlanPart.tiers, l10n.staffPlanPartTiers(tiers)),
          (PlanPart.addons, l10n.staffPlanPartAddOns(addOns)),
        ],
        segmentSemanticLabels: {
          PlanPart.features: l10n.staffPlanPartFeaturesA11y(features),
          PlanPart.tiers: l10n.staffPlanPartTiersA11y(tiers),
          PlanPart.addons: l10n.staffPlanPartAddOnsA11y(addOns),
        },
      ),
    );

    final Widget body;
    if (ready) {
      body = _PartFade(
        key: ValueKey(_form.part),
        child: switch (_form.part) {
          PlanPart.details => PlanDetailsPart(
            form: _form,
            errors: _errors,
            problems: problems,
          ),
          PlanPart.features => PlanFeaturesPart(
            form: _form,
            errors: _errors,
            problems: problems,
            onAdd: _addFeature,
          ),
          PlanPart.tiers => PlanTiersPart(
            form: _form,
            errors: _errors,
            problems: problems,
            onAdd: _addTier,
          ),
          PlanPart.addons => PlanAddOnsPart(
            form: _form,
            errors: _errors,
            problems: problems,
            onAdd: _addAddOn,
          ),
        },
      );
    } else if (async.hasError && !async.isLoading) {
      body = isEdit && async.error is NotFoundException
          ? StateCard(
              icon: Symbols.workspace_premium_rounded,
              title: l10n.staffPlanGone,
              liveRegion: true,
            )
          : ErrorStateView(
              error: async.error!,
              onRetry: () => retryPlanFormSource(ref, widget.planId),
            );
    } else {
      body = PlanDetailsSkeleton(label: l10n.staffPlanFormLoadingA11y);
    }

    final notice = _notice;
    return FullScreenFormScaffold(
      title: isEdit ? l10n.staffPlanFormUpdate : l10n.staffPlansNew,
      backLabel: backLabel,
      controller: _scroll,
      spacing: 18,
      dirty: _form.dirty,
      saving: _saving,
      keyboardBars: ready ? _keyboardBars() : const {},
      bottomBar: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (notice != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InlineErrorReveal(
                key: ValueKey(notice),
                child: Semantics(
                  liveRegion: true,
                  child: InlineNotice(body: notice),
                ),
              ),
            ),
          UmoButton(
            label: isEdit ? l10n.staffPlanFormUpdate : l10n.staffPlanCreate,
            loading: _saving,
            onPressed: ready ? _save : null,
          ),
        ],
      ),
      children: [segments, body],
    );
  }
}

/// A part comes in with a 150 ms fade when the segment changes (the one
/// leaving goes at once, so no field is ever drawn twice).
class _PartFade extends StatelessWidget {
  const _PartFade({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: UmoMotion.select,
      curve: UmoMotion.ease,
      child: child,
      builder: (context, t, child) =>
          Opacity(opacity: t, alwaysIncludeSemantics: true, child: child),
    );
  }
}
