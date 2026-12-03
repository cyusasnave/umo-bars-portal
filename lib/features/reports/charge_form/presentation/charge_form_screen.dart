import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_range_editor.dart';
import 'package:umo_bars_portal/core/widgets/fields/picker_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/text_area.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/reports/charge_form/application/charge_form_controller.dart';
import 'package:umo_bars_portal/features/reports/charge_form/presentation/charge_loan_list.dart';
import 'package:umo_bars_portal/features/reports/charge_form/presentation/charge_result_sheet.dart';
import 'package:umo_bars_portal/features/reports/charge_form/presentation/employee_picker_sheet.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_states.dart';

/// What the form's route completes with once loans were charged (all of
/// them, or "View charged loans" after a partial charge): Charged loans
/// shows its Active tab from the top. Null when it was cancelled.
enum ChargeFormResult { charged }

/// Charge to employee (`Routes.chargeNew`, Canvas 6 ChargeForm): a
/// full-screen form on the root navigator, over the tab bar.
///
/// Pick the employee (This month is preset), adjust the Start / End date
/// wheels or the Last month / This month chips, untick loans, add a note,
/// then charge with the passcode. Every charged loan closes the form back
/// to Charged loans with "Loans charged: N"; a partial or empty charge
/// opens the result sheet over the form; a refused or unconfirmed charge
/// keeps the form with its reason above the button. Never retried.
class ChargeFormScreen extends ConsumerStatefulWidget {
  const ChargeFormScreen({super.key});

  @override
  ConsumerState<ChargeFormScreen> createState() => _ChargeFormScreenState();
}

class _ChargeFormScreenState extends ConsumerState<ChargeFormScreen> {
  final _notes = TextEditingController();
  bool _hasNotes = false;
  bool? _fromChargedLoans;

  ChargeFormController get _form => ref.read(chargeFormProvider.notifier);

  @override
  void initState() {
    super.initState();
    _notes.addListener(_notesChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fromChargedLoans ??= _openedFromChargedLoans(context);
  }

  @override
  void dispose() {
    _notes
      ..removeListener(_notesChanged)
      ..dispose();
    super.dispose();
  }

  void _notesChanged() {
    final has = _notes.text.trim().isNotEmpty;
    if (has != _hasNotes) setState(() => _hasNotes = has);
  }

  String Function(num) _money() {
    final currency = ref.read(currencyCodeProvider);
    return (amount) => formatMoney(amount, currency: currency);
  }

  Future<void> _pickEmployee(ChargeFormState s, DateTime today) async {
    FocusScope.of(context).unfocus();
    final picked = await showEmployeePicker(context, selected: s.employee);
    if (picked != null && mounted) _form.pickEmployee(picked, today);
  }

  Future<void> _charge(ChargeFormState s) async {
    final employee = s.employee;
    if (!s.ready || employee == null) return;
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    final money = _money();
    final form = _form;
    final note = _notes.text;
    final attempt = await showPasscodeSheet<ChargeAttempt>(
      context,
      title: l10n.repChargePasscodeTitle,
      subtitle: l10n.repChargePasscodeBody(money(s.total), employee.name),
      onSubmit: (passcode) => verifyPasscodeThen<ChargeAttempt>(
        ref,
        passcode,
        busyLabel: l10n.repCharging,
        () async {
          final attempt = await form.charge(note: note);
          return switch (attempt) {
            ChargeAnswered(:final result) when result.allCharged =>
              PasscodeCheck<ChargeAttempt>.accepted(attempt),
            ChargeNotSent() => PasscodeCheck<ChargeAttempt>.offline(
              l10n.formOfflineNotSaved,
            ),
            _ => PasscodeCheck<ChargeAttempt>.handOff(attempt),
          };
        },
      ),
    );
    if (!mounted || attempt == null) return;

    switch (attempt) {
      case ChargeAnswered(:final result) when result.allCharged:
        _toChargedLoans(toast: l10n.repLoansCharged(result.charges.length));
      case ChargeAnswered(:final result):
        // The charged loans leave the list; the skipped ones stay, ticked.
        form.reload();
        await umoSheetsClosed();
        if (!mounted) return;
        final action = await showChargeResultSheet(
          context,
          result: result,
          money: money,
        );
        if (action == ChargeResultAction.viewCharged && mounted) {
          await umoSheetsClosed();
          if (mounted) _toChargedLoans();
        }
      case ChargeRefused(:final message):
        unawaited(UmoHaptic.error.play());
        form.showNotice(ChargeRefusedNotice(message));
      case ChargeUnknown():
        unawaited(UmoHaptic.error.play());
        form.showNotice(const ChargeUnknownNotice());
      case ChargeNotSent():
        return;
    }
  }

  /// Back to Charged loans, which shows its Active tab (critic 31): a pop
  /// when the form was opened from it, else it takes the form's place.
  void _toChargedLoans({String? toast}) {
    final root = Navigator.of(context, rootNavigator: true);
    final route = ModalRoute.of(context);
    final navigator = route?.navigator;
    if (_fromChargedLoans != false &&
        route != null &&
        navigator != null &&
        route.isActive) {
      navigator.popUntil((r) => identical(r, route));
      navigator.pop(ChargeFormResult.charged);
    } else {
      GoRouter.of(context).pushReplacement(Routes.chargedLoans());
    }
    if (toast != null && root.mounted) showUmoToast(root.context, toast);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(businessDateProvider);
    final dayError = ref.watch(
      businessDayProvider.select(settledBusinessDayError),
    );
    final s = ref.watch(chargeFormProvider);
    // Read once with the form, kept while it is open: the picker's list.
    ref.watch(employeesProvider);
    ref.watch(currencyCodeProvider);
    final backLabel = l10n.backTo(l10n.repChargedLoans);

    if (today == null) {
      return FullScreenFormScaffold(
        title: l10n.repChargeToEmployee,
        backLabel: backLabel,
        spacing: 20,
        children: [
          if (dayError != null)
            ReportErrorCard(
              error: dayError,
              onRetry: () =>
                  unawaited(ref.read(businessDayProvider.notifier).refresh()),
            )
          else
            ReportSkeleton(label: l10n.listLoadingA11y, rows: 3),
        ],
      );
    }

    final money = _money();
    final employee = s.employee;
    final picked = employee != null;
    final total = s.total;
    final reduced = UmoMotion.reduced(context);

    final who = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        PickerField(
          icon: Symbols.person_rounded,
          label: l10n.repEmployee,
          value: employee?.name,
          placeholder: l10n.repSelectEmployee,
          semanticLabel: employee == null
              ? l10n.repEmployeeNoneA11y
              : l10n.repEmployeeA11y(employee.name),
          onTap: s.submitting ? null : () => _pickEmployee(s, today),
        ),
        DateRangeEditor(
          from: picked ? s.from : null,
          to: picked ? s.to : null,
          onChanged: _form.setRange,
          fromLabel: l10n.repStartDate,
          toLabel: l10n.repEndDate,
          placeholder: l10n.repPickDate,
          today: today,
          max: today,
          enabled: picked && !s.submitting,
        ),
        AnimatedOpacity(
          opacity: picked ? 1 : 0.45,
          duration: reduced ? Duration.zero : UmoMotion.select,
          curve: UmoMotion.ease,
          child: Semantics(
            enabled: picked,
            child: ChipScroller<PeriodPreset>(
              options: [
                (
                  value: PeriodPreset.lastMonth,
                  label: l10n.periodLastMonth,
                  icon: null,
                ),
                (
                  value: PeriodPreset.thisMonth,
                  label: l10n.periodThisMonth,
                  icon: null,
                ),
              ],
              value: picked ? s.quick : null,
              semanticLabel: l10n.periodQuickA11y,
              onChanged: picked && !s.submitting
                  ? (preset) => _form.applyQuick(preset, today)
                  : null,
            ),
          ),
        ),
      ],
    );

