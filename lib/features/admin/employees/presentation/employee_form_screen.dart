import 'dart:async' hide TimeoutException;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/admin/employees/application/employee_form_controller.dart';
import 'package:umo_bars_portal/features/admin/employees/presentation/role_chips.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_providers.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_signals.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/admin_errors.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/employee_rules.dart';

/// New employee (no [employeeId]) or Update employee (Canvas 7
/// EmployeeForm, EmpEdit, EmpErrors), full screen over the tab bar. It
/// closes back to its opener (Employees or the Administration hub) with the
/// toast there; a business switch closes it unsaved.
///
/// Update starts from the list row ([seed], an [Employee]) and reads GET
/// /auth/user/{id} on open: fresh values for what the user hasn't changed,
/// and the current email the PATCH sends back. Save waits in its loading
/// look until that read has landed. Only the picked roles the editor can
/// see are sent (owner, 2/12, answer 5).
///
/// New sends POST /administration/user once per tap: it is never retried
/// on its own. An opener may pass its name as the route's `extra` (a
/// String, e.g. "Administration") for the back button; otherwise it reads
/// "Back to Employees".
class EmployeeFormScreen extends ConsumerStatefulWidget {
  const EmployeeFormScreen({super.key, this.employeeId, this.seed});

  final String? employeeId;

  /// The list row; lost when the router refreshes, so only the first one
  /// is used.
  final Object? seed;

