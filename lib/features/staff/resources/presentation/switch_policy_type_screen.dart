import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/controls/remove_button.dart';
import 'package:umo_bars_portal/core/widgets/form/add_link.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/passcode/confirm_action.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/staff/resources/application/resources_providers.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';
import 'package:umo_bars_portal/features/staff/shared/data/access_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart'
    show StaffLookup;
import 'package:umo_bars_portal/features/staff/shared/domain/staff_error_text.dart';

/// Switch policy type (Routes.staffResourcePolicyType, Canvas 8 ResPolicy),
/// full screen over the tab bar. [seed] is the ResourceNode from the
/// resource sheet.
///
/// The other policy type is picked at first; rows start empty. Each row is
/// a role (or user) and the permissions it gets; a subject picked in one
/// row isn't offered in the others. Switch (only once the type differs)
/// asks for the passcode, then PUT …/policy-type replaces every permission
/// on the resource with the rows' (rows without a subject are dropped, an
/// empty list is allowed). It closes with true after a switch.
class SwitchPolicyTypeScreen extends ConsumerWidget {
  const SwitchPolicyTypeScreen({
    super.key,
    required this.resourceId,
    this.seed,
  });

  final String resourceId;
  final Object? seed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seed = this.seed;
    if (seed is ResourceNode && seed.id == resourceId) {
      return _SwitchPolicyForm(node: seed);
    }
    final l10n = context.l10n;
    final node = ref.watch(staffResourceNodeProvider(resourceId));
    return switch (node) {
      AsyncData(value: final found?) => _SwitchPolicyForm(node: found),
      AsyncData() => FullScreenFormScaffold(
        title: l10n.staffResourceSwitchPolicy,
        backLabel: l10n.staffResourcesBack,
        children: [
          StateCard(
            variant: StateCardVariant.compact,
            icon: Symbols.search_off_rounded,
            title: l10n.staffResourceGone,
          ),
        ],
      ),
      AsyncError(:final error) => FullScreenFormScaffold(
        title: l10n.staffResourceSwitchPolicy,
        backLabel: l10n.staffResourcesBack,
        children: [
          ErrorStateView(
            error: error,
            onRetry: () =>
                ref.invalidate(staffResourceNodeProvider(resourceId)),
            errorTitle: l10n.staffResourcesErrorTitle,
            errorBody: l10n.staffResourcesErrorBody,
          ),
        ],
      ),
      _ => FullScreenFormScaffold(
        title: l10n.staffResourceSwitchPolicy,
        backLabel: l10n.staffResourcesBack,
        children: [
          ListSkeleton(
            label: l10n.staffResourcesLoadingA11y,
            rows: 2,
            trailing: false,
          ),
        ],
      ),
    };
  }
}

/// One assignment row: a subject (role or user id) and its scope ids.
class _Row {
  _Row(this.key, {Set<String>? scopes}) : scopes = scopes ?? {};

  final int key;
  String? subject;
  final Set<String> scopes;
  bool leaving = false;
}

typedef _Subject = ({String id, String label});

class _SwitchPolicyForm extends ConsumerStatefulWidget {
  const _SwitchPolicyForm({required this.node});

  final ResourceNode node;

  @override
  ConsumerState<_SwitchPolicyForm> createState() => _SwitchPolicyFormState();
}

class _SwitchPolicyFormState extends ConsumerState<_SwitchPolicyForm> {
  String? _type;
  final _rows = <_Row>[];
  int _nextKey = 0;
  bool _busy = false;

  ResourceNode get _node => widget.node;

  List<_Row> get _shownRows => [
    for (final r in _rows)
      if (!r.leaving) r,
  ];

  void _pickType(String id) {
    if (id == _type) return;
    setState(() {
      _type = id;
      _rows.clear();
    });
  }

  void _addRow(List<StaffScope>? scopes) {
    final read = scopes
        ?.where((s) => s.name.toUpperCase() == 'READ')
        .map((s) => s.id)
        .firstOrNull;
    setState(() => _rows.add(_Row(_nextKey++, scopes: {?read})));
  }

  void _removeRow(_Row row) {
    setState(() => row.leaving = true);
  }

  void _rowGone(_Row row) {
    if (mounted) setState(() => _rows.remove(row));
  }

