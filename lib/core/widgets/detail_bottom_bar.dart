import 'package:flutter/widgets.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';

/// A details screen's pinned actions (Canvas 5 voucher details: Slip |
/// Edit): two equal columns 10 pt apart, or [leading] alone when there is
/// no [trailing] (no UPDATE). At the largest text sizes they stack, the
/// primary [trailing] on top. Pass it as `PushedScaffold.bottomBar`.
class DetailBottomBar extends StatelessWidget {
  const DetailBottomBar({super.key, required this.leading, this.trailing});

  /// The secondary action ("Slip").
  final Widget leading;

  /// The primary action ("Edit").
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    if (trailing == null) return leading;
    return ButtonPair(leading: leading, trailing: trailing);
  }
}
