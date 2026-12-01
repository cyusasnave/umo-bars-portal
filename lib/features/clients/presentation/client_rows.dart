import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/core/widgets/avatar.dart';
import 'package:umo_bars_portal/core/widgets/record_row.dart';
import 'package:umo_bars_portal/features/clients/data/client_models.dart';
import 'package:umo_bars_portal/features/clients/domain/client_rules.dart';

/// A client in the Clients card: 40 pt initials, the wrapping name over the
/// masked phone ("078•••2145", none without a phone), the chevron. Read as
/// "Aline Uwase, phone ending 2145".
///
/// With [leaving] the row fades and its height closes in 250 ms (ease-in),
/// then [onLeft] runs to take it out of the list; Reduce Motion skips the
/// animation.
class ClientRow extends StatefulWidget {
  const ClientRow({
    super.key,
    required this.client,
    required this.onTap,
    this.leaving = false,
    this.onLeft,
  });

  final Client client;
  final VoidCallback onTap;
  final bool leaving;
  final VoidCallback? onLeft;

  @override
  State<ClientRow> createState() => _ClientRowState();
}

class _ClientRowState extends State<ClientRow>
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
  void didUpdateWidget(ClientRow oldWidget) {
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
    final client = widget.client;
    final phone = client.phone;
    final tail = phone == null ? null : phoneTail(phone);
    final label = phone == null
        ? client.name
        : tail == null
        ? '${client.name}, $phone'
        : context.l10n.clientsRowLabel(client.name, tail);

    Widget row = RecordRow(
      title: client.name,
      meta: phone == null ? null : maskClientPhone(phone),
      leading: InitialsAvatar.forName(
        client.name,
        size: 40,
        tone: AvatarTone.client,
      ),
      onTap: widget.onTap,
      semanticLabel: label,
      lineGap: 2,
      minHeight: 64,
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
