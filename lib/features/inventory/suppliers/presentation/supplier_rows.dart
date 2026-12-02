import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/core/widgets/record_row.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';

/// A supplier in the Suppliers card (Canvas 4): the 40 pt #F4F4F5 circle
/// with local_shipping, the wrapping name over "0788 300 100 · TIN 100 004
/// 211" (the phone grouped when it is 10 digits; the TIN only when there is
/// one), the chevron. Read as "{name}, {phone}".
///
/// With [leaving] the row fades and its height closes in 250 ms (ease-in),
/// then [onLeft] runs; Reduce Motion skips the animation.
class SupplierRow extends StatefulWidget {
  const SupplierRow({
    super.key,
    required this.supplier,
    required this.onTap,
    this.leaving = false,
    this.onLeft,
  });

  final Supplier supplier;
  final VoidCallback onTap;
  final bool leaving;
  final VoidCallback? onLeft;

  @override
  State<SupplierRow> createState() => _SupplierRowState();
}

class _SupplierRowState extends State<SupplierRow>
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
  void didUpdateWidget(SupplierRow oldWidget) {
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
    final supplier = widget.supplier;
    final phone = displayContactPhone(supplier.phone);
    final tin = supplier.tin;
    final meta = tin == null ? phone : context.l10n.supplierRowTin(phone, tin);

    Widget row = RecordRow(
      title: supplier.name,
      meta: meta.isEmpty ? null : meta,
      leading: const RowIcon.circle(Symbols.local_shipping_rounded, size: 40),
      onTap: widget.onTap,
      semanticLabel: phone.isEmpty ? supplier.name : '${supplier.name}, $phone',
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
