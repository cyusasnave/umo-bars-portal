import 'dart:async' hide TimeoutException;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/controls/switch_row.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_time_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/picker_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/text_area.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/staff/apps/application/apps_providers.dart';
import 'package:umo_bars_portal/features/staff/apps/versions/target_picker_sheet.dart';
import 'package:umo_bars_portal/features/staff/apps/versions/version_row.dart';
import 'package:umo_bars_portal/features/staff/apps/versions/versions_controller.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_dates.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_error_text.dart';

enum _Field { version, scope, target, from }

/// The server's column limits (minAcceptableVersion 40, versionExpr 80,
/// notes / reason 255).
const _kPolicyVersionMax = 40;
const _kAllowanceVersionMax = 80;
const _kNoteMax = 255;

/// New or Update version policy / allowance (Routes.staffVersionNew,
/// Routes.staffVersionEdit), full screen over the tab bar (Canvas 8 VerForm
/// and VerAllowForm): the version, for an allowance the Scope chips and the
/// Device / User picker, Effective from and Effective to (the date-and-time
/// sheet; "No end date" leaves the end out, which a PUT clears), Mandatory
/// and Notes / Reason. [seed] is the VersionRule when opened from its
/// sheet; without it the rule is read by id.
///
/// A save reloads both version lists (keeping their searches) and closes
/// the form with its toast above the tab bar; a failure keeps everything
/// typed and shows why above the button.
class VersionFormScreen extends ConsumerStatefulWidget {
  const VersionFormScreen({
    super.key,
    required this.appId,
    required this.kind,
    this.versionId,
    this.seed,
  });

  final String appId;
  final VersionKind kind;
  final String? versionId;
  final Object? seed;

  @override
  ConsumerState<VersionFormScreen> createState() => _VersionFormScreenState();
}

typedef _Snapshot = ({
  String version,
  String? scope,
  String? targetId,
  DateTime? from,
  DateTime? to,
  bool mandatory,
  String note,
});

class _VersionFormScreenState extends ConsumerState<VersionFormScreen> {
  final _version = TextEditingController();
  final _note = TextEditingController();
  final _versionFocus = FocusNode();
  final _errors = FormErrors<_Field>(_Field.values);

  bool _ready = false;
  bool _saving = false;
  String? _notice;

  String? _scope;
  String? _targetId;

  /// The picked target's name; null shows the known name or the raw id.
  String? _targetName;
  DateTime? _from;
  DateTime? _to;
  bool _mandatory = false;
  late _Snapshot _initial;

  bool get _isEdit => widget.versionId != null;
  bool get _policy => widget.kind == VersionKind.policy;

  VersionRuleKey get _ruleKey => (kind: widget.kind, id: widget.versionId!);

