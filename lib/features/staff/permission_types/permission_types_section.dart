import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/controls/remove_button.dart';
import 'package:umo_bars_portal/core/widgets/form/add_link.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/passcode/confirm_action.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/features/staff/permission_types/new_permission_type_sheet.dart';
import 'package:umo_bars_portal/features/staff/resources/application/resources_providers.dart';
import 'package:umo_bars_portal/features/staff/shared/data/access_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_error_text.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';

/// The staff-only "Only on {resource}" section (Canvas 8 PermissionTypes):
/// the caps header with the "Umo staff" chip, a card of the scopes that
/// belong to [resourceId] alone (title and code, Remove with
/// REMOVE_PERMISSION behind the passcode; "None yet." when there are none)
/// and "+ New permission type" with ADD_PERMISSION. Global scopes are never
/// listed or removable. Shown only in a staff session.
///
/// Canvas 7's role screen mounts it 10 pt below its scope card; it reads
/// [staffResourceScopesProvider], so a screen that toggles scopes stays in
/// step after New or Remove.
class PermissionTypesSection extends ConsumerStatefulWidget {
  const PermissionTypesSection({
    super.key,
    required this.resourceId,
    required this.resourceName,
  });

  final String resourceId;
  final String resourceName;

  @override
  ConsumerState<PermissionTypesSection> createState() =>
      _PermissionTypesSectionState();
}

class _PermissionTypesSectionState
    extends ConsumerState<PermissionTypesSection> {
  /// Rows already drawn: a row outside it opens in (a new permission type).
  Set<String>? _known;

  /// Removed rows closing until the scopes have loaded again.
  final _leaving = <String>{};
  bool _busy = false;

  String get _title => widget.resourceName;

  Future<void> _new(List<StaffScope> scopes) async {
    if (_busy) return;
    _busy = true;
    try {
      final saved = await showNewPermissionTypeSheet(
        context,
        resourceId: widget.resourceId,
        resourceName: _title,
        taken: {for (final s in scopes) s.name.trim().toUpperCase()},
      );
      if (saved && mounted) {
        showUmoToast(context, context.l10n.staffPermTypesCreatedToast);
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _remove(StaffScope scope) async {
    if (_busy) return;
    _busy = true;
    try {
      final l10n = context.l10n;
      final container = ProviderScope.containerOf(context, listen: false);
      final run = await runWithPasscode<void>(
        context,
        ref,
        title: l10n.staffPermTypesRemoveTitle(enumLabel(scope.name)),
        message: l10n.staffPermTypesRemoveBody(_title),
        busyLabel: l10n.staffPermTypesRemoving,
        offlineMessage: l10n.staffOfflineNothingChanged,
        goneMessage: l10n.staffPermTypesGone,
        errorText: (e) => staffErrorText(l10n, e),
        action: () =>
            container.read(staffAccessRepositoryProvider).deleteScope(scope.id),
      );
      if (run == null || !mounted) return;
      if (run is PasscodeRunDone<void>) {
        showUmoToast(context, l10n.staffPermTypesDeletedToast);
      }
      setState(() => _leaving.add(scope.id));
      if (!UmoMotion.reduced(context)) {
        await Future<void>.delayed(UmoMotion.close);
      }
      container.invalidate(staffResourceScopesProvider(widget.resourceId));
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(staffScopeProvider) == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final provider = staffResourceScopesProvider(widget.resourceId);
    ref.listen(provider, (_, next) {
      if (next.hasValue && !next.isLoading && _leaving.isNotEmpty) {
        setState(_leaving.clear);
      }
    });
    final scopes = ref.watch(provider);
    final canAdd = ref.watch(allowsProvider(StaffGates.permTypeAdd)) == true;
    final canRemove =
        ref.watch(allowsProvider(StaffGates.permTypeRemove)) == true;

    final Widget card;
    if (scopes.value case final all?) {
      final own = [
        for (final s in all)
          if (s.isPermissionType) s,
      ];
      final known = _known;
      _known = {...?known, for (final s in own) s.id};
      card = UmoCard(
        child: own.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.staffPermTypesNone, style: UmoType.meta),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, scope) in own.indexed)
                    _Presence(
                      key: ValueKey(scope.id),
                      appear: known != null && !known.contains(scope.id),
                      leaving: _leaving.contains(scope.id),
                      child: _ScopeRow(
                        scope: scope,
                        first: i == 0,
                        onRemove: canRemove
                            ? () => unawaited(_remove(scope))
                            : null,
                      ),
                    ),
                ],
              ),
      );
    } else if (scopes.hasError && !scopes.isLoading) {
      card = InlineNotice(
        body: l10n.staffPermTypesErrorTitle,
        actionLabel: l10n.tryAgain,
        onAction: () => ref.invalidate(provider),
      );
    } else {
      card = ListSkeleton(
        label: l10n.staffPermTypesLoadingA11y,
        rows: 2,
        trailing: false,
      );
    }

    final all = scopes.value;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.staffPermTypesOnlyOnA11y(_title),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          _Header(title: l10n.staffPermTypesOnlyOn(_title)),
          card,
          if (canAdd && all != null)
            AddLink(
              label: l10n.staffPermTypesNew,
              onPressed: () => unawaited(_new(all)),
            ),
        ],
      ),
    );
  }
}

/// `.sech.caps`: "ONLY ON PURCHASES" (12/18 600, 0.06em, #52525B) and the
/// "Umo staff" chip (#F4F4F5 / #3F3F46, sentence case) at the far end.
class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 22),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                label: title,
                excludeSemantics: true,
                child: Text(
                  title.toUpperCase(),
                  style: UmoType.sectionHeaderCaps,
                ),
              ),
            ),
            StatusChip(
              label: context.l10n.staffPermTypesUmoStaff,
              tone: ChipTone.muted,
            ),
          ],
        ),
      ),
    );
  }
}

/// One permission type (`.scrow`, at least 60 pt, padding 12 12 12 16):
/// the 17/22 title ("Print slip") over its 13/18 tabular code, and the
/// raised red remove button with [onRemove].
class _ScopeRow extends StatelessWidget {
  const _ScopeRow({
    required this.scope,
    required this.first,
    required this.onRemove,
  });

  final StaffScope scope;
  final bool first;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final title = enumLabel(scope.name);
    final remove = onRemove;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: first
            ? null
            : const Border(top: BorderSide(color: UmoColors.hairline)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(title, style: UmoType.body),
                      Text(scope.name, style: UmoType.footnote),
                    ],
                  ),
                ),
              ),
              if (remove != null)
                RemoveButton(
                  semanticLabel: context.l10n.staffRemoveName(title),
                  onTap: remove,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A new row opens and fades in over 200 ms; a removed one closes over
/// 250 ms. Reduce Motion: no movement.
class _Presence extends StatefulWidget {
  const _Presence({
    super.key,
    required this.appear,
    required this.leaving,
    required this.child,
  });

  final bool appear;
  final bool leaving;
  final Widget child;

  @override
  State<_Presence> createState() => _PresenceState();
}

class _PresenceState extends State<_Presence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(
    vsync: this,
    duration: UmoMotion.expand,
    reverseDuration: UmoMotion.close,
    value: widget.appear ? 0 : 1,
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
  void didUpdateWidget(_Presence old) {
    super.didUpdateWidget(old);
    if (widget.leaving == old.leaving) return;
    if (!widget.leaving) {
      _shown.value = 1;
    } else if (UmoMotion.reduced(context)) {
      _shown.value = 0;
    } else {
      unawaited(_shown.reverse());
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
