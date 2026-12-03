import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/icon_lines.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/staff/customers/application/customer_detail_providers.dart';
import 'package:umo_bars_portal/features/staff/customers/domain/customer_text.dart';
import 'package:umo_bars_portal/features/staff/shared/data/admin_models.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_dates.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/status_tones.dart';

const _tabular = [FontFeature.tabularFigures()];

final _lineStrong = UmoType.bodyStrong.copyWith(fontFeatures: _tabular);
final _hint = UmoType.hint.copyWith(fontFeatures: _tabular);
final _hintDark = _hint.copyWith(color: UmoColors.tileIcon);

/// One details section (Canvas 8 `.sech caps` then `.card`): the header,
/// 12 pt, then the card. [body] is the card's rows, or null while it loads
/// (two skeleton rows) or when it failed ([error] with [onRetry]); an empty
/// list shows [emptyText]. Rows with an [error] are a failed reload: they
/// stay, under a retry line. Pass only a settled error (not while loading).
class CustomerSection extends StatelessWidget {
  const CustomerSection({
    super.key,
    required this.title,
    required this.rows,
    required this.emptyText,
    this.error,
    this.onRetry,
  });

  final String title;
  final List<Widget>? rows;
  final String emptyText;
  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = this.rows;
    final Widget card;
    if (rows == null && error != null) {
      card = UmoCard(
        padding: const EdgeInsets.all(16),
        child: InlineRetry(
          message: l10n.listRefreshFailedLead,
          retryLabel: l10n.tryAgain,
          onRetry: onRetry ?? () {},
        ),
      );
    } else if (rows == null) {
      card = Semantics(
        label: l10n.listLoadingA11y,
        liveRegion: true,
        child: const ExcludeSemantics(
          child: DetailCard(children: [_SkeletonRow(), _SkeletonRow()]),
        ),
      );
    } else if (rows.isEmpty) {
      card = UmoCard(
        padding: const EdgeInsets.all(16),
        child: Text(emptyText, style: UmoType.meta),
      );
    } else {
      card = DetailCard(children: rows);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 22),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: UmoSectionHeader(
              title,
              caps: true,
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
          ),
        ),
        if (rows != null && error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InlineRetry(
              message: l10n.listRefreshFailedLead,
              retryLabel: l10n.tryAgain,
              onRetry: onRetry ?? () {},
            ),
          ),
        card,
      ],
    );
  }
}

/// A record's balance (`.drow`): code and balance, then the account status
/// and its credit limit.
class BalanceRow extends StatelessWidget {
  const BalanceRow({super.key, required this.record});

  final CustomerRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = record;
    final balance = customerMoney(r.accountBalance, r.currency);
    final status = enumLabel(r.accountStatus);
    final limit = r.creditLimit == null
        ? null
        : customerMoney(r.creditLimit!, r.currency);
    return _DataRow(
      semanticLabel: [
        r.customerCode,
        balance,
        status,
        if (limit != null) l10n.staffLimitLower(limit),
      ].where((t) => t.isNotEmpty).join(', '),
      lines: [
        _SplitLine(
          left: Text(r.customerCode, style: _lineStrong),
          right: Text(balance, style: UmoType.amount),
        ),
        _SplitLine(
          left: Text(status, style: _hint),
          right: limit == null
              ? null
              : Text(l10n.staffCustomerLimit(limit), style: _hint),
        ),
      ],
    );
  }
}

/// A business of the owner (not tappable): the storefront tile, the name
/// and '{address} · {currency}', both wrapping.
class BusinessRow extends StatelessWidget {
  const BusinessRow({super.key, required this.business});

  final Business business;

  @override
  Widget build(BuildContext context) {
    final meta = [
      business.address.trim(),
      business.currency.code.trim(),
    ].where((t) => t.isNotEmpty).join(' · ');
    return _TileRow(
      icon: Symbols.storefront_rounded,
      title: business.name,
      detail: meta.isEmpty ? null : meta,
      semanticLabel: [
        business.name,
        meta,
      ].where((t) => t.isNotEmpty).join(', '),
    );
  }
}

/// A subscription: plan and status, '{code} · {n} businesses · {amount} ·
/// {cycle}', then next billing / auto-renew or the end date (critic 18).
class SubscriptionRow extends StatelessWidget {
  const SubscriptionRow({
    super.key,
    required this.subscription,
    required this.names,
    required this.codes,
  });

