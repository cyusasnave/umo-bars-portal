import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a reports write changed (critic 53). The charge form and the revert
/// flow bump topics; Client loans and both Charged loans tabs watch theirs,
/// so no feature imports another's providers.
enum ReportTopic { clientLoans, chargedLoans }

/// A counter per topic that only goes up. A list puts
/// `ref.watch(reportsChangedProvider(ReportTopic.clientLoans))` in its
/// controller's build (or `watchQuery`), so a bump reloads it.
final reportsChangedProvider =
    NotifierProvider.family<ReportsChangedNotifier, int, ReportTopic>(
      ReportsChangedNotifier.new,
    );

class ReportsChangedNotifier extends Notifier<int> {
  ReportsChangedNotifier(this.topic);

  final ReportTopic topic;

  @override
  int build() => 0;

  void bump() => state++;
}

/// After a charge or a revert, whatever the outcome showed:
/// `ref.reportsChanged(ReportTopic.values)`.
extension ReportsChangedRefX on Ref {
  void reportsChanged(Iterable<ReportTopic> topics) {
    for (final topic in topics.toSet()) {
      read(reportsChangedProvider(topic).notifier).bump();
    }
  }
}

extension ReportsChangedWidgetRefX on WidgetRef {
  void reportsChanged(Iterable<ReportTopic> topics) {
    for (final topic in topics.toSet()) {
      read(reportsChangedProvider(topic).notifier).bump();
    }
  }
}
