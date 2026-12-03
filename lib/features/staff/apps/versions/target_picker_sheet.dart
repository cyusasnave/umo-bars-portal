import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/staff/apps/application/apps_providers.dart';
import 'package:umo_bars_portal/features/staff/apps/versions/versions_controller.dart';

/// The Device or User picker (Canvas 8 AppVersions "who"): a white sheet
/// titled [title], the search on #F4F4F5 ("Search devices"), then the
/// targets of [scope] 50 a page from the server (searched there), each a
/// radio row (name over its sub line, the blue check on [selectedId]).
/// Resolves to the picked target; null when closed.
Future<ScopeTarget?> showTargetPickerSheet(
  BuildContext context, {
  required String scope,
  required String title,
  String? selectedId,
}) => showUmoSheet<ScopeTarget>(
  context,
  title: title,
  builder: (context, controller) => _TargetPicker(
    scope: scope,
    selectedId: selectedId,
    controller: controller,
  ),
);

class _TargetPicker extends ConsumerStatefulWidget {
  const _TargetPicker({
    required this.scope,
    required this.selectedId,
    required this.controller,
  });

  final String scope;
  final String? selectedId;
  final ScrollController controller;

  @override
  ConsumerState<_TargetPicker> createState() => _TargetPickerState();
}

class _TargetPickerState extends ConsumerState<_TargetPicker> {
  List<ScopeTarget>? _requestedFor;

  bool get _user => widget.scope == VersionScope.user;

  void _maybeLoad(PagedState<ScopeTarget, String> state, int index) {
    final page = state.page;
    if (page == null ||
        state.dimmed ||
        !page.hasMore ||
        page.loadingMore ||
        page.loadMoreError != null ||
        index < page.items.length - 5 ||
        identical(_requestedFor, page.items)) {
      return;
    }
    _requestedFor = page.items;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          ref.read(staffScopeTargetsProvider(widget.scope).notifier).loadMore(),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = staffScopeTargetsProvider(widget.scope);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    final search = Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        4 - UmoSearchField.hitSlop,
        16,
        10 - UmoSearchField.hitSlop,
      ),
      child: UmoSearchField(
        placeholder: _user
            ? l10n.staffVersionSearchUsers
            : l10n.staffVersionSearchDevices,
        tone: UmoSearchFieldTone.sheet,
        onQuery: notifier.search,
      ),
    );

    Widget message(Widget child) => SingleChildScrollView(
      controller: widget.controller,
      padding: EdgeInsets.fromLTRB(16, 24, 16, umoSheetBottomMargin(context)),
      child: child,
    );

    final Widget content;
    if (state.showError) {
      content = message(
        InlineRetry(
          message: _user
              ? l10n.staffVersionUsersError
              : l10n.staffVersionDevicesError,
          retryLabel: l10n.tryAgain,
          onRetry: () => unawaited(notifier.refresh()),
          center: true,
        ),
      );
    } else if (state.showSkeleton) {
      content = message(
        Semantics(
          label: _user
              ? l10n.staffVersionUsersLoadingA11y
              : l10n.staffVersionDevicesLoadingA11y,
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 26,
              children: [
                for (var i = 0; i < 4; i++)
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Skeleton(width: 180, height: 14),
                      Skeleton(width: 120, height: 12),
                    ],
                  ),
              ],
            ),
          ),
        ),
      );
    } else if (state.items.isEmpty) {
      final query = state.query;
      content = message(
        Opacity(
          opacity: state.dimmed ? 0.7 : 1,
          child: StateCard(
            variant: StateCardVariant.list,
            bare: true,
            liveRegion: true,
            icon: query.isEmpty
                ? (_user
                      ? Symbols.person_rounded
                      : Symbols.tablet_android_rounded)
                : Symbols.search_off_rounded,
            title: query.isEmpty
                ? (_user
                      ? l10n.staffVersionNoUsers
                      : l10n.staffVersionNoDevices)
                : (_user
                      ? l10n.staffVersionUsersNoMatch(query)
                      : l10n.staffVersionDevicesNoMatch(query)),
          ),
        ),
      );
    } else {
      final page = state.page!;
      final items = page.items;
      final footer = page.loadMoreError != null
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: InlineRetry(
                message: l10n.listLoadMoreFailed,
                retryLabel: l10n.retry,
                onRetry: () => unawaited(notifier.retryMore()),
                center: true,
              ),
            )
          : page.loadingMore
          ? const LoadingMoreRow()
          : null;
      content = Semantics(
        role: SemanticsRole.radioGroup,
        label: widget.scope == VersionScope.user
            ? l10n.staffVersionUser
            : l10n.staffVersionDevice,
        explicitChildNodes: true,
        child: Opacity(
          opacity: state.dimmed ? 0.7 : 1,
          child: ListView.builder(
            controller: widget.controller,
            shrinkWrap: true,
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              umoSheetBottomMargin(context),
            ),
            itemCount: items.length + (footer == null ? 0 : 1),
            itemBuilder: (context, i) {
              if (i >= items.length) return footer!;
              _maybeLoad(state, i);
              final target = items[i];
              final row = _TargetRow(
                target: target,
                selected: target.id == widget.selectedId,
                onTap: () => Navigator.of(context).pop(target),
              );
              if (i == 0) return row;
              return DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: UmoColors.hairline)),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: row,
                ),
              );
            },
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        search,
        Flexible(child: content),
      ],
    );
  }
}

/// A picker row (".row" with padding-left 4): the name 17/22 over the sub
/// 13/18 #52525B, the 22 pt blue check when chosen. A radio.
class _TargetRow extends StatelessWidget {
  const _TargetRow({
    required this.target,
    required this.selected,
    required this.onTap,
  });

  final ScopeTarget target;
  final bool selected;
  final VoidCallback onTap;

  static final _subStyle = UmoType.hint.copyWith(
    fontSize: 13,
    height: 18 / 13,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  @override
  Widget build(BuildContext context) {
    final sub = target.sub;
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      haptic: UmoHaptic.selection,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      semanticLabel: sub == null ? target.name : '${target.name}, $sub',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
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
                    Text(target.name, style: UmoType.body),
                    if (sub != null) Text(sub, style: _subStyle),
                  ],
                ),
              ),
              if (selected)
                const Icon(
                  Symbols.check_rounded,
                  size: 22,
                  color: UmoColors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
