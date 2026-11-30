import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/home/application/home_controller.dart';
import 'package:umo_bars_portal/features/home/data/home_models.dart';
import 'package:umo_bars_portal/features/home/presentation/sheets/breakdown_sheet.dart';

/// The Credits sheet: the [period] label, [total] (`report.credits`), one
/// card per holder in API order, then "All client loans" (READ on
/// /reports/client-loans), which closes the sheet and opens Reports › Client
/// loans.
Future<void> showCreditsSheet(
  BuildContext context, {
  required Period period,
  required num total,
  required List<CreditHolder> holders,
}) async {
  final router = GoRouter.of(context);
  final next = await showUmoSheet<_CreditsNext>(
    context,
    title: context.l10n.homeCredits,
    padding: breakdownSheetPadding,
    child: _CreditsBody(period: period, total: total, holders: holders),
  );
  if (next == _CreditsNext.clientLoans) router.go(Routes.clientLoans);
}

enum _CreditsNext { clientLoans }

class _CreditsBody extends ConsumerWidget {
  const _CreditsBody({
    required this.period,
    required this.total,
    required this.holders,
  });

  final Period period;
  final num total;
  final List<CreditHolder> holders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currency = ref.watch(currencyCodeProvider);
    final allClientLoans =
        ref.watch(homeAllowsProvider(HomeGates.clientLoans)) == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        SheetTotalHeader(period: period, total: total),
        if (holders.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(l10n.homeNoCredits, style: UmoType.meta),
          ),
        if (holders.isNotEmpty || allClientLoans)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              for (final holder in holders)
                _HolderCard(holder: holder, currency: currency),
              if (allClientLoans)
                UmoButton(
                  label: l10n.homeAllClientLoans,
                  onPressed: () =>
                      Navigator.pop(context, _CreditsNext.clientLoans),
                  kind: UmoButtonKind.tinted,
                  size: UmoButtonSize.compact,
                  expand: true,
                  trailingIcon: Symbols.chevron_right_rounded,
                ),
            ],
          ),
      ],
    );
  }
}

/// One holder (padding 12 16, gap 8): name 17/600 that wraps, the Server or
/// Client tag and the amount, then a "server · note" line per credit.
class _HolderCard extends StatelessWidget {
  const _HolderCard({required this.holder, required this.currency});

  final CreditHolder holder;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tag = holder.isServer
        ? l10n.homeCreditsServerTag
        : l10n.homeCreditsClientTag;
    final amount = formatMoney(holder.amount, currency: currency);
    final name = Text(holder.name, style: UmoType.bodySemibold);
    final chip = StatusChip(
      label: tag,
      tone: holder.isServer ? ChipTone.warning : ChipTone.neutral,
    );
    final value = Text(amount, style: UmoType.amount, softWrap: false);

    final top = LayoutBuilder(
      builder: (context, constraints) {
        if (!_stacks(context, tag, amount, constraints.maxWidth)) {
          return Row(
            spacing: 8,
            children: [
              Expanded(child: name),
              chip,
              value,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            name,
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                chip,
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: value,
                ),
              ],
            ),
          ],
        );
      },
    );

    return Semantics(
      container: true,
      child: UmoCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Semantics(
              label: '${holder.name}, $tag, $amount',
              excludeSemantics: true,
              child: top,
            ),
            for (final credit in holder.credits)
              _CreditLine(credit: credit, currency: currency),
          ],
        ),
      ),
    );
  }

  /// The name goes on its own line, with the tag and amount under it, when
  /// its longest word wouldn't fit beside them: names break only between
  /// words. Always at the accessibility text sizes.
  bool _stacks(BuildContext context, String tag, String amount, double width) {
    if (umoLargeText(context)) return true;
    final bold = MediaQuery.boldTextOf(context);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double measure(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: bold
              ? style.merge(const TextStyle(fontWeight: FontWeight.bold))
              : style,
        ),
        textScaler: scaler,
        textDirection: direction,
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      return w;
    }

    var word = 0.0;
    for (final part in holder.name.split(RegExp(r'\s+'))) {
      if (part.isEmpty) continue;
      final w = measure(part, UmoType.bodySemibold);
      if (w > word) word = w;
    }
    // StatusChip: 12/16 text with 8 pt padding on both sides.
    final chip =
        measure(tag, UmoType.chip.copyWith(fontSize: 12, height: 16 / 12)) + 16;
    final value = measure(amount, UmoType.amount);
    return word + 8 + chip + 8 + value > width;
  }
}

class _CreditLine extends StatelessWidget {
  const _CreditLine({required this.credit, required this.currency});

  final CreditEntry credit;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final server = credit.server.trim();
    final note = credit.note;
    final text = note == null
        ? server
        : server.isEmpty
        ? note
        : context.l10n.homeCreditLine(server, note);
    final amount = formatMoney(credit.amount, currency: currency);
    return Semantics(
      label: text.isEmpty ? amount : '$text, $amount',
      excludeSemantics: true,
      child: SheetAmountLine(
        text: text,
        amount: amount,
        style: UmoType.metaTabular,
        amountStyle: UmoType.metaTabular,
      ),
    );
  }
}
