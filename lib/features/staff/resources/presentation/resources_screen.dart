import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/features/staff/resources/application/resources_providers.dart';
import 'package:umo_bars_portal/features/staff/resources/presentation/resource_form_sheet.dart';
import 'package:umo_bars_portal/features/staff/resources/presentation/resource_period.dart';
import 'package:umo_bars_portal/features/staff/resources/presentation/resource_sheet.dart';
import 'package:umo_bars_portal/features/staff/resources/presentation/resource_tree.dart';
import 'package:umo_bars_portal/features/staff/shared/data/access_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_dates.dart';

/// The Resources tab root (Routes.staffResources, Canvas 8 Resources).
///
/// - Bar: the Umo mark, "Resources", and + New resource with CREATE.
/// - The Date added period (All time by default), the search (300 ms), then
///   the tree card and "12 resources" under it. The tree is the whole
///   catalogue in one call; a search or period shows what the server
///   returns, flattened as it returns it, with every parent that has
///   children open.
/// - A row opens the details sheet; Switch policy type and Permission types
///   are pushed from it. After any write the tree, the viewer's menu tree
///   and route scopes reload.
class ResourcesScreen extends ConsumerStatefulWidget {
  const ResourcesScreen({super.key});

  @override
  ConsumerState<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends ConsumerState<ResourcesScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(resourcesSearchProvider),
  );

  /// Top-level rows opened by hand (closed by default).
  final _expanded = <String>{};

  /// While a search shows: the rows open for it (every parent it returned
  /// with children, then as toggled), and the search they were set for.
  Set<String>? _searchExpanded;
  String? _searchFor;

  /// Deleted rows closing until the tree has loaded again.
  final _leaving = <String>{};
  bool _inFlow = false;

  /// A pushed screen is starting: taps wait for the next frame.
  bool _pushing = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Set<String> get _open => _searchExpanded ?? _expanded;

  Future<void> _flow(Future<void> Function() run) async {
    if (_inFlow || _pushing) return;
    _inFlow = true;
    try {
      await run();
    } finally {
      _inFlow = false;
    }
  }

  Future<void> _refresh() async {
    try {
      ref
        ..invalidate(resourceTreeProvider)
        ..invalidate(staffResourceIndexProvider);
      await ref.read(resourceTreeProvider.future);
    } catch (_) {
      // The error shows in place of (or above) the tree.
    }
  }

  void _toggle(ResourceNode root) => setState(() {
    final open = _open;
    if (!open.remove(root.id)) open.add(root.id);
  });

  void _clearAll() {
    _search.clear();
    ref.read(resourcesSearchProvider.notifier).set('');
    resetResourcesPeriod(ref);
    FocusScope.of(context).unfocus();
  }

  Future<void> _pickPeriod() =>
      _flow(() async => pickResourcesPeriod(context, ref));

  Future<void> _new() => _flow(() async {
    final saved = await showResourceFormSheet(
      context,
      mode: ResourceFormMode.create,
    );
    if (saved != null && mounted) {
      showUmoToast(context, context.l10n.staffResourceAddedToast);
    }
  });

  Future<void> _openNode(
    ResourceNode node,
    ResourceIndex index, {
    required bool filtered,
  }) => _flow(() async {
    final end = await runResourceFlow(
      context,
      ref,
      node: node,
      index: index,
      filtered: filtered,
    );
    if (!mounted) return;
    switch (end) {
      case null:
        break;
      case ResourceChildAdded(:final parentId):
        final top = index.topOf(parentId)?.id ?? parentId;
        setState(() {
          _expanded.add(top);
          _searchExpanded?.add(top);
        });
      case ResourceDeleted(:final id):
        await _leave(id);
      // Pushes aren't awaited: a tab reselect or a redirect drops the
      // pushed screen without completing its future.
      case ResourceOpenPolicy(:final node):
        _holdTaps();
        unawaited(
          context
              .push<bool>(Routes.staffResourcePolicyType(node.id), extra: node)
              .then((switched) {
                if (switched == true && mounted) {
                  showUmoToast(
                    context,
                    context.l10n.staffResourcePolicySwitchedToast,
                  );
                }
              }),
        );
      case ResourceOpenPermissionTypes(:final node):
        _holdTaps();
        unawaited(
          context.push<void>(
            Routes.staffResourcePermissionTypes(node.id),
            extra: node.name,
          ),
        );
    }
  });

  void _holdTaps() {
    _pushing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _pushing = false);
  }

  /// The deleted row (with what is under it) closes in 250 ms, then the
  /// tree reloads: its children come back at the top level.
  Future<void> _leave(String id) async {
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _leaving.add(id));
    if (!UmoMotion.reduced(context)) {
      await Future<void>.delayed(UmoMotion.close);
    }
    resourcesChanged(container);
  }

  /// Opens every parent a new search returned with children.
  void _followSearch(AsyncValue<List<ResourceNode>> tree, String search) {
    if (search.isEmpty) {
      _searchExpanded = null;
      _searchFor = null;
      return;
    }
    final roots = tree.value;
    if (_searchFor == search || roots == null || tree.isLoading) return;
    _searchFor = search;
    _searchExpanded = {
      for (final root in roots)
        if (root.children.isNotEmpty) root.id,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.listen(resourceTreeProvider, (_, next) {
      if (next.hasValue && !next.isLoading && _leaving.isNotEmpty) {
        setState(_leaving.clear);
      }
    });
    final tree = ref.watch(resourceTreeProvider);
    final search = ref.watch(resourcesSearchProvider);
    final period = ref.watch(
      staffPeriodProvider(StaffPeriods.resourcesDateAdded),
    );
    _followSearch(tree, search);
    final canCreate =
        ref.watch(allowsProvider(StaffGates.resourceCreate)) == true;
    // Keeps the details sheet's Delete answering while scopes reload.
    ref.watch(allowsProvider(StaffGates.resourceDelete));
    final filtered = search.isNotEmpty || !period.isOpenEnded;
    // Fetched ahead, so a row opens without waiting for the whole tree.
    if (filtered) ref.watch(staffResourceIndexProvider);

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ResourcesPeriodButton(onTap: () => unawaited(_pickPeriod())),
        ),
        // Board: the period row's −6 margin, then 14 to the search; less
        // the 2 pt both 48 pt boxes reach past their drawings.
        const SizedBox(height: 4),
        UmoSearchField(
          controller: _search,
          placeholder: l10n.staffResourcesSearch,
          onQuery: ref.read(resourcesSearchProvider.notifier).set,
        ),
        const SizedBox(height: 12),
      ],
    );

    final body = AsyncBody<List<ResourceNode>>(
      value: tree,
      onRetry: () => ref.invalidate(resourceTreeProvider),
      loading: ListSkeleton(
        label: l10n.staffResourcesLoadingA11y,
        rows: 6,
        trailing: false,
      ),
      error: (error, retry) => ErrorStateView(
        error: error,
        onRetry: retry,
        errorTitle: l10n.staffResourcesErrorTitle,
        errorBody: l10n.staffResourcesErrorBody,
      ),
      data: (roots) {
        if (roots.isEmpty) {
          return ResourcesEmptyCard(
            icon: filtered ? Symbols.search_off_rounded : Symbols.tune_rounded,
            title: search.isNotEmpty
                ? l10n.listNoResults(search)
                : filtered
                ? l10n.staffResourcesNoneInPeriod
                : l10n.staffResourcesEmptyTitle,
            onClear: filtered ? _clearAll : null,
          );
        }
        final index = ResourceIndex(roots);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            ResourceTreeCard(
              roots: roots,
              isOpen: (root) => _open.contains(root.id),
              onToggle: _toggle,
              onOpen: (node) =>
                  unawaited(_openNode(node, index, filtered: filtered)),
              leaving: _leaving,
            ),
            ResourceCountLine(count: index.count),
          ],
        );
      },
    );

    return TabRootScaffold.slivers(
      title: l10n.tabResources,
      // The period button's 48 pt box starts 2 pt above its drawing (the
      // board's 124 pt top with the row's −2 margin).
      contentTop: 66,
      onRefresh: _refresh,
      trailing: [
        if (canCreate)
          UmoCircleButton(
            icon: Symbols.add_rounded,
            label: l10n.staffResourcesNew,
            onTap: () => unawaited(_new()),
          ),
      ],
      header: [SliverToBoxAdapter(child: header)],
      body: [SliverToBoxAdapter(child: body)],
    );
  }
}
