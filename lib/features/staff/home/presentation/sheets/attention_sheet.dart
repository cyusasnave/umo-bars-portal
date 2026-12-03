import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/staff/home/application/staff_home_controller.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/home_rows.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_dates.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';

/// Which list a Home sheet shows: a Needs attention row, or one
/// subscription status ([StaffAttentionQuery.status] holds its name).
enum StaffAttentionKind { overdue, failed, suspended, status }

typedef StaffAttentionQuery = ({StaffAttentionKind kind, String? status});

/// The grey list sheet behind a Needs attention row, the Payments figure
/// (failed) and each Subscriptions status row. Rows lead with the customer
/// code (owner decision 1), amounts in each record's own currency, 20 a page
/// with "Loading more". "Open Customers" (customers gate) closes the sheet
/// and switches to the Customers tab. [count] is the number Home showed,
/// until the list's own total arrives.
Future<void> showStaffAttentionSheet(
  BuildContext context, {
  required StaffAttentionKind kind,
  StaffLookup? status,
  int? count,
}) async {
  final router = GoRouter.of(context);
  final query = (kind: kind, status: status?.name);
  final next = await showUmoSheet<_Next>(
    context,
    grey: true,
    semanticLabel: _title(context.l10n, query),
    builder: (context, controller) =>
        _AttentionSheet(query: query, count: count, controller: controller),
  );
  if (next == _Next.customers) router.go(Routes.staffCustomers);
}

enum _Next { customers }

String _title(AppLocalizations l10n, StaffAttentionQuery query) =>
    switch (query.kind) {
      StaffAttentionKind.overdue => l10n.staffHomeOverdueInvoices,
      StaffAttentionKind.failed => l10n.staffHomeFailedPayments,
      StaffAttentionKind.suspended => l10n.staffHomeSuspendedCustomers,
      StaffAttentionKind.status => l10n.staffHomeStatusSheetTitle(
        enumLabel(query.status),
      ),
    };

String _subtitle(AppLocalizations l10n, StaffAttentionKind kind, int count) =>
    switch (kind) {
      StaffAttentionKind.overdue => l10n.staffSheetSub(
        l10n.staffHomeOverdueSub,
        count,
      ),
      StaffAttentionKind.failed => l10n.staffSheetSub(
        l10n.staffHomeFailedSub,
        count,
      ),
      StaffAttentionKind.suspended => l10n.staffSheetSub(
        l10n.staffHomeSuspendedSub,
        count,
      ),
      StaffAttentionKind.status => formatCount(count),
    };

/// One row of a Home sheet, with the customer code its record pointed to
/// (null when that customer wasn't found).
sealed class _Item {
  const _Item();

  String get id;
}

final class _InvoiceItem extends _Item {
  const _InvoiceItem(this.invoice, this.code);

  final StaffInvoice invoice;
  final String? code;

  @override
  String get id => invoice.id;
}

final class _PaymentItem extends _Item {
  const _PaymentItem(this.payment, this.code);

  final StaffPayment payment;
  final String? code;

  @override
  String get id => payment.id;
}

final class _CustomerItem extends _Item {
  const _CustomerItem(this.record);

  final CustomerRecord record;

  @override
  String get id => record.id;
}

final class _SubscriptionItem extends _Item {
  const _SubscriptionItem(this.subscription, this.code);

  final StaffSubscription subscription;
  final String? code;

  @override
  String get id => subscription.id;
}

final _attentionListProvider = NotifierProvider.autoDispose
    .family<
      _AttentionList,
      PagedState<_Item, StaffAttentionQuery>,
      StaffAttentionQuery
    >(_AttentionList.new);

class _AttentionList extends PagedController<_Item, StaffAttentionQuery> {
  _AttentionList(this.arg);

  final StaffAttentionQuery arg;

  @override
  StaffAttentionQuery get initialQuery => arg;

  @override
  String? watchScope() => ref.watch(staffScopeProvider);

