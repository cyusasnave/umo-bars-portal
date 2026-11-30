import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/l10n/locale_controller.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/features/auth/presentation/welcome/language_sheet.dart';
import 'package:umo_bars_portal/features/auth/presentation/welcome/welcome_tiles.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/brand_background.dart';

/// First launch: the brand-blue page with the language switch, the floating
/// tiles, the headline and "Get started" (DESIGN rule 16). The route's fade is
/// the hand-off cross-fade from the splash.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  // Preserve: Reduce Motion gets its own 200 ms fades, not a sped-up drop.
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  );
  bool _started = false;
  bool _leaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _entrance
      ..duration = UmoMotion.reduced(context)
          ? WelcomeEntrance.reducedLength
          : WelcomeEntrance.length
      ..forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  Future<void> _getStarted() async {
    if (_leaving) return;
    _leaving = true;
    await ref.read(sessionControllerProvider.notifier).markWelcomeSeen();
    if (mounted) context.go(Routes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reduced = UmoMotion.reduced(context);
    final insets = MediaQuery.paddingOf(context);
    // The canvas bar sits at 54 and the button 30 from the bottom on a
    // 393 × 852 phone; elsewhere they follow the safe area.
    final barTop = math.min(insets.top, 54.0);
    final bottomGap = insets.bottom > 34 ? insets.bottom : 30.0;

    return Scaffold(
      backgroundColor: AuthColors.brandBlue,
      body: BrandBackground(
        tone: BrandTone.brand,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: barTop),
                    const _TopBar(),
                    Expanded(
                      child: WelcomeTiles(
                        entrance: _entrance,
                        reduced: reduced,
                      ),
                    ),
                    _Intro(entrance: _entrance, reduced: reduced),
                    const SizedBox(height: 48),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: AuthButton(
                        label: l10n.welcomeGetStarted,
                        kind: AuthButtonKind.gold,
                        trailingIcon: Symbols.arrow_forward_rounded,
                        onPressed: _getStarted,
                      ),
                    ),
                    SizedBox(height: bottomGap),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = LanguageOption.of(ref.watch(localeControllerProvider));
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 8),
        child: Row(
          children: [
            const BrandMark(width: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Pressable(
                  onTap: () => showLanguageSheet(context),
                  haptic: UmoHaptic.selection,
                  semanticLabel: context.l10n.welcomeLanguageButtonA11y(
                    language.name,
                  ),
                  child: ExcludeSemantics(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            const Icon(
                              Symbols.language_rounded,
                              size: 20,
                              opticalSize: 24,
                              color: AuthColors.onPrimary,
                            ),
                            Flexible(
                              child: Text(
                                language.name,
                                textScaler: MediaQuery.textScalerOf(context)
                                    .clamp(maxScaleFactor: 2),
                                style: AuthType.link.copyWith(
                                  color: AuthColors.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Icon(
                              Symbols.expand_more_rounded,
                              size: 18,
                              opticalSize: 24,
                              color: AuthColors.onPrimary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.entrance, required this.reduced});

  final AnimationController entrance;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AnimatedBuilder(
      animation: entrance,
      builder: (context, child) {
        final (opacity, dy) = WelcomeEntrance.text(
          WelcomeEntrance.elapsed(entrance),
          reduced: reduced,
        );
        return Opacity(
          opacity: opacity,
          child: Transform.translate(offset: Offset(0, dy), child: child),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.welcomeHeadline,
                // Same cap as the large-text title, so words never split.
                textScaler: AuthType.titleScaler(context),
                style: AuthType.title.copyWith(
                  fontSize: 44,
                  height: 46 / 44,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.04 * 44,
                  color: AuthColors.onPrimary,
                ),
              ),
            ),
            Text(
              l10n.welcomeSubtitle,
              style: AuthType.body.copyWith(color: AuthColors.welcomeSubtitle),
            ),
          ],
        ),
      ),
    );
  }
}