  final StaffSubscription subscription;
  final OwnerSubscriptions names;

  /// customerId → customer code.
  final Map<String, String> codes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = staffDateFormat(context);
    final s = subscription;
    final plan = names.planNames[s.planId] ?? s.subscriptionNumber;
    final status = enumLabel(s.statusName);
    final cycle = enumLabel(names.cycleNames[s.billingCycleId]);
    final line1 = [
      codes[s.customerId] ?? '',
      l10n.staffBusinessCount(s.quantity),
      customerMoney(s.totalAmount, s.currencyCode),
      cycle,
    ].where((t) => t.isNotEmpty).join(' · ');
    final next = s.nextBillingDate;
    final end = s.endDate;
    final line2 = switch (s.statusName.trim().toUpperCase()) {
      'ACTIVE' => [
        if (next != null) l10n.staffNextBilling(f.day(next)),
        s.autoRenew ? l10n.staffAutoRenewOn : l10n.staffAutoRenewOff,
      ].join(' · '),
      'CANCELLED' ||
      'EXPIRED' => end == null ? '' : l10n.staffEnded(f.day(end)),
      _ => next == null ? '' : l10n.staffNextBilling(f.day(next)),
    };
    return _DataRow(
      semanticLabel: [
        plan,
        status,
        line1,
        line2,
      ].where((t) => t.isNotEmpty).join(', '),
      lines: [
        _SplitLine(
          left: Text(plan, style: _lineStrong),
          right: status.isEmpty
              ? null
              : StatusChip(label: status, tone: staffStatusTone(s.statusName)),
        ),
        Text(line1, style: _hintDark),
        if (line2.isNotEmpty) Text(line2, style: _hint),
      ],
    );
  }
}

/// An invoice: number and total, '{date} · due {date}' with the status
/// chip, then what is still due in amber.
class InvoiceRow extends StatelessWidget {
  const InvoiceRow({super.key, required this.invoice});

