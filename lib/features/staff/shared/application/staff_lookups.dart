import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/list_query.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/staff/shared/data/access_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/data/device_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_requests.dart';

/// A staff lookup: pending while there is no staff session, fetched again
/// for another staff user, dropped when nobody watches it (loaded once per
/// sheet or form opening). Never keyed to a business.
FutureProvider<T> staffLookup<T>(
  Future<T> Function(Ref ref, CancelToken cancel) load,
) => FutureProvider.autoDispose<T>((ref) {
  final scope = ref.watch(staffScopeProvider);
  if (scope == null) return Completer<T>().future;
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return load(ref, cancel);
}, retry: noProviderRetry);

FutureProvider<List<StaffLookup>> _subscription(SubscriptionLookup lookup) =>
    staffLookup(
      (ref, cancel) => ref
          .read(staffSubscriptionRepositoryProvider)
          .lookup(lookup, cancelToken: cancel),
    );

FutureProvider<List<StaffLookup>> _device(DeviceLookup lookup) => staffLookup(
  (ref, cancel) => ref
      .read(staffDeviceRepositoryProvider)
      .lookup(lookup, cancelToken: cancel),
);

FutureProvider<List<StaffLookup>> _access(AccessLookup lookup) => staffLookup(
  (ref, cancel) => ref
      .read(staffAccessRepositoryProvider)
      .lookup(lookup, cancelToken: cancel),
);

final staffPlanTypesProvider = _subscription(SubscriptionLookup.planTypes);
final staffBillingCyclesProvider = _subscription(
  SubscriptionLookup.billingCycles,
);

/// Currencies with id, code and name (plans send the id, customer filters
/// the code).
final staffCurrenciesProvider = _subscription(SubscriptionLookup.currencies);
final staffPlanStatusesProvider = _subscription(
  SubscriptionLookup.planStatuses,
);
final staffPlanFeatureTypesProvider = _subscription(
  SubscriptionLookup.planFeatureTypes,
);

/// Home's Subscriptions rows, in lookup order.
final staffSubscriptionStatusesProvider = _subscription(
  SubscriptionLookup.subscriptionStatuses,
);

/// Customers' Account status filter (sends the name).
final staffAccountStatusesProvider = _subscription(
  SubscriptionLookup.accountStatuses,
);

/// The six platforms (`id` = value 'ANDROID', `name` = label 'Android').
final staffPlatformsProvider = _device(DeviceLookup.platforms);

/// DEVICE / USER with their labels.
final staffScopeTypesProvider = _device(DeviceLookup.scopeTypes);

/// The 15 resource types (ids differ per database: never hard-code).
final staffResourceTypesProvider = _access(AccessLookup.resourceTypes);

/// 'role' / 'user' with 'Role policy' / 'User policy'.
final staffPolicyTypesProvider = _access(AccessLookup.policyTypes);

/// planId → plan name, from one unfiltered GET /subscription/plan (subscriptions
/// carry only the id).
final staffPlanNamesProvider = staffLookup<Map<String, String>>((
  ref,
  cancel,
) async {
  final page = await ref
      .read(staffSubscriptionRepositoryProvider)
      .plans(
        const ListQuery(size: 200, sortField: 'id', descending: false),
        cancelToken: cancel,
      );
  return Map.unmodifiable({for (final p in page.items) p.id: p.name});
});

/// billingCycleId → cycle name (format it with `enumLabel`).
final staffCycleNamesProvider = FutureProvider.autoDispose<Map<String, String>>(
  (ref) async {
    final cycles = await ref.watch(staffBillingCyclesProvider.future);
    return Map.unmodifiable({for (final c in cycles) c.id: c.name});
  },
  retry: noProviderRetry,
);

/// currencyId → currency code (payments carry only the id).
final staffCurrencyCodesProvider =
    FutureProvider.autoDispose<Map<String, String>>((ref) async {
      final currencies = await ref.watch(staffCurrenciesProvider.future);
      return Map.unmodifiable({
        for (final c in currencies)
          if (c.code != null) c.id: c.code!,
      });
    }, retry: noProviderRetry);
