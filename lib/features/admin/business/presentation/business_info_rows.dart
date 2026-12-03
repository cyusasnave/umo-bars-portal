import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/hour_picker_sheet.dart';
import 'package:umo_bars_portal/features/admin/business/data/business_requests.dart';
import 'package:umo_bars_portal/features/admin/business/presentation/business_logo.dart';

final _labelStyle = UmoType.footnote.copyWith(fontFeatures: const []);
final _valueStyle = UmoType.body.copyWith(
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// A business profile row (".info"): min 64, padding 12 16, gap 12; the
/// 36 pt neutral tile, then the 13/18 #52525B [label] over the 17/22
/// [value], which wraps (never truncated). One node for screen readers:
/// "{label}, {value}". A new value cross-fades in (150 ms).
class LabelledInfoRow extends StatelessWidget implements DetailCardRow {
  const LabelledInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  bool get dividerAbove => true;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$label, $value',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              RowIcon.tile(icon),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 1,
                  children: [
                    Text(label, style: _labelStyle),
                    AnimatedSwitcher(
                      duration: UmoMotion.select,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.centerLeft,
                        children: [...previous, ?current],
                      ),
                      child: Text(
                        value,
                        key: ValueKey(value),
                        style: _valueStyle,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The profile's header card: the 64 pt logo tile, then the name (20/25
/// 600, wraps) over the grey "TIN 108456732" chip, shown only when the
/// business has a TIN. Read as "{name}, TIN {number}".
class BusinessHeaderCard extends StatelessWidget {
  const BusinessHeaderCard({super.key, required this.business});

  final Business business;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tin = business.registrationNumber.trim();
    final chip = tin.isEmpty ? null : l10n.admBizTin(tin);
    final large = umoLargeText(context);
    final tile = BusinessLogoTile(name: business.name, url: business.logo);
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(business.name, style: UmoType.cardTitle),
        if (chip != null) StatusChip(label: chip, tone: ChipTone.muted),
      ],
    );
    return Semantics(
      container: true,
      label: [business.name, ?chip].join(', '),
      excludeSemantics: true,
      child: UmoCard(
        padding: const EdgeInsets.all(16),
        // At the accessibility sizes the logo sits above the name, so the
        // name keeps the card's width.
        child: large
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: [tile, texts],
              )
            : Row(
                spacing: 14,
                children: [
                  tile,
                  Expanded(child: texts),
                ],
              ),
      ),
    );
  }
}

/// The eight rows of the info card, in the portal's order: Address,
/// Contact email, Contact phone, Currency ("Rwandan Franc (RWF)"), Momo
/// code, Momo name, Day ends at ("04:00") and Credit category ("None" when
/// none, or when it was deleted). An empty value reads "-".
class BusinessInfoCard extends StatelessWidget {
  const BusinessInfoCard({super.key, required this.business});

  final Business business;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final b = business;
    String shown(String? value) {
      final v = value?.trim() ?? '';
      return v.isEmpty ? l10n.admBizEmptyValue : v;
    }

    final currency = b.currency;
    final currencyText = currency.code.trim().isEmpty
        ? shown(currency.name)
        : currency.name.trim().isEmpty
        ? currency.code.trim()
        : l10n.admBizCurrencyValue(currency.name.trim(), currency.code.trim());
    final cutoff = normalizeCutoffTime(b.cutoffTime) ?? shown(b.cutoffTime);
    final credit = b.creditCategoryName?.trim();

    return DetailCard(
      children: [
        LabelledInfoRow(
          icon: Symbols.location_on_rounded,
          label: l10n.admBizAddress,
          value: shown(b.address),
        ),
        LabelledInfoRow(
          icon: Symbols.mail_rounded,
          label: l10n.admBizContactEmail,
          value: shown(b.contactEmail),
        ),
        LabelledInfoRow(
          icon: Symbols.call_rounded,
          label: l10n.admBizContactPhone,
          value: shown(b.contactPhone),
        ),
        LabelledInfoRow(
          icon: Symbols.payments_rounded,
          label: l10n.admBizCurrency,
          value: currencyText,
        ),
        LabelledInfoRow(
          icon: Symbols.tag_rounded,
          label: l10n.admBizMomoCode,
          value: shown(b.momoCode),
        ),
        LabelledInfoRow(
          icon: Symbols.badge_rounded,
          label: l10n.admBizMomoName,
          value: shown(b.momoName),
        ),
        LabelledInfoRow(
          icon: Symbols.schedule_rounded,
          label: l10n.admBizDayEndsAt,
          value: cutoff,
        ),
        LabelledInfoRow(
          icon: Symbols.credit_card_rounded,
          label: l10n.admBizCreditCategory,
          value: credit == null || credit.isEmpty ? l10n.admBizNone : credit,
        ),
      ],
    );
  }
}

/// First load: the header card with a 64 pt grey tile and two bars, then
/// the info card's eight rows (36 pt tile and two bars), pulsing.
class BusinessProfileSkeleton extends StatelessWidget {
  const BusinessProfileSkeleton({super.key, required this.semanticLabel});

  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            const UmoCard(
              padding: EdgeInsets.all(16),
              child: Row(
                spacing: 14,
                children: [
                  Skeleton(width: 64, height: 64, radius: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
                        Skeleton(width: 180, height: 18),
                        Skeleton(width: 96, height: 14, radius: 7),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            DetailCard(
              children: [
                for (var i = 0; i < 8; i++)
                  const SizedBox(
                    height: 64,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        spacing: 12,
                        children: [
                          Skeleton(
                            width: 36,
                            height: 36,
                            radius: UmoRadius.tile,
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 6,
                              children: [
                                Skeleton(width: 84, height: 11),
                                Skeleton(width: 160, height: 15),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