  final StaffInvoice invoice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = staffDateFormat(context);
    final v = invoice;
    final total = customerMoney(v.totalAmount, v.currencyCode);
    final status = enumLabel(v.statusName);
    final dates = [
      if (v.invoiceDate case final date?) f.day(date),
      if (v.dueDate case final due?) l10n.staffDueOn(f.day(due)),
    ].join(' · ');
    final due = v.amountDue > 0
        ? l10n.staffAmountDue(customerMoney(v.amountDue, v.currencyCode))
        : null;
    return _DataRow(
      semanticLabel: [
        v.invoiceNumber,
        total,
        dates,
        status,
        ?due,
      ].where((t) => t.isNotEmpty).join(', '),
      lines: [
        _SplitLine(
          left: Text(v.invoiceNumber, style: _lineStrong),
          right: Text(total, style: UmoType.amount),
        ),
        _SplitLine(
          left: Text(dates, style: _hint),
          right: status.isEmpty
              ? null
              : StatusChip(label: status, tone: staffStatusTone(v.statusName)),
        ),
        if (due != null)
          Text(
            due,
            style: _hint.copyWith(
              color: UmoColors.glyphAmber,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

/// A payment: number and amount (the code from the currency lookup, else
/// the payment's currency name, else the amount alone), the date and the
/// method with the status chip.
class PaymentRow extends StatelessWidget {
  const PaymentRow({
    super.key,
    required this.payment,
    required this.currencyCodes,
    required this.methods,
  });

  final StaffPayment payment;
  final Map<String, String> currencyCodes;

  /// The owner's saved methods by id (empty until they load).
  final Map<String, CustomerPaymentMethod> methods;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = staffDateFormat(context);
    final p = payment;
    final amount = customerMoney(p.amount, p.currencyIn(currencyCodes));
    final status = enumLabel(p.statusName);
    final method = methods[p.paymentMethodId];
    final meta = [
      if (p.paymentDate case final date?) f.day(date),
      if (method != null) methodKindLabel(l10n, method),
    ].join(' · ');
    return _DataRow(
      semanticLabel: [
        p.paymentNumber,
        amount,
        meta,
        status,
      ].where((t) => t.isNotEmpty).join(', '),
      lines: [
        _SplitLine(
          left: Text(p.paymentNumber, style: _lineStrong),
          right: Text(amount, style: UmoType.amount),
        ),
        _SplitLine(
          left: Text(meta, style: _hint),
          right: status.isEmpty
              ? null
              : StatusChip(label: status, tone: staffStatusTone(p.statusName)),
        ),
      ],
    );
  }
}

/// A contact: name (with 'Primary'), position, phone and email.
class ContactRow extends StatelessWidget {
  const ContactRow({super.key, required this.contact});

  final CustomerContact contact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = contact;
    return _DataRow(
      semanticLabel: [
        c.name,
        if (c.isPrimary) l10n.staffCustomerPrimary,
        ?c.position,
        ?c.phone,
        ?c.email,
      ].where((t) => t.isNotEmpty).join(', '),
      lines: [
        _SplitLine(
          left: Text(c.name, style: UmoType.bodyStrong),
          right: c.isPrimary
              ? StatusChip(
                  label: l10n.staffCustomerPrimary,
                  tone: ChipTone.info,
                )
              : null,
        ),
        if (c.position case final position?)
          Text(position, style: UmoType.hint),
        if (c.phone != null || c.email != null)
          IconLines(
            lines: [
              if (c.phone case final phone?)
                (icon: Symbols.call_rounded, text: phone, tabular: true),
              if (c.email case final email?)
                (icon: Symbols.mail_rounded, text: email, tabular: false),
            ],
          ),
      ],
    );
  }
}

/// A saved payment method: its tile, '{type} · {provider}', the masked
/// number (and card expiry), then Default / Verified tags.
class PaymentMethodRow extends StatelessWidget {
  const PaymentMethodRow({super.key, required this.method});

  final CustomerPaymentMethod method;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final m = method;
    final title = methodTitle(l10n, m);
    final detail = methodDetail(l10n, m);
    final tags = [
      if (m.isDefault) l10n.staffMethodDefault,
      if (m.isVerified) l10n.staffMethodVerified,
    ];
    return _TileRow(
      icon: switch (m.kind) {
        PaymentMethodKind.mobileMoney => Symbols.phone_iphone_rounded,
        PaymentMethodKind.card => Symbols.credit_card_rounded,
        PaymentMethodKind.bankTransfer => Symbols.account_balance_rounded,
        PaymentMethodKind.other => Symbols.payments_rounded,
      },
      title: title,
      detail: detail,
      tags: tags,
      semanticLabel: [title, ?detail, ...tags].join(', '),
    );
  }
}

/// `.drow`: padding 12 16, lines 3 pt apart, one node for screen readers.
class _DataRow extends StatelessWidget {
  const _DataRow({required this.semanticLabel, required this.lines});

  final String semanticLabel;
  final List<Widget> lines;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 3,
          children: lines,
        ),
      ),
    );
  }
}

/// `.dline`: [left] wrapping, [right] on its baseline 12 pt after it; at
/// the accessibility sizes [right] drops under [left], never cut.
class _SplitLine extends StatelessWidget {
  const _SplitLine({required this.left, this.right});

  final Widget left;
  final Widget? right;

  @override
  Widget build(BuildContext context) {
    final right = this.right;
    if (right == null) return left;
    if (umoLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 3,
        children: [left, right],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 12,
      children: [
        Expanded(child: left),
        right,
      ],
    );
  }
}

/// `.orow` without a chevron: a 36 pt #F4F4F5 tile (r10, 20 pt #3F3F46
/// glyph, 2 pt down), then the 17/22 500 title and 15/20 detail, both
/// wrapping, and optional muted tags.
class _TileRow extends StatelessWidget {
  const _TileRow({
    required this.icon,
    required this.title,
    required this.semanticLabel,
    this.detail,
    this.tags = const [],
  });

  final IconData icon;
  final String title;
  final String? detail;
  final List<String> tags;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 10, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: UmoColors.tile,
                  borderRadius: BorderRadius.circular(UmoRadius.tile),
                ),
                child: Icon(icon, size: 20, color: UmoColors.tileIcon),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(title, style: UmoType.bodyStrong),
                  if (detail case final detail?)
                    Text(
                      detail,
                      style: UmoType.meta.copyWith(fontFeatures: _tabular),
                    ),
                  if (tags.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final tag in tags)
                            StatusChip(label: tag, tone: ChipTone.muted),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row-shaped placeholder inside a loading section's card.
class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          FractionallySizedBox(widthFactor: 0.55, child: Skeleton(height: 14)),
          FractionallySizedBox(widthFactor: 0.4, child: Skeleton(height: 12)),
        ],
      ),
    );
  }
}
