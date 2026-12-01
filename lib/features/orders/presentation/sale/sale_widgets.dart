import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/quantity.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_page.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';
import 'package:umo_bars_portal/features/orders/domain/order_labels.dart';

ChipTone orderChipTone(OrderChipTone tone) => switch (tone) {
  OrderChipTone.success => ChipTone.successSoft,
  OrderChipTone.caution => ChipTone.caution,
  OrderChipTone.danger => ChipTone.danger,
  OrderChipTone.info => ChipTone.info,
};

/// The Canvas 3 pill for an order chip (Earlier day, Declared, Credit, Paid…).
StatusChip orderStatusChip(AppLocalizations l10n, OrderChip chip) =>
    StatusChip(label: chip.label(l10n), tone: orderChipTone(chip.tone));

/// The sale screen's Details rows, in the board's order: Tab, Server, Payment
/// mode (one row per split part, the later ones unlabelled and without a
/// hairline), Paid by, Tip (received by), Loan registered to, Comment. Empty
/// when the sale has none of them.
List<Widget> saleDetailRows(
  AppLocalizations l10n,
  Sale sale, {
  required String currency,
}) {
  final tab = saleTabLabel(sale);
  final server = sale.creator;
  final paidBy = salePaidBy(sale);
  final receiver = saleTipReceiver(sale);
  final client = sale.partyName;
  final comment = saleComment(sale);
  return [
    if (tab != null) KeyValueRow(label: l10n.saleTab, value: tab),
    if (server != null) KeyValueRow(label: l10n.saleServer, value: server),
    ..._paymentModeRows(l10n, sale, currency),
    if (paidBy != null) KeyValueRow(label: l10n.ordersPaidBy, value: paidBy),
    if (sale.tipAmount > 0)
      KeyValueRow(
        label: l10n.ordersTip,
        value: formatMoney(sale.tipAmount, currency: currency),
        hint: receiver == null ? null : l10n.saleReceivedBy(receiver),
      ),
    if (sale.isCredit && client != null)
      KeyValueRow(label: l10n.ordersLoanRegisteredTo, value: client),
    if (comment != null) KeyValueRow(label: l10n.ordersComment, value: comment),
  ];
}

List<Widget> _paymentModeRows(
  AppLocalizations l10n,
  Sale sale,
  String currency,
) {
  final label = l10n.ordersPaymentMode;
  if (sale.payments.length > 1) {
    return [
      for (final (i, part) in sale.payments.indexed)
        if (i == 0)
          KeyValueRow(label: label, value: _partValue(part, currency))
        else
          KeyValueRow(
            label: '',
            value: _partValue(part, currency),
            dividerAbove: false,
            semanticLabel: '$label, ${_partValue(part, currency)}',
          ),
    ];
  }
  // A credit sale's account is the client's debtor ledger: say Credit.
  final value = sale.isCredit ? l10n.ordersCredit : sale.account;
  return [if (value != null) KeyValueRow(label: label, value: value)];
}

String _partValue(SalePayment part, String currency) =>
    [?part.account, formatMoney(part.amount, currency: currency)].join(' · ');

/// "Items (2) · 5 units" (units only when every line is in pieces) over the
/// item lines with their returned chips, Discount and Total.
class SaleItemsSection extends StatelessWidget {
  const SaleItemsSection({
    super.key,
    required this.sale,
    required this.currency,
  });

  final Sale sale;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lines = sale.items.length;
    final units = saleUnitCount(sale);
    return DetailSection(
      title: units == null
          ? l10n.ordersItemsCount(lines)
          : l10n.saleItemsUnits(lines, units),
      child: DetailCard(
        children: [
          for (final item in sale.items)
            LineItemRow(
              name: item.name ?? '',
              hint: formatQuantityLine(
                item.quantity,
                item.unitPrice,
                unit: item.unit,
                currency: currency,
              ),
              amount: formatMoney(item.totalPrice, currency: currency),
              chip: _returnChip(l10n, item),
            ),
          if (sale.discount > 0)
            SummaryLine(
              label: l10n.ordersDiscount,
              amount: formatSignedMoney(
                sale.discount,
                MoneySign.minus,
                currency: currency,
                compact: true,
              ),
              muted: true,
              amountColor: UmoColors.glyphAmber,
            ),
          SummaryLine(
            label: l10n.saleTotal,
            amount: formatMoney(sale.amount, currency: currency),
            emphasis: true,
          ),
        ],
      ),
    );
  }

  StatusChip? _returnChip(AppLocalizations l10n, SaleItem item) =>
      switch (itemReturnState(item)) {
        null => null,
        ReturnState.full => StatusChip(
          label: l10n.saleReturned,
          tone: ChipTone.danger,
        ),
        ReturnState.partial => StatusChip(
          label: l10n.saleNReturned(
            formatQuantity(item.returnedQuantity, unit: item.unit),
          ),
          tone: ChipTone.caution,
        ),
      };
}

/// The sale screen without a sale to draw (first load, failed load, 404): the
/// page, the back button where [PushedScaffold] puts it, and [child] where
/// the title block starts, with room for the tab bar below.
class SaleStateScaffold extends StatelessWidget {
  const SaleStateScaffold({super.key, required this.child});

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
                  child: UmoBackButton(label: context.l10n.saleBackToOrders),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The sale screen's shape while it loads without row data: the title and
/// day lines, the Total card, then the Details and Items cards. One status
/// node, "Loading sale".
class SaleSkeleton extends StatelessWidget {
  const SaleSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: context.l10n.saleLoadingA11y,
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
                _Bar(lineHeight: 41, width: 190, height: 30, radius: 8),
                _Bar(lineHeight: 20, width: 170, height: 14),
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
                _Bar(lineHeight: 41, width: 150, height: 30, radius: 8),
              ],
            ),
          ),
          _SkeletonSection(rows: 4, lines: false),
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
                lines ? _lineRow(i) : _keyValueRow(i),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static const _widths = [96.0, 72.0, 112.0, 84.0];

  Widget _keyValueRow(int i) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _Bar(lineHeight: 22, width: _widths[i % 4], height: 14),
        _Bar(lineHeight: 22, width: _widths[(i + 2) % 4], height: 14),
      ],
    ),
  );

  Widget _lineRow(int i) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            _Bar(lineHeight: 22, width: _widths[(i + 2) % 4] + 30, height: 14),
            const _Bar(lineHeight: 18, width: 92, height: 12),
          ],
        ),
        const _Bar(lineHeight: 22, width: 80, height: 14),
      ],
    ),
  );
}

/// A skeleton block centred in a text line of [lineHeight].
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
