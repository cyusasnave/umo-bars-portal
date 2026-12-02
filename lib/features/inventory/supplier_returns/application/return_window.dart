import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/data/return_requests.dart';

/// The active business's return window in days (7 when never saved), read
/// when Supplier returns or New return opens and kept while either is up.
/// [ReturnWindowNotifier.save] posts a new value and shows it at once.
final returnWindowProvider =
    AsyncNotifierProvider.autoDispose<ReturnWindowNotifier, int>(
      ReturnWindowNotifier.new,
      retry: noProviderRetry,
    );

class ReturnWindowNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() {
    final businessId = ref.watch(activeBusinessIdProvider);
    if (businessId == null) return Completer<int>().future;
    final cancel = CancelToken();
    ref.onDispose(cancel.cancel);
    return ref
        .read(supplierReturnRepositoryProvider)
        .returnWindow(cancelToken: cancel);
  }

  /// Throws what the server refused; the value stays as it was then.
  Future<int> save(int days) async {
    final link = ref.keepAlive();
    try {
      final saved = await ref
          .read(supplierReturnRepositoryProvider)
          .saveReturnWindow(days);
      if (ref.mounted) state = AsyncData(saved);
      return saved;
    } finally {
      link.close();
    }
  }
}
