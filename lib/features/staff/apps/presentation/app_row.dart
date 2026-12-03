import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/staff/apps/application/apps_providers.dart';
import 'package:umo_bars_portal/features/staff/shared/presentation/staff_type.dart';

/// An application in the Apps card (Canvas 8 ".orow"): the 40 pt #EFF6FF
/// tile with `apps`, the wrapping name over "UMO_BARS · Android · iOS"
/// (15/20 #52525B tabular), the chevron. Read as "{name}, code {code},
/// {platforms}".
class AppRow extends StatelessWidget {
  const AppRow({
    super.key,
    required this.app,
    required this.platformLabels,
    required this.onTap,
  });

  final StaffApplication app;
  final Map<String, String>? platformLabels;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final platforms = [
      for (final link in app.urls) platformLabel(platformLabels, link.platform),
    ].join(' · ');
    final meta = [app.code, if (platforms.isNotEmpty) platforms].join(' · ');
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: context.l10n.staffAppRowA11y(
        app.name,
        app.code,
        platforms,
      ),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
        child: Row(
          spacing: 12,
          children: [
            const AppTile(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(app.name, style: UmoType.bodyStrong),
                  if (meta.isNotEmpty) Text(meta, style: UmoType.metaTabular),
                ],
              ),
            ),
            const UmoChevron(),
          ],
        ),
      ),
    );
  }
}

/// `.apptile`: 40 pt, radius 12, #EFF6FF with `apps` 22 #1D4ED8.
class AppTile extends StatelessWidget {
  const AppTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: StaffTints.app.bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Symbols.apps_rounded, size: 22, color: StaffTints.app.fg),
      ),
    );
  }
}

/// A row that fades and closes its height in 250 ms (ease-in) once
/// [leaving], then calls [onLeft]; Reduce Motion skips the animation.
class LeavingRow extends StatefulWidget {
  const LeavingRow({
    super.key,
    required this.leaving,
    required this.onLeft,
    required this.child,
  });

  final bool leaving;
  final VoidCallback onLeft;
  final Widget child;

  @override
  State<LeavingRow> createState() => _LeavingRowState();
}

class _LeavingRowState extends State<LeavingRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _leave = AnimationController(
    vsync: this,
    duration: UmoMotion.close,
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _leave,
    curve: UmoMotion.easeIn.flipped,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLeave();
  }

  @override
  void didUpdateWidget(LeavingRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeLeave();
  }

  void _maybeLeave() {
    if (!widget.leaving || _started) return;
    _started = true;
    if (UmoMotion.reduced(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _left());
      return;
    }
    _leave.reverse().whenComplete(_left);
  }

  void _left() {
    if (mounted) widget.onLeft();
  }

  @override
  void dispose() {
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.leaving) return widget.child;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: _curve,
          child: SizeTransition(
            sizeFactor: _curve,
            alignment: Alignment.topCenter,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// The count under a list card: 13/18 #71717A tabular, centred, padding
/// 2 0 8 ("3 applications").
class ListCountFooter extends StatelessWidget {
  const ListCountFooter(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 2, 0, 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: UmoType.footnote.copyWith(
          fontSize: 13,
          height: 18 / 13,
          color: UmoColors.textTertiary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Page 1's skeleton in the row's shape: [rows] rows of a tile (when
/// [tile]) and two bars, or (versions) a title, two lines and chips.
class AppsListSkeleton extends StatelessWidget {
  const AppsListSkeleton({
    super.key,
    required this.label,
    this.rows = 3,
    this.tile = true,
    this.chips = false,
  });

  final String label;
  final int rows;
  final bool tile;
  final bool chips;

  static const _widths = [0.62, 0.48, 0.56];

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
    final w = _widths[i % _widths.length];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        spacing: 12,
        children: [
          if (tile) const Skeleton(width: 40, height: 40, radius: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                FractionallySizedBox(
                  widthFactor: w,
                  child: const Skeleton(height: 14),
                ),
                FractionallySizedBox(
                  widthFactor: w - 0.1,
                  child: const Skeleton(height: 12),
                ),
                if (chips)
                  const Row(
                    spacing: 6,
                    children: [
                      Skeleton(width: 52, height: 22, radius: 11),
                      Skeleton(width: 76, height: 22, radius: 11),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
