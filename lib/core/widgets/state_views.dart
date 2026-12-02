import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';

enum StateCardVariant {
  /// M0/M1 look: 56 pt button, 10 pt gaps (splash, placeholders).
  regular,

  /// Home offline/error: padding 28 24, gap 12, 40 pt icon, 20/25 title,
  /// 48 pt r14 button 8 pt lower.
  compact,

  /// Home "No sales yet": 36 pt icon, 17/22 title, 48 pt r12 button 4 pt
  /// lower.
  empty,

  /// List empty and no-results cards (Canvas 3): padding 32 24, gap 10,
  /// 44 pt #A1A1AA icon, 20/25 title, 15/20 tabular body, a 48 pt r12 tinted
  /// action 6 pt lower (or, with [StateCardAction.primary], a 48 pt r16 blue
  /// one 8 pt lower: Products' "Add a product").
  list,

  /// A finished step (Canvas 4 Opening stock "… is set"): padding 28 24,
  /// gap 10, a 40 pt icon (pass [StateCard.iconFill] and its colour), 20/25
  /// title, 15/20 body, a 48 pt r12 tinted action 6 pt lower.
  done,
}

enum StateCardAction {
  /// #EFF6FF / #1D4ED8, 48 pt, radius 12 ("Clear search").
  tinted,

  /// #2563EB / white, 48 pt, radius 16 ("Add a product" with its icon).
  primary,
}

/// One centred card for empty, error and offline views. It is its own
/// semantics node, never merged into the list around it: the title is a
/// header, the body a line of its own, the action a separate button.
///
/// [bare] draws the same content without the card (Clients' "No clients
/// match …", which also has no [body]); the caller adds the 32 pt above it.
///
/// The [StateCardVariant.list] and [StateCardVariant.done] cards take an
/// [actionKind] and an [actionIcon] for their action, and [iconFill] draws
/// the glyph filled (the green check_circle).
class StateCard extends StatelessWidget {
  const StateCard({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.iconColor,
    this.actionLabel,
    this.onAction,
    this.variant = StateCardVariant.regular,
    this.liveRegion = false,
    this.bare = false,
    this.actionKind = StateCardAction.tinted,
    this.actionIcon,
    this.iconFill = false,
  });

  final IconData icon;
  final String title;
  final String? body;

  /// #52525B by default; #A1A1AA for [StateCardVariant.list].
  final Color? iconColor;
  final String? actionLabel;
  final VoidCallback? onAction;
  final StateCardVariant variant;

  /// Announced when it appears (errors, offline), and again when its title
  /// changes.
  final bool liveRegion;
  final bool bare;
  final StateCardAction actionKind;
  final IconData? actionIcon;
  final bool iconFill;

  @override
  Widget build(BuildContext context) {
    final regular = variant == StateCardVariant.regular;
    final empty = variant == StateCardVariant.empty;
    final hasAction = actionLabel != null && onAction != null;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: switch (variant) {
        StateCardVariant.list => _list(hasAction: hasAction),
        StateCardVariant.done => _done(hasAction: hasAction),
        _ => _card(regular: regular, empty: empty, hasAction: hasAction),
      },
    );
  }

  Widget _message({
    required double spacing,
    required bool empty,
    bool tabularBody = false,
  }) {
    final title = Semantics(
      header: true,
      child: WholeWordsText(
        this.title,
        style: empty ? UmoType.bodySemibold : UmoType.cardTitle,
        textAlign: TextAlign.center,
      ),
    );
    final body = this.body == null
        ? null
        : Text(
            this.body!,
            style: tabularBody ? UmoType.metaTabular : UmoType.meta,
            textAlign: TextAlign.center,
          );
    if (!liveRegion) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: spacing,
        children: [title, ?body],
      );
    }
    // iOS reads only a live node's own label, so the flag sits on the merged
    // title and body; a new title gives a new node and is announced again.
    return MergeSemantics(
      key: ValueKey(this.title),
      child: Semantics(
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: spacing,
          children: [title, ?body],
        ),
      ),
    );
  }

  /// The list and done cards' action: tinted 6 pt lower, primary 8.
  Widget _action() {
    if (actionKind == StateCardAction.primary) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: UmoButton.compactPrimary(
          label: actionLabel!,
          onPressed: onAction,
          icon: actionIcon,
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: UmoButton.compactTinted(
        label: actionLabel!,
        onPressed: onAction,
        icon: actionIcon,
      ),
    );
  }

  Widget _glyph(double size, Color color) => ExcludeSemantics(
    child: Icon(icon, size: size, color: color, fill: iconFill ? 1 : null),
  );

  Widget _list({required bool hasAction}) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        _glyph(44, iconColor ?? UmoColors.chevron),
        _message(spacing: 10, empty: false, tabularBody: true),
        if (hasAction) _action(),
      ],
    );
    if (bare) {
      return SizedBox(width: double.infinity, child: content);
    }
    return UmoCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: SizedBox(width: double.infinity, child: content),
    );
  }

  Widget _done({required bool hasAction}) {
    return UmoCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            _glyph(40, iconColor ?? UmoColors.textSecondary),
            _message(spacing: 10, empty: false),
            if (hasAction) _action(),
          ],
        ),
      ),
    );
  }

  Widget _card({
    required bool regular,
    required bool empty,
    required bool hasAction,
  }) {
    return UmoCard(
      padding: regular
          ? const EdgeInsets.fromLTRB(24, 28, 24, 24)
          : const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: regular ? 10 : 12,
        children: [
          ExcludeSemantics(
            child: Icon(
              icon,
              size: empty ? 36 : 40,
              color: iconColor ?? UmoColors.textSecondary,
            ),
          ),
          _message(spacing: regular ? 10 : 12, empty: empty),
          if (hasAction && regular)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: IntrinsicWidth(
                child: UmoButton(label: actionLabel!, onPressed: onAction),
              ),
            ),
          if (hasAction && !regular)
            Padding(
              padding: EdgeInsets.only(top: empty ? 4 : 8),
              child: UmoButton(
                label: actionLabel!,
                onPressed: onAction,
                size: UmoButtonSize.compact,
                radius: empty ? UmoRadius.emptyButton : null,
              ),
            ),
        ],
      ),
    );
  }
}

