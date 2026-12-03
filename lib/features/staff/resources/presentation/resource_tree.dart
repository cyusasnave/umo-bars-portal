import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/disclosure_row.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/staff/resources/application/resources_providers.dart';
import 'package:umo_bars_portal/features/staff/shared/data/access_requests.dart';

/// The resource tree card (Canvas 8 Resources): one row per top-level
/// resource (type tile, name, "Menu · /orders · 2 children", policy chip),
/// its descendants in the #FAFAFA block under it once [isOpen], each level
/// 16 pt further in. Any row opens [onOpen]. Rows in [leaving] fade and
/// close in 250 ms with what is under them.
class ResourceTreeCard extends StatelessWidget {
  const ResourceTreeCard({
    super.key,
    required this.roots,
    required this.isOpen,
    required this.onToggle,
    required this.onOpen,
    this.leaving = const {},
  });

  final List<ResourceNode> roots;
  final bool Function(ResourceNode root) isOpen;
  final ValueChanged<ResourceNode> onToggle;
  final ValueChanged<ResourceNode> onOpen;
  final Set<String> leaving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = <Widget>[];
    for (final root in roots) {
      rows.add(
        _Leave(
          key: ValueKey(root.id),
          leaving: leaving.contains(root.id),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: rows.isEmpty
                  ? null
                  : const Border(top: BorderSide(color: UmoColors.hairline)),
            ),
            child: _rootRow(l10n, root),
          ),
        ),
      );
    }
    return UmoCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }

  Widget _rootRow(AppLocalizations l10n, ResourceNode root) {
    final meta = resourceMeta(l10n, root, children: true);
    final policy = policyLabel(root);
    final kids = root.children.length;
    final open = kids > 0 && isOpen(root);
    return DisclosureRow(
      semanticLabel: l10n.staffResourceRowA11y(root.name, meta, policy),
      onTap: () => onOpen(root),
      expanded: open,
      onToggle: kids > 0 ? () => onToggle(root) : null,
      toggleLabel: kids == 0
          ? null
          : open
          ? l10n.staffResourceHideChildren(kids, root.name)
          : l10n.staffResourceShowChildren(kids, root.name),
      content: _RootContent(node: root, meta: meta, policy: policy),
      children: [
        for (final (node, parent, depth) in _descendants(root, 1))
          _Leave(
            key: ValueKey(node.id),
            leaving: leaving.contains(node.id) || leaving.contains(parent.id),
            child: DisclosureChildRow(
              title: node.name,
              meta: resourceMeta(l10n, node),
              depth: depth,
              semanticLabel: l10n.staffResourceChildA11y(
                node.name,
                parent.name,
                resourceMeta(l10n, node),
              ),
              onTap: () => onOpen(node),
            ),
          ),
      ],
    );
  }

  /// Depth first, each level by ordering (as the API sorts them).
  static Iterable<(ResourceNode, ResourceNode, int)> _descendants(
    ResourceNode parent,
    int depth,
  ) sync* {
    for (final child in parent.children) {
      yield (child, parent, depth);
      yield* _descendants(child, depth + 1);
    }
  }
}

/// The top-level row's tile and texts: the 36 pt #F4F4F5 tile ('label' for
/// a Label resource, 'menu' otherwise) 2 pt lower, then 3 pt apart the
/// 17/22 500 name (wraps), the 14/19 tabular meta and the policy chip.
class _RootContent extends StatelessWidget {
  const _RootContent({
    required this.node,
    required this.meta,
    required this.policy,
  });

  final ResourceNode node;
  final String meta;
  final String policy;

  @override
  Widget build(BuildContext context) {
    final isLabel = (node.typeName ?? '').toUpperCase() == 'LABEL';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: UmoColors.tile,
              borderRadius: BorderRadius.circular(UmoRadius.tile),
            ),
            child: Icon(
              isLabel ? Symbols.label_rounded : Symbols.menu_rounded,
              size: 20,
              color: UmoColors.tileIcon,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [
              Text(node.name, style: UmoType.bodyStrong),
              Text(meta, style: resourceMetaStyle),
              if (policy.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [StatusChip(label: policy, tone: ChipTone.info)],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// `.rmeta`: 14/19 #52525B, tabular.
final resourceMetaStyle = UmoType.hint.copyWith(
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// The count under the card: "12 resources", 13/18 #71717A tabular,
/// centred, padding 2 0 8.
class ResourceCountLine extends StatelessWidget {
  const ResourceCountLine({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 2, 0, 8),
      child: Text(
        context.l10n.staffResourcesCount(count),
        textAlign: TextAlign.center,
        style: UmoType.footnote.copyWith(color: UmoColors.textTertiary),
      ),
    );
  }
}

/// The empty card (pad 32 24, gap 10): search_off 44 #A1A1AA, the 20/25
/// title and, with [onClear], the "Clear search and date" text link.
class ResourcesEmptyCard extends StatelessWidget {
  const ResourcesEmptyCard({
    super.key,
    required this.title,
    this.icon = Symbols.search_off_rounded,
    this.onClear,
  });

  final String title;
  final IconData icon;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final clear = onClear;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: UmoCard(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            ExcludeSemantics(
              child: Icon(icon, size: 44, color: UmoColors.chevron),
            ),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: UmoType.cardTitle,
              ),
            ),
            if (clear != null)
              UmoTextButton(
                label: context.l10n.staffResourcesClearSearchDate,
                onPressed: clear,
                fontSize: 15,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
          ],
        ),
      ),
    );
  }
}

/// Fades and closes its height in 250 ms once [leaving] (a deleted
/// resource); Reduce Motion closes at once.
class _Leave extends StatefulWidget {
  const _Leave({super.key, required this.leaving, required this.child});

  final bool leaving;
  final Widget child;

  @override
  State<_Leave> createState() => _LeaveState();
}

class _LeaveState extends State<_Leave> with SingleTickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(
    vsync: this,
    duration: UmoMotion.close,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Leave old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (!widget.leaving) {
      _shown.value = 1;
      return;
    }
    if (_shown.status == AnimationStatus.reverse || _shown.value == 0) return;
    if (UmoMotion.reduced(context)) {
      _shown.value = 0;
    } else {
      _shown.animateBack(0, curve: UmoMotion.easeIn);
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.leaving) return widget.child;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: SizeFadeTransition(animation: _shown, child: widget.child),
      ),
    );
  }
}
