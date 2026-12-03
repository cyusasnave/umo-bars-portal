import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';

/// The count under a list card ("6 employees", "5 roles"): 13/18 #71717A
/// tabular, centred, wrapping at large text sizes. It sits [gap] under the
/// card (the boards' 14 pt column gap) with the boards' 2 pt above and 8 pt
/// below. Pass the ICU plural (`l10n.empCount(total)`); counts come from
/// `totalElements` or the unpaged list's length, never from rows on screen.
class ListCountFooter extends StatelessWidget {
  const ListCountFooter(this.text, {super.key, this.gap = 14});

  final String text;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, gap + 2, 16, 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: UmoType.footnote.copyWith(color: UmoColors.textTertiary),
      ),
    );
  }
}
