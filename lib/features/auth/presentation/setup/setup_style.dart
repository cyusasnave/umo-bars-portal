import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/features/auth/data/auth_models.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

/// Setup colours the shared auth tokens don't carry.
abstract final class SetupColors {
  static const hairline = Color(0xFFE9ECF1);
  static const ring = Color(0xFF8190A5);
  static const removeRed = Color(0xFFDC2626);
  static const dark = Color(0xFF0F172A);
  static const undo = Color(0xFF93C5FD);
  static const toastIcon = Color(0xFF86EFAC);
  static const toastBody = Color(0xFFCBD5E1);
  static const toastShadow = Color(0x2E0F172A);
  static const trialFill = Color(0xFFF0FDF4);
  static const alertFill = Color(0xFFFEF2F2);
  static const logoFill = Color(0xFF1E2A6E);
  static const pressed = Color(0xFFF1F5F9);
  static const doneTick = Color(0xFF15803D);
}

/// Inter at the canvas size / line height.
TextStyle setupText(
  double size,
  double line, {
  FontWeight weight = FontWeight.w400,
  Color color = AuthColors.text,
  bool tabular = false,
  double em = 0,
}) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  height: line / size,
  fontWeight: weight,
  letterSpacing: em * size,
  color: color,
  fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
);

/// "KH" from "Kigali Heights Lounge": first letters of the first two words.
String setupInitials(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .take(2)
    .map((w) => w.characters.first.toUpperCase())
    .join();

String setupMoney(num amount, Plan plan) =>
    formatMoney(amount, currency: plan.currency);

/// The portal's per-business price: the matching tier, else the base price.
num setupUnitPrice(Plan plan, int quantity) =>
    plan.tierFor(quantity)?.unitPrice ?? plan.basePrice;

String setupCycle(AppLocalizations l10n, String? raw) {
  final value = (raw ?? '').trim();
  return switch (value.toUpperCase()) {
    'DAILY' || 'DAY' => l10n.setupCycleDay,
    'WEEKLY' || 'WEEK' => l10n.setupCycleWeek,
    'MONTHLY' || 'MONTH' => l10n.setupCycleMonth,
    'QUARTERLY' || 'QUARTER' => l10n.setupCycleQuarter,
    'YEARLY' || 'ANNUALLY' || 'ANNUAL' || 'YEAR' => l10n.setupCycleYear,
    _ => value.toLowerCase(),
  };
}

/// "RWF 30,000 / month"; just the amount when the plan has no cycle.
String setupPriceLine(AppLocalizations l10n, Plan plan, num amount) {
  final money = setupMoney(amount, plan);
  final cycle = setupCycle(l10n, plan.billingCycle);
  return cycle.isEmpty ? money : l10n.setupPlanPrice(money, cycle);
}

/// Today + trialPeriodDays, e.g. "14 December 2026". Kinyarwanda dates use
/// English month names, as Flutter ships no rw date symbols.
String setupTrialEnd(BuildContext context, Plan plan) {
  final now = DateTime.now();
  final end = DateTime(now.year, now.month, now.day + plan.trialPeriodDays);
  final code = Localizations.localeOf(context).languageCode;
  try {
    return DateFormat('d MMMM y', code == 'rw' ? 'en' : code).format(end);
  } catch (_) {
    return DateFormat('d MMMM y', 'en').format(end);
  }
}

/// The 13 pt line under a field. [error] turns it red with the error icon and
/// announces it; the weight stays regular, as on the canvas.
class SetupHelp extends StatelessWidget {
  const SetupHelp(this.text, {super.key, this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final color = error ? AuthColors.danger : AuthColors.textSecondary;
    return Semantics(
      liveRegion: error,
      container: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            if (error)
              SizedBox(
                height: 18,
                child: Icon(Symbols.error_rounded, size: 16, color: color),
              ),
            Expanded(
              child: Text(text, style: AuthType.help.copyWith(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}

/// The red "Not saved yet." card that sits above the main button.
class SetupAlert extends StatelessWidget {
  const SetupAlert({super.key, required this.lead, this.body});

  final String lead;
  final String? body;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: SetupColors.alertFill,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            const Icon(
              Symbols.error_rounded,
              size: 20,
              color: AuthColors.danger,
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: lead,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (body != null) TextSpan(text: ' $body'),
                  ],
                ),
                style: setupText(15, 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// White card with the 1 pt #E9ECF1 inner hairline (16 pt corners).
class SetupCard extends StatelessWidget {
  const SetupCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SetupColors.hairline),
      ),
      child: child,
    );
  }
}

/// The 32 pt spinner, title and body centred on the page ("Confirming your
/// payment", "Payment didn't go through", loading).
class SetupCentreMessage extends StatelessWidget {
  const SetupCentreMessage({
    super.key,
    required this.leading,
    required this.title,
    this.body,
    this.gap = 16,
  });

  final Widget leading;
  final String title;
  final String? body;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [
            leading,
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: setupText(22, 28, weight: FontWeight.w700, em: -0.02),
              ),
            ),
            if (body != null)
              Text(
                body!,
                textAlign: TextAlign.center,
                style: setupText(15, 20, color: AuthColors.textSecondary),
              ),
          ],
        ),
      ),
    );
  }
}
