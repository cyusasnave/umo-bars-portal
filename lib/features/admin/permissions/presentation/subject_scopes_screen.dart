import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/controls/switch_row.dart';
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
import 'package:umo_bars_portal/features/admin/shared/application/admin_providers.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/admin_errors.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/scope_words.dart';

/// What sits under the switch card: Canvas 8's "Only on {resource}" section
/// (M8). [scopes] are the menu's scopes in the fixed order.
typedef SubjectScopesBelow = Widget Function(
  BuildContext context,
  AccessResource resource,
  List<AccessScope> scopes,
);

/// A role's (or user's) scopes on one menu (Canvas 7 PermSubject): the
/// subject as the large title, the menu under it, then one switch per scope
/// in the fixed order (critic 10) with the API's description, or none. A
/// switch flips at once and spins while its call runs, the others wait; the
/// holders are read again and every switch settles from them; a failure
/// flips it back with a toast (critic 60). Without the edit gate the
/// switches are read-only glyphs. Turning off a scope on your own role asks
/// nothing (owner, 2/12, answer 3). Global: a business switch keeps it open
/// and reads it again.
class SubjectScopesScreen extends ConsumerStatefulWidget {
  const SubjectScopesScreen({
    super.key,
    required this.resourceId,
    required this.subjectId,
    this.seed,
    this.below,
  });

  final String resourceId;
  final String subjectId;

  /// A [SubjectSeed]; null after go_router refreshed (the first is kept).
  final Object? seed;

  /// Empty in M7.
  final SubjectScopesBelow? below;

  @override
  ConsumerState<SubjectScopesScreen> createState() =>
      _SubjectScopesScreenState();
}

class _SubjectScopesScreenState extends ConsumerState<SubjectScopesScreen> {
  SubjectSeed? _seed;

  SubjectKey get _key =>
      (resourceId: widget.resourceId, subjectId: widget.subjectId);

  @override
  void initState() {
    super.initState();
    _keepSeed();
  }

  @override
  void didUpdateWidget(SubjectScopesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _keepSeed();
  }

  void _keepSeed() {
    if (widget.seed case final SubjectSeed seed when _seed == null) {
      _seed = seed;
    }
  }

  void _retry() {
    for (final provider in [
      resourceScopesProvider(widget.resourceId),
      resourceSubjectsProvider(widget.resourceId),
    ]) {
      if (ref.read(provider).hasError) ref.invalidate(provider);
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(resourceScopesProvider(widget.resourceId));
    ref.invalidate(resourceSubjectsProvider(widget.resourceId));
    try {
      await ref.read(resourceSubjectsProvider(widget.resourceId).future);
    } catch (_) {
      // The notice says it.
    }
  }

  Future<void> _toggle(AccessScope scope, bool on) async {
    final l10n = context.l10n;
    final outcome = await ref
        .read(subjectScopesProvider(_key).notifier)
        .toggle(scope, on: on);
    if (!mounted) return;
    switch (outcome) {
      case ScopeToggled(:final on):
        showUmoToast(context, on ? l10n.permAssigned : l10n.permUnassigned);
      case ScopeToggleFailed(:final error):
        UmoHaptic.error.play();
        showUmoToast(
          context,
          isOfflineError(error)
              ? l10n.formOfflineNotSaved
              : adminErrorText(l10n, error, fallback: l10n.permUpdateFailed),
          error: true,
        );
      case ScopeSettled() || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final seed = _seed;
    final catalog = seed == null ? ref.watch(accessResourcesProvider) : null;
    final resource =
        seed?.resource ??
        (catalog?.value == null
            ? null
            : findAccessResource(catalog!.requireValue, widget.resourceId));
    final scopes = ref.watch(resourceScopesProvider(widget.resourceId));
    final subjects = ref.watch(resourceSubjectsProvider(widget.resourceId));
    final control = ref.watch(subjectScopesProvider(_key));
    final canEdit =
        ref.watch(allowsProvider(AdminGates.permissionsEdit)) == true;

    // The live holder; none once its last scope was turned off.
    final subject = subjects.value
        ?.where((s) => s.subjectId == widget.subjectId)
        .firstOrNull;
    final name = subject?.name ?? seed?.subject.name ?? '';

    final children = <Widget>[];
    final scopeList = scopes.value;
    if (scopeList == null || !subjects.hasValue) {
      final error = scopes.hasError && !scopes.isLoading
          ? scopes.error
          : subjects.hasError && !subjects.isLoading
          ? subjects.error
          : null;
      children.add(
        error != null
            ? ErrorStateView(
                variant: StateCardVariant.list,
                error: error,
                onRetry: _retry,
                errorTitle: l10n.permLoadError,
              )
            : _ScopesSkeleton(label: l10n.listLoadingA11y),
      );
    } else {
      final failed = scopes.hasError || subjects.hasError;
      if (failed && !scopes.isLoading && !subjects.isLoading) {
        final error = scopes.error ?? subjects.error;
        children.add(
          InlineNotice(
            lead: isOfflineError(error)
                ? l10n.listRefreshOfflineLead
                : l10n.listRefreshFailedLead,
            body: l10n.listRefreshStaleBody,
            actionLabel: l10n.tryAgain,
            onAction: _retry,
          ),
        );
      }
      children.add(
        scopeList.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(l10n.permNoScopes, style: UmoType.meta),
              )
            : UmoCard(
                child: DividedRows(
                  children: [
                    for (final scope in scopeList)
                      _ScopeRow(
                        scope: scope,
                        on:
                            control.overrides[scope.id] ??
                            subject?.holds(scope.id) ??
                            false,
                        editable: canEdit,
                        busy: control.busyScopeId == scope.id,
                        waiting: control.busy,
                        onChanged: (on) => _toggle(scope, on),
                      ),
                  ],
                ),
              ),
      );
      if (widget.below case final below? when resource != null) {
        children.add(below(context, resource, scopeList));
      }
    }

    return PushedScaffold(
      title: name,
      subtitle: resource?.name,
      subtitleGap: 4,
      backLabel: l10n.backTo(resource?.name ?? l10n.admPermissions),
      spacing: 14,
      collapsingTitle: true,
      onRefresh: _refresh,
      children: children,
    );
  }
}

/// One scope (.scrow): min 64, padding 12 12 12 16, gap 12; the scope in
/// words 17/22 and its API description 13/18 #52525B, both wrapping; the
/// switch (top-aligned at large text sizes). The whole row toggles and
/// reads as one switch named by the scope. [busy]: its call runs (spinner,
/// not tappable); [waiting]: another's does (switch inactive). Read-only:
/// the role details' glyph, read "On" / "Off".
class _ScopeRow extends StatelessWidget {
  const _ScopeRow({
    required this.scope,
    required this.on,
    required this.editable,
    required this.busy,
    required this.waiting,
    required this.onChanged,
  });

