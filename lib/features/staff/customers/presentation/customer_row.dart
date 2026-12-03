import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/staff/customers/application/customers_controller.dart';
import 'package:umo_bars_portal/features/staff/customers/domain/customer_text.dart';
import 'package:umo_bars_portal/features/staff/shared/data/admin_models.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/owner_rows.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/status_tones.dart';

const _tabular = [FontFeature.tabularFigures()];

/// One owner in the Customers card (Canvas 8 `.orow`): the '#' avatar, the
/// customer codes (owner decision 1: names only on the details) with the
/// account status chip, then the business count and the balances, each in
/// its record's own currency. Read as one button.
class CustomerRow extends ConsumerWidget {
  const CustomerRow({super.key, required this.row, required this.onTap});

  final OwnerRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final codes = row.codesLabel.isEmpty
        ? l10n.staffUnknownCustomer
        : row.codesLabel;
    final rawStatus = ownerStatus(row);
    final status = enumLabel(rawStatus);
    final balance = l10n.staffCustomersBalance(ownerBalances(row.records));
    final businesses = row.accountId.isEmpty
        ? const AsyncValue<List<Business>>.data([])
        : ref.watch(staffOwnerBusinessesProvider(row.accountId));
    final count = businesses.value?.length;
    // A reload keeps the old error: show the skeleton until it settles.
    final failed = businesses.hasError && !businesses.isLoading;
    final bizText = count == null
        ? (failed ? l10n.staffCustomersBusinessesUnavailable : '')
        : count == 0
        ? l10n.staffCustomersNoBusinesses
        : l10n.staffBusinessCount(count);
    final label = [
      codes,
      status,
      bizText,
      balance,
    ].where((t) => t.isNotEmpty).join(', ');

    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 10, 12),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  const _CodeAvatar(),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 4,
                      children: [
                        _TitleLine(
                          title: codes,
                          chip: status.isEmpty
                              ? null
                              : StatusChip(
                                  label: status,
                                  tone: staffStatusTone(rawStatus),
                                ),
                        ),
                        _MetaLine(
                          icon: Symbols.storefront_rounded,
                          child: count == null && !failed
                              ? const _MetaSkeleton()
                              : Text(
                                  bizText,
                                  style: count == null
                                      ? _meta.copyWith(
                                          color: UmoColors.textTertiary,
                                        )
                                      : _meta,
                                ),
                        ),
                        _MetaLine(
                          icon: Symbols.account_balance_wallet_rounded,
                          child: Text(
                            balance,
                            style: _meta.copyWith(fontFeatures: _tabular),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const UmoChevron(),
          ],
        ),
      ),
    );
  }
}

/// ACTIVE when any record is active, else the status of the record with the
/// lowest customer code (the board's code-sorted statusOf), whatever order
/// the records arrived in.
String ownerStatus(OwnerRow row) {
  final active = row.records.where((r) => r.isActive);
  if (active.isNotEmpty) return active.first.accountStatus;
  return row.records
      .reduce((a, b) => b.customerCode.compareTo(a.customerCode) < 0 ? b : a)
      .accountStatus;
}

/// Each record's '{currency} {balance}' in code order, joined ' · '; never
/// summed across currencies.
String ownerBalances(List<CustomerRecord> records) {
  final sorted = [...records]
    ..sort((a, b) => a.customerCode.compareTo(b.customerCode));
  return [for (final r in sorted) customerMoney(r.accountBalance, r.currency)]
      .join(' · ');
}

final _meta = UmoType.hint.copyWith(color: UmoColors.tileIcon);

/// The title wrapping at the left and the chip on its baseline at the
/// right; at the accessibility sizes the chip drops under the title.
class _TitleLine extends StatelessWidget {
  const _TitleLine({required this.title, required this.chip});

  final String title;
  final Widget? chip;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      title,
      style: UmoType.bodyStrong.copyWith(fontFeatures: _tabular),
    );
    final chip = this.chip;
    if (chip == null) return text;
    if (umoLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [text, chip],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 12,
      children: [
        Expanded(child: text),
        chip,
      ],
    );
  }
}

/// A 16 pt #71717A glyph on the first line, 6 pt, then [child].
class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.icon, required this.child});

  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final lineHeight = MediaQuery.textScalerOf(context).scale(19);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        SizedBox(
          height: lineHeight,
          child: Center(
            child: Icon(icon, size: 16, color: UmoColors.textTertiary),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

/// The business count while it loads: a 14 pt bar, 90 wide, on the line.
class _MetaSkeleton extends StatelessWidget {
  const _MetaSkeleton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(19),
      child: const Align(
        alignment: AlignmentDirectional.centerStart,
        child: Skeleton(width: 90, height: 14),
      ),
    );
  }
}

/// 40 pt #EFF6FF circle with a #1D4ED8 15 pt 600 '#': rows lead with codes.
class _CodeAvatar extends StatelessWidget {
  const _CodeAvatar();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: UmoColors.primarySubtle,
          shape: BoxShape.circle,
        ),
        child: Text(
          '#',
          textScaler: TextScaler.noScaling,
          style: UmoType.body.copyWith(
            fontSize: 15,
            height: 20 / 15,
            fontWeight: FontWeight.w600,
            color: UmoColors.primaryPressed,
          ),
        ),
      ),
    );
  }
}
