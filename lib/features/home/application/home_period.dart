import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/utils/period.dart';

/// Home's chosen period for the active business. Null until the business
/// date T is known for that business (first load, or a switch to another
/// business; a refused switch and Unlock keep the T already shown).
///
/// Kept per business in memory for the session (Lock and Unlock keep it;
/// signing out forgets it); a business opened for the first time starts on
/// Today. Presets follow T when it rolls over; custom ranges stay as picked.
/// Orders keeps its own period.
final homePeriodProvider = NotifierProvider<HomePeriodNotifier, Period?>(
  HomePeriodNotifier.new,
);

class HomePeriodNotifier extends Notifier<Period?> {
  final _byBusiness = <String, Period>{};
  String? _userId;

  @override
  Period? build() {
    final userId = ref.watch(
      sessionControllerProvider.select((s) => s.user?.id),
    );
    if (userId != _userId) {
      _byBusiness.clear();
      _userId = userId;
    }
    final businessId = ref.watch(activeBusinessIdProvider);
    final today = ref.watch(businessDateProvider);
    if (businessId == null || today == null) return null;
    final period =
        _byBusiness[businessId]?.rebase(today) ?? Period.today(today);
    _byBusiness[businessId] = period;
    return period;
  }

  /// A tile or the wheels' range from the period sheet. Picking the period
  /// already shown does nothing.
  void select(Period period) {
    final businessId = ref.read(activeBusinessIdProvider);
    if (businessId == null) return;
    _byBusiness[businessId] = period;
    state = period;
  }
}