  final AccessScope scope;
  final bool on;
  final bool editable;
  final bool busy;
  final bool waiting;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = scopeWord(l10n, scope.code);
    final description = scope.description;
    final large = umoLargeText(context);

    final texts = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          WholeWordsText(title, style: UmoType.body),
          if (description != null) Text(description, style: UmoType.alertBody),
        ],
      ),
    );

    Widget row(List<Widget> trailing) => ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          crossAxisAlignment: large
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          spacing: 12,
          children: [texts, ...trailing],
        ),
      ),
    );

    if (!editable) {
      return Semantics(
        container: true,
        label: [title, on ? l10n.permOn : l10n.permOff].join(', '),
        hint: description,
        excludeSemantics: true,
        child: row([
          Icon(
            on ? Symbols.check_circle_rounded : Symbols.cancel_rounded,
            fill: 1,
            size: 22,
            color: on ? UmoColors.glyphGreen : UmoColors.chevron,
          ),
        ]),
      );
    }

    final enabled = !waiting;
    void toggle() => onChanged(!on);
    return Semantics(
      toggled: on,
      enabled: enabled,
      label: title,
      hint: description,
      onTap: enabled ? toggle : null,
      excludeSemantics: true,
      child: Pressable(
        onTap: enabled ? toggle : null,
        scale: 1,
        pressedColor: UmoColors.surfacePressed,
        haptic: UmoHaptic.selection,
        button: false,
        child: row([
          if (busy) const UmoSpinner(),
          IgnorePointer(
            child: UmoSwitch(
              value: on,
              // Inactive while another scope's call runs; the busy one keeps
              // its colour.
              onChanged: enabled || busy ? (_) {} : null,
            ),
          ),
        ]),
      ),
    );
  }
}

/// Five scope rows while the scopes and holders load.
class _ScopesSkeleton extends StatelessWidget {
  const _ScopesSkeleton({required this.label});

  final String label;

  static const _widths = [0.30, 0.38, 0.34, 0.42, 0.56];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: UmoCard(
          child: DividedRows(
            children: [
              for (final width in _widths)
                SizedBox(
                  height: 64,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                    child: Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 6,
                            children: [
                              FractionallySizedBox(
                                widthFactor: width,
                                child: const Skeleton(height: 14),
                              ),
                              FractionallySizedBox(
                                widthFactor: width + 0.12,
                                child: const Skeleton(height: 10),
                              ),
                            ],
                          ),
                        ),
                        const Skeleton(width: 51, height: 31, radius: 16),
                      ],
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