  Future<void> _save(StaffLookup type) async {
    if (_busy) return;
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    final grants = [
      for (final row in _shownRows)
        if (row.subject case final subject?)
          for (final scope in row.scopes)
            PermissionGrant(subjectId: subject, scopeId: scope),
    ];
    _busy = true;
    try {
      final run = await runWithPasscode<void>(
        context,
        ref,
        title: l10n.staffResourceSwitchTitle(
          _node.name,
          lookupLabel(type.name, type.id).toLowerCase(),
        ),
        message: l10n.staffResourceSwitchBody,
        busyLabel: l10n.staffResourceSwitching,
        offlineMessage: l10n.staffOfflineNothingChanged,
        goneMessage: l10n.staffResourceGone,
        errorText: (e) => staffErrorText(l10n, e),
        action: () => container
            .read(staffAccessRepositoryProvider)
            .switchPolicyType(
              _node.id,
              policyTypeId: type.id,
              permissions: grants,
            ),
      );
      if (run == null) return;
      resourcesChanged(container);
      await umoSheetsClosed();
      if (!mounted) return;
      context.pop(run is PasscodeRunDone<void>);
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final types = ref.watch(staffPolicyTypesProvider);
    final options = types.value;
    if (_type == null && options != null && options.isNotEmpty) {
      _type = options
          .firstWhere(
            (t) => t.id != _node.policyTypeId,
            orElse: () => options.first,
          )
          .id;
    }
    final type = options?.where((t) => t.id == _type).firstOrNull;
    final byUser = type != null && isUserPolicy(type.id, type.name);
    final scopes = ref.watch(staffResourceScopesProvider(_node.id));
    final subjects = type == null
        ? const AsyncValue<List<_Subject>>.loading()
        : byUser
        ? ref
              .watch(staffAllUsersProvider)
              .whenData(
                (users) => [for (final u in users) (id: u.id, label: u.label)],
              )
        : ref
              .watch(staffRolesProvider)
              .whenData(
                (roles) => [for (final r in roles) (id: r.id, label: r.name)],
              );
    final canSwitch = type != null && type.id != _node.policyTypeId;

    final Widget typeChips;
    if (options != null) {
      typeChips = ChipScroller<String>(
        semanticLabel: l10n.staffResourcePolicyType,
        options: [
          for (final t in options)
            (value: t.id, label: lookupLabel(t.name, t.id), icon: null),
        ],
        value: _type,
        onChanged: _pickType,
      );
    } else if (types.hasError && !types.isLoading) {
      typeChips = _Retry(
        onRetry: () => ref.invalidate(staffPolicyTypesProvider),
      );
    } else {
      typeChips = const OptionChipPlaceholders(widths: [104, 104]);
    }

    final noSubjects = subjects.value?.isEmpty ?? false;
    final rows = _rows;
    return FullScreenFormScaffold(
      title: l10n.staffResourceSwitchPolicy,
      subtitle: _node.name,
      backLabel: l10n.staffResourcesBack,
      spacing: 18,
      dirty: _shownRows.isNotEmpty,
      bottomBar: Semantics(
        hint: canSwitch ? null : l10n.staffResourceSwitchSameHint,
        child: UmoButton(
          label: l10n.staffResourceSwitchPolicy,
          onPressed: type != null && canSwitch
              ? () => unawaited(_save(type))
              : null,
        ),
      ),
      children: [
        _Warning(text: l10n.staffResourceSwitchWarning),
        Semantics(
          container: true,
          label: l10n.staffResourcePolicyType,
          explicitChildNodes: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Label(l10n.staffResourcePolicyType),
              const SizedBox(height: 8),
              typeChips,
            ],
          ),
        ),
        if (type != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UmoSectionHeader(
                byUser
                    ? l10n.staffResourceUsersPermissions
                    : l10n.staffResourceRolesPermissions,
                caps: true,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              const SizedBox(height: 10),
              if (subjects.hasError &&
                  !subjects.isLoading &&
                  !subjects.hasValue)
                _Retry(
                  onRetry: () => ref.invalidate(
                    byUser ? staffAllUsersProvider : staffRolesProvider,
                  ),
                )
              else if (noSubjects)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    l10n.staffResourceNothingToAssign,
                    style: UmoType.meta,
                  ),
                )
              else ...[
                for (final row in rows)
                  _RowPresence(
                    key: ValueKey(row.key),
                    leaving: row.leaving,
                    onGone: () => _rowGone(row),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _AssignmentCard(
                        index: _shownRows.indexOf(row) + 1,
                        byUser: byUser,
                        row: row,
                        subjects: subjects,
                        taken: {
                          for (final other in _shownRows)
                            if (!identical(other, row)) ?other.subject,
                        },
                        scopes: scopes,
                        onSubject: (id) => setState(() => row.subject = id),
                        onScope: (id) => setState(() {
                          if (!row.scopes.remove(id)) row.scopes.add(id);
                        }),
                        onRemove: () => _removeRow(row),
                        onRetrySubjects: () => ref.invalidate(
                          byUser ? staffAllUsersProvider : staffRolesProvider,
                        ),
                        onRetryScopes: () => ref.invalidate(
                          staffResourceScopesProvider(_node.id),
                        ),
                      ),
                    ),
                  ),
                AddLink(
                  label: byUser
                      ? l10n.staffResourceAddUser
                      : l10n.staffResourceAddRole,
                  onPressed: () => _addRow(scopes.value),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

/// One row's card (pad 12 12 14 16): "Role" / "User" with its remove
/// button, the subject chips (one radio group), "Permissions" and the
/// scope chips (checkboxes, a check before the label when on).
class _AssignmentCard extends StatelessWidget {
  const _AssignmentCard({
    required this.index,
    required this.byUser,
    required this.row,
    required this.subjects,
    required this.taken,
    required this.scopes,
    required this.onSubject,
    required this.onScope,
    required this.onRemove,
    required this.onRetrySubjects,
    required this.onRetryScopes,
  });

  final int index;
  final bool byUser;
  final _Row row;
  final AsyncValue<List<_Subject>> subjects;
  final Set<String> taken;
  final AsyncValue<List<StaffScope>> scopes;
  final ValueChanged<String> onSubject;
  final ValueChanged<String> onScope;
  final VoidCallback onRemove;
  final VoidCallback onRetrySubjects;
  final VoidCallback onRetryScopes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fallback = byUser
        ? l10n.staffResourceUserN(index)
        : l10n.staffResourceRoleN(index);
    final subjectList = subjects.value;
    final who =
        subjectList
            ?.where((s) => s.id == row.subject)
            .map((s) => s.label)
            .firstOrNull ??
        fallback;

    final Widget subjectChips;
    if (subjectList != null) {
      subjectChips = Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.radioGroup,
        label: fallback,
        child: OptionChipWrap(
          children: [
            for (final s in subjectList)
              if (!taken.contains(s.id))
                OptionChip(
                  tone: OptionChipTone.page,
                  label: s.label,
                  selected: s.id == row.subject,
                  onTap: () => onSubject(s.id),
                ),
          ],
        ),
      );
    } else if (subjects.hasError && !subjects.isLoading) {
      subjectChips = _Retry(onRetry: onRetrySubjects);
    } else {
      subjectChips = const OptionChipPlaceholders();
    }

    final scopeList = scopes.value;
    final Widget scopeChips;
    if (scopeList != null && scopeList.isEmpty) {
      scopeChips = Padding(
        padding: const EdgeInsets.symmetric(vertical: OptionChip.hitSlop),
        child: Text(l10n.staffResourceNoScopes, style: UmoType.meta),
      );
    } else if (scopeList != null) {
      scopeChips = Semantics(
        container: true,
        explicitChildNodes: true,
        label: l10n.staffResourcePermissionsFor(who),
        child: OptionChipWrap(
          children: [
            for (final s in scopeList)
              _ScopeChip(
                label: lookupLabel(s.name, s.id),
                checked: row.scopes.contains(s.id),
                onTap: () => onScope(s.id),
              ),
          ],
        ),
      );
    } else if (scopes.hasError && !scopes.isLoading) {
      scopeChips = _Retry(onRetry: onRetryScopes);
    } else {
      scopeChips = const OptionChipPlaceholders(widths: [64, 72, 72, 64]);
    }

    // Chips keep 4 pt of target above and below their drawing, so the gaps
    // here are the board's less that band.
    return UmoCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 14 - OptionChip.hitSlop),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: _Label(
                  byUser ? l10n.staffResourceUser : l10n.staffResourceRole,
                  inset: false,
                ),
              ),
              RemoveButton(
                semanticLabel: l10n.staffRemoveName(who),
                onTap: onRemove,
              ),
            ],
          ),
          const SizedBox(height: 6 - OptionChip.hitSlop),
          subjectChips,
          const SizedBox(height: 10 - OptionChip.hitSlop),
          _Label(l10n.staffResourcePermissions, inset: false),
          const SizedBox(height: 10 - OptionChip.hitSlop),
          scopeChips,
        ],
      ),
    );
  }
}

