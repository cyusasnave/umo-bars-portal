import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_repository.dart';

/// Every portion size of the active business, in the server's order (Full
/// bottle last): the Portion sizes screen, the product form's portion rows,
/// the details' "25 ml" hints. Read once per opening of whoever watches it;
/// invalidate it after Portion sizes saves.
final portionSizesProvider = FutureProvider.autoDispose<List<PortionSize>>((
  ref,
) {
  final businessId = ref.watch(activeBusinessIdProvider);
  if (businessId == null) return Completer<List<PortionSize>>().future;
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return ref.read(productRepositoryProvider).portionSizes(cancelToken: cancel);
}, retry: noProviderRetry);

/// The portion size a variant follows, or null (typed by hand, or deleted).
PortionSize? portionSizeOf(String? portionSizeId, List<PortionSize> sizes) {
  if (portionSizeId == null) return null;
  for (final s in sizes) {
    if (s.id == portionSizeId) return s;
  }
  return null;
}
