import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/home/application/home_controller.dart';
import 'package:umo_bars_portal/features/home/data/home_repository.dart';

/// A count read for one business.
typedef BusinessCount = ({String businessId, int count});

/// The open tabs behind the Open tabs quick action: ORDER_PLACED drafts up to
/// the business date T (earlier nights included, as Orders' Open tab lists
/// them). Fetched only with READ on /orders; null while it can't be fetched.
/// Follows the business and T. M3: `ref.invalidate(openTabsCountProvider)`
/// after a tab is opened, paid or closed.
final openTabsCountProvider = FutureProvider.autoDispose<BusinessCount?>((
  ref,
) async {
  final businessId = ref.watch(activeBusinessIdProvider);
  final today = ref.watch(businessDateProvider);
  final allowed = ref.watch(homeAllowsProvider(HomeGates.orders)) ?? false;
  if (businessId == null || today == null || !allowed) return null;
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  final count = await ref
      .read(homeRepositoryProvider)
      .openTabsCount(businessDate: today, cancelToken: cancel);
  return (businessId: businessId, count: count);
}, retry: noProviderRetry);

/// The count badge on Open tabs: null (no badge) at 0, on error, while
/// unknown, or for another business. The last count stays while it reloads.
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