  @override
  ConsumerState<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends ConsumerState<EmployeeFormScreen> {
  late final _form = EmployeeFormController(employeeId: widget.employeeId);
  final _errors = FormErrors<EmpField>(EmpField.values);

  bool _saving = false;

  /// Saved: it only closes.
  bool _done = false;

  /// The employee was removed elsewhere (a 404).
  bool _gone = false;

  String? _notice;

  late final bool _isEdit = widget.employeeId != null;

  @override
  void initState() {
    super.initState();
    _form.addListener(_changed);
    if (widget.seed case final Employee row) _form.seed(row);
    final id = widget.employeeId;
    if (id != null) {
      ref.listenManual<AsyncValue<EmployeeDetail>>(employeeDetailProvider(id), (
        _,
        next,
      ) {
        if (next.isLoading) return;
        if (next.value case final detail?) {
          _form.applyDetail(detail);
        } else if (next.hasError && isEmployeeGone(next.error)) {
          _markGone();
        }
      }, fireImmediately: true);
    }
  }

  @override
  void didUpdateWidget(EmployeeFormScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.seed case final Employee row) _form.seed(row);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _form
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  void _markGone() {
    if (_gone) return;
    setState(() {
      _gone = true;
      _saving = false;
    });
    ref.afterEmployeeChange();
  }

  String _backLabel(AppLocalizations l10n) {
    Object? extra;
    try {
      extra = GoRouterState.of(context).extra;
    } catch (_) {}
    if (extra is String && extra.trim().isNotEmpty) return l10n.backTo(extra);
    return l10n.backTo(l10n.admEmployees);
  }

  bool get _isSelf {
    final id = widget.employeeId;
    if (id == null) return false;
    return ref.read(sessionControllerProvider).user?.id == id;
  }

  // ---- Saving ----

  Future<void> _save() async {
    if (_saving || _done || _gone) return;
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final roles = ref.read(adminRolesProvider).value;
    final problems = _form.errors(l10n, roles);
    setState(() {
      _errors.tried = true;
      _notice = null;
    });
    if (problems.isNotEmpty) return _errors.fail(context, problems);

    final id = widget.employeeId;
    final email = _form.detail?.email;
    if (id != null && email == null) return;
    final input = _form.input(roles!);
    final self = _isSelf;
    final container = ProviderScope.containerOf(context, listen: false);
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final repository = container.read(adminRepositoryProvider);
    setState(() => _saving = true);

    try {
      if (id == null) {
        await repository.createEmployee(input);
      } else {
        await repository.updateEmployee(id, input, email: email!);
      }
    } catch (error) {
      if (!mounted) {
        // Closed while saving: a create whose answer was lost may have
        // landed.
        if (_mayHaveLanded(error) || _partial(error)) {
          container.afterEmployeeChange();
        }
        if (rootNavigator.mounted) {
          showUmoToast(
            rootNavigator.context,
            _closedFailure(l10n, error),
            error: true,
          );
        }
        return;
      }
      _failed(error);
      return;
    }

    container.afterEmployeeChange();
    if (self) container.afterSelfEdit();
    unawaited(UmoHaptic.success.play());
    final message = id == null ? l10n.empSavedToast : l10n.empUpdatedToast;
    if (!mounted) {
      if (rootNavigator.mounted) showUmoToast(rootNavigator.context, message);
      return;
    }
    setState(() {
      _saving = false;
      _done = true;
    });
    showUmoToast(context, message);
    context.pop();
  }

  /// A create that went out but got no answer may have been saved; one
  /// that never left (no connection) was not.
  bool _mayHaveLanded(Object error) {
    if (_isEdit || error is! TimeoutException) return false;
    final cause = error.cause;
    return !(cause is DioException &&
        cause.type == DioExceptionType.connectionTimeout);
  }

  bool _partial(Object error) =>
      adminServerError(error) == AdminServerError.partialCreate;

  String _closedFailure(AppLocalizations l10n, Object error) {
    if (_mayHaveLanded(error)) return l10n.formUnknownOutcome;
    if (isOfflineError(error)) return l10n.formOfflineNotSaved;
    return adminErrorText(l10n, error, fallback: l10n.formCouldntSave);
  }

  /// auth's refusals of the username or email ("Username already taken",
  /// its invalid-username message, "The provided identifier … is already
  /// associated with …") belong under Phone number.
  static bool _aboutPhone(String message) {
    final lower = message.toLowerCase();
    return lower.contains('username') ||
        lower.contains('email') ||
        lower.contains('phone') ||
        lower.contains('already associated with');
  }

  void _failed(Object error) {
    final l10n = context.l10n;
    if (_isEdit && isEmployeeGone(error)) return _markGone();
    String? notice;
    String? phoneError;
    var reload = false;
    if (_mayHaveLanded(error)) {
      notice = l10n.formUnknownOutcome;
      reload = true;
    } else if (isOfflineError(error)) {
      notice = l10n.formOfflineNotSaved;
    } else if (_partial(error)) {
      notice = l10n.empCreatePartial;
      reload = true;
    } else {
      final text = adminErrorText(l10n, error, fallback: l10n.formCouldntSave);
      final refused =
          error is BadRequestException ||
          error is ValidationException ||
          error is ConflictException;
      if (refused && _aboutPhone(text)) {
        phoneError = text;
      } else {
        notice = text;
      }
    }
    // A phone refusal gets its one error haptic from _errors.fail.
    if (phoneError == null) unawaited(UmoHaptic.error.play());
    setState(() {
      _saving = false;
      _notice = notice;
    });
    if (reload) ref.afterEmployeeChange();
    if (phoneError != null) {
      _form.serverPhoneError = phoneError;
      _errors.fail(
        context,
        _form.errors(l10n, ref.read(adminRolesProvider).value),
      );
    }
  }

  // ---- Building ----

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final roles = ref.watch(adminRolesProvider);
    final id = widget.employeeId;
    final detail = id == null ? null : ref.watch(employeeDetailProvider(id));
    final detailFailed =
        detail != null &&
        detail.hasError &&
        !detail.isLoading &&
        !isEmployeeGone(detail.error);

    final List<Widget> children;
    Widget? bottomBar;
    if (_gone) {
      children = [
        StateCard(
          variant: StateCardVariant.list,
          icon: Symbols.person_off_rounded,
          title: l10n.empGone,
          liveRegion: true,
          actionLabel: _backLabel(l10n),
          onAction: () => context.pop(),
        ),
      ];
    } else if (!_form.ready) {
      children = [
        if (detailFailed)
          ErrorStateView(
            error: detail.error!,
            onRetry: () => ref.invalidate(employeeDetailProvider(id!)),
          )
        else
          _placeholder(l10n),
      ];
    } else {
      children = _fields(l10n, roles);
      bottomBar = _bottomBar(
        l10n,
        detail: detail,
        detailFailed: detailFailed,
        waiting:
            (detail != null && _form.detail == null && !detailFailed) ||
            (roles.isLoading && !roles.hasValue),
      );
    }

    return FullScreenFormScaffold(
      title: _isEdit ? l10n.empFormEditTitle : l10n.empFormNewTitle,
      backLabel: _backLabel(l10n),
      dirty: !_done && !_gone && _form.dirty,
      saving: _saving,
      spacing: 18,
      bottomBar: bottomBar,
      children: children,
    );
  }

