import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_page.dart';

/// State cards fade in over 150 ms when they appear; at once under Reduce
/// Motion. Key it by what it shows so a new card fades in again.
class PurchasesFadeIn extends StatelessWidget {
  const PurchasesFadeIn({super.key, required this.child});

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

/// Page 1 failed with nothing on screen: "No internet connection" with the
/// purchases body for a real connection failure, else "Couldn’t load
/// purchases". Try again asks page 1 again. Both tabs use it.
class PurchasesErrorCard extends StatelessWidget {
  const PurchasesErrorCard({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErrorStateView(
      error: error,
      onRetry: onRetry,
      variant: StateCardVariant.list,
      offlineBody: l10n.purchasesOfflineBody,
      errorTitle: l10n.purchasesErrorTitle,
    );
  }
}

/// A refresh or a query change failed with rows on screen.
class PurchasesRefreshNotice extends StatelessWidget {
  const PurchasesRefreshNotice({
    super.key,
    required this.offline,
    required this.onRetry,
    this.body,
  });

  final bool offline;
  final VoidCallback onRetry;

  /// Defaults to "This list may be out of date."
  final String? body;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InlineNotice(
      lead: offline ? l10n.listRefreshOfflineLead : l10n.listRefreshFailedLead,
      body: body ?? l10n.listRefreshStaleBody,
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
    );
  }
}

/// The Purchases tab's empty card (Canvas 4: shopping_cart 44 #A1A1AA, card
/// padding 32 24): a search first ("No purchases match “x”" + Clear
/// search), then filters ("No purchases here" + Clear filters), else the
/// plain card.
class PurchasesEmptyCard extends StatelessWidget {
  const PurchasesEmptyCard({
    super.key,
    required this.search,
    required this.filtered,
    required this.onClearSearch,
    required this.onClearFilters,
  });

  final String search;
  final bool filtered;
  final VoidCallback onClearSearch;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (search.isNotEmpty) {
      return StateCard(
        variant: StateCardVariant.list,
        liveRegion: true,
        icon: Symbols.search_off_rounded,
        title: l10n.purchasesNoMatch(search),
        actionLabel: l10n.clearSearch,
        onAction: onClearSearch,
      );
    }
    return StateCard(
      variant: StateCardVariant.list,
      liveRegion: true,
      icon: Symbols.shopping_cart_rounded,
      title: l10n.purchasesEmptyTitle,
      body: l10n.purchasesEmptyBody,
      actionLabel: filtered ? l10n.clearFilters : null,
      onAction: filtered ? onClearFilters : null,
    );
  }
}

/// The Pending tab's empty card (phone_iphone): a search first ("No pending
/// purchases match “x”" + Clear search); "No pending purchases" with
/// "Purchases recorded in the bar app appear here." when the global count is
/// 0 or the period is already Any day (the portal); otherwise a narrower
/// "Received between" hides them: "Nothing received in this period" with
/// Show any day (owner, 2/12).
class PendingEmptyCard extends StatelessWidget {
  const PendingEmptyCard({
    super.key,
    required this.search,
    required this.noneAtAll,
    required this.onClearSearch,
    this.onShowAnyDay,
  });

  final String search;

  /// The global pending count is 0.
  final bool noneAtAll;
  final VoidCallback onClearSearch;

  /// Null when the period is already Any day.
  final VoidCallback? onShowAnyDay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (search.isNotEmpty) {
      return StateCard(
        variant: StateCardVariant.list,
        liveRegion: true,
        icon: Symbols.search_off_rounded,
        title: l10n.pendingNoMatch(search),
        actionLabel: l10n.clearSearch,
        onAction: onClearSearch,
      );
    }
    final widen = onShowAnyDay;
    if (noneAtAll || widen == null) {
      return StateCard(
        variant: StateCardVariant.list,
        liveRegion: true,
        icon: Symbols.phone_iphone_rounded,
        title: l10n.pendingEmptyTitle,
        body: l10n.pendingEmptyBody,
      );
    }
    return StateCard(
      variant: StateCardVariant.list,
      liveRegion: true,
      icon: Symbols.phone_iphone_rounded,
      title: l10n.pendingPeriodEmptyTitle,
      actionLabel: l10n.pendingShowAnyDay,
      onAction: widen,
    );
  }
}

/// The purchase details without a purchase to draw (first load without a
/// seed, a failed load, 404): the page, the back button where
/// PushedScaffold puts it, and [child] where the title block starts.
class PurchaseStateScaffold extends StatelessWidget {
  const PurchaseStateScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: UmoColors.page,
        body: UmoPage(
          child: Stack(
            children: [
              ListView(
                padding: EdgeInsets.fromLTRB(
                  UmoSpace.gutter,
                  top + 60,
                  UmoSpace.gutter,
                  124,
                ),
                children: [child],
              ),
              Positioned(
                left: 14,
                top: top,
                height: 56,
                child: Center(
                  child: UmoBackButton(
                    label: context.l10n.purchaseBackToPurchases,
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

/// 404: "This purchase is no longer available." with Back.
class PurchaseGoneCard extends StatelessWidget {
  const PurchaseGoneCard({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StateCard(
      variant: StateCardVariant.compact,
      liveRegion: true,
      icon: Symbols.shopping_cart_rounded,
      title: l10n.purchaseNotFound,
      actionLabel: l10n.back,
      onAction: onBack,
    );
  }
}

/// The details' shape while they load without a row: the number and its
/// line, the Total card, the Details and Items cards. One status node,
/// "Loading purchase".
class PurchaseSkeleton extends StatelessWidget {
  const PurchaseSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: context.l10n.purchaseLoadingA11y,
      excludeSemantics: true,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UmoSpace.pushedBlock,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                _Bar(lineHeight: 41, width: 150, height: 30, radius: 8),
                _Bar(lineHeight: 20, width: 190, height: 14),
              ],
            ),
          ),
          UmoCard(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                _Bar(lineHeight: 20, width: 44, height: 14),
                _Bar(lineHeight: 41, width: 170, height: 30, radius: 8),
              ],
            ),
          ),
          _SkeletonSection(rows: 5, lines: false),
          _SkeletonSection(rows: 3, lines: true),
        ],
      ),
    );
  }
}

class _SkeletonSection extends StatelessWidget {
  const _SkeletonSection({required this.rows, required this.lines});

  final int rows;
  final bool lines;

  static const _widths = [96.0, 72.0, 112.0, 84.0];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: _Bar(lineHeight: 22, width: 72, height: 12),
        ),
        UmoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: UmoColors.hairline,
                  ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: lines ? 12 : 13,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          _Bar(
                            lineHeight: 22,
                            width: _widths[i % 4] + (lines ? 30 : 0),
                            height: 14,
                          ),
                          if (lines)
                            const _Bar(lineHeight: 18, width: 92, height: 12),
                        ],
                      ),
                      _Bar(
                        lineHeight: 22,
                        width: _widths[(i + 2) % 4],
                        height: 14,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.lineHeight,
    required this.width,
    required this.height,
    this.radius = 6,
  });

  final double lineHeight;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: lineHeight,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        child: Skeleton(width: width, height: height, radius: radius),
      ),
    );
  }
}