  @override
  Object? idOf(_Item item) => item.id;

  @override
  Future<Paged<_Item>> fetch(
    StaffAttentionQuery query,
    int page,
    CancelToken cancelToken,
  ) async {
    final repo = ref.read(staffSubscriptionRepositoryProvider);

    // The page's customer codes in one `customer.id` IN call, best effort:
    // without them the rows lead with the record's own number.
    Future<Map<String, String>> codes(Iterable<String> ids) async {
      try {
        final records = await repo.customersByIds(
          ids,
          cancelToken: cancelToken,
        );
        return {for (final r in records) r.id: r.customerCode};
      } on CancelledException {
        rethrow;
      } on ApiException {
        return const {};
      }
    }

    switch (query.kind) {
      case StaffAttentionKind.overdue:
        final rows = await repo.invoices(
          StaffHomeQueries.overdueInvoices.onPage(page),
          cancelToken: cancelToken,
        );
        final byId = await codes(rows.items.map((i) => i.customerId));
        return Paged(
          items: [
            for (final i in rows.items) _InvoiceItem(i, byId[i.customerId]),
          ],
          pagination: rows.pagination,
        );
      case StaffAttentionKind.failed:
        final rows = await repo.payments(
          StaffHomeQueries.failedPayments.onPage(page),
          cancelToken: cancelToken,
        );
        final byId = await codes(rows.items.map((p) => p.customerId));
        return Paged(
          items: [
            for (final p in rows.items) _PaymentItem(p, byId[p.customerId]),
          ],
          pagination: rows.pagination,
        );
      case StaffAttentionKind.suspended:
        final rows = await repo.customers(
          StaffHomeQueries.suspendedCustomers.onPage(page),
          cancelToken: cancelToken,
        );
        return Paged(
          items: [for (final r in rows.items) _CustomerItem(r)],
          pagination: rows.pagination,
        );
      case StaffAttentionKind.status:
        final rows = await repo.subscriptions(
          StaffHomeQueries.subscriptionsWithStatus(query.status ?? '')
              .onPage(page),
          cancelToken: cancelToken,
        );
        final byId = await codes(rows.items.map((s) => s.customerId));
        return Paged(
          items: [
            for (final s in rows.items)
              _SubscriptionItem(s, byId[s.customerId]),
          ],
          pagination: rows.pagination,
        );
    }
  }
}

/// The sheet: header (title, '{sub} · {count}'), then `.sbody` (4 16 34 16,
/// gap 12) with the rows card and Open Customers.
class _AttentionSheet extends ConsumerWidget {
  const _AttentionSheet({
    required this.query,
    required this.count,
    required this.controller,
  });

  final StaffAttentionQuery query;
  final int? count;
  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = _attentionListProvider(query);
    final list = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final customers = ref
        .watch(staffAccessProvider)
        .allows(StaffGates.customers);
    final total = list.total ?? count;

