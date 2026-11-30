import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/brand_background.dart';

/// The light auth layout from Canvas 1: photo background, the glass back
/// button floating at the top, a scrolling column (title, subtitle, fields)
/// whose top fades under the header, and a dock (step bars + CTA) that rides
/// above the keyboard.
///
/// Without [cta], [steps] sit alone at the bottom (code and passcode screens:
/// 16 pt above the keyboard, or on the safe area). Pass [body] instead of
/// [title]/[children] for a custom layout such as the centred passcode
/// screens; the header and dock stay.
///
/// With [palette] [AuthPalette.app] it sits on the app's page instead of the
/// photo, its widgets take the zinc colours, and the column comes in with the
/// route's push instead of the step slide.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    this.title,
    this.subtitle,
    this.children = const [],
    this.body,
    this.banner,
    this.onBack,
    this.backLabel,
    this.headerTrailing,
    this.steps,
    this.cta,
    this.secondaryCta,
    this.belowCta,
    this.contentGap = 16,
    this.stepKey,
    this.palette = AuthPalette.auth,
    this.canPop,
  });

  final String? title;
  final String? subtitle;

  /// Below the intro, [contentGap] apart.
  final List<Widget> children;

  /// Replaces the scrolling column; it is laid out below the header.
  final Widget? body;

  /// First in the column, above the title ("No internet connection." card).
  final Widget? banner;

  /// Shows the back button; also handles the system back gesture.
  final VoidCallback? onBack;

  /// "Back" by default; "Back to sign in" where the canvas says so.
  final String? backLabel;

  /// Right side of the header, e.g. Setup's red "Sign out".
  final Widget? headerTrailing;

  /// Usually a [StepBars]: 14 pt above the CTA, or alone at the bottom.
  final Widget? steps;

  /// Usually an [AuthButton].
  final Widget? cta;

  /// Under the CTA, 4 pt apart (Setup's "Pay … now instead").
  final Widget? secondaryCta;

  /// Under the CTA only while the keyboard is down ("New to Umo? …").
  final Widget? belowCta;

  /// 16 on forms, 20 on code screens.
  final double contentGap;

  /// Changing it replays the step-enter slide on the column.
  final Object? stepKey;
  final AuthPalette palette;

  /// Whether Back and the edge swipe may leave without [onBack]; by default
  /// only when there is no [onBack]. True lets the swipe work while the
  /// screen has nothing to lose; [onBack] still runs for the back button.
  final bool? canPop;

  /// Header height: 56, or 64 at the largest text sizes.
  static double headerHeight(BuildContext context) =>
      AuthType.largeText(context) ? 64 : 56;

  /// Where content starts below the safe area: 64, or 72 at the largest
  /// text sizes.
  static double contentInset(BuildContext context) =>
      AuthType.largeText(context) ? 72 : 64;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final safeTop = media.padding.top;
    final keyboard = media.viewInsets.bottom;
    final keyboardUp = keyboard > 0;
    final safeBottom = math.max(media.padding.bottom, 16.0);
    final contentTop = safeTop + contentInset(context);

    // The CTA dock sits below the content; only lone step bars float over it.
    final floatingSteps = cta == null && steps != null;
    // "N of 5" is 13/18 text, so large text makes the lone bars taller.
    final stepsHeight = math.max(
      18.0,
      MediaQuery.textScalerOf(context).scale(13) * 18 / 13,
    );
    final contentBottom = cta != null
        ? 0.0
        : keyboard +
              (floatingSteps
                  ? stepsHeight + (keyboardUp ? 16 : safeBottom)
                  : 0);

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: contentGap,
      children: [
        ?banner,
        if (title != null) AuthIntro(title: title!, subtitle: subtitle),
        ...children,
      ],
    );

    final content = body != null
        ? Padding(
            padding: EdgeInsets.only(top: contentTop, bottom: contentBottom),
            child: body,
          )
        : _EdgeFade(
            top: safeTop,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
              padding: EdgeInsets.fromLTRB(
                20,
                contentTop,
                20,
                contentBottom + 24,
              ),
              child: palette.inApp
                  ? column
                  : StepEnter(key: ValueKey(stepKey), child: column),
            ),
          );

    final scaffold = Scaffold(
      backgroundColor: palette.inApp ? UmoColors.page : AuthColors.page,
      resizeToAvoidBottomInset: false,
      body: BrandBackground(
        tone: palette.inApp ? BrandTone.app : BrandTone.light,
        child: Stack(
          children: [
            // Always a Column, so adding or removing the CTA keeps the
            // content's state.
            Positioned.fill(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _region(1, content)),
                  if (cta != null)
                    _region(
                      2,
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          12,
                          16,
                          keyboard + (keyboardUp ? 12 : safeBottom),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (steps != null)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
                                child: steps,
                              ),
                            cta!,
                            if (secondaryCta != null) ...[
                              const SizedBox(height: 4),
                              secondaryCta!,
                            ],
                            if (belowCta != null && !keyboardUp) ...[
                              const SizedBox(height: 4),
                              belowCta!,
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: safeTop,
              height: headerHeight(context),
              child: _region(
                0,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    spacing: 12,
                    children: [
                      if (onBack != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: AuthBackButton(
                            onTap: onBack!,
                            label: backLabel,
                          ),
                        ),
                      const Spacer(),
                      ?headerTrailing,
                    ],
                  ),
                ),
              ),
            ),
            // Last, so it can come and go without moving the header.
            if (floatingSteps)
              Positioned(
                left: 20,
                right: 20,
                bottom: keyboardUp ? keyboard + 16 : safeBottom,
                child: _region(2, steps!),
              ),
          ],
        ),
      ),
    );

    // Always there (only canPop changes), so hiding Back while busy doesn't
    // rebuild the step: its state, focus and enter slide are kept.
    return PopScope(
      canPop: canPop ?? onBack == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack?.call();
      },
      child: AuthPaletteScope(palette: palette, child: scaffold),
    );
  }

  /// Screen readers go header (0), content (1), dock (2), as on the boards;
  /// the scroll view starts at the top of the screen, so geometry alone would
  /// read the form before Back.
  static Widget _region(double order, Widget child) => Semantics(
    container: true,
    explicitChildNodes: true,
    sortKey: OrdinalSortKey(order),
    child: child,
  );
}