  Widget _placeholder(AppLocalizations l10n) {
    return Semantics(
      label: l10n.empFormLoadingA11y,
      child: const ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [
            Row(
              spacing: 10,
              children: [
                Expanded(child: Skeleton(height: 56, radius: 16)),
                Expanded(child: Skeleton(height: 56, radius: 16)),
              ],
            ),
            Skeleton(height: 56, radius: 16),
          ],
        ),
      ),
    );
  }

  Widget _field(EmpField field, String? error, Widget input) => KeyedSubtree(
    key: _errors.fieldKey(field),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [input, ?_errors.shown(field, error)],
    ),
  );

  List<Widget> _fields(
    AppLocalizations l10n,
    AsyncValue<List<AdminRole>> roles,
  ) {
    final problems = _form.errors(l10n, roles.value);
    bool bad(EmpField f) => _errors.tried && problems[f] != null;

    final first = _field(
      EmpField.firstName,
      problems[EmpField.firstName],
      BigInputField(
        style: FieldStyle.solid,
        label: l10n.empFirstName,
        controller: _form.firstName,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.givenName],
        autocorrect: false,
        maxLength: kEmployeeNameMax,
        hasError: bad(EmpField.firstName),
      ),
    );
    final last = _field(
      EmpField.lastName,
      problems[EmpField.lastName],
      BigInputField(
        style: FieldStyle.solid,
        label: l10n.empLastName,
        controller: _form.lastName,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.familyName],
        autocorrect: false,
        maxLength: kEmployeeNameMax,
        hasError: bad(EmpField.lastName),
      ),
    );
    // Side by side on the board; stacked at accessibility text sizes.
    final stacked = MediaQuery.textScalerOf(context).scale(17) / 17 > 1.3;

    return [
      if (stacked)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [first, last],
        )
      else
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(child: first),
            Expanded(child: last),
          ],
        ),
      _field(
        EmpField.phone,
        problems[EmpField.phone],
        BigInputField(
          style: FieldStyle.solid,
          label: l10n.empPhone,
          icon: Symbols.call_rounded,
          placeholder: l10n.empPhonePlaceholder,
          controller: _form.phone,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.telephoneNumber],
          inputFormatters: [employeePhoneLengthFormatter],
          autocorrect: false,
          enableSuggestions: false,
          tabularFigures: true,
          hasError: bad(EmpField.phone),
        ),
      ),
      KeyedSubtree(
        key: _errors.fieldKey(EmpField.roles),
        child: RoleChips(
          roles: roles,
          selected: _form.roleIds,
          onToggle: _form.toggleRole,
          onRetry: () => ref.invalidate(adminRolesProvider),
          error: _errors.shown(EmpField.roles, problems[EmpField.roles]),
        ),
      ),
    ];
  }

  Widget _bottomBar(
    AppLocalizations l10n, {
    required AsyncValue<EmployeeDetail>? detail,
    required bool detailFailed,
    required bool waiting,
  }) {
    final notice = _notice;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (detailFailed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InlineRetry(
              message: isOfflineError(detail!.error)
                  ? l10n.noConnectionTitle
                  : l10n.errorTitle,
              retryLabel: l10n.tryAgain,
              onRetry: () =>
                  ref.invalidate(employeeDetailProvider(widget.employeeId!)),
            ),
          )
        else if (notice != null)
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
          label: _isEdit ? l10n.empUpdate : l10n.empAdd,
          loading: _saving || waiting,
          loadingLabel: _saving ? l10n.saving : null,
          onPressed: detailFailed ? null : _save,
        ),
      ],
    );
  }
}
