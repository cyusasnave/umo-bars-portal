import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';
import 'package:umo_bars_portal/features/admin/permissions/application/subject_scopes_controller.dart';
import 'package:umo_bars_portal/features/admin/permissions/presentation/assign_subject_sheet.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_providers.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';

/// Who has a menu (Canvas 7 PermResource): the roles (or, on a user-policy
/// menu, the people) holding any scope on it, A–Z, each with "{n}
/// permissions", and Assign role. The scopes load alongside for Assign and
/// the subject screen. A deleted role's leftover grants make the holders
/// call fail with a 404 (critic 23): the error card, not an empty list.
/// Global: a business switch keeps it open and reads it again.
class ResourceScreen extends ConsumerStatefulWidget {
  const ResourceScreen({super.key, required this.resourceId, this.seed});

  final String resourceId;

  /// The menu node tapped ([AccessResource]); null on a deep link.
  final Object? seed;

  @override
  ConsumerState<ResourceScreen> createState() => _ResourceScreenState();
}

class _ResourceScreenState extends ConsumerState<ResourceScreen> {
  // go_router drops an object extra when it refreshes: keep the first.
  AccessResource? _seed;
  bool _busy = false;
  bool _opening = false;

  String get _id => widget.resourceId;

  @override
  void initState() {
    super.initState();
    _keepSeed();
  }

  @override
  void didUpdateWidget(ResourceScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _keepSeed();
  }

