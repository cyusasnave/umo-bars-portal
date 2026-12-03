import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/staff/home/application/staff_home_controller.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/attention_rows.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/figures_card.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/latest_payments.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/new_customers.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/staff_home_skeleton.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/status_rows.dart';

/// The staff Home tab root (Routes.staffHome): the Settings gear, then the
/// figures, Needs attention, Subscriptions by status, New customers and
/// Latest payments (Canvas 8 Main). Owner decision 2 leaves out the period
/// button: every number is current or all-time. Pull to refresh works in
/// every state.
class StaffHomeScreen extends ConsumerWidget {
  const StaffHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final home = ref.watch(staffHomeControllerProvider);
    final controller = ref.read(staffHomeControllerProvider.notifier);
    void retry() => unawaited(controller.refresh());

    final Widget body;
    if (home.showSkeleton) {
      final superAdmin = ref.watch(
        sessionControllerProvider.select(
          (s) => s.config?.superAdministrator ?? false,
        ),
      );
      body = StaffHomeSkeleton(
        key: const ValueKey('skeleton'),
        tiles: superAdmin ? 4 : 3,
      );
    } else if (home.showError) {
      body = FadeInRise(
        key: const ValueKey('error'),
        child: home.offline
            ? ErrorStateView(error: home.error!, onRetry: retry)
            : _FiguresErrorCard(onRetry: retry),
      );
    } else {
      body = _Body(home: home, onRetry: retry);
    }

    return TabRootScaffold.slivers(
      title: l10n.tabHome,
      // The board's content starts at 124: 14 under the 56 pt bar.
      contentTop: 70,
      onRefresh: controller.refresh,
      trailing: [
        UmoCircleButton(
          icon: Symbols.settings_rounded,
          label: l10n.settings,
          onTap: () => context.push(Routes.settings),
        ),
      ],
      body: [SliverToBoxAdapter(child: body)],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.home, required this.onRetry});

  final StaffHomeState home;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = home.data!;
    final refreshError = home.refreshError;
    final sections = <Widget>[
      StaffFiguresCard(data: data),
      StaffAttentionSection(data: data, onRetry: onRetry),
      StaffStatusSection(statuses: data.statuses, onRetry: onRetry),
      if (data.newCustomers?.isEmpty != true)
        StaffNewCustomersSection(owners: data.newCustomers, onRetry: onRetry),
      if (data.latestPayments?.isEmpty != true)
        StaffLatestPaymentsSection(
          payments: data.latestPayments,
          currencyCodes: data.currencyCodes,
          onRetry: onRetry,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (refreshError != null) ...[
          FadeInRise(
            child: InlineNotice(
              lead: isOfflineError(refreshError)
                  ? l10n.homeRefreshOfflineLead
                  : l10n.homeRefreshFailedLead,
              body: l10n.homeRefreshStaleBody,
              actionLabel: l10n.tryAgain,
              onAction: onRetry,
            ),
          ),
          const SizedBox(height: 16),
        ],
        DimWhileLoading(
          loading: home.dimmed,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 28,
            children: [
              for (var i = 0; i < sections.length; i++)
                FadeInRise(index: i, child: sections[i]),
            ],
          ),
        ),
      ],
    );
  }
}

/// Every figure count failed (HomeError): padding 28 24, gap 10, cloud_off
/// 40 #B91C1C, "Couldn’t load the figures", the 15/20 body and Try again.
class _FiguresErrorCard extends StatelessWidget {
  const _FiguresErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: UmoCard(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            spacing: 10,
            children: [
              const ExcludeSemantics(
                child: Icon(
                  Symbols.cloud_off_rounded,
                  size: 40,
                  color: UmoColors.danger,
                ),
              ),
              MergeSemantics(
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    spacing: 10,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.staffHomeLoadErrorTitle,
                          textAlign: TextAlign.center,
                          style: UmoType.cardTitle,
                        ),
                      ),
                      Text(
                        l10n.errorBody,
                        textAlign: TextAlign.center,
                        style: UmoType.meta,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: UmoButton.short(
                  label: l10n.tryAgain,
                  onPressed: onRetry,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
