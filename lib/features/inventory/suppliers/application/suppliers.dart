import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/suppliers/data/supplier_requests.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

const kSuppliersPageSize = 20;

/// The Suppliers screen's rows: GET /core/supplier, 20 a page, newest first,
/// for the active business and READ on /inventory/purchases. The query is
/// the trimmed search; a new one keeps the rows dimmed until its page 1
/// lands. A bump of `inventoryChanged(suppliers)` reads page 1 again with
/// the rows at full strength. Dropped when Suppliers closes.
final suppliersListProvider =
    NotifierProvider.autoDispose<
      SuppliersController,
      PagedState<Supplier, String>
    >(SuppliersController.new);

class SuppliersController extends PagedController<Supplier, String> {
  @override
  String get initialQuery => '';

  @override
  Gate? get gate => InventoryGates.suppliers;

  @override
  PagedState<Supplier, String> build() {
    ref.listen(inventoryChangedProvider(InventoryTopic.suppliers), (_, _) {
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
    });
    return super.build();
  }

  @override
  Future<Paged<Supplier>> fetch(
    String query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(supplierRepositoryProvider)
      .page(
        page: page,
        size: kSuppliersPageSize,
        search: query,
        cancelToken: cancelToken,
      );

  @override
  Object? idOf(Supplier item) => item.id.isEmpty ? null : item.id;

  void search(String text) => setQuery(text.trim());
}

/// After a supplier is added, changed or deleted: Suppliers reads page 1
/// again and the purchase form's picker list (the A–Z lookup) is reloaded.
/// Takes the container so a save that lands after its sheet closed still
/// reaches the lists.
void suppliersChanged(ProviderContainer container) {
  suppliersListChanged(container);
  container.invalidate(suppliersProvider);
}

/// Only Suppliers' page 1; a delete reloads the lookup at once and this
/// once its row has faded out.
void suppliersListChanged(ProviderContainer container) => container
    .read(inventoryChangedProvider(InventoryTopic.suppliers).notifier)
    .bump();
