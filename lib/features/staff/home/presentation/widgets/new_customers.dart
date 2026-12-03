import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/staff/home/application/staff_home_controller.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/home_rows.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/owner_rows.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_dates.dart';

/// New customers: the 3 newest owners (records combined by account), titled
/// by their customer codes (owner decision 1), with their business count
/// and customer-since date. With the customers gate, "See all" switches to
/// the Customers tab and a row opens that owner's details there. Hidden
/// when there are no customers at all.
class StaffNewCustomersSection extends ConsumerWidget {
  const StaffNewCustomersSection({
    super.key,
    required this.owners,
    required this.onRetry,
  });

  /// Null: the list failed.
  final List<OwnerRow>? owners;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owners = this.owners;
    if (owners != null && owners.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final open = ref.watch(staffAccessProvider).allows(StaffGates.customers);
    return StaffHomeSection(
      title: l10n.staffHomeNewCustomers,
      trailing: open
          ? UmoTextButton(
              label: l10n.staffHomeSeeAll,
              fontSize: 15,
              padding: const EdgeInsetsDirectional.only(start: 8),
              onPressed: () => context.go(Routes.staffCustomers),
            )
          : null,
      child: owners == null
          ? StaffSectionRetry(onRetry: onRetry)
          : StaffRowsCard(
              children: [
                for (final owner in owners)
                  _OwnerRow(
                    owner: owner,
                    onTap: open && owner.accountId.isNotEmpty
                        ? () =>
                              context.go(Routes.staffCustomer(owner.accountId))
                        : null,
                  ),
              ],
            ),
    );
  }
}

/// `.orow` (padding 12 10 12 16, gap 12): the 40 pt '#' avatar, the codes
/// (17/22 500, wrap) with the since date at the right (14/19 tabular), the
/// business count under them, and the chevron when it opens.
class _OwnerRow extends ConsumerWidget {
  const _OwnerRow({required this.owner, required this.onTap});

  final OwnerRow owner;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final since = owner.since;
    final date = since == null ? null : staffDateFormat(context).day(since);
    final businesses = ref.watch(
      staffOwnerBusinessCountProvider(owner.accountId),
    );
    final meta = switch (businesses) {
      AsyncData(:final value) => l10n.staffBusinessCount(value),
      AsyncError() => l10n.staffCustomersBusinessesUnavailable,
      _ => '',
    };
    final title = owner.codesLabel;
    final label = date == null
        ? [title, if (meta.isNotEmpty) meta].join(', ')
        : l10n.staffHomeNewCustomerA11y(title, meta, date);

    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: onTap == null ? null : UmoColors.surfacePressed,
      button: onTap != null,
      semanticLabel: label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
        child: Row(
          spacing: 12,
          children: [
            const StaffCodeAvatar(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 3,
                children: [
                  StaffDLine(
                    title: Text(title, style: staffRowTitle),
                    trailing: date == null
                        ? const SizedBox.shrink()
                        : Text(
                            date,
                            softWrap: false,
                            style: UmoType.hint.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    child: Text(meta, key: ValueKey(meta), style: staffRowMeta),
                  ),
                ],
              ),
            ),
            if (onTap != null) const UmoChevron(),
          ],
        ),
      ),
    );
  }
}

/// `.av` for an owner known by codes only: 40 pt #EFF6FF circle with '#'
/// in #1D4ED8 15/600. Decorative.
class StaffCodeAvatar extends StatelessWidget {
  const StaffCodeAvatar({super.key});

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
          style: UmoType.avatarInitials.copyWith(
            fontSize: 15,
            height: 1,
            fontWeight: FontWeight.w600,
            color: UmoColors.profileInitials,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
