import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_repository.dart';

/// One pending purchase (GET /core/purchase-draft/{id}) for the business it
/// was opened in: the Complete form's prefill and the draft sheet's
/// refresh. A completed one is a value ([PurchaseDraft.isCompleted], with
/// voucherNo): show "This purchase was already completed as …" instead of
/// the form. A business switch fails with [DraftLeftBusiness].
///
/// Map a failure with [draftIssueOf] (404: discarded, deleted with its
/// purchase, or another business's).
final draftDetailProvider = AsyncNotifierProvider.autoDispose
    .family<DraftDetailNotifier, PurchaseDraft, String>(
      DraftDetailNotifier.new,
      retry: noProviderRetry,
    );

class DraftDetailNotifier extends AsyncNotifier<PurchaseDraft> {
  DraftDetailNotifier(this.id);

  final String id;
  String? _businessId;

  @override
  Future<PurchaseDraft> build() async {
    final businessId = ref.watch(activeBusinessIdProvider);
    if (businessId == null) return Completer<PurchaseDraft>().future;
    if (_businessId != null && businessId != _businessId) {
      throw const DraftLeftBusiness();
    }
    _businessId = businessId;
    final cancel = CancelToken();
    ref.onDispose(cancel.cancel);
    return ref.read(purchaseRepositoryProvider).draft(id, cancelToken: cancel);
  }
}

class DraftLeftBusiness implements Exception {
  const DraftLeftBusiness();
}

RecordIssue draftIssueOf(Object? error) => switch (error) {
  NotFoundException() => RecordIssue.notFound,
  ForbiddenException() || DraftLeftBusiness() => RecordIssue.leave,
  _ when isOfflineError(error) => RecordIssue.offline,
  _ => RecordIssue.failed,
};