/// The offline or error card for a failed load (nothing cached is shown).
/// Offline only for real connection failures ([isOfflineError]); a decode
/// failure or an unexpected status reads as "couldn't load". Pass the
/// screen's own copy, e.g. Home's "Couldn't load your figures".
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.error,
    required this.onRetry,
    this.offlineTitle,
    this.offlineBody,
    this.errorTitle,
    this.errorBody,
    this.variant = StateCardVariant.compact,
  });

  final Object error;
  final VoidCallback onRetry;
  final String? offlineTitle;
  final String? offlineBody;
  final String? errorTitle;
  final String? errorBody;
  final StateCardVariant variant;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final offline = isOfflineError(error);
    return StateCard(
      variant: variant,
      liveRegion: true,
      icon: offline ? Symbols.wifi_off_rounded : Symbols.error_rounded,
      iconColor: offline ? UmoColors.textSecondary : UmoColors.danger,
      title: offline
          ? (offlineTitle ?? l10n.noConnectionTitle)
          : (errorTitle ?? l10n.errorTitle),
      body: offline
          ? (offlineBody ?? l10n.noConnectionBody)
          : (errorBody ?? l10n.errorBody),
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
    );
  }
}

/// Skeleton block in the real content's shape, pulsing every 1.2 s
/// (still under Reduce Motion).
class Skeleton extends StatefulWidget {
  const Skeleton({
    super.key,
    this.width,
    required this.height,
    this.radius = 6,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  // Down then back up, each half of the 1.2 s loop.
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: UmoMotion.skeletonPulse ~/ 2,
  );
  late final Animation<double> _opacity = _pulse.drive(
    Tween(begin: 1.0, end: 0.5).chain(CurveTween(curve: Curves.easeInOut)),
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
      opacity: _opacity,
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

/// Real rows arriving after a load: fade in over 200 ms rising 6 pt, each
/// [index] 30 ms after the one above (the stagger stops after six). Reduce
/// Motion shows them at once.
class FadeInRise extends StatefulWidget {
  const FadeInRise({
    super.key,
    required this.child,
    this.index = 0,
    this.rise = UmoMotion.rowRise,
  });

  final Widget child;
  final int index;
  final double rise;

  @override
  State<FadeInRise> createState() => _FadeInRiseState();
}

class _FadeInRiseState extends State<FadeInRise>
    with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: UmoMotion.expand,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _in,
    curve: UmoMotion.ease,
  );
  Timer? _delay;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (UmoMotion.reduced(context)) {
      _in.value = 1;
      return;
    }
    final steps = widget.index.clamp(0, UmoMotion.staggerMax - 1);
    _delay = Timer(UmoMotion.stagger * steps, () {
      if (mounted) _in.forward();
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, widget.rise * (1 - _curve.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// A list card of skeleton rows while page 1 loads, in the record row's
/// shape, under one status node ([label], e.g. "Loading orders"); the blocks
/// are hidden from screen readers.
///
/// Orders (default): 5 rows of 62 pt, padding 14 16, gap 12; two bars at the
/// left (14 and 12 tall, at varying widths) and, with [trailing], an
/// 88 × 14 amount and a 64 × 12 chip at the right. Clients: [avatar] adds a
/// 40 pt circle and the bars sit at 55% and 40% (rows 68 pt); pass
/// `rows: 6, trailing: false`.
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({
    super.key,
    required this.label,
    this.rows = 5,
    this.avatar = false,
    this.trailing = true,
  });

  final String label;
  final int rows;
  final bool avatar;
  final bool trailing;

  static const _titleWidths = [0.70, 0.52, 0.64, 0.58, 0.46];
  static const _metaWidths = [0.55, 0.62, 0.48, 0.60, 0.52];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: UmoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: UmoColors.hairline,
                  ),
                _row(i),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(int i) {
    final title = avatar ? 0.55 : _titleWidths[i % _titleWidths.length];
    final meta = avatar ? 0.40 : _metaWidths[i % _metaWidths.length];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        spacing: 12,
        children: [
          if (avatar) const Skeleton(width: 40, height: 40, radius: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                FractionallySizedBox(
                  widthFactor: title,
                  child: const Skeleton(height: 14),
                ),
                FractionallySizedBox(
                  widthFactor: meta,
                  child: const Skeleton(height: 12),
                ),
              ],
            ),
          ),
          if (trailing)
            const Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 8,
              children: [
                Skeleton(width: 88, height: 14),
                Skeleton(width: 64, height: 12, radius: 11),
              ],
            ),
        ],
      ),
    );
  }
}
