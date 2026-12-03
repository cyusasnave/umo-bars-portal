import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';

/// The left-aligned "+ Add …" text link (".tlink": 44 pt drawn in a 48 pt
/// target, padding-left 4, add 20 + 15/20 600 #2563EB): "Add feature",
/// "Add tier", "Add link", "New permission type". [inline] drops the inset
/// and the alignment, for a link inside a wrapping row.
class AddLink extends StatelessWidget {
  const AddLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.inline = false,
    this.icon = Symbols.add_rounded,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool inline;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final button = UmoTextButton(
      label: label,
      onPressed: onPressed,
      icon: icon,
      fontSize: 15,
      padding: EdgeInsetsDirectional.only(start: inline ? 0 : 4, end: 8),
    );
    if (inline) return button;
    return Align(alignment: AlignmentDirectional.centerStart, child: button);
  }
}
