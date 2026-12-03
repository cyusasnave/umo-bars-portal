import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';

/// The sticky Save button: "Add payment · RWF 20,000", "Update transfer ·
/// RWF 400,000", or the plain label at RWF 0. The figure changes in place
/// as digits are typed; at the largest text sizes (capped at 2×) the label
/// wraps to centred lines. After a failed upload it reads "Try again". A spinner
/// replaces the label while saving.
class VoucherFormBar extends StatelessWidget {
  const VoucherFormBar({
    super.key,
    required this.kind,
    required this.editing,
    required this.total,
    required this.currency,
    required this.saving,
    required this.onPressed,
    this.retry = false,
  });

  final VoucherKind kind;
  final bool editing;
  final num total;
  final String currency;
  final bool saving;
  final bool retry;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = retry
        ? l10n.tryAgain
        : total > 0
        ? kind.cta(
            l10n,
            formatMoney(total, currency: currency),
            editing: editing,
          )
        : (editing ? kind.updateLabel(l10n) : kind.addLabel(l10n));
    // Capped at 2× like the pickers and the hero, so the sticky bar never
    // outgrows a small screen at the largest sizes.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2,
      child: UmoButton(label: label, loading: saving, onPressed: onPressed),
    );
  }
}