  @override
  void initState() {
    super.initState();
    _version.addListener(_changed);
    _note.addListener(_changed);
    if (!_isEdit) {
      _load(null);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _versionFocus.requestFocus();
      });
      return;
    }
    final seed = widget.seed;
    if (seed is VersionRule &&
        seed.id == widget.versionId &&
        seed.kind == widget.kind) {
      _load(seed);
      return;
    }
    ref.listenManual<AsyncValue<VersionRule>>(
      staffVersionRuleProvider(_ruleKey),
      (_, next) {
        final rule = next.value;
        if (rule == null || _ready || !mounted) return;
        setState(() => _load(rule));
      },
      fireImmediately: true,
    );
  }

  void _load(VersionRule? rule) {
    _version.text = rule?.version ?? '';
    _note.text = rule?.note ?? '';
    _from = rule?.effectiveFrom;
    _to = rule?.effectiveTo;
    _mandatory = rule?.mandatory ?? false;
    if (rule case final VersionAllowance a) {
      _scope = a.scope.isEmpty ? null : a.scope;
      _targetId = a.scopeId.isEmpty ? null : a.scopeId;
      // Opened cold: look the name up as the list does.
      unawaited(
        ref.read(staffAllowanceNamesProvider(widget.appId).notifier).resolve([
          a,
        ]),
      );
    }
    _initial = _snapshot();
    _ready = true;
  }

  _Snapshot _snapshot() => (
    version: _version.text,
    scope: _scope,
    targetId: _targetId,
    from: _from,
    to: _to,
    mandatory: _mandatory,
    note: _note.text,
  );

  bool get _dirty => _ready && _snapshot() != _initial;

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _version.dispose();
    _note.dispose();
    _versionFocus.dispose();
    super.dispose();
  }

  // The device manager matches only an exact version or a '.*' prefix.
  static final _expression = RegExp(r'^\d+(\.\d+)*(\.\*)?$');

  Map<_Field, String> _validate(AppLocalizations l10n) => {
    if (_version.text.trim().isEmpty)
      _Field.version: _policy
          ? l10n.staffVersionMinAcceptableRequired
          : l10n.staffVersionExpressionRequired
    else if (!_policy && !_expression.hasMatch(_version.text.trim()))
      _Field.version: l10n.staffVersionExpressionInvalid,
    if (!_policy && _scope == null)
      _Field.scope: l10n.staffVersionScopeRequired,
    if (!_policy && _scope != null && _targetId == null)
      _Field.target: _scope == VersionScope.user
          ? l10n.staffVersionUserRequired
          : l10n.staffVersionDeviceRequired,
    if (_from == null) _Field.from: l10n.staffVersionEffectiveFromRequired,
  };

  // ---- Pickers ----

  void _pickScope(String scope) {
    if (scope == _scope) return;
    setState(() {
      _scope = scope;
      _targetId = null;
      _targetName = null;
    });
  }

  Future<void> _pickTarget(String label) async {
    final scope = _scope;
    if (scope == null) return;
    FocusScope.of(context).unfocus();
    final picked = await showTargetPickerSheet(
      context,
      scope: scope,
      title: label,
      selectedId: _targetId,
    );
    if (picked == null || !mounted || scope != _scope) return;
    setState(() {
      _targetId = picked.id;
      _targetName = picked.name;
    });
  }

  Future<void> _pickFrom() async {
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final pick = await showDateTimePickerSheet(
      context,
      title: l10n.staffVersionEffectiveFrom,
      current: _from,
      today: ref.read(staffTodayProvider),
    );
    final at = pick?.at;
    if (at == null || !mounted) return;
    setState(() => _from = at);
  }

  Future<void> _pickTo() async {
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final today = ref.read(staffTodayProvider);
    final pick = await showDateTimePickerSheet(
      context,
      title: l10n.staffVersionEffectiveTo,
      current: _to,
      today: today,
      allowNoEnd: true,
      initial: _from ?? dateOnly(today),
    );
    if (pick == null || !mounted) return;
    setState(() => _to = pick.at);
  }

  // ---- Saving ----

  Future<void> _save() async {
    if (_saving || !_ready) return;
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

    final repository = ref.read(staffDeviceRepositoryProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    final id = widget.versionId;
    final note = _note.text.trim();
    final scope = _scope;
    final targetId = _targetId;
    final targetName = _targetName;
    setState(() => _saving = true);
    try {
      if (_policy) {
        await repository.savePolicy(
          VersionPolicyInput(
            applicationId: widget.appId,
            minAcceptableVersion: _version.text.trim().replaceAll(',', '.'),
            effectiveFrom: _from!,
            effectiveTo: _to,
            mandatory: _mandatory,
            notes: note.isEmpty ? null : note,
          ),
          id: id,
        );
      } else {
        await repository.saveAllowance(
          VersionAllowanceInput(
            applicationId: widget.appId,
            versionExpression: _version.text.trim(),
            scope: scope!,
            scopeId: targetId!,
            effectiveFrom: _from!,
            effectiveTo: _to,
            mandatory: _mandatory,
            reason: note.isEmpty ? null : note,
          ),
          id: id,
        );
      }
    } catch (error) {
      // An answer lost on the way may hide a save that landed.
      appsChanged(container, AppsTopic.versions);
      if (!mounted) return;
      unawaited(UmoHaptic.error.play());
      setState(() {
        _saving = false;
        _notice = _failure(l10n, error);
      });
      return;
    }
    unawaited(UmoHaptic.success.play());
    if (!_policy && targetName != null) {
      container
          .read(staffAllowanceNamesProvider(widget.appId).notifier)
          .remember(scope!, ScopeTarget(id: targetId!, name: targetName));
    }
    appsChanged(container, AppsTopic.versions);
    if (!mounted) return;
    final message = switch ((_policy, _isEdit)) {
      (true, false) => l10n.staffVersionPolicyCreatedToast,
      (true, true) => l10n.staffVersionPolicyUpdatedToast,
      (false, false) => l10n.staffVersionAllowanceCreatedToast,
      (false, true) => l10n.staffVersionAllowanceUpdatedToast,
    };
    // Into the root overlay, which outlives the form.
    showUmoToast(context, message);
    Navigator.of(context).pop(true);
  }

  String _failure(AppLocalizations l10n, Object error) {
    // A create that went out and got no answer may have landed.
    if (!_isEdit && error is TimeoutException) {
      final cause = error.cause;
      final neverLeft =
          cause is DioException &&
          cause.type == DioExceptionType.connectionTimeout;
      if (!neverLeft) return l10n.formUnknownOutcome;
    }
    if (_isEdit && isDeviceRecordGone(error)) return _goneText(l10n);
    return staffErrorText(l10n, error);
  }

  String _goneText(AppLocalizations l10n) =>
      _policy ? l10n.staffVersionPolicyGone : l10n.staffVersionAllowanceGone;

  // ---- Building ----

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = switch ((_policy, _isEdit)) {
      (true, false) => l10n.staffVersionNewPolicy,
      (true, true) => l10n.staffVersionUpdatePolicy,
      (false, false) => l10n.staffVersionNewAllowance,
      (false, true) => l10n.staffVersionUpdateAllowance,
    };
    final cta = switch ((_policy, _isEdit)) {
      (true, false) => l10n.staffVersionAddPolicy,
      (true, true) => l10n.staffVersionUpdatePolicy,
      (false, false) => l10n.staffVersionAddAllowance,
      (false, true) => l10n.staffVersionUpdateAllowance,
    };

    final List<Widget> children;
    if (_ready) {
      children = _fields(l10n);
    } else {
      final async = ref.watch(staffVersionRuleProvider(_ruleKey));
      if (async.hasError && !async.isLoading) {
        final error = async.error!;
        children = [
          if (isDeviceRecordGone(error))
            StateCard(
              icon: Symbols.rule_rounded,
              title: _goneText(l10n),
              liveRegion: true,
            )
          else
            ErrorStateView(
              error: error,
              onRetry: () => ref.invalidate(staffVersionRuleProvider(_ruleKey)),
            ),
        ];
      } else {
        children = [_FormSkeleton(label: l10n.staffVersionFormLoadingA11y)];
      }
    }

    final notice = _notice;
    return FullScreenFormScaffold(
      title: title,
      backLabel: l10n.staffVersionBackToVersions,
      spacing: 18,
      dirty: _dirty,
      saving: _saving,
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
            label: cta,
            loading: _saving,
            onPressed: _ready ? _save : null,
          ),
        ],
      ),
      children: children,
    );
  }

  List<Widget> _fields(AppLocalizations l10n) {
    final errors = _validate(l10n);
    final enabled = !_saving;
    final f = staffDateFormat(context);

    Widget block(_Field field, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        KeyedSubtree(key: _errors.fieldKey(field), child: child),
        ?_errors.shown(field, errors[field]),
      ],
    );
    bool failed(_Field field) => _errors.tried && errors[field] != null;

    final version = block(
      _Field.version,
      _policy
          ? BigInputField(
              style: FieldStyle.solid,
              label: l10n.staffVersionMinAcceptable,
              placeholder: l10n.staffVersionMinAcceptablePlaceholder,
              controller: _version,
              focusNode: _versionFocus,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              autocorrect: false,
              enableSuggestions: false,
              tabularFigures: true,
              maxLength: _kPolicyVersionMax,
              // Comma-decimal regions show only ',' on the decimal pad; the
              // server splits versions on '.'.
              inputFormatters: [
                TextInputFormatter.withFunction(
                  (_, next) =>
                      next.copyWith(text: next.text.replaceAll(',', '.')),
                ),
              ],
              hasError: failed(_Field.version),
              readOnly: _saving,
            )
          : BigInputField(
              style: FieldStyle.solid,
              label: l10n.staffVersionExpression,
              placeholder: l10n.staffVersionExpressionPlaceholder,
              controller: _version,
              focusNode: _versionFocus,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              enableSuggestions: false,
              tabularFigures: true,
              maxLength: _kAllowanceVersionMax,
              hasError: failed(_Field.version),
              readOnly: _saving,
            ),
    );

    final from = _from;
    final to = _to;
    final fromText = from == null ? null : staffDateTime(f, from);
    final toText = to == null
        ? l10n.staffVersionNoEndDate
        : staffDateTime(f, to);
    final dates = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        block(
          _Field.from,
          PickerField(
            icon: Symbols.calendar_today_rounded,
            label: l10n.staffVersionEffectiveFrom,
            value: fromText,
            placeholder: l10n.staffVersionPickDateTime,
            hasError: failed(_Field.from),
            semanticLabel: l10n.staffDateTimeRowA11y(
              l10n.staffVersionEffectiveFrom,
              fromText ?? l10n.staffVersionNotSet,
            ),
            onTap: enabled ? () => unawaited(_pickFrom()) : null,
          ),
        ),
        PickerField(
          icon: Symbols.event_rounded,
          label: l10n.staffVersionEffectiveToOptional,
          value: toText,
          semanticLabel: l10n.staffDateTimeRowA11y(
            l10n.staffVersionEffectiveTo,
            to == null ? l10n.staffVersionNoEndDateLower : toText,
          ),
          onTap: enabled ? () => unawaited(_pickTo()) : null,
        ),
      ],
    );

    return [
      version,
      if (!_policy) ..._allowanceFields(l10n, errors, failed, block),
      dates,
      SwitchRow(
        title: l10n.staffVersionMandatory,
        value: _mandatory,
        onChanged: enabled ? (on) => setState(() => _mandatory = on) : null,
      ),
      UmoTextArea(
        label: _policy
            ? l10n.staffVersionNotesOptional
            : l10n.staffVersionReasonOptional,
        semanticLabel: _policy
            ? l10n.staffVersionNotes
            : l10n.staffVersionReason,
        placeholder: _policy
            ? l10n.staffVersionNotesPlaceholder
            : l10n.staffVersionReasonPlaceholder,
        controller: _note,
        maxLength: _kNoteMax,
        enabled: enabled,
      ),
    ];
  }

  /// The Scope chips (DEVICE / USER from the lookup; anything else has no
  /// target list and is left out) and, once one is picked, the Device or
  /// User picker.
  List<Widget> _allowanceFields(
    AppLocalizations l10n,
    Map<_Field, String> errors,
    bool Function(_Field) failed,
    Widget Function(_Field, Widget) block,
  ) {
    final scopes = ref.watch(staffScopeTypesProvider);
    final scope = _scope;

    final Widget chips;
    if (scopes.hasValue) {
      final options = <ChipOption<String>>[
        for (final s in scopes.value!)
          if (s.id == VersionScope.device || s.id == VersionScope.user)
            (value: s.id, label: s.name, icon: scopeIcon(s.id)),
      ];
      if (scope != null && !options.any((o) => o.value == scope)) {
        options.add((value: scope, label: scope, icon: scopeIcon(scope)));
      }
      chips = ChipScroller<String>(
        options: options,
        value: scope,
        onChanged: _saving ? null : _pickScope,
        semanticLabel: l10n.staffVersionScope,
      );
    } else if (scopes.hasError && !scopes.isLoading) {
      chips = Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: InlineRetry(
          message: l10n.staffVersionScopesError,
          retryLabel: l10n.tryAgain,
          onRetry: () => ref.invalidate(staffScopeTypesProvider),
        ),
      );
    } else {
      chips = const ExcludeSemantics(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2),
          child: Row(
            spacing: 8,
            children: [
              Skeleton(width: 96, height: 40, radius: 20),
              Skeleton(width: 80, height: 40, radius: 20),
            ],
          ),
        ),
      );
    }

    final scopeSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ExcludeSemantics(
            child: Text(l10n.staffVersionScope, style: _labelStyle),
          ),
        ),
        KeyedSubtree(key: _errors.fieldKey(_Field.scope), child: chips),
        ?_errors.shown(_Field.scope, errors[_Field.scope]),
      ],
    );

    if (scope == null) return [scopeSection];

    final user = scope == VersionScope.user;
    final label = user ? l10n.staffVersionUser : l10n.staffVersionDevice;
    final targetId = _targetId;
    final names = ref.watch(staffAllowanceNamesProvider(widget.appId));
    final name = targetId == null
        ? null
        : _targetName ?? names[(scope: scope, id: targetId)] ?? targetId;
    return [
      scopeSection,
      block(
        _Field.target,
        PickerField(
          icon: scopeIcon(scope),
          label: label,
          value: name,
          placeholder: user
              ? l10n.staffVersionPickUser
              : l10n.staffVersionPickDevice,
          hasError: failed(_Field.target),
          semanticLabel: l10n.staffDateTimeRowA11y(
            label,
            name ?? l10n.staffVersionNotPicked,
          ),
          onTap: _saving ? null : () => unawaited(_pickTarget(label)),
        ),
      ),
    ];
  }

  /// `.lbl`: 13/18 600 #52525B.
  static final _labelStyle = UmoType.sectionHeader.copyWith(
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: UmoColors.textSecondary,
  );
}

/// The edit form while its rule loads: the field shapes, nothing to type.
class _FormSkeleton extends StatelessWidget {
  const _FormSkeleton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: const ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [
            Skeleton(height: 56, radius: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Skeleton(height: 60, radius: 16),
                Skeleton(height: 60, radius: 16),
              ],
            ),
            Skeleton(height: 60, radius: 20),
            Skeleton(height: 88, radius: 16),
          ],
        ),
      ),
    );
  }
}
