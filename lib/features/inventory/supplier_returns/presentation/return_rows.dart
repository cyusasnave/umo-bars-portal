import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/record_row.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/data/return_models.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/presentation/return_items.dart';

/// A return in the Supplier returns card: "Return for PUV-43" and the total,
/// "Fri 27/11 · by Aimable Nkurunziza", then the items line (two, then "+N
/// more"); the chevron. Read as "title, date, total, items".
///
/// With [leaving] the row fades and its height closes in 250 ms (ease-in),
/// then [onLeft] runs; Reduce Motion skips the animation.
class ReturnRow extends StatefulWidget {
  const ReturnRow({
    super.key,
    required this.ret,
    required this.currency,
    required this.currentYear,
    required this.onTap,
    this.leaving = false,
    this.onLeft,
  });

  final StockReturn ret;
  final String currency;
  final int currentYear;
  final VoidCallback onTap;
  final bool leaving;
  final VoidCallback? onLeft;

  @override
  State<ReturnRow> createState() => _ReturnRowState();
}

class _ReturnRowState extends State<ReturnRow>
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
  void didUpdateWidget(ReturnRow oldWidget) {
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
    final ret = widget.ret;
    final f = UmoDateFormat(l10n, currentYear: widget.currentYear);
    final date = ret.date == null ? null : f.day(ret.date!);
    final by = ret.requestedByFullName;
    final meta = date == null
        ? by
        : by == null
        ? date
        : l10n.returnsRowMeta(date, by);
    final title = returnTitle(l10n, ret);
    final total = formatMoney(ret.total, currency: widget.currency);
    final items = returnItemsLine(l10n, ret);

    Widget row = RecordRow(
      title: title,
      amount: total,
      meta: meta,
      detail: items.isEmpty ? null : items,
      onTap: widget.onTap,
      semanticLabel: [
        title,
        ?date,
        total,
        if (items.isNotEmpty) items,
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
