import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/list_query.dart';
import 'package:umo_bars_portal/core/export/export_fetch.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/staff/customers/application/customers_controller.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_requests.dart';

/// Every record of an owner (`accountId` EQUALS, all pages), in code order.
/// Only this failing shows the details' error card.
final customerOwnerRecordsProvider = FutureProvider.autoDispose
    .family<List<CustomerRecord>, String>((ref, accountId) async {
      if (ref.watch(staffScopeProvider) == null) {
        return Completer<List<CustomerRecord>>().future;
      }
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      final repo = ref.read(staffSubscriptionRepositoryProvider);
      final records = await fetchAllPages(
        (page, size, cancelToken) => repo.customers(
          ListQuery(
            page: page,
            size: size,
            sortField: 'createdOn',
            filters: [
              ListFilter('accountId', FilterOperator.equals, accountId),
            ],
          ),
          cancelToken: cancelToken,
        ),
        cancelToken: cancel,
        idOf: (r) => r.id,
      );
      return _byCode(records);
    }, retry: noProviderRetry);

/// The owner's records read one by one (GET /customer/{id}): the only
/// source of contacts and payment methods, so of the owner's name.
final customerProfilesProvider = FutureProvider.autoDispose
    .family<List<CustomerRecord>, String>((ref, accountId) async {
      final records = await ref.watch(
        customerOwnerRecordsProvider(accountId).future,
      );
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      final repo = ref.read(staffSubscriptionRepositoryProvider);
      final profiles = await Future.wait([
        for (final r in records) repo.customer(r.id, cancelToken: cancel),
      ]);
      return _byCode(profiles);
    }, retry: noProviderRetry);

/// The owner's subscriptions, with plan and cycle names when their maps
/// load (a failed map leaves the names out rather than the section).
@immutable
class OwnerSubscriptions {
  const OwnerSubscriptions(this.items, this.planNames, this.cycleNames);

  final List<StaffSubscription> items;
  final Map<String, String> planNames;
  final Map<String, String> cycleNames;
}

final customerSubscriptionsProvider = FutureProvider.autoDispose
    .family<OwnerSubscriptions, String>((ref, accountId) async {
      final ids = await _recordIds(ref, accountId);
      if (ids.isEmpty) return const OwnerSubscriptions([], {}, {});
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      final plans = _optional(ref.watch(staffPlanNamesProvider.future));
      final cycles = _optional(ref.watch(staffCycleNamesProvider.future));
      final page = await ref
          .read(staffSubscriptionRepositoryProvider)
          .subscriptions(
            ListQuery(
              size: 100,
              sortField: 'createdOn',
              filters: [_customerIn(ids)],
            ),
            cancelToken: cancel,
          );
      return OwnerSubscriptions(page.items, await plans, await cycles);
    }, retry: noProviderRetry);

/// The three latest invoices of all the owner's records.
final customerInvoicesProvider = FutureProvider.autoDispose
    .family<List<StaffInvoice>, String>((ref, accountId) async {
      final ids = await _recordIds(ref, accountId);
      if (ids.isEmpty) return const [];
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      final page = await ref
          .read(staffSubscriptionRepositoryProvider)
          .invoices(
            ListQuery(
              size: 3,
              sortField: 'invoiceDate',
              filters: [_customerIn(ids)],
            ),
            cancelToken: cancel,
          );
      return page.items;
    }, retry: noProviderRetry);

/// The three latest payments, with the currency codes by id when that lookup
/// loads.
@immutable
class OwnerPayments {
  const OwnerPayments(this.items, this.currencyCodes);

  final List<StaffPayment> items;
  final Map<String, String> currencyCodes;
}

final customerPaymentsProvider = FutureProvider.autoDispose
    .family<OwnerPayments, String>((ref, accountId) async {
      final ids = await _recordIds(ref, accountId);
      if (ids.isEmpty) return const OwnerPayments([], {});
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      final codes = _optional(ref.watch(staffCurrencyCodesProvider.future));
      final page = await ref
          .read(staffSubscriptionRepositoryProvider)
          .payments(
            ListQuery(
              size: 3,
              sortField: 'paymentDate',
              filters: [_customerIn(ids)],
            ),
            cancelToken: cancel,
          );
      return OwnerPayments(page.items, await codes);
    }, retry: noProviderRetry);

/// Pull to refresh on the details: every section again.
Future<void> refreshCustomerDetails(WidgetRef ref, String accountId) {
  ref.invalidate(staffOwnerBusinessesProvider(accountId));
  return ref
      .refresh(customerOwnerRecordsProvider(accountId).future)
      .then((_) {}, onError: (_) {});
}

Future<List<String>> _recordIds(Ref ref, String accountId) async {
  final records = await ref.watch(
    customerOwnerRecordsProvider(accountId).future,
  );
  return [
    for (final r in records)
      if (r.id.isNotEmpty) r.id,
  ];
}

/// `customer.id` EQUALS one id, IN (one comma-joined value) for several.
ListFilter _customerIn(List<String> ids) => ids.length == 1
    ? ListFilter('customer.id', FilterOperator.equals, ids.single)
    : ListFilter.inList('customer.id', ids);

Future<Map<String, String>> _optional(Future<Map<String, String>> map) =>
    map.catchError((Object _) => const <String, String>{});

List<CustomerRecord> _byCode(List<CustomerRecord> records) => List.unmodifiable(
  [...records]..sort((a, b) => a.customerCode.compareTo(b.customerCode)),
);
