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
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/application/categories.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/presentation/category_sheet.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

/// The chevron's label: Products, or the product form underneath.
String productSetupBackLabel(BuildContext context, {required bool tabBar}) {
  final l10n = context.l10n;
  if (tabBar) return l10n.productBackToProducts;
  final path = GoRouterState.of(context).uri.path;
  return l10n.backTo(
    path.contains('/edit/')
        ? l10n.productFormEditTitle
        : l10n.productFormNewTitle,
  );
}

/// Categories (Canvas 4): a drill-down from Products' Product setup (tab bar
/// kept), or over the product form on the root navigator ([tabBar] false).
/// Every category with its type, searched on the phone as you type; "+"
/// (CREATE) adds one and a row (UPDATE or DELETE) opens its sheet.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key, this.tabBar = true});

  /// False when opened over the product form.
  final bool tabBar;

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  final _search = TextEditingController();
  String _query = '';
  bool _inFlow = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(InventoryCategory? category) async {
    if (_inFlow) return;
    final categories = ref.read(inventoryCategoriesProvider).value;
    if (categories == null) return;
    _inFlow = true;
    try {
      final result = await runCategoryFlow(
        context,
        ref: ref,
        categories: categories,
        category: category,
        canSave: category == null
            ? true
            : ref.read(allowsProvider(InventoryGates.categoryUpdate)) == true,
        canDelete:
            ref.read(allowsProvider(InventoryGates.categoryDelete)) == true,
        onSeeProducts: widget.tabBar ? _seeProducts : null,
      );
      if (result == null || !mounted) return;
      final l10n = context.l10n;
      showUmoToast(context, switch (result.change) {
        CategoryChange.added => l10n.categoryAddedToast(result.name),
        CategoryChange.updated => l10n.categoryUpdatedToast,
        CategoryChange.deleted => l10n.deletedNameToast(result.name),
      }, aboveTabBar: widget.tabBar);
    } finally {
      _inFlow = false;
    }
  }

  void _seeProducts(String categoryName) {
    if (!mounted) return;
    context.go(
      Uri(
        path: Routes.products,
        queryParameters: {'category': categoryName},
      ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(inventoryCategoriesProvider);
    final canCreate =
        ref.watch(allowsProvider(InventoryGates.categoryCreate)) == true;
    final canOpen =
        ref.watch(allowsProvider(InventoryGates.categoryUpdate)) == true ||
        ref.watch(allowsProvider(InventoryGates.categoryDelete)) == true;

    return PushedScaffold(
      title: l10n.categoriesTitle,
      subtitle: l10n.categoriesSubtitle,
      subtitleGap: 4,
      tabBar: widget.tabBar,
      backLabel: productSetupBackLabel(context, tabBar: widget.tabBar),
      // The search box has 2 pt of slop above and below: 14 pt drawn gaps.
      spacing: 14 - UmoSearchField.hitSlop,
      onRefresh: () => ref.refresh(inventoryCategoriesProvider.future),
      actions: [
        if (canCreate && async.hasValue)
          UmoCircleButton.compact(
            icon: Symbols.add_rounded,
            label: l10n.categoryAdd,
            onTap: () => unawaited(_open(null)),
          ),
      ],
      children: [
        UmoSearchField(
          placeholder: l10n.categoriesSearch,
          controller: _search,
          debounce: Duration.zero,
          onQuery: (query) => setState(() => _query = query),
        ),
        ..._body(async, canOpen: canOpen),
      ],
    );
  }

  List<Widget> _body(
    AsyncValue<List<InventoryCategory>> async, {
    required bool canOpen,
  }) {
    final l10n = context.l10n;
    final categories = async.value;
    if (categories == null) {
      if (async.hasError && !async.isLoading) {
        return [
          ErrorStateView(
            error: async.error!,
            onRetry: () => ref.invalidate(inventoryCategoriesProvider),
            offlineBody: l10n.categoriesOfflineBody,
            errorTitle: l10n.categoriesErrorTitle,
          ),
        ];
      }
      return [ListSkeleton(label: l10n.listLoadingA11y, trailing: true)];
    }

    final shown = filterCategories(categories, _query);
    final query = _query.trim();
    return [
      if (async.hasError && !async.isLoading)
        InlineNotice(
          lead: isOfflineError(async.error)
              ? l10n.listRefreshOfflineLead
              : l10n.listRefreshFailedLead,
          body: l10n.listRefreshStaleBody,
          actionLabel: l10n.tryAgain,
          onAction: () => ref.invalidate(inventoryCategoriesProvider),
        ),
      if (shown.isEmpty)
        StateCard(
          variant: StateCardVariant.list,
          liveRegion: query.isNotEmpty,
          icon: Symbols.category_rounded,
          title: query.isEmpty
              ? l10n.categoriesEmptyTitle
              : l10n.categoriesNoMatch(query),
          body: query.isEmpty ? l10n.categoriesEmptyBody : l10n.tryAnotherName,
        )
      else
        _FadeIn(
          child: UmoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < shown.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: UmoColors.hairline,
                    ),
                  _CategoryRow(
                    key: ValueKey(shown[i].id),
                    category: shown[i],
                    onTap: canOpen ? () => unawaited(_open(shown[i])) : null,
                  ),
                ],
              ],
            ),
          ),
        ),
    ];
  }
}

/// ".orow": the 36 pt type tile, the name (wraps) over the type's title,
/// the type chip and, when it opens the sheet, the chevron.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({super.key, required this.category, this.onTap});

  final InventoryCategory category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = categoryTypeOf(category);
    final label = type.label(l10n);
    final title = type.title(l10n);
    // At the largest sizes the chip moves under the title, so the name
    // keeps the width.
    final large = umoLargeText(context);
    final chip = StatusChip(label: label, tone: type.chipTone);
    final row = Padding(
      padding: EdgeInsets.fromLTRB(16, 12, onTap == null ? 16 : 10, 12),
      child: Row(
        spacing: 10,
        children: [
          RowIcon.tile(type.icon),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(category.name, style: UmoType.bodyStrong),
                Text(title, style: UmoType.meta),
                if (large) chip,
              ],
            ),
          ),
          if (!large) chip,
          if (onTap != null) const UmoChevron(),
        ],
      ),
    );
    final semantics = l10n.categoryRowA11y(category.name, label, title);
    if (onTap == null) {
      return Semantics(
        container: true,
        label: semantics,
        excludeSemantics: true,
        child: row,
      );
    }
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: semantics,
      excludeSemantics: true,
      child: row,
    );
  }
}

class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (UmoMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: UmoMotion.select,
      curve: UmoMotion.ease,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: child,
    );
  }
}
