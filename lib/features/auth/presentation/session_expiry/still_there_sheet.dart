import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/presentation/unlock/unlock_widgets.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_sheet.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

/// "Still there?" (Canvas 1 · Session about to expire): counts down to
/// [SessionState.sessionEndsAt]. [SessionExpiryListener] opens and closes it;
/// it has no dismiss of its own, so the user picks one of the two actions.
class StillThereSheet extends ConsumerStatefulWidget {
  const StillThereSheet({super.key});

  /// Specs: the sheet shows when the refresh ends in 60 s.
  static const window = Duration(seconds: 60);

  @override
  ConsumerState<StillThereSheet> createState() => _StillThereSheetState();
}

class _StillThereSheetState extends ConsumerState<StillThereSheet> {
  static const _announceAt = {30, 10, 5};

  Timer? _ticker;
  bool _staying = false;
  bool _leaving = false;
  bool _offline = false;
  int? _announced;

  @override
  void initState() {
    super.initState();
    UmoHaptic.warning.play();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  int _secondsLeft(DateTime? endsAt) {
    if (endsAt == null) return 0;
    final left = endsAt.difference(DateTime.now()).inMilliseconds / 1000;
    return left.ceil().clamp(0, StillThereSheet.window.inSeconds);
  }

  void _tick() {
    if (!mounted) return;
    setState(() {});
    final seconds = _secondsLeft(
      ref.read(sessionControllerProvider).sessionEndsAt,
    );
    if (_announceAt.contains(seconds) && _announced != seconds) {
      _announced = seconds;
      SemanticsService.sendAnnouncement(
        View.of(context),
        context.l10n.sessionExpirySecondsLeft(seconds),
        Directionality.of(context),
      );
    }
  }

  Future<void> _stay() async {
    if (_staying || _leaving) return;
    final session = ref.read(sessionControllerProvider.notifier);
    setState(() {
      _staying = true;
      _offline = false;
    });
    // Refreshed or refused: the listener closes this sheet.
    final result = await session.staySignedIn();
    if (!mounted) return;
    setState(() {
      _staying = false;
      _offline = result == RefreshResult.offline;
    });
  }

  Future<void> _signOut() async {
    if (_staying || _leaving) return;
    setState(() => _leaving = true);
    final session = ref.read(sessionControllerProvider.notifier);
    final router = ref.read(appRouterProvider);
    await session.signOut();
    router.go(Routes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final endsAt = ref.watch(
      sessionControllerProvider.select((s) => s.sessionEndsAt),
    );
    final seconds = _secondsLeft(endsAt);
    final clock =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    final window = StillThereSheet.window.inSeconds;

    return PopScope(
      canPop: false,
      child: AuthSheet(
        title: l10n.sessionExpiryTitle,
        semanticLabel: l10n.sessionExpirySheetLabel,
        bodyWidget: _Body(text: l10n.sessionExpiryBody(clock), clock: clock),
        actions: [
          Semantics(
            label: l10n.sessionExpiryProgressLabel,
            value: l10n.sessionExpirySecondsLeft(seconds),
            excludeSemantics: true,
            child: _Progress(value: seconds / window),
          ),
          if (_offline)
            SheetNotice(
              lead: l10n.authNoConnectionLead,
              body: l10n.sessionExpiryNoConnectionBody,
            ),
          // The canvas spaces these two 4 pt apart, the sheet's actions 8.
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                AuthButton(
                  label: l10n.sessionExpiryStay,
                  loading: _staying,
                  onPressed: _leaving ? null : _stay,
                ),
                AuthTextButton(
                  label: l10n.authSignOut,
                  color: AuthColors.primary,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  onPressed: _staying || _leaving ? null : _signOut,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Your sign-in ends in **0:42** for security. …"
class _Body extends StatelessWidget {
  const _Body({required this.text, required this.clock});

  final String text;
  final String clock;

  @override
  Widget build(BuildContext context) {
    final style = AuthType.subtitle.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final at = text.indexOf(clock);
    if (at < 0) return Text(text, style: style);
    // Canvas 9: each tick cross-fades in 150 ms; Reduce Motion swaps in place.
    final number = AnimatedSwitcher(
      duration: UmoMotion.reduced(context) ? Duration.zero : UmoMotion.select,
      child: Text(
        clock,
        key: ValueKey(clock),
        // The WidgetSpan already scales its child with the text.
        textScaler: TextScaler.noScaling,
        style: style.copyWith(
          color: AuthColors.text,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    // One node, as before the clock became a widget.
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: text.substring(0, at)),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: number,
            ),
            TextSpan(text: text.substring(at + clock.length)),
          ],
        ),
        style: style,
      ),
    );
  }
}

/// 6 pt bar, #E2E8F0 track, #2563EB fill shrinking each second.
class _Progress extends StatelessWidget {
  const _Progress({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: Container(
        height: 6,
        color: AuthColors.progressTrack,
        alignment: AlignmentDirectional.centerStart,
        child: AnimatedFractionallySizedBox(
          duration: UmoMotion.reduced(context)
              ? Duration.zero
              : const Duration(seconds: 1),
          widthFactor: value.clamp(0.0, 1.0),
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AuthColors.primary,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    );
  }
}
