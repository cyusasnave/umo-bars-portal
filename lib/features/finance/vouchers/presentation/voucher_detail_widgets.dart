import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/attachments.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/figures.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_page.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_models.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_rules.dart';

/// "Sat 28/11" (with the year outside the business year), or ''.
String voucherDay(BuildContext context, DateTime? date, DateTime? today) {
  if (date == null) return '';
  return UmoDateFormat.of(context, currentYear: today?.year).day(date);
}

/// The line under the no.: "{date} · {who}" for payments, the date alone
/// for transfers.
String voucherSubtitle(Voucher voucher, VoucherKind kind, String day) {
  if (kind == VoucherKind.contra) return day;
  // Made always names the ledger (Payment for), never a party snapshot.
  final who = kind == VoucherKind.receipt
      ? voucherTitle(voucher, kind)
      : voucher.ledger;
  return [if (day.isNotEmpty) day, who].join(' · ');
}

/// "Back to Payments made".
String voucherBackLabel(AppLocalizations l10n, VoucherKind kind) =>
    l10n.backTo(kind.listTitle(l10n));

/// The details' sections, 20 pt apart: the Amount card (with the transfer's
/// From → To line and the credit-sale chip), Details, Particulars (payments
/// made with particulars) and Attachments.
List<Widget> voucherDetailBlocks(
  BuildContext context, {
  required Voucher voucher,
  required VoucherKind kind,
  required String currency,
  required String day,
}) {
  final l10n = context.l10n;
  final none = l10n.valueNone;
  String money(num value) => formatMoney(value, currency: currency);
  // Canvas 5 draws "None" in the value colour.
  KeyValueRow kv(String label, String? value) =>
      KeyValueRow(label: label, value: value ?? none);
  String? text(String? value) =>
      value == null || value.trim().isEmpty ? null : value;

  final urls = [
    for (final a in voucher.attachments)
      if (a.url.isNotEmpty) a.url,
  ];
  return [
    TotalCard(
      label: l10n.finAmount,
      amount: voucher.amount,
      currency: currency,
      footer: kind == VoucherKind.contra
          ? FlowLine(from: voucher.ledger, to: voucher.account)
          : null,
      chips: [
        if (isCreditSalePayment(voucher))
          StatusChip(label: l10n.finCreditSalePayment, tone: ChipTone.muted),
      ],
    ),
    DetailSection(
      title: l10n.finDetails,
      child: DetailCard(
        children: [
          kv(l10n.finDate, day.isEmpty ? null : day),
          kv(kind.ledgerLabel(l10n), text(voucher.ledger)),
          if (kind == VoucherKind.receipt && showsParty(voucher, kind))
            kv(l10n.finPartyName, voucher.partyName),
          kv(kind.accountLabel(l10n), text(voucher.account)),
          kv(l10n.finDescription, text(voucher.description)),
        ],
      ),
    ),
    if (kind.hasParticulars && voucher.particulars.isNotEmpty)
      DetailSection(
        title: l10n.finParticularsCount(voucher.particulars.length),
        child: DetailCard(
          children: [
            for (final p in voucher.particulars)
              LineItemRow(
                name: p.name,
                hint: p.description,
                amount: money(p.amount),
              ),
            SummaryLine(
              label: l10n.total,
              amount: money(voucher.amount),
              emphasis: true,
            ),
          ],
        ),
      ),
    DetailSection(
      title: l10n.finAttachments,
      child: AttachmentList(
        items: [for (final url in urls) AttachmentItem.existing(url)],
        emptyText: l10n.attachmentsNone,
        onView: (i) => unawaited(openAttachment(context, urls[i])),
      ),
    ),
  ];
}

/// The details without a voucher to draw (first load without a row, a
/// failed load, 404): the page, the back button where PushedScaffold puts
/// it, and [child] where the title block starts.
class VoucherStateScaffold extends StatelessWidget {
  const VoucherStateScaffold({
    super.key,
    required this.kind,
    required this.child,
  });

  final VoucherKind kind;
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
                    label: voucherBackLabel(context.l10n, kind),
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

/// 404 or another kind's id: "This payment is no longer available." with
/// Back.
class VoucherGoneCard extends StatelessWidget {
  const VoucherGoneCard({super.key, required this.kind, required this.onBack});

  final VoucherKind kind;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StateCard(
      variant: StateCardVariant.compact,
      liveRegion: true,
      icon: kind.icon,
      title: kind.notFound(l10n),
      actionLabel: l10n.back,
      onAction: onBack,
    );
  }
}

/// No connection or a failed first load, with Try again.
class VoucherErrorCard extends StatelessWidget {
  const VoucherErrorCard({
    super.key,
    required this.kind,
    required this.error,
    required this.onRetry,
  });

  final VoucherKind kind;
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErrorStateView(
      error: error,
      onRetry: onRetry,
      offlineBody: kind == VoucherKind.contra
          ? l10n.finTransferDetailOfflineBody
          : l10n.finPaymentDetailOfflineBody,
    );
  }
}

/// The details' shape while they load without a row: the no. and its line,
/// the Amount card and the Details card. One status node, "Loading the
/// payment".
class VoucherSkeleton extends StatelessWidget {
  const VoucherSkeleton({super.key, required this.kind});

  final VoucherKind kind;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: kind.loadingA11y(context.l10n),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UmoSpace.pushedBlock,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                _Bar(lineHeight: 41, width: 120, height: 30, radius: 8),
                _Bar(lineHeight: 20, width: 170, height: 14),
              ],
            ),
          ),
          const UmoCard(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                _Bar(lineHeight: 20, width: 56, height: 14),
                _Bar(lineHeight: 41, width: 170, height: 30, radius: 8),
              ],
            ),
          ),
          _SkeletonSection(rows: kind == VoucherKind.receipt ? 5 : 4),
        ],
      ),
    );
  }
}

class _SkeletonSection extends StatelessWidget {
  const _SkeletonSection({required this.rows});

  final int rows;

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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Bar(lineHeight: 22, width: _widths[i % 4], height: 14),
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
