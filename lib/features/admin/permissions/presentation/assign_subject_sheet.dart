import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_providers.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_signals.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/admin_errors.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/scope_words.dart';

/// Assign role (Canvas 7 PermAssign): "Assign role to {resource}", every
/// role from GET /auth/role not yet on the menu (owner, 2/12, answer 2), or
/// for a user-policy menu the people of the viewer's businesses. One pick,
/// then "Assign {name}" grants the READ scope (else the first with "read"
/// in its name, else the first; none → nothing is sent). True once
/// assigned: the caller toasts. Closes on a business switch.
Future<bool?> showAssignSubjectSheet(
  BuildContext context, {
  required AccessResource resource,
}) {
  final l10n = context.l10n;
  final users = resource.policy == AccessPolicy.user;
  return showWhileSameBusiness(
    context,
    () => showUmoSheet<bool>(
      context,
      title: users
          ? l10n.permAssignUserTitle(resource.name)
          : l10n.permAssignRoleTitle(resource.name),
      builder: (context, controller) =>
          _AssignBody(controller: controller, resource: resource),
    ),
  );
}

typedef _Candidate = ({String id, String name, String? detail});

class _AssignBody extends ConsumerStatefulWidget {
  const _AssignBody({required this.controller, required this.resource});

  final ScrollController controller;
  final AccessResource resource;

  @override
  ConsumerState<_AssignBody> createState() => _AssignBodyState();
}

class _AssignBodyState extends ConsumerState<_AssignBody> {
  _Candidate? _picked;
  bool _sending = false;
  String? _error;

  AccessResource get _resource => widget.resource;
  bool get _users => _resource.policy == AccessPolicy.user;

  AsyncValue<List<_Candidate>> _candidates() {
    final assigned = {
      for (final s
          in ref.watch(resourceSubjectsProvider(_resource.id)).value ??
              const <ResourceSubject>[])
        s.subjectId,
    };
    final AsyncValue<List<_Candidate>> all = _users
        ? ref
              .watch(policyUsersProvider)
              .whenData(
                (people) => [
                  for (final p in people)
                    (id: p.id, name: p.name, detail: p.phone),
                ],
              )
        : ref
              .watch(allRolesProvider)
              .whenData(
                (roles) => [
                  for (final r in roles) (id: r.id, name: r.name, detail: null),
                ],
              );
    return all.whenData(
      (list) => [
        for (final c in list)
          if (c.id.isNotEmpty && !assigned.contains(c.id)) c,
      ],
    );
  }

  void _retry() =>
      ref.invalidate(_users ? policyUsersProvider : allRolesProvider);

  void _pick(_Candidate candidate) {
    if (_sending) return;
    setState(() {
      _picked = candidate;
      _error = null;
    });
  }

  Future<void> _assign() async {
    final picked = _picked;
    if (picked == null || _sending) return;
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() {
      _sending = true;
      _error = null;
    });
    String? error;
    try {
      final List<AccessScope> scopes;
      try {
        scopes = await container.read(
          resourceScopesProvider(_resource.id).future,
        );
      } catch (_) {
        // The provider doesn't retry by itself: the next tap reads again.
        container.invalidate(resourceScopesProvider(_resource.id));
        rethrow;
      }
      final scope = assignScope(scopes);
      if (scope == null) {
        error = l10n.permNoScopesAssign;
      } else {
        await container.read(adminRepositoryProvider).grant(_resource.id, [
          (subjectId: picked.id, scopeId: scope.id),
        ]);
        container.afterPermissionChange(resourceId: _resource.id);
        UmoHaptic.success.play();
        // Force-closed meanwhile (business switch, lock): pop nothing else.
        if (!mounted) return;
        final route = ModalRoute.of(context);
        if (route == null) return;
        if (!route.isCurrent) {
          route.navigator?.removeRoute(route, true);
          return;
        }
        Navigator.of(context).pop(true);
        return;
      }
    } catch (e) {
      error = isOfflineError(e)
          ? l10n.formOfflineNotSaved
          : adminErrorText(l10n, e, fallback: l10n.permAssignFailed);
    }
    UmoHaptic.error.play();
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = _candidates();
    final picked = _picked;
    final list = value.value;
    // A pick that is no longer offered (assigned meanwhile) is dropped.
    final current =
        picked != null && (list?.any((c) => c.id == picked.id) ?? false)
        ? picked
        : null;

    final Widget body;
    if (list == null) {
      body = value.hasError && !value.isLoading
          ? InlineNotice(
              lead: isOfflineError(value.error)
                  ? l10n.listRefreshOfflineLead
                  : (_users ? l10n.listRefreshFailedLead : l10n.roleLoadError),
              actionLabel: l10n.tryAgain,
              onAction: _retry,
            )
          : _AssignSkeleton(label: l10n.listLoadingA11y);
    } else if (list.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        child: Text(
          _users ? l10n.permAllUsersAssigned : l10n.permAllRolesAssigned,
          style: UmoType.meta,
        ),
      );
    } else {
      body = Semantics(
        container: true,
        explicitChildNodes: true,
        label: _users ? l10n.permAssignUser : l10n.permAssignRole,
        child: DividedRows(
          children: [
            for (final c in list)
              _RadioRow(
                candidate: c,
                selected: current?.id == c.id,
                onTap: () => _pick(c),
              ),
          ],
        ),
      );
    }

    final footer = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (_error case final error?) InlineError(error),
        UmoButton(
          label: current == null
              ? (_users ? l10n.permPickUser : l10n.permPickRole)
              : l10n.permAssignNamed(current.name),
          onPressed: current == null ? null : _assign,
          loading: _sending,
        ),
      ],
    );

    return PopScope(
      canPop: !_sending,
      child: UmoSheetBody(
        controller: widget.controller,
        footer: footer,
        child: body,
      ),
    );
  }
}

/// A radio row (the board's .row in the sheet): min 52, padding-left 4,
/// the name 17/22 500 (wraps; a person's phone under it) and the 22 pt blue
/// check on the pick, fading in 150 ms.
class _RadioRow extends StatelessWidget {
  const _RadioRow({
    required this.candidate,
    required this.selected,
    required this.onTap,
  });

  final _Candidate candidate;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final detail = candidate.detail;
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      haptic: UmoHaptic.selection,
      button: false,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      semanticLabel: detail == null
          ? candidate.name
          : '${candidate.name}, $detail',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 10, 10),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    WholeWordsText(candidate.name, style: UmoType.bodyStrong),
                    if (detail != null && detail.isNotEmpty)
                      Text(detail, style: UmoType.metaTabular),
                  ],
                ),
              ),
              AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: UmoMotion.reduced(context)
                    ? Duration.zero
                    : UmoMotion.select,
                curve: UmoMotion.ease,
                child: const Icon(
                  Symbols.check_rounded,
                  size: 22,
                  color: UmoColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Three skeleton rows while the roles (or people) load.
class _AssignSkeleton extends StatelessWidget {
  const _AssignSkeleton({required this.label});

  final String label;

  static const _widths = [0.46, 0.34, 0.56];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: DividedRows(
          children: [
            for (final width in _widths)
              SizedBox(
                height: 52,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 10, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: width,
                      child: const Skeleton(height: 14),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
