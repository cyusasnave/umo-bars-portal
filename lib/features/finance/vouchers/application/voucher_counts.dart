import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/count.dart';
import 'package:umo_bars_portal/core/finance/finance_changed.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_repository.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_requests.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';

/// Every voucher of a kind (no period, search or filter; size=1): tells
/// "No payments made yet" from "Nothing in this period" when a narrowed
/// page 1 is empty (critic 18). Watch it only then; re-read after
/// `financeChanged(kind.topic)` and on `ref.invalidate`.
final voucherTotalProvider = FutureProvider.autoDispose
    .family<BusinessCount?, VoucherKind>((ref, kind) async {
      final businessId = ref.watch(activeBusinessIdProvider);
      final allowed = ref.watch(allowsProvider(kind.gates.read)) ?? false;
      ref.watch(financeChangedProvider(kind.topic));
      if (businessId == null || !allowed) return null;
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      final count = await ref
          .read(voucherRepositoryProvider)
          .count(kind, voucherListParams(size: 1), cancelToken: cancel);
      return (businessId: businessId, count: count);
    }, retry: noProviderRetry);

/// The kind's total for the active business: null while unknown or for
/// another business; [VoucherTotal.failed] when it couldn't be read.
final voucherTotalValueProvider = Provider.autoDispose
    .family<VoucherTotal, VoucherKind>((ref, kind) {
      final businessId = ref.watch(activeBusinessIdProvider);
      final value = ref.watch(voucherTotalProvider(kind));
      if (value.hasError && !value.isLoading) return VoucherTotal.failed;
      final data = value.value;
      if (businessId == null || data == null || data.businessId != businessId) {
        return VoucherTotal.unknown;
      }
      return data.count == 0 ? VoucherTotal.none : VoucherTotal.some;
    });

enum VoucherTotal {
  /// Still loading.
  unknown,

  /// The kind has no voucher at all: first use.
  none,

  /// At least one voucher, outside the current period or filters.
  some,

  /// The count failed: read it as [some] ("Nothing in this period" offers
  /// Show all, which answers either way).
  failed,
}
