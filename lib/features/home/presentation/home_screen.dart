import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/home/application/home_controller.dart';
import 'package:umo_bars_portal/features/home/application/home_period.dart';
import 'package:umo_bars_portal/features/home/application/open_tabs.dart';
import 'package:umo_bars_portal/features/home/application/out_of_stock.dart';
import 'package:umo_bars_portal/features/home/presentation/sheets/out_of_stock_sheet.dart';
import 'package:umo_bars_portal/features/home/presentation/widgets/business_switcher.dart';
import 'package:umo_bars_portal/features/home/presentation/widgets/greeting_block.dart';
import 'package:umo_bars_portal/features/home/presentation/widgets/home_skeleton.dart';
import 'package:umo_bars_portal/features/home/presentation/widgets/home_states.dart';
import 'package:umo_bars_portal/features/home/presentation/widgets/payment_methods_card.dart';
import 'package:umo_bars_portal/features/home/presentation/widgets/sales_card.dart';
import 'package:umo_bars_portal/features/home/presentation/widgets/servers_card.dart';

/// The switch result already toasted. Kept outside the screen so a Home
/// rebuilt after Unlock doesn't toast the same switch again.
BusinessSwitchState? _announcedSwitch;

/// The Home tab root (Routes.home): greeting and business, quick actions,
/// the period, then the daily report's sales card, payment methods and
/// servers, with their loading, error, empty and refresh states. Pull to
/// refresh works in every state.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _announceSwitch());
  }

  /// "Now showing {business}" once the new business's figures are on
  /// screen; an error toast when the switch didn't happen.
  void _announceSwitch() {
    if (!mounted) return;
    final result = ref.read(businessSwitchProvider);
    if (identical(result, _announcedSwitch)) return;
    final l10n = context.l10n;
    switch (result) {
      case BusinessSwitchDone(:final business):
        final home = ref.read(homeControllerProvider);
        if (home.report == null || home.businessId != business.id) return;
        _announcedSwitch = result;
        showUmoToast(context, l10n.switchBusinessToast(business.name));
      case BusinessSwitchFailed(:final target, :final failure):
        _announcedSwitch = result;
        final current =
            ref.read(sessionControllerProvider).config?.activeBusiness?.name ??
            '';
        showUmoToast(
          context,
          result.unavailable
              ? l10n.switchBusinessUnavailable(target.name)
              : failure is NetworkFailure
              ? l10n.switchBusinessOffline(current)
              : l10n.switchBusinessFailed(target.name),
          error: true,
        );
      default:
        return;
    }
  }

  Future<void> _pickPeriod() async {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    final picked = await showDatePickerSheet(
      context,
      current: ref.read(homePeriodProvider),
      today: today,
    );
    if (!mounted || picked == null) return;
    ref.read(homeControllerProvider.notifier).selectPeriod(picked);
  }

  Future<void> _refresh() =>
      ref.read(homeControllerProvider.notifier).refresh();

  @override
  Widget build(BuildContext context) {
    ref.listen(businessSwitchProvider, (_, _) => _announceSwitch());
    ref.listen(homeControllerProvider, (_, _) => _announceSwitch());

    final l10n = context.l10n;
    final home = ref.watch(homeControllerProvider);
    final switchState = ref.watch(businessSwitchProvider);
    final currency = ref.watch(currencyCodeProvider);
    final actions = _quickActions(context);

    final outOfSync = switchState is BusinessSwitchOutOfSync;
    final showPeriod = !outOfSync && !home.showError;
    // The board's 28 pt under the quick actions (20 under the switcher's
    // extra tap area when there are none); the period button's 48 pt box
    // starts 10 pt higher than that and ends 2 pt before the card.
    final sectionsGap = actions.isEmpty ? 20.0 : 28.0;

    final Widget body;
    if (switchState is BusinessSwitchOutOfSync) {
      body = FadeInRise(
        key: const ValueKey('out-of-sync'),
        child: HomeErrorCard(
          offline: switchState.failure is NetworkFailure,
          onRetry: () => ref.read(businessSwitchProvider.notifier).retry(),
        ),
      );
    } else if (home.showSkeleton) {
      body = const HomeSkeleton(key: ValueKey('skeleton'));
    } else if (home.showError) {
      body = FadeInRise(
        key: const ValueKey('error'),
        child: HomeErrorCard(
          offline: home.offline,
          onRetry: () => unawaited(_refresh()),
        ),
      );
    } else {
      body = KeyedSubtree(
        key: ValueKey('figures-${home.businessId}'),
        child: _Figures(
          home: home,
          currency: currency,
          onRetry: () => unawaited(_refresh()),
        ),
      );
    }

    return TabRootScaffold(
      title: l10n.tabHome,
      onRefresh: _refresh,
      trailing: [
        const _StockButton(),
        UmoCircleButton(
          icon: Symbols.settings_rounded,
          label: l10n.settings,
          onTap: () => context.push(Routes.settings),
        ),
      ],
      children: [
        const Column(
          spacing: 2,
          children: [GreetingBlock(), BusinessSwitcher()],
        ),
        if (actions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(
              top: 16 - BusinessSwitcher.hitExtension,
            ),
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label: l10n.homeQuickActionsA11y,
              child: QuickActionsRow(actions: actions),
            ),
          ),
        if (showPeriod) ...[
          SizedBox(height: sectionsGap - 10),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: PeriodButton(period: home.selected, onTap: _pickPeriod),
          ),
          const SizedBox(height: 2),
        ] else
          SizedBox(height: sectionsGap),
        body,
      ],
    );
  }

  /// Each action follows its portal scope; hidden (never dimmed) without it
  /// or while it is checked.
  List<QuickAction> _quickActions(BuildContext context) {
    final l10n = context.l10n;
    bool allows(HomeGate gate) => ref.watch(homeAllowsProvider(gate)) == true;
    final openTabs = ref.watch(openTabsBadgeProvider);
    return [
      if (allows(HomeGates.orders))
        QuickAction(
          icon: Symbols.local_bar_rounded,
          first: l10n.homeQuickOpenTabsFirst,
          second: l10n.homeQuickOpenTabsSecond,
          count: openTabs,
          semanticLabel: openTabs == null
              ? l10n.homeQuickOpenTabsA11y
              : l10n.homeQuickOpenTabsCountA11y(openTabs),
          onTap: () => context.go(Routes.orders),
        ),
      if (ref.watch(allowsCreateProvider(HomeGates.purchase)) == true)
        QuickAction(
          icon: Symbols.shopping_cart_rounded,
          first: l10n.homeQuickNewPurchaseFirst,
          second: l10n.homeQuickNewPurchaseSecond,
          adds: true,
          semanticLabel: l10n.homeQuickNewPurchaseA11y,
          onTap: () => context.push(Routes.purchaseNew),
        ),
      if (ref.watch(allowsCreateProvider(HomeGates.paymentMade)) == true)
        QuickAction(
          icon: Symbols.call_made_rounded,
          first: l10n.homeQuickPaymentMadeFirst,
          second: l10n.homeQuickPaymentMadeSecond,
          adds: true,
          semanticLabel: l10n.homeQuickPaymentMadeA11y,
          onTap: () => context.push(Routes.paymentMadeNew),
        ),
      if (allows(HomeGates.clientLoans))
        QuickAction(
          icon: Symbols.handshake_rounded,
          first: l10n.homeQuickClientLoansFirst,
          second: l10n.homeQuickClientLoansSecond,
          semanticLabel: l10n.homeQuickClientLoansA11y,
          onTap: () => context.go(Routes.clientLoans),
        ),
    ];
  }
}

