import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_repository.dart';

/// GET /core/product-unit/base for the active business: every stock item
/// sends a productUnitId (the form shows no unit field). Watched by the
/// product form while it is open.
final baseUnitsProvider = FutureProvider.autoDispose<List<ProductUnit>>((ref) {
  final businessId = ref.watch(activeBusinessIdProvider);
  if (businessId == null) return Completer<List<ProductUnit>>().future;
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return ref.read(productRepositoryProvider).baseUnits(cancelToken: cancel);
}, retry: noProviderRetry);

/// The unit to send: the one whose short name is [shortName] (Edit: the
/// product's `productUnit`, so the unit never silently changes), else
/// Piece "pc", else the first. Null for an empty list.
ProductUnit? pickBaseUnit(List<ProductUnit> units, {String? shortName}) {
  ProductUnit? named(String name) {
    final n = name.trim().toLowerCase();
    for (final u in units) {
      if (u.shortName.trim().toLowerCase() == n) return u;
    }
    return null;
  }

  final wanted = shortName?.trim() ?? '';
  return (wanted.isEmpty ? null : named(wanted)) ??
      named('pc') ??
      (units.isEmpty ? null : units.first);
}