    final List<Widget> body;
    if (list.showSkeleton) {
      body = [
        SliverToBoxAdapter(
          child: ListSkeleton(
            label: l10n.staffHomeListLoading,
            rows: math.max(1, math.min(count ?? 3, 5)),
          ),
        ),
      ];
    } else if (list.showError) {
      body = [
        SliverToBoxAdapter(child: StaffSectionRetry(onRetry: notifier.refresh)),
      ];
    } else if (list.isEmpty) {
      body = [
        SliverToBoxAdapter(
          child: UmoCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Text(l10n.staffHomeSheetEmpty, style: UmoType.meta),
          ),
        ),
      ];
    } else {
      body = [
        PagedCardSliver<_Item>(
          page: list.page!,
          dimmed: list.dimmed,
          onLoadMore: notifier.loadMore,
          onRetry: notifier.retryMore,
          itemBuilder: (context, item, _) => _ItemRow(item: item),
        ),
      ];
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UmoSheetHeader(
          title: _title(l10n, query),
          subtitle: total == null ? null : _subtitle(l10n, query.kind, total),
        ),
        Flexible(
          child: CustomScrollView(
            controller: controller,
            shrinkWrap: true,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  umoSheetBottomMargin(context),
                ),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    ...body,
                    if (customers)
                      SliverPadding(
                        padding: const EdgeInsets.only(top: 12),
                        sliver: SliverToBoxAdapter(
                          child: UmoButton.short(
                            label: l10n.staffHomeOpenCustomers,
                            icon: Symbols.groups_rounded,
                            kind: UmoButtonKind.secondary,
                            expand: true,
                            onPressed: () =>
                                Navigator.pop(context, _Next.customers),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow({required this.item});

  final _Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dates = staffDateFormat(context);
    String day(DateTime d) => dates.day(d);

    switch (item) {
      case _InvoiceItem(:final invoice, :final code):
        final due = invoice.dueDate;
        return StaffRecordLines(
          title: code ?? invoice.invoiceNumber,
          amount: staffMoney(invoice.totalAmount, invoice.currencyCode),
          meta: [
            if (code != null && invoice.invoiceNumber.isNotEmpty)
              invoice.invoiceNumber,
            if (due != null) l10n.staffDueOn(day(due)),
          ].join(' · '),
          note: invoice.amountDue > 0
              ? l10n.staffAmountDue(
                  staffMoney(invoice.amountDue, invoice.currencyCode),
                )
              : null,
        );
      case _PaymentItem(:final payment, :final code):
        final codes = ref.watch(staffCurrencyCodesProvider).value ?? const {};
        final at = payment.paymentDate;
        return StaffRecordLines(
          title: code ?? payment.paymentNumber,
          amount: staffMoney(payment.amount, payment.currencyIn(codes)),
          meta: [
            if (code != null && payment.paymentNumber.isNotEmpty)
              payment.paymentNumber,
            if (at != null) day(at),
          ].join(' · '),
          note: payment.failedReason,
        );
      case _CustomerItem(:final record):
        final businesses = ref.watch(
          staffOwnerBusinessCountProvider(record.accountId),
        );
        return StaffRecordLines(
          title: record.customerCode,
          amount: staffMoney(record.accountBalance, record.currency),
          meta: [
            ?switch (businesses) {
              AsyncData(:final value) => l10n.staffBusinessCount(value),
              AsyncError() => l10n.staffCustomersBusinessesUnavailable,
              _ => null,
            },
            if (record.creditLimit case final limit?)
              l10n.staffLimitLower(staffMoney(limit, record.currency)),
          ].join(' · '),
          note: record.notes,
          noteColor: UmoColors.warning,
        );
      case _SubscriptionItem(:final subscription, :final code):
        final plans = ref.watch(staffPlanNamesProvider).value ?? const {};
        final plan = plans[subscription.planId];
        final next = subscription.nextBillingDate;
        final end = subscription.endDate;
        final today = ref.watch(staffTodayProvider);
        return StaffRecordLines(
          title: code ?? subscription.subscriptionNumber,
          amount: staffMoney(
            subscription.totalAmount,
            subscription.currencyCode,
          ),
          meta: [
            ?plan,
            if (code != null && subscription.subscriptionNumber.isNotEmpty)
              subscription.subscriptionNumber,
            if (next != null)
              l10n.staffHomeNextBillingLower(day(next))
            else if (end != null)
              dateOnly(end).isBefore(today)
                  ? l10n.staffHomeEndedLower(day(end))
                  : l10n.staffHomeEndsLower(day(end)),
            if (next != null)
              subscription.autoRenew
                  ? l10n.staffAutoRenewOnLower
                  : l10n.staffAutoRenewOffLower,
          ].join(' · '),
          note: next != null && !subscription.autoRenew
              ? l10n.staffHomeWontRenew
              : null,
          noteColor: UmoColors.warning,
        );
    }
  }
}
