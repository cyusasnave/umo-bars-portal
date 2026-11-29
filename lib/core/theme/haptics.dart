import 'package:flutter/services.dart';

/// The five haptics from the Motion spec. Never the only signal.
enum UmoHaptic {
  none,
  selection,
  light,
  success,
  warning,
  error;

  Future<void> play() async {
    switch (this) {
      case UmoHaptic.none:
        return;
      case UmoHaptic.selection:
        return HapticFeedback.selectionClick();
      case UmoHaptic.light:
        return HapticFeedback.lightImpact();
      case UmoHaptic.success:
        return HapticFeedback.mediumImpact();
      case UmoHaptic.warning:
        return HapticFeedback.heavyImpact();
      case UmoHaptic.error:
        await HapticFeedback.heavyImpact();
        await Future<void>.delayed(const Duration(milliseconds: 90));
        return HapticFeedback.heavyImpact();
    }
  }
}
