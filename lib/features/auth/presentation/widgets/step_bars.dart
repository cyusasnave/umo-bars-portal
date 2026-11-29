import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

/// Equal 4 pt bars and "2 of 3" (read as "Step 2 of 3"). Bars up to and
/// including [current] are filled.
class StepBars extends StatelessWidget {
  const StepBars({
    super.key,
    required this.current,
    required this.total,
    this.inactiveColor = AuthColors.stepInactive,
    this.semanticLabel,
  });

  /// 1-based.
  final int current;
  final int total;

  /// [AuthColors.stepInactiveSoft] on sign-up and setup.
  final Color inactiveColor;

  /// Overrides "Step N of M", e.g. "Business setup · step 2 of 5".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label: semanticLabel ?? l10n.authStepOfA11y(current, total),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 18),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Row(
                spacing: 4,
                children: [
                  for (var i = 1; i <= total; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: UmoMotion.select,
                        height: 4,
                        decoration: BoxDecoration(
                          color: i <= current
                              ? AuthColors.stepActive
                              : inactiveColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Text(l10n.authStepOf(current, total), style: AuthType.stepCount),
          ],
        ),
      ),
    );
  }
}