/// A permission chip: the page `.opt` look with checkbox semantics and a
/// `check` 18 before the label when on.
class _ScopeChip extends StatelessWidget {
  const _ScopeChip({
    required this.label,
    required this.checked,
    required this.onTap,
  });

  final String label;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.select;
    final fg = checked ? UmoColors.primaryPressed : UmoColors.text;
    return Pressable(
      onTap: onTap,
      haptic: UmoHaptic.selection,
      checked: checked,
      semanticLabel: label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: OptionChip.hitSlop),
        child: AnimatedContainer(
          duration: duration,
          curve: UmoMotion.ease,
          constraints: const BoxConstraints(minHeight: OptionChip.height),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: checked ? UmoColors.primarySubtle : UmoColors.surface,
            borderRadius: BorderRadius.circular(UmoRadius.pill),
            boxShadow: [
              BoxShadow(
                color: UmoColors.hairline.withValues(alpha: checked ? 0 : 1),
                spreadRadius: 1,
              ),
            ],
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(UmoRadius.pill),
            border: Border.all(
              color: UmoColors.primary.withValues(alpha: checked ? 1 : 0),
              width: 1.5,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              if (checked) Icon(Symbols.check_rounded, size: 18, color: fg),
              Flexible(
                child: Text(
                  label,
                  style: UmoType.body.copyWith(
                    fontSize: 15,
                    height: 20 / 15,
                    fontWeight: checked ? FontWeight.w600 : FontWeight.w500,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.lbl`: 13/18 600 #52525B, padding 0 4 (none inside a card).
class _Label extends StatelessWidget {
  const _Label(this.text, {this.inset = true});

  final String text;
  final bool inset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset ? 4 : 0),
      child: Text(text, style: UmoType.sectionHeader),
    );
  }
}

/// The amber `.warn` notice: r16, padding 14 16, #FFFBEB, the `warning` 20
/// glyph 10 pt before the 15/20 #92400E text.
class _Warning extends StatelessWidget {
  const _Warning({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: UmoColors.warningSubtle,
        borderRadius: BorderRadius.circular(UmoRadius.field),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          const ExcludeSemantics(
            child: Icon(
              Symbols.warning_rounded,
              size: 20,
              color: UmoColors.warning,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: UmoType.notice.copyWith(color: UmoColors.warning),
            ),
          ),
        ],
      ),
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InlineNotice(
      body: l10n.filterOptionsLoadFailed,
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
    );
  }
}

/// A new row opens and fades in over 200 ms; a removed one closes over
/// 250 ms, then [onGone]. Reduce Motion: no movement.
class _RowPresence extends StatefulWidget {
  const _RowPresence({
    super.key,
    required this.leaving,
    required this.onGone,
    required this.child,
  });

  final bool leaving;
  final VoidCallback onGone;
  final Widget child;

  @override
  State<_RowPresence> createState() => _RowPresenceState();
}

class _RowPresenceState extends State<_RowPresence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(
    vsync: this,
    duration: UmoMotion.expand,
    reverseDuration: UmoMotion.close,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_shown.isDismissed && !widget.leaving) {
      if (UmoMotion.reduced(context)) {
        _shown.value = 1;
      } else {
        unawaited(_shown.forward());
      }
    }
  }

  @override
  void didUpdateWidget(_RowPresence old) {
    super.didUpdateWidget(old);
    if (widget.leaving && !old.leaving) {
      if (UmoMotion.reduced(context)) {
        WidgetsBinding.instance.addPostFrameCallback((_) => widget.onGone());
      } else {
        unawaited(_shown.reverse().then((_) => widget.onGone()));
      }
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: widget.leaving,
      child: ExcludeSemantics(
        excluding: widget.leaving,
        child: SizeFadeTransition(animation: _shown, child: widget.child),
      ),
    );
  }
}
