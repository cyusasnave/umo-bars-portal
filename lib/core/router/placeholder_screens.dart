import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';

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

class PlaceholderInventoryRoot extends StatelessWidget {
  const PlaceholderInventoryRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderTabRoot(
      title: context.l10n.tabInventory,
      extra: [
        HubList(
          items: [
            HubItem(
              icon: Symbols.receipt_long_rounded,
              title: 'Orders',
              onTap: () => context.go('/inventory/orders'),
            ),
          ],
        ),
        const SizedBox(height: 20),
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