  void _keepSeed() {
    if (widget.seed case final AccessResource seed when _seed == null) {
      _seed = seed;
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(resourceScopesProvider(_id));
    ref.invalidate(resourceSubjectsProvider(_id));
    try {
      await ref.read(resourceSubjectsProvider(_id).future);
    } catch (_) {
      // The notice or error card says it.
    }
  }

  void _retry() {
    ref.invalidate(resourceSubjectsProvider(_id));
    if (ref.read(resourceScopesProvider(_id)).hasError) {
      ref.invalidate(resourceScopesProvider(_id));
    }
  }

  // Not tied to the push future: a router refresh never completes it.
  void _openSubject(AccessResource resource, ResourceSubject subject) {
    if (_opening || _busy || ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    _opening = true;
    unawaited(
      context.push<Object?>(
        Routes.adminPermissionSubject(_id, subject.subjectId),
        extra: SubjectSeed(resource: resource, subject: subject),
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _opening = false;
    });
  }

  Future<void> _assign(AccessResource resource) async {
    if (_busy || _opening || ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    _busy = true;
    try {
      final done = await showAssignSubjectSheet(context, resource: resource);
      if (done == true && mounted) {
        final l10n = context.l10n;
        showUmoToast(
          context,
          resource.policy == AccessPolicy.user
              ? l10n.permUserAssigned
              : l10n.permRoleAssigned,
        );
      }
    } finally {
      if (mounted) _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final catalog = _seed == null ? ref.watch(accessResourcesProvider) : null;
    final resource =
        _seed ??
        (catalog?.value == null
            ? null
            : findAccessResource(catalog!.requireValue, _id));

    final List<Widget> children;
    if (resource == null) {
      children = [
        if (catalog != null && catalog.hasError && !catalog.isLoading)
          ErrorStateView(
            variant: StateCardVariant.list,
            error: catalog.error!,
            onRetry: () => ref.invalidate(accessResourcesProvider),
            errorTitle: l10n.permLoadError,
          )
        else if (catalog?.hasValue ?? false)
          StateCard(
            variant: StateCardVariant.list,
            icon: Symbols.account_tree_rounded,
            title: l10n.permMenusEmpty,
          )
        else
          ListSkeleton(label: l10n.listLoadingA11y, rows: 3, trailing: false),
      ];
    } else if (resource.policy == AccessPolicy.none) {
      children = [_PlainLine(l10n.permNoPolicy)];
    } else {
      children = _holders(context, resource);
    }

    return PushedScaffold(
      title: resource?.name ?? '',
      backLabel: l10n.backTo(l10n.admPermissions),
      spacing: 14,
      collapsingTitle: true,
      onRefresh: resource == null || resource.policy == AccessPolicy.none
          ? null
          : _refresh,
      children: children,
    );
  }

  List<Widget> _holders(BuildContext context, AccessResource resource) {
    final l10n = context.l10n;
    final users = resource.policy == AccessPolicy.user;
    final subjects = ref.watch(resourceSubjectsProvider(_id));
    // Loaded alongside: Assign's default scope and the subject screen.
    final scopes = ref.watch(resourceScopesProvider(_id));
    final canEdit =
        ref.watch(allowsProvider(AdminGates.permissionsEdit)) == true;
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.expand;

    return [
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: UmoSectionHeader(
          users ? l10n.permUsers : l10n.permRoles,
          caps: true,
          padding: const EdgeInsets.symmetric(horizontal: 4),
        ),
      ),
      AsyncBody<List<ResourceSubject>>(
        value: subjects,
        onRetry: _retry,
        gap: 14,
        loading: ListSkeleton(
          label: l10n.listLoadingA11y,
          rows: 3,
          trailing: false,
        ),
        error: (error, retry) => ErrorStateView(
          variant: StateCardVariant.list,
          error: error,
          onRetry: retry,
          errorTitle: l10n.permLoadError,
        ),
        notice: (error, retry) => InlineNotice(
          lead: isOfflineError(error)
              ? l10n.listRefreshOfflineLead
              : l10n.listRefreshFailedLead,
          body: l10n.listRefreshStaleBody,
          actionLabel: l10n.tryAgain,
          onAction: retry,
        ),
        data: (list) => AnimatedSize(
          duration: duration,
          curve: UmoMotion.ease,
          alignment: Alignment.topCenter,
          child: list.isEmpty
              ? _PlainLine(users ? l10n.permNoUsers : l10n.permNoSubjects)
              : UmoCard(
                  child: DividedRows(
                    children: [
                      for (final subject in list)
                        _SubjectRow(
                          subject: subject,
                          users: users,
                          onTap: () => _openSubject(resource, subject),
                        ),
                    ],
                  ),
                ),
        ),
      ),
      // Assign needs the scopes: a failed load says so, with its own retry.
      if (canEdit &&
          subjects.hasValue &&
          scopes.hasError &&
          !scopes.isLoading &&
          !scopes.hasValue)
        InlineNotice(
          lead: isOfflineError(scopes.error)
              ? l10n.listRefreshOfflineLead
              : l10n.listRefreshFailedLead,
          actionLabel: l10n.tryAgain,
          onAction: () => ref.invalidate(resourceScopesProvider(_id)),
        ),
      if (canEdit && subjects.hasValue && scopes.hasValue)
        UmoButton(
          label: users ? l10n.permAssignUser : l10n.permAssignRole,
          icon: Symbols.add_rounded,
          kind: UmoButtonKind.secondary,
          onPressed: () => _assign(resource),
        ),
    ];
  }
}

/// A holder (.orow): the 36 pt #EFF6FF tile with shield_person (person for
/// users), the name 17/22 500 that wraps, "{n} permissions" under it, and
/// the chevron.
class _SubjectRow extends StatelessWidget {
  const _SubjectRow({
    required this.subject,
    required this.users,
    required this.onTap,
  });

  final ResourceSubject subject;
  final bool users;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: l10n.permSubjectRowA11y(subject.name, subject.count),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
        child: Row(
          spacing: 10,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: UmoColors.primarySubtle,
                borderRadius: BorderRadius.circular(UmoRadius.tile),
              ),
              child: Icon(
                users ? Symbols.person_rounded : Symbols.shield_person_rounded,
                size: 20,
                color: UmoColors.primaryPressed,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  WholeWordsText(subject.name, style: UmoType.bodyStrong),
                  Text(
                    l10n.permCount(subject.count),
                    style: UmoType.metaTabular,
                  ),
                ],
              ),
            ),
            const UmoChevron(),
          ],
        ),
      ),
    );
  }
}

/// A plain 15/20 #52525B line in place of a card (padding 0 4).
class _PlainLine extends StatelessWidget {
  const _PlainLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(text, style: UmoType.meta),
    );
  }
}
