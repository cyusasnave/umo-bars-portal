import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';

/// One centred card for empty, error and offline views.
class StateCard extends StatelessWidget {
  const StateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.iconColor = UmoColors.textSecondary,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color iconColor;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Icon(icon, size: 40, color: iconColor),
          Text(title, style: UmoType.cardTitle, textAlign: TextAlign.center),
          Text(
            body,
            style: UmoType.meta,
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: IntrinsicWidth(
                child: UmoButton(label: actionLabel!, onPressed: onAction),
              ),
            ),
        ],
      ),
    );
  }
}

/// Picks the offline or error card for an API failure; data on screen is never wiped.
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final offline = error is NetworkException || error is TimeoutException;
    return StateCard(
      icon: offline ? Symbols.wifi_off_rounded : Symbols.cloud_off_rounded,
      iconColor: offline ? UmoColors.textSecondary : UmoColors.danger,
      title: offline ? l10n.noConnectionTitle : l10n.errorTitle,
      body: offline ? l10n.noConnectionBody : l10n.errorBody,
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
    );
  }
}

/// Skeleton block in the real content's shape, pulsing every 1.2 s
/// (still under Reduce Motion).
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.width, required this.height, this.radius = 6});

  final double? width;
  final double height;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: UmoMotion.skeletonPulse,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (UmoMotion.reduced(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 1.0, end: 0.55).animate(_pulse),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: UmoColors.skeleton,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}
