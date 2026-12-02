import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// The field that opens a picker sheet (.pick: Voucher date, Supplier, Paid
/// from, Date): min 60, radius 16, white with the solid ring (2 pt red on
/// [hasError]), padding 8 12 8 16, gap 12; the 22 pt #71717A [icon], the
/// 12/16 600 #52525B [label] over the 17/22 500 [value] (or the 400 #71717A
/// [placeholder]), an optional 13/18 #52525B [detail] ("Current balance RWF
/// 420,000"), then the chevron. One button for screen readers: "{label},
/// {value}" (or "none selected").
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.placeholder,
    this.detail,
    this.hasError = false,
    this.semanticLabel,
  });

  final IconData icon;
  final String label;
  final String? value;

  /// "Select supplier"; shown while [value] is null.
  final String? placeholder;
  final String? detail;
  final bool hasError;

  /// Null shows the field disabled (while saving).
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    final shown = value ?? placeholder;
    return Pressable(
      onTap: onTap,
      haptic: UmoHaptic.selection,
      scale: 0.98,
      excludeSemantics: true,
      semanticLabel:
          semanticLabel ??
          [label, value ?? context.l10n.noneSelected, ?detail].join(', '),
      child: SolidFieldFrame(
        hasError: hasError,
        minHeight: 60,
        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 2,
          child: Row(
            spacing: 12,
            children: [
              Icon(icon, size: 22, color: UmoColors.textTertiary),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 2,
                  children: [
                    Text(label, style: _labelStyle),
                    if (shown != null)
                      Text(
                        shown,
                        style: value != null ? _valueStyle : _placeholderStyle,
                      ),
                    if (detail case final detail?)
                      Text(detail, style: UmoType.footnote),
                  ],
                ),
              ),
              const Icon(
                Symbols.chevron_right_rounded,
                size: 20,
                color: UmoColors.chevron,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final _labelStyle = UmoType.caption.copyWith(
  fontWeight: FontWeight.w600,
  color: UmoColors.textSecondary,
);

final _valueStyle = UmoType.bodyStrong.copyWith(
  fontFeatures: const [FontFeature.tabularFigures()],
);

final _placeholderStyle = UmoType.body.copyWith(color: UmoColors.textTertiary);
