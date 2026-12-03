import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a finance write changed (critic 5). Forms, commands and quick-add
/// sheets bump topics; lists and details watch theirs, so no feature imports
/// another's providers. A voucher kind's topic is `VoucherKind.topic`.
enum FinanceTopic { paymentsMade, paymentsReceived, moneyTransfers, accounts }

/// A counter per topic that only goes up. Put
/// `ref.watch(financeChangedProvider(kind.topic))` in a provider's build (or
/// a listener that refreshes it), so a bump reloads it.
final financeChangedProvider =
    NotifierProvider.family<FinanceChangedNotifier, int, FinanceTopic>(
      FinanceChangedNotifier.new,
    );

class FinanceChangedNotifier extends Notifier<int> {
  FinanceChangedNotifier(this.topic);

  final FinanceTopic topic;

  @override
  int build() => 0;

  void bump() => state++;
}

/// After a write: `ref.financeChanged({kind.topic})` or
/// `ref.financeChanged({FinanceTopic.accounts})`.
extension FinanceChangedRefX on Ref {
  void financeChanged(Iterable<FinanceTopic> topics) {
    for (final topic in topics.toSet()) {
      read(financeChangedProvider(topic).notifier).bump();
    }
  }
}

extension FinanceChangedWidgetRefX on WidgetRef {
  void financeChanged(Iterable<FinanceTopic> topics) {
    for (final topic in topics.toSet()) {
      read(financeChangedProvider(topic).notifier).bump();
    }
  }
}
