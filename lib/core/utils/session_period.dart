import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/utils/period.dart';

/// Which screen a period belongs to, and the preset it starts on.
///
/// ```dart
/// const ordersPeriod = PeriodScope('orders');
/// final period = ref.watch(screenPeriodProvider(ordersPeriod));
/// ref.read(screenPeriodProvider(ordersPeriod).notifier).select(picked);
/// ```
@immutable
class PeriodScope {
  const PeriodScope(this.key, {this.defaultPreset = PeriodPreset.today});

  final String key;

  /// What a business opened for the first time starts on.
  final PeriodPreset defaultPreset;

  @override
  bool operator ==(Object other) =>
      other is PeriodScope &&
      other.key == key &&
      other.defaultPreset == defaultPreset;

  @override
  int get hashCode => Object.hash(key, defaultPreset);

  @override
  String toString() => 'PeriodScope($key)';
}

/// A screen's chosen period for the active business, one per (user,
/// business, scope). Null until the business date T is known for that
/// business.
///
/// Kept in memory for the session (Lock and Unlock keep it; another user
/// forgets it); a business opened for the first time starts on
/// [PeriodScope.defaultPreset]. Presets follow T when it rolls over; custom
/// ranges stay as picked. Each scope is separate from the others and from
/// Home's period.
final screenPeriodProvider =
    NotifierProvider.family<ScreenPeriodNotifier, Period?, PeriodScope>(
      ScreenPeriodNotifier.new,
    );

class ScreenPeriodNotifier extends Notifier<Period?> {
  ScreenPeriodNotifier(this.scope);

  final PeriodScope scope;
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
        _byBusiness[businessId]?.rebase(today) ??
        Period.preset(scope.defaultPreset, today);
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

/// Canvas 4's list periods: each kept for the session per (user, business),
/// separate from Home's, Orders' and each other's. Every list starts on This
/// week (Sunday to Saturday around T), except Pending, which starts on All.
abstract final class InventoryPeriods {
  static const purchases = PeriodScope(
    'inventory.purchases',
    defaultPreset: PeriodPreset.thisWeek,
  );

  /// Purchases' Pending from app tab ("Received · Any day").
  static const pending = PeriodScope(
    'inventory.purchases.pending',
    defaultPreset: PeriodPreset.all,
  );

  static const supplierReturns = PeriodScope(
    'inventory.supplier-returns',
    defaultPreset: PeriodPreset.thisWeek,
  );

  /// One per movement list, keyed by its route
  /// (`InventoryPeriods.movement(kind.route)`).
  static PeriodScope movement(String route) => PeriodScope(
    'inventory.movement:$route',
    defaultPreset: PeriodPreset.thisWeek,
  );
}

/// Canvas 6's report periods (critic 8): one per screen, kept for the session
/// per (user, business), separate from every other screen's. Each starts on
/// All time; the balance sheet starts on As of today (one-date mode, which
/// sends no date). Ledger transactions keep their own, not the list's, and
/// both Charged loans tabs share one.
abstract final class ReportPeriods {
  static const inventory = PeriodScope(
    'reports.inventory',
    defaultPreset: PeriodPreset.allTime,
  );
  static const businessLoans = PeriodScope(
    'reports.business-loans',
    defaultPreset: PeriodPreset.allTime,
  );
  static const clientLoans = PeriodScope(
    'reports.client-loans',
    defaultPreset: PeriodPreset.allTime,
  );
  static const chargedLoans = PeriodScope(
    'reports.charged-loans',
    defaultPreset: PeriodPreset.allTime,
  );
  static const balanceSheet = PeriodScope(
    'reports.balance-sheet',
    defaultPreset: PeriodPreset.today,
  );
  static const incomeStatement = PeriodScope(
    'reports.income-statement',
    defaultPreset: PeriodPreset.allTime,
  );
  static const cashFlow = PeriodScope(
    'reports.cash-flow-statement',
    defaultPreset: PeriodPreset.allTime,
  );
  static const trialBalance = PeriodScope(
    'reports.trial-balance',
    defaultPreset: PeriodPreset.allTime,
  );
  static const generalLedger = PeriodScope(
    'reports.general-ledger',
    defaultPreset: PeriodPreset.allTime,
  );
  static const ledgerTransactions = PeriodScope(
    'reports.ledger-transactions',
    defaultPreset: PeriodPreset.allTime,
  );
}

/// Canvas 5's voucher lists: each kept for the session per (user, business),
/// separate from the others. They start on All, as the portal does (owner,
/// 2/12); the sheet offers [presets] plus a custom range.
abstract final class FinancePeriods {
  static const presets = PeriodPreset.purchases;

  static const paymentsMade = PeriodScope(
    'finance.payments-made',
    defaultPreset: PeriodPreset.all,
  );
  static const paymentsReceived = PeriodScope(
    'finance.payments-received',
    defaultPreset: PeriodPreset.all,
  );
  static const moneyTransfers = PeriodScope(
    'finance.money-transfers',
    defaultPreset: PeriodPreset.all,
  );
}
