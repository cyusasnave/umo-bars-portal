import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/orders/application/open_tabs.dart';

// Stand-ins for the tab roots until each module milestone replaces them.

class PlaceholderTabRoot extends StatelessWidget {
  const PlaceholderTabRoot({
    super.key,
    required this.title,
    this.extra = const [],
    this.trailing = const [],
  });

  final String title;
  final List<Widget> extra;

  /// Top bar buttons, e.g. the staff Home gear.
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    return TabRootScaffold(
      title: title,
      trailing: trailing,
      children: [
        ...extra,
        StateCard(
          icon: Symbols.construction_rounded,
          title: title,
          body: context.l10n.screenComingSoon,
        ),
      ],
    );
  }
}

/// The Inventory hub until M4: only its first row, Orders, with the open
/// tabs as its note ("5 open"; none at 0, on error or while unknown).
/// Hidden without READ on /orders.
class PlaceholderInventoryRoot extends ConsumerWidget {
  const PlaceholderInventoryRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final orders = ref.watch(allowsProvider(OrdersGates.orders)) == true;
    final open = orders ? ref.watch(openTabsBadgeProvider) : null;
    return PlaceholderTabRoot(
      title: l10n.tabInventory,
      extra: [
        if (orders) ...[
          HubList(
            items: [
              HubItem(
                icon: Symbols.receipt_long_rounded,
                title: l10n.ordersTitle,
                note: open == null ? null : l10n.ordersOpenCount(open),
                onTap: () => context.go(Routes.orders),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}

class PlaceholderPushed extends StatelessWidget {
  const PlaceholderPushed({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return PushedScaffold(
      title: title,
      children: [
        StateCard(
          icon: Symbols.construction_rounded,
          title: title,
          body: context.l10n.screenComingSoon,
        ),
      ],
    );
  }
}
