import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/count.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/period.dart';

export 'package:umo_bars_portal/core/api/count.dart' show BusinessCount;

/// The open tabs behind Home's Open tabs quick action and the Inventory
/// "Orders · N open" row: ORDER_PLACED drafts with Orders' Today rule (only
/// `businessDateTo` = T, so open tabs from earlier nights count too), as the
/// Open tab lists them. Fetched only with READ on /orders; null while it
/// can't be fetched. Follows the business and T. Orders' pull to refresh
/// calls `ref.invalidate(openTabsCountProvider)`.
final openTabsCountProvider = FutureProvider.autoDispose<BusinessCount?>((
  ref,
) async {
  final businessId = ref.watch(activeBusinessIdProvider);
  final today = ref.watch(businessDateProvider);
  final allowed = ref.watch(allowsProvider(OrdersGates.orders)) ?? false;
  if (businessId == null || today == null || !allowed) return null;
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  final params = Period.today(today).applyTo(
    const ListParams(filters: {'status': 'ORDER_PLACED'}),
    businessDate: true,
    onlyToForToday: true,
  );
  final count = await ref
      .read(apiClientProvider)
      .runRetrying(
        () => CountRequest(
          '/core/voucher/sales/draft',
          params,
          cancelToken: cancel,
        ),
      );
  return (businessId: businessId, count: count);
}, retry: noProviderRetry);

/// The open-tabs count to show (Home's badge, the Inventory "N open" note):
/// null (nothing shown) at 0, on error, while unknown, or for another
/// business. The last count stays while it reloads.
final openTabsBadgeProvider = Provider.autoDispose<int?>((ref) {
  final businessId = ref.watch(activeBusinessIdProvider);
  final value = ref.watch(openTabsCountProvider);
  if (businessId == null || value.hasError) return null;
  final data = value.value;
  if (data == null || data.businessId != businessId || data.count <= 0) {
    return null;
  }
  return data.count;
});
