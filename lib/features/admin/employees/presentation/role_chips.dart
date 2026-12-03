import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';

/// The employee form's "EMPLOYEE ROLE" section (Canvas 7 ".sech.caps" +
/// ".qchips"): the caps header, 10 pt, then one sideways row of page
/// [OptionChip]s, edge to edge past the 16 pt gutters, chips 8 apart, a
/// check glyph on each picked one; [error] (the inline error line) 10 pt
/// under it.
///
/// Several roles can be picked: each chip is a checkbox for screen readers
/// ("Cashier, checked") inside the "Employee role" group. While the roles
/// load, five grey pills hold the row; a failed load shows an inline retry,
/// and an empty list says how to add one.
class RoleChips extends StatelessWidget {
  const RoleChips({
    super.key,
    required this.roles,
    required this.selected,
    required this.onToggle,
    required this.onRetry,
    this.error,
  });

  final AsyncValue<List<AdminRole>> roles;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback onRetry;
  final Widget? error;

  static const _placeholderWidths = [104.0, 88.0, 80.0, 96.0, 72.0];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = roles.value;
    final Widget content;
    if (list == null && roles.hasError && !roles.isLoading) {
      content = InlineRetry(
        message: isOfflineError(roles.error)
            ? l10n.noConnectionTitle
            : l10n.empRolesLoadError,
        retryLabel: l10n.tryAgain,
        onRetry: onRetry,
      );
    } else if (list == null) {
      content = Semantics(
        label: l10n.empRolesLoadingA11y,
        child: ExcludeSemantics(
          child: _Bleed(
            horizontal: UmoSpace.gutter,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: UmoSpace.gutter,
                vertical: 2,
              ),
              child: Row(
                spacing: 8,
                children: [
                  for (final width in _placeholderWidths)
                    Skeleton(
                      width: width,
                      height: OptionChip.height,
                      radius: UmoRadius.pill,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    } else if (list.isEmpty) {
      content = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(l10n.empNoRoles, style: UmoType.meta),
      );
    } else {
      // The group Semantics sits inside _Bleed: a box laid out at the
      // trimmed size around it would cut each chip's 48 pt target to 44.
      content = _Bleed(
        horizontal: UmoSpace.gutter,
        vertical: OptionChip.hitSlop - 2,
        // With no error line under it, the bottom band would fall outside
        // this column, so the row keeps it in its own height.
        keepBottom: error == null,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: l10n.empRoleSection,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: UmoSpace.gutter),
            child: Row(
              spacing: 8,
              children: [
                for (final role in list)
                  _RoleChip(
                    key: ValueKey(role.id),
                    name: role.name,
                    selected: selected.contains(role.id),
                    onTap: () => onToggle(role.id),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 22),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: UmoSectionHeader(
              l10n.empRoleSection,
              caps: true,
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
          ),
        ),
        content,
        ?error,
      ],
    );
  }
}

/// One role: an [OptionChip] read as a checkbox, not as a radio.
class _RoleChip extends StatelessWidget {
  const _RoleChip({
    super.key,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      checked: selected,
      label: name,
      onTap: onTap,
      child: ExcludeSemantics(
        child: OptionChip(
          label: name,
          selected: selected,
          onTap: onTap,
          icon: selected ? Symbols.check_rounded : null,
          tone: OptionChipTone.page,
          singleLine: true,
        ),
      ),
    );
  }
}

/// Lays [child] out [horizontal] pt wider on each side and [vertical] pt
/// taller above and below than the room it is given, reports the given
/// width and the trimmed height, and still paints and hit-tests all of it:
/// the row is drawn to the screen edges and each chip keeps its 48 pt
/// target while the row takes the board's 44 pt. Taps in the 16 pt side
/// gutters still miss, since the form's padded column bounds hit tests
/// sideways (as M4's chip row). With [keepBottom] the bottom band stays in
/// the reported height, for a row with nothing under it to take the taps.
class _Bleed extends SingleChildRenderObjectWidget {
  const _Bleed({
    required this.horizontal,
    this.vertical = 0,
    this.keepBottom = false,
    required super.child,
  });

  final double horizontal;
  final double vertical;
  final bool keepBottom;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBleed(horizontal, vertical, keepBottom);

  @override
  void updateRenderObject(BuildContext context, _RenderBleed renderObject) {
    renderObject
      ..horizontal = horizontal
      ..vertical = vertical
      ..keepBottom = keepBottom;
  }
}

class _RenderBleed extends RenderShiftedBox {
  _RenderBleed(this._horizontal, this._vertical, this._keepBottom)
    : super(null);

  double _horizontal;
  double _vertical;
  bool _keepBottom;

  double get _bottom => _keepBottom ? 0 : _vertical;

  set horizontal(double value) {
    if (value == _horizontal) return;
    _horizontal = value;
    markNeedsLayout();
  }

  set vertical(double value) {
    if (value == _vertical) return;
    _vertical = value;
    markNeedsLayout();
  }

  set keepBottom(bool value) {
    if (value == _keepBottom) return;
    _keepBottom = value;
    markNeedsLayout();
  }

  BoxConstraints _childConstraints(BoxConstraints constraints) {
    final width = constraints.maxWidth + _horizontal * 2;
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: constraints.maxHeight + _vertical * 2,
    );
  }

  Size _size(BoxConstraints constraints, Size child) => constraints.constrain(
    Size(
      constraints.maxWidth,
      (child.height - _vertical - _bottom).clamp(0, double.infinity),
    ),
  );

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(
      -_horizontal,
      -_vertical,
    );
    size = _size(constraints, child.size);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _size(constraints, child!.getDryLayout(_childConstraints(constraints)));

  @override
  double computeMinIntrinsicHeight(double width) =>
      (super.computeMinIntrinsicHeight(width + _horizontal * 2) -
              _vertical -
              _bottom)
          .clamp(0, double.infinity);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (super.computeMaxIntrinsicHeight(width + _horizontal * 2) -
              _vertical -
              _bottom)
          .clamp(0, double.infinity);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final area = Rect.fromLTRB(
      -_horizontal,
      -_vertical,
      size.width + _horizontal,
      size.height + _bottom,
    );
    if (!area.contains(position)) return false;
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}
