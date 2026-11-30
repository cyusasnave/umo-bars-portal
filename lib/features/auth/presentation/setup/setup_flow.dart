import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_activation.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_business_step.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_contact_step.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_controller.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_fields.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_list_step.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_payment.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_plan_step.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_shell.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_style.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/keyboard_bar.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/step_bars.dart';

/// Business setup (Canvas 1 · flow 7): business, contact and payments, your
/// businesses, plan, review; then IremboPay or the trial, activation, Home.
class SetupFlow extends ConsumerStatefulWidget {
  const SetupFlow({super.key});

  @override
  ConsumerState<SetupFlow> createState() => _SetupFlowState();
}

class _SetupFlowState extends ConsumerState<SetupFlow> {
  final _fields = SetupFields();
  bool _handingOff = false;

  SetupController get _ctrl => ref.read(setupControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _fields.syncFrom(ref.read(setupControllerProvider).draft.data);
  }

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _openPayment(String? invoice) async {
    if (invoice == null || !mounted) return;
    final result = await showIremboPaySheet(context, invoiceNumber: invoice);
    if (!mounted) return;
    _ctrl.paymentClosed(result);
  }

  Future<void> _handOff() async {
    if (_handingOff) return;
    _handingOff = true;
    final toast = _doneToast(ref.read(setupControllerProvider));
    if (toast != null) {
      showSetupDoneToast(context, title: toast.$1, body: toast.$2);
    }
    await ref.read(sessionControllerProvider.notifier).enterApp();
  }

  (String, String?)? _doneToast(SetupState s) {
    final l10n = context.l10n;
    final plan = s.selectedPlan;
    switch (s.outcome) {
      case SetupOutcome.trial:
        return (
          l10n.setupToastTrialTitle,
          plan == null
              ? null
              : l10n.setupToastTrialBody(setupTrialEnd(context, plan)),
        );
      case SetupOutcome.paid:
        final balance = s.selectedBalance;
        if (plan == null || balance == null) return null;
        final invoice = s.invoiceNumber;
        return (
          l10n.setupToastPaidTitle(setupMoney(balance.totalAmount, plan)),
          invoice == null ? null : l10n.setupToastPaidBody(invoice),
        );
      case null:
        return null;
    }
  }

