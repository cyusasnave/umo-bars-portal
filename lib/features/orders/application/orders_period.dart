import 'package:umo_bars_portal/core/utils/session_period.dart';

const ordersPeriodScope = PeriodScope('orders');

/// Orders' period, one for the three tabs: Today for a business opened the
/// first time, kept per business for the session, separate from Home's.
/// Null until T is known.
///
/// ```dart
/// final period = ref.watch(ordersPeriodProvider);
/// ref.read(ordersPeriodProvider.notifier).select(picked);
/// ```
final ordersPeriodProvider = screenPeriodProvider(ordersPeriodScope);
