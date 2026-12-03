import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';

/// A voucher list's two portal filters: the voucher's `ledger` slot
/// (Payment for, Payment from, From account) and its `account` slot
/// (Payment mode, To account).
enum VoucherFilterField { ledger, account }

/// The filter groups of [kind] in the sheet's order (also the chips'):
/// Payment mode then Payment for / from; From account then To account.
List<VoucherFilterField> voucherFilterOrder(VoucherKind kind) =>
    kind == VoucherKind.contra
    ? const [VoucherFilterField.ledger, VoucherFilterField.account]
    : const [VoucherFilterField.account, VoucherFilterField.ledger];

const Object _keep = Object();

/// The applied (or draft) filters, each a ledger name the server
/// contains-matches, sent as the portal sends it.
@immutable
class VoucherFilters {
  const VoucherFilters({this.ledger, this.account});

  static const none = VoucherFilters();

  final String? ledger;
  final String? account;

  static bool _set(String? value) => value != null && value.trim().isNotEmpty;

  String? valueOf(VoucherFilterField field) => switch (field) {
    VoucherFilterField.ledger => ledger,
    VoucherFilterField.account => account,
  };

  int get count =>
      VoucherFilterField.values.where((field) => _set(valueOf(field))).length;

  bool get isEmpty => count == 0;

  /// Pass a value to set it, null to clear it; leave a group out to keep it.
  VoucherFilters copyWith({Object? ledger = _keep, Object? account = _keep}) =>
      VoucherFilters(
        ledger: identical(ledger, _keep) ? this.ledger : ledger as String?,
        account: identical(account, _keep) ? this.account : account as String?,
      );

  VoucherFilters without(VoucherFilterField field) => switch (field) {
    VoucherFilterField.ledger => copyWith(ledger: null),
    VoucherFilterField.account => copyWith(account: null),
  };

  /// The applied chips in [kind]'s sheet order, with the trimmed value.
  List<({VoucherFilterField field, String value})> chips(VoucherKind kind) => [
    for (final field in voucherFilterOrder(kind))
      if (_set(valueOf(field))) (field: field, value: valueOf(field)!.trim()),
  ];

  @override
  bool operator ==(Object other) =>
      other is VoucherFilters &&
      other.ledger == ledger &&
      other.account == account;

  @override
  int get hashCode => Object.hash(ledger, account);
}

/// A kind's applied filters, kept while its list is open (also under a
/// pushed voucher) and dropped when it closes. A business switch clears
/// them, as its ledgers differ.
final voucherFiltersProvider = NotifierProvider.autoDispose
    .family<VoucherFiltersNotifier, VoucherFilters, VoucherKind>(
      VoucherFiltersNotifier.new,
    );

class VoucherFiltersNotifier extends Notifier<VoucherFilters> {
  VoucherFiltersNotifier(this.kind);

  final VoucherKind kind;
  String? _businessId;

  @override
  VoucherFilters build() {
    final businessId = ref.watch(activeBusinessIdProvider);
    final kept = stateOrNull ?? VoucherFilters.none;
    if (businessId == null) return kept;
    final switched = _businessId != null && businessId != _businessId;
    _businessId = businessId;
    return switched ? VoucherFilters.none : kept;
  }

  void apply(VoucherFilters filters) {
    if (filters != state) state = filters;
  }

  void remove(VoucherFilterField field) => apply(state.without(field));

  void clear() => apply(VoucherFilters.none);
}
