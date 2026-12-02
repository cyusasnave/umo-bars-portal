import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';

/// A form section's header (.fhd): the 17/22 600 [title] (" · optional" in
/// 400 #52525B with [optional]), the 14/19 #52525B [subtitle] 2 pt under it,
/// padding 0 4; [action] ("Manage", "Portion sizes", "Scan") sits at the
/// right of the title, see [FormSectionHeader.link]. Sections put their
/// content 10 pt under it.
class FormSectionHeader extends StatelessWidget {
  const FormSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.optional = false,
    this.action,
  });

  final String title;
  final String? subtitle;
  final bool optional;
  final Widget? action;

  /// The board's right-hand ".tlink" (15/20 600 blue, padding-right 0), in a
  /// 48 pt target.
  static Widget link({
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    String? semanticLabel,
  }) => UmoTextButton(
    label: label,
    onPressed: onPressed,
    icon: icon,
    fontSize: 15,
    padding: const EdgeInsets.only(left: 8),
    semanticLabel: semanticLabel,
  );

  @override
  Widget build(BuildContext context) {
    final text = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          Semantics(
            header: true,
            child: Text.rich(
              TextSpan(
                text: title,
                children: [
                  if (optional)
                    TextSpan(
                      text: ' · ${context.l10n.optionalTag}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        color: UmoColors.textSecondary,
                      ),
                    ),
                ],
              ),
              style: UmoType.bodySemibold,
            ),
          ),
          if (subtitle case final subtitle?)
            Text(subtitle, style: UmoType.hint),
        ],
      ),
    );
    final action = this.action;
    if (action == null) return text;
    return Row(
      spacing: 8,
      children: [
        Expanded(child: text),
        action,
      ],
    );
  }
}
