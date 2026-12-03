import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/finance/finance_changed.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_models.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_repository.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';

/// Which voucher a details screen or edit form shows.
typedef VoucherRef = ({VoucherKind kind, String id});

/// One voucher (GET /core/voucher/{id}) for the business it was opened in:
/// voucher details and the edit form's prefill. Show the list row (the
/// route's `extra`) while the first read runs: `value ?? seed`.
///
/// It reads again on `ref.invalidate(voucherDetailProvider(ref))` and after
/// every `financeChanged({kind.topic})` bump (critic 14: after a save the
/// slip URL is new), keeping the voucher shown meanwhile. Bump after a
/// delete only once the details have closed.
///
/// Fails with [NotThisVoucherKind] when the id is another kind's voucher
/// (show it as not found), [VoucherLeftBusiness] after a business switch
/// (leave), or the [ApiException] (404 not found, 403 leave, offline,
/// failed).
final voucherDetailProvider = AsyncNotifierProvider.autoDispose
    .family<VoucherDetailNotifier, Voucher, VoucherRef>(
      VoucherDetailNotifier.new,
      retry: noProviderRetry,
    );

class VoucherDetailNotifier extends AsyncNotifier<Voucher> {
  VoucherDetailNotifier(this.voucher);

  final VoucherRef voucher;
  String? _businessId;

  @override
  Future<Voucher> build() async {
    final businessId = ref.watch(activeBusinessIdProvider);
    ref.watch(financeChangedProvider(voucher.kind.topic));
    if (businessId == null) return Completer<Voucher>().future;
    if (_businessId != null && businessId != _businessId) {
      throw const VoucherLeftBusiness();
    }
    _businessId = businessId;
    final cancel = CancelToken();
    ref.onDispose(cancel.cancel);
    final found = await ref
        .read(voucherRepositoryProvider)
        .byId(voucher.id, cancelToken: cancel);
    if (found.kind != voucher.kind) throw const NotThisVoucherKind();
    return found;
  }
}

/// The details were opened in another business than the active one.
class VoucherLeftBusiness implements Exception {
  const VoucherLeftBusiness();
}

/// GET /core/voucher/{id} answered with another kind of voucher.
class NotThisVoucherKind implements Exception {
  const NotThisVoucherKind();
}