/// 28 pt title and an optional 15 pt subtitle, 6 pt apart.
class AuthIntro extends StatelessWidget {
  const AuthIntro({
    super.key,
    required this.title,
    this.subtitle,
    this.centered = false,
  });

  final String title;
  final String? subtitle;

  /// Passcode screens: centred, max width 320, 8 pt apart.
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final palette = AuthPalette.of(context);
    final align = centered ? TextAlign.center : TextAlign.start;
    final column = Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: centered ? 8 : 6,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: AuthType.title.copyWith(color: palette.text),
            textAlign: align,
            textScaler: AuthType.titleScaler(context),
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: AuthType.subtitle.copyWith(
              color: palette.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            textAlign: align,
          ),
      ],
    );
    return centered
        ? ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: column,
          )
        : column;
  }
}

/// Slides in 32 pt from the right while fading in (380 ms); a plain fade
/// under Reduce Motion. Give it a new key to replay.
class StepEnter extends StatefulWidget {
  const StepEnter({super.key, required this.child});

  final Widget child;

  @override
  State<StepEnter> createState() => _StepEnterState();
}

class _StepEnterState extends State<StepEnter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: UmoMotion.onboardingStep,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _controller,
    curve: UmoMotion.ease,
  );
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = UmoMotion.reduced(context);
    if (_controller.status == AnimationStatus.dismissed) {
      _controller.duration = UmoMotion.of(context, UmoMotion.onboardingStep);
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _t.value.clamp(0, 1),
        child: _reduced
            ? child
            : Transform.translate(
                offset: Offset(32 * (1 - _t.value), 0),
                child: child,
              ),
      ),
    );
  }
}

/// The glass back button: 48 pt target, 44 pt frosted circle, 30 pt chevron;
/// 56 / 56 / 40 at the largest text sizes.
class AuthBackButton extends StatefulWidget {
  const AuthBackButton({super.key, required this.onTap, this.label});

  final VoidCallback onTap;
  final String? label;

  @override
  State<AuthBackButton> createState() => _AuthBackButtonState();
}

class _AuthBackButtonState extends State<AuthBackButton> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    final large = AuthType.largeText(context);
    final circle = large ? 56.0 : 44.0;
    final palette = AuthPalette.of(context);
    return Semantics(
      button: true,
      label: widget.label ?? context.l10n.back,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: () {
          UmoHaptic.light.play();
          widget.onTap();
        },
        child: SizedBox.square(
          dimension: large ? 56 : 48,
          child: Center(
            child: AnimatedScale(
              scale: _down && !reduced ? 0.92 : 1,
              duration: AuthMotion.backPress,
              curve: UmoMotion.ease,
              child: Container(
                width: circle,
                height: circle,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: palette.backButtonShadow,
                ),
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: AnimatedContainer(
                      duration: AuthMotion.backPress,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(
                          alpha: _down ? 0.75 : 0.5,
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.55),
                        ),
                      ),
                      // The 1 pt inner highlight along the top edge.
                      foregroundDecoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment(0, -0.9),
                          colors: [Color(0xE6FFFFFF), Color(0x00FFFFFF)],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 2),
                        child: Icon(
                          Symbols.chevron_left_rounded,
                          size: large ? 40 : 30,
                          weight: 500,
                          color: palette.text,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fades content out under the floating header and over its last 20 pt
/// (the top of the CTA dock, or the bottom of the screen).
class _EdgeFade extends StatelessWidget {
  const _EdgeFade({required this.top, required this.child});

  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        if (!h.isFinite || h <= 0) return child;
        double stop(double y) => (y / h).clamp(0.0, 1.0);
        return ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [
              0,
              stop(math.max(0, top - 14)),
              stop(top + 58),
              stop(h - 20),
              1,
            ],
            colors: const [
              Color(0x00000000),
              Color(0x00000000),
              Color(0xFF000000),
              Color(0xFF000000),
              Color(0x00000000),
            ],
          ).createShader(rect),
          child: child,
        );
      },
    );
  }
}
