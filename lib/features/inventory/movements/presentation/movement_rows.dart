import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/quantity.dart';
import 'package:umo_bars_portal/core/widgets/record_row.dart';
import 'package:umo_bars_portal/features/inventory/movements/data/movement_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/movement_kind.dart';

/// "+1 pc", "−2 pc", "0 pc" for a count (signed by isAddition, none when
/// unknown); "2 pc" for a removal. Up to 3 decimals, the unit always.
String movementQuantityText(MovementKind kind, StockMovement m) {
  final q = m.quantity.abs();
  if (!kind.isCount) return formatQuantity(q, unit: m.unit, alwaysUnit: true);
  return formatQuantity(
    m.isReduction ? -q : q,
    unit: m.unit,
    alwaysUnit: true,
    signed: m.isAddition == true,
  );
}

/// Counts: #166534 up, #B91C1C down, #52525B at zero or unknown. Removals:
/// null (the row's #09090B).
Color? movementQuantityColor(MovementKind kind, StockMovement m) {
  if (!kind.isCount) return null;
  final zero = formatQuantity(m.quantity.abs()) == '0';
  if (zero || m.isAddition == null) return UmoColors.textSecondary;
  return m.isReduction ? UmoColors.danger : UmoColors.success;
}

/// "RWF 2,100"; "−RWF 2,200" for a count below the system stock.
String movementValueText(
  MovementKind kind,
  StockMovement m, {
  String currency = 'RWF',
}) {
  final value = m.value.abs();
  return formatMoney(
    kind.isCount && m.isReduction ? -value : value,
    currency: currency,
  );
}

/// "Sat 28/11" (with the year outside the business year), or an em dash
/// when the API sent no date.
String movementDayText(UmoDateFormat f, StockMovement m) =>
    m.date == null ? '—' : f.day(m.date!);

/// A movement in its list card (Canvas 4 Movements .orow): the API name
/// (wraps) and the quantity on line 1, "Sat 28/11 · reason" and the value on
/// line 2, the chevron. No status chip: pending entries read like the
/// others, as on the portal (owner, 1/12). Read as one button: "Mützig 33
/// cl, minus 2 pc, Sat 28/11, Two broken bottles, minus RWF 2,200".
///
/// With [leaving] the row fades and its height closes in 250 ms (ease-in),
/// then [onLeft] runs; Reduce Motion skips the animation.
class MovementRow extends StatefulWidget {
  const MovementRow({
    super.key,
    required this.kind,
    required this.movement,
    required this.dates,
    required this.currency,
    required this.onTap,
    this.leaving = false,
    this.onLeft,
  });

  final MovementKind kind;
  final StockMovement movement;
  final UmoDateFormat dates;
  final String currency;
  final VoidCallback onTap;
  final bool leaving;
  final VoidCallback? onLeft;

  @override
  State<MovementRow> createState() => _MovementRowState();
}

class _MovementRowState extends State<MovementRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _leave = AnimationController(
    vsync: this,
    duration: UmoMotion.close,
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _leave,
    curve: UmoMotion.easeIn.flipped,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLeave();
  }

  @override
  void didUpdateWidget(MovementRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeLeave();
  }

  void _maybeLeave() {
    if (!widget.leaving || _started) return;
    _started = true;
    if (UmoMotion.reduced(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _left());
      return;
    }
    _leave.reverse().whenComplete(_left);
  }

  void _left() {
    if (mounted) widget.onLeft?.call();
  }

  @override
  void dispose() {
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = widget.kind;
    final m = widget.movement;
    final quantity = movementQuantityText(kind, m);
    final value = movementValueText(kind, m, currency: widget.currency);
    final day = movementDayText(widget.dates, m);
    final reason = m.description;
    final meta = reason == null ? day : '$day · $reason';

    Widget row = RecordRow(
      title: m.name,
      amount: quantity,
      amountColor: movementQuantityColor(kind, m),
      meta: meta,
      metaTrailing: value,
      onTap: widget.onTap,
      semanticLabel: [
        m.name,
        spokenSignedText(l10n, quantity),
        day,
        ?reason,
        spokenSignedText(l10n, value),
      ].join(', '),
    );
    if (widget.leaving) {
      row = IgnorePointer(
        child: ExcludeSemantics(
          child: FadeTransition(
            opacity: _curve,
            child: SizeTransition(
              sizeFactor: _curve,
              alignment: Alignment.topCenter,
              child: row,
            ),
          ),
        ),
      );
    }
    return row;
  }
}