  void _systemBack(SetupState s) {
    if (s.phase == SetupPhase.form && s.activation == null) _ctrl.back();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(setupControllerProvider.select((s) => s.draftVersion), (_, _) {
      _fields.syncFrom(ref.read(setupControllerProvider).draft.data);
    });
    ref.listen(setupControllerProvider.select((s) => s.step), (previous, next) {
      if (previous != next) FocusManager.instance.primaryFocus?.unfocus();
    });
    ref.listen(
      setupControllerProvider.select((s) => s.activation?.done ?? false),
      (_, done) {
        if (done) _handOff();
      },
    );

    final s = ref.watch(setupControllerProvider);
    final page = switch (s.phase) {
      SetupPhase.loading => const _LoadingView(),
      SetupPhase.loadFailed => _LoadFailedView(
        failure: s.loadFailure,
        onRetry: _ctrl.retryLoad,
      ),
      SetupPhase.pending => const SetupPendingView(),
      SetupPhase.failed => SetupFailedView(
        count: s.quantity,
        total: _total(s),
        onRetry: () async => _openPayment(await _ctrl.retryPayment()),
        onChooseAnother: _ctrl.chooseAnotherPlan,
      ),
      SetupPhase.form => _form(context, s),
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _systemBack(s);
      },
      child: AnimatedSwitcher(
        duration: UmoMotion.reduced(context)
            ? UmoMotion.reducedFade
            : UmoMotion.close,
        child: KeyedSubtree(key: ValueKey(s.phase), child: page),
      ),
    );
  }

  String? _total(SetupState s) {
    final plan = s.selectedPlan;
    final balance = s.selectedBalance;
    return plan == null || balance == null
        ? null
        : setupMoney(balance.totalAmount, plan);
  }

  Widget _form(BuildContext context, SetupState s) {
    final l10n = context.l10n;
    final ctrl = _ctrl;
    final activating = s.activation != null;
    final firstStep = s.step == SetupStep.business && s.count == 0;
    final total = _total(s);

    final children = switch (s.step) {
      SetupStep.business => setupBusinessStep(
        context,
        state: s,
        ctrl: ctrl,
        fields: _fields,
      ),
      SetupStep.contact => setupContactStep(
        context,
        state: s,
        ctrl: ctrl,
        fields: _fields,
      ),
      SetupStep.list => setupListStep(context, state: s, ctrl: ctrl),
      SetupStep.plan => setupPlanStep(context, state: s, ctrl: ctrl),
      SetupStep.review => setupReviewStep(context, state: s, ctrl: ctrl),
    };

    final (String label, VoidCallback onTap) = switch (s.step) {
      SetupStep.business => (l10n.setupNextContact, ctrl.continueBusiness),
      SetupStep.contact => (l10n.setupSaveBusiness, ctrl.commitDraft),
      SetupStep.list => (
        s.saveFailure != null ? l10n.tryAgain : l10n.setupChoosePlan,
        ctrl.choosePlan,
      ),
      SetupStep.plan => (
        s.selectedPlan == null
            ? l10n.setupSelectPlan
            : l10n.setupContinueWith(s.selectedPlan!.name),
        ctrl.continueWithPlan,
      ),
      // The server decides: a trial can still come back with an invoice.
      SetupStep.review when s.trialSelected => (
        l10n.setupStartTrial,
        () async => _openPayment(await ctrl.checkout(trial: true)),
      ),
      SetupStep.review => (
        total == null ? l10n.setupPayFallback : l10n.setupPay(total),
        () async => _openPayment(await ctrl.checkout(trial: false)),
      ),
    };
    final idle = s.busy == SetupBusy.none && !s.saving;
    // "Pay … now instead" is running: its own line shows the spinner, since a
    // spinner on "Start free trial" would say the trial is starting.
    final payingInstead = s.trialSelected && s.busy == SetupBusy.pay;
    final loading =
        s.saving ||
        (s.step == SetupStep.review &&
            (s.trialSelected
                ? s.busy == SetupBusy.trial
                : s.busy == SetupBusy.pay));

    final failure = switch (s.step) {
      SetupStep.list => s.saveFailure,
      SetupStep.review => s.startFailure,
      _ => null,
    };
    final alert = failure == null
        ? null
        : SetupAlert(
            lead: s.step == SetupStep.list
                ? l10n.setupSaveFailedLead
                : l10n.setupStartFailedLead,
            body: failure.isNetwork || failure.message == null
                ? (s.step == SetupStep.list
                      ? l10n.setupSaveFailedBody
                      : l10n.setupStartFailedBody)
                : failure.message,
          );

    final removed = s.removed;
    // The phone and number pads have no return key.
    return KeyboardBarHost(
      bars: {
        _fields.phoneFocus: KeyboardBar(
          onPrevious: _fields.addressFocus.requestFocus,
          onNext: _fields.emailFocus.requestFocus,
        ),
        _fields.momoCodeFocus: KeyboardBar(
          onPrevious: _fields.emailFocus.requestFocus,
          onNext: _fields.momoNameFocus.requestFocus,
        ),
      },
      child: SetupShell(
        stepKey: '${s.step.name}-${s.cur}',
        focusNodes: _fields.focusNodes,
        onBack: firstStep ? null : ctrl.back,
        headerTrailing: firstStep
            ? AuthTextButton(
                label: l10n.authSignOut,
                onPressed: () =>
                    ref.read(sessionControllerProvider.notifier).signOut(),
                color: AuthColors.danger,
                padding: const EdgeInsets.symmetric(horizontal: 12),
              )
            : null,
        steps: StepBars(
          current: s.stepNo,
          total: SetupStep.values.length,
          inactiveColor: AuthColors.stepInactiveSoft,
          semanticLabel:
              (s.step == SetupStep.business || s.step == SetupStep.contact) &&
                  s.count > 0
              ? l10n.setupBusinessStepA11y(
                  s.cur + 1,
                  s.stepNo,
                  SetupStep.values.length,
                )
              : l10n.setupStepA11y(s.stepNo, SetupStep.values.length),
        ),
        alert: alert,
        cta: AuthButton(
          label: label,
          loading: loading,
          onPressed: s.canContinue && idle ? onTap : null,
        ),
        secondaryCta:
            s.step == SetupStep.review && s.trialSelected && total != null
            ? SizedBox(
                height: 48,
                child: Center(
                  child: payingInstead
                      ? Semantics(
                          liveRegion: true,
                          label: l10n.setupPayNowInstead(total),
                          excludeSemantics: true,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: [
                              const AuthSpinner(size: 20, strokeWidth: 2.5),
                              Flexible(
                                child: AuthTextButton(
                                  label: l10n.setupPayNowInstead(total),
                                  onPressed: null,
                                  disabledColor: AuthColors.link,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  tabular: true,
                                ),
                              ),
                            ],
                          ),
                        )
                      : AuthTextButton(
                          label: l10n.setupPayNowInstead(total),
                          onPressed: idle
                              ? () async => _openPayment(
                                  await ctrl.checkout(trial: false),
                                )
                              : null,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          tabular: true,
                        ),
                ),
              )
            : null,
        toast: s.step == SetupStep.list && removed != null
            ? SetupRemovedToast(
                name: removed.entry.data.name.trim(),
                onUndo: ctrl.undoRemove,
              )
            : null,
        dockHidden: activating,
        overlay: activating
            ? SetupActivationOverlay(
                activation: s.activation!,
                quantity: s.quantity,
                paid: s.outcome == SetupOutcome.paid,
                onRetry: ctrl.retryActivation,
              )
            : null,
        children: children,
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return SetupPlainPage(
      child: Semantics(
        label: context.l10n.setupLoading,
        liveRegion: true,
        child: const AuthSpinner(size: 32, strokeWidth: 3),
      ),
    );
  }
}

class _LoadFailedView extends ConsumerWidget {
  const _LoadFailedView({required this.failure, required this.onRetry});

  final AuthFailure? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final offline = failure?.isNetwork ?? false;
    return SetupPlainPage(
      headerTrailing: AuthTextButton(
        label: l10n.authSignOut,
        onPressed: () => ref.read(sessionControllerProvider.notifier).signOut(),
        color: AuthColors.danger,
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      bottom: AuthButton(label: l10n.tryAgain, onPressed: onRetry),
      child: SetupCentreMessage(
        gap: 12,
        leading: Icon(
          offline ? Symbols.wifi_off_rounded : Symbols.error_rounded,
          size: 48,
          color: offline ? AuthColors.textSecondary : AuthColors.danger,
        ),
        title: offline ? l10n.noConnectionTitle : l10n.errorTitle,
        body: offline
            ? l10n.setupOfflineBody
            : (failure?.message ?? l10n.errorBody),
      ),
    );
  }
}