    final loans = ChargeLoanList(
      state: s,
      today: today,
      money: money,
      onToggle: _form.toggle,
      onTickAll: _form.tickAll,
      onRetry: _form.reload,
    );

    final notice = switch (s.notice) {
      ChargeRefusedNotice(:final message?) => InlineNotice(
        lead: message,
        body: l10n.repNothingCharged,
      ),
      ChargeRefusedNotice() => InlineNotice(body: l10n.errorBody),
      ChargeUnknownNotice() => InlineNotice(body: l10n.formUnknownOutcome),
      null => null,
    };

    final button = UmoButton(
      label: total > 0
          ? l10n.repChargeCta(money(total))
          : l10n.repChargeToEmployee,
      loading: s.submitting,
      onPressed: s.ready ? () => _charge(s) : null,
    );

    return FullScreenFormScaffold(
      title: l10n.repChargeToEmployee,
      backLabel: backLabel,
      spacing: 20,
      dirty: picked || _hasNotes,
      saving: s.submitting,
      bottomBar: AnimatedSize(
        duration: reduced ? Duration.zero : UmoMotion.expand,
        curve: UmoMotion.ease,
        alignment: Alignment.bottomCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (notice != null)
              // At the largest text sizes the reason scrolls in its own
              // band, so the button always stays on screen.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.3,
                ),
                child: SingleChildScrollView(child: RepFadeIn(child: notice)),
              ),
            button,
          ],
        ),
      ),
      children: [
        who,
        loans,
        UmoTextArea(
          label: l10n.repNotesOptional,
          semanticLabel: l10n.repNotesA11y,
          placeholder: l10n.repNotesPlaceholder,
          controller: _notes,
          maxLength: 255,
          enabled: !s.submitting,
        ),
      ],
    );
  }
}

/// False only when the form was pushed over something other than Charged
/// loans; when it can't be told, the form pops back to what is under it.
bool? _openedFromChargedLoans(BuildContext context) {
  try {
    final matches = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .matches;
    if (matches.length < 2 || matches.last is! ImperativeRouteMatch) {
      // Declared under Charged loans: a deep link has it underneath.
      return true;
    }
    final below = _leafLocation(matches[matches.length - 2]);
    return Uri.parse(below).path == Routes.chargedLoansPath;
  } catch (_) {
    return null;
  }
}

String _leafLocation(RouteMatchBase match) => switch (match) {
  ImperativeRouteMatch() => match.matchedLocation,
  ShellRouteMatch(:final matches) when matches.isNotEmpty => _leafLocation(
    matches.last,
  ),
  _ => match.matchedLocation,
};