/// The figures on screen: an inline notice when the last refresh failed,
/// then the sales card and either the empty card or Payment methods and
/// Servers, dimmed to 70% while newer figures load. Blocks fade in one after
/// another when they first appear.
class _Figures extends StatelessWidget {
  const _Figures({
    required this.home,
    required this.currency,
    required this.onRetry,
  });

  final HomeState home;
  final String currency;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final report = home.report!;
    final period = home.period ?? home.selected!;
    final refreshError = home.refreshError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (refreshError != null) ...[
          FadeInRise(
            child: HomeRefreshNotice(
              offline: isOfflineError(refreshError),
              onRetry: onRetry,
            ),
          ),
          const SizedBox(height: 16),
        ],
        DimWhileLoading(
          loading: home.dimmed,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 32,
            children: [
              FadeInRise(
                key: const ValueKey('sales'),
                child: SalesCard(
                  report: report,
                  period: period,
                  currency: currency,
                ),
              ),
              if (report.isEmpty)
                FadeInRise(
                  key: const ValueKey('empty'),
                  index: 1,
                  child: HomeEmptyCard(
                    today: period.preset == PeriodPreset.today,
                  ),
                )
              else ...[
                FadeInRise(
                  key: const ValueKey('payment-methods'),
                  index: 1,
                  child: PaymentMethodsSection(
                    report: report,
                    period: period,
                    currency: currency,
                  ),
                ),
                FadeInRise(
                  key: const ValueKey('servers'),
                  index: 2,
                  child: ServersSection(report: report, currency: currency),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The out-of-stock button: shown with CREATE on /inventory/purchases and a
/// count above 0 (or with no badge when the count failed). Comes and goes
/// with a 150 ms fade; the badge pops when the count changes.
class _StockButton extends ConsumerWidget {
  const _StockButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bell = ref.watch(outOfStockBellProvider);
    final count = bell.count;
    return AnimatedSwitcher(
      duration: UmoMotion.reduced(context) ? Duration.zero : UmoMotion.select,
      switchInCurve: UmoMotion.ease,
      switchOutCurve: UmoMotion.easeIn,
      child: bell.visible
          ? UmoCircleButton(
              key: const ValueKey('stock'),
              icon: Symbols.remove_shopping_cart_rounded,
              label: count == null
                  ? l10n.homeOutOfStockTitle
                  : l10n.homeOutOfStockButtonA11y(count),
              count: count,
              onTap: () => showOutOfStockSheet(context),
            )
          : const SizedBox.shrink(key: ValueKey('none')),
    );
  }
}
