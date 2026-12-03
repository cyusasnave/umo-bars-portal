import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/figures.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/features/staff/home/application/staff_home_controller.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/sheets/attention_sheet.dart';
import 'package:umo_bars_portal/features/staff/shared/presentation/staff_type.dart';

/// The Businesses figure's glyph (#7C3AED, Canvas 8 only).
const _businessesGlyph = Color(0xFF7C3AED);

/// The figures card (padding 12, no title, read as "Umo so far"):
/// Customers (all records; chevron to the Customers tab with the customers
/// gate), Businesses (super administrators only, owner decision 3),
/// Subscriptions (Active, 'N on trial') and Payments ('N failed', chevron to
/// the Failed payments sheet when above 0). Owner decision 2 leaves out the
/// period, so every figure is all-time. A figure whose count failed is left
/// out.
class StaffFiguresCard extends ConsumerWidget {
  const StaffFiguresCard({super.key, required this.data});

  final StaffHomeData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final customersGate = ref
        .watch(staffAccessProvider)
        .allows(StaffGates.customers);
    final customers = data[StaffHomeCount.customers];
    final businesses = data[StaffHomeCount.businesses];
    final active = data[StaffHomeCount.active];
    final trial = data[StaffHomeCount.trial];
    final payments = data[StaffHomeCount.payments];
    final failed = data[StaffHomeCount.failed];

    var index = 0;
    final tiles = <Widget>[
      if (customers != null)
        FigureTile(
          index: index++,
          icon: Symbols.groups_rounded,
          iconColor: UmoColors.primary,
          label: l10n.staffHomeFigCustomers,
          value: formatCount(customers),
          sub: l10n.periodAllTime,
          valueStyle: StaffType.figureValue,
          onTap: customersGate ? () => context.go(Routes.staffCustomers) : null,
        ),
      if (businesses != null)
        FigureTile(
          index: index++,
          icon: Symbols.storefront_rounded,
          iconColor: _businessesGlyph,
          label: l10n.staffHomeFigBusinesses,
          value: formatCount(businesses),
          sub: l10n.staffHomeFigBusinessesSub,
          valueStyle: StaffType.figureValue,
        ),
      if (active != null)
        FigureTile(
          index: index++,
          icon: Symbols.autorenew_rounded,
          iconColor: UmoColors.glyphGreen,
          label: l10n.staffHomeFigSubscriptions,
          value: formatCount(active),
          sub: trial == null ? null : l10n.staffHomeFigSubscriptionsSub(trial),
          valueStyle: StaffType.figureValue,
        ),
      if (payments != null)
        FigureTile(
          index: index++,
          icon: Symbols.payments_rounded,
          iconColor: UmoColors.glyphAmber,
          label: l10n.staffHomeFigPayments,
          value: formatCount(payments),
          sub: failed == null
              ? null
              : failed > 0
              ? l10n.staffHomeFigFailed(failed)
              : l10n.staffHomeFigNoneFailed,
          valueStyle: StaffType.figureValue,
          onTap: failed != null && failed > 0
              ? () => showStaffAttentionSheet(
                  context,
                  kind: StaffAttentionKind.failed,
                  count: failed,
                )
              : null,
        ),
    ];

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.staffHomeFiguresA11y,
      child: UmoCard(
        padding: const EdgeInsets.all(12),
        child: FigureGrid(children: tiles),
      ),
    );
  }
}
