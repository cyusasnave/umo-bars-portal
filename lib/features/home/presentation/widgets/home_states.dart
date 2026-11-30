import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/home/application/home_controller.dart';

/// "No internet connection" or "Couldn't load your figures" with Try again,
/// in place of the figures (nothing earlier is kept on the phone).
class HomeErrorCard extends StatelessWidget {
  const HomeErrorCard({
    super.key,
    required this.offline,
    required this.onRetry,
  });

  final bool offline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StateCard(
      variant: StateCardVariant.compact,
      icon: offline ? Symbols.wifi_off_rounded : Symbols.error_rounded,
      iconColor: offline ? UmoColors.textSecondary : UmoColors.danger,
      title: offline ? l10n.noConnectionTitle : l10n.homeErrorTitle,
      body: offline ? l10n.homeOfflineBody : l10n.homeErrorBody,
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
      liveRegion: true,
    );
  }
}

/// The period has no sales at all. "Add your products" shows only when the
/// business has no products yet and the user may create them.
class HomeEmptyCard extends ConsumerWidget {
  const HomeEmptyCard({super.key, required this.today});

  /// Titled "No sales yet today" for Today, else "No sales in this period".
  final bool today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final addProducts = ref.watch(showAddProductsProvider);
    return StateCard(
      variant: StateCardVariant.empty,
      icon: Symbols.point_of_sale_rounded,
      title: today ? l10n.homeEmptyTitleToday : l10n.homeEmptyTitlePeriod,
      body: l10n.homeEmptyBody,
      // No product form until M4: the Inventory tab stands in for it.
      actionLabel: addProducts ? l10n.homeAddProducts : null,
      onAction: addProducts ? () => context.go(Routes.inventory) : null,
    );
  }
}

/// A refresh or a period change failed with figures on screen: they stay,
/// and this sits above them with Try again.
class HomeRefreshNotice extends StatelessWidget {
  const HomeRefreshNotice({
    super.key,
    required this.offline,
    required this.onRetry,
  });

  final bool offline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InlineNotice(
      lead: offline ? l10n.homeRefreshOfflineLead : l10n.homeRefreshFailedLead,
      body: l10n.homeRefreshStaleBody,
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
    );
  }
}

/// One muted line in a section's card when that part of the report is empty
/// ("No payments received in this period").
class HomeMutedLine extends StatelessWidget {
  const HomeMutedLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(text, style: UmoType.meta),
          ),
        ),
      ),
    );
  }
}
