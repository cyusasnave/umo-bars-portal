import 'package:intl/intl.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';

final _whole = NumberFormat('#,##0', 'en');
final _cents = NumberFormat('#,##0.00', 'en');

/// A plan amount in full, with separators: `30,000`, and 2 decimals only
/// when the value has them (`9.99`, `1,200.50`). Never abbreviated.
String planAmount(num? value) {
  final v = parseAmount(value);
  return v == v.roundToDouble() ? _whole.format(v) : _cents.format(v);
}

/// `RWF 30,000`, `USD 9.99`: always in the plan's own currency.
String planMoney(String currency, num? value) =>
    '$currency ${planAmount(value)}';

/// A count or size without trailing zeros: `10`, `1,000`, `2.5`.
String planNumber(num value) => value == value.roundToDouble()
    ? _whole.format(value)
    : NumberFormat('#,##0.##', 'en').format(value);

/// '{type} · {cycle}' with the lookup names formatted ('SEMI_ANNUAL' →
/// 'Semi annual'); a missing part is left out, null when both are.
String? planTypeCycle(AppLocalizations l10n, StaffPlan plan) {
  final type = enumLabel(plan.planType);
  final cycle = enumLabel(plan.billingCycle);
  if (type.isEmpty && cycle.isEmpty) return null;
  if (type.isEmpty) return cycle;
  if (cycle.isEmpty) return type;
  return l10n.staffDotJoin(type, cycle);
}

/// The trial chip's words: '14-day trial' or 'No trial'.
String planTrialLabel(AppLocalizations l10n, StaffPlan plan) =>
    plan.trialPeriodDays > 0
    ? l10n.staffPlanTrialDays(plan.trialPeriodDays)
    : l10n.staffPlanNoTrial;
