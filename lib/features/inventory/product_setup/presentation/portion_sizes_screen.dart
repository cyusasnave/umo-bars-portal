import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/controls/segmented_control.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_alert.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/application/portion_sizes_editor.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/presentation/categories_screen.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/presentation/portion_helper_sheet.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/presentation/portion_size_sheet.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

/// The bottles "What this gives you" works out for: 700 ml, 750 ml, 1 L.
const _bottles = [(700, '700 ml'), (750, '750 ml'), (1000, '1 L')];

/// The toast's lift over the sticky bar (12 + 56 + 12 pt).
const _overBar = 80.0;

/// Portion sizes (Canvas 4): a drill-down from Products' Product setup (tab
/// bar kept), or over the product form ([tabBar] false). Each size opens its
/// sheet; every change waits for one "Save changes" (UPDATE). "What this
/// gives you" works the sizes out for a 700 ml, 750 ml or 1 L bottle.
class PortionSizesScreen extends ConsumerStatefulWidget {
  const PortionSizesScreen({super.key, this.tabBar = true});

  /// False when opened over the product form.
  final bool tabBar;

  @override
  ConsumerState<PortionSizesScreen> createState() => _PortionSizesScreenState();
}

class _PortionSizesScreenState extends ConsumerState<PortionSizesScreen> {
  int _bottle = 750;
  bool _inFlow = false;

  PortionSizesEditor get _editor =>
      ref.read(portionSizesEditorProvider.notifier);

  void _toast(String message, {bool error = false, bool overBar = false}) {
    final base = widget.tabBar ? 104.0 : 34.0;
    showUmoToast(
      context,
      message,
      error: error,
      bottom: base + (overBar ? _overBar : 0),
    );
  }

  Future<void> _open(String key) async {
    if (_inFlow) return;
    final row = _editor.row(key);
    if (row == null) return;
    _inFlow = true;
    try {
      final result = await runPortionSizeFlow(
        context,
        row: row,
        nameTaken: (name) => _editor.nameTaken(key, name),
      );
      if (!mounted) return;
      switch (result) {
        case PortionApplied(row: final draft):
          _editor.apply(draft);
        case PortionRemoved():
          _editor.remove(key);
          final l10n = context.l10n;
          final name = row.unnamed ? l10n.portionNew : row.name.trim();
          if (!row.isNew) {
            _toast(
              row.linked > 0
                  ? l10n.portionWillBeRemovedUsed(name)
                  : l10n.portionWillBeRemoved(name),
              overBar: true,
            );
          }
        case null:
      }
    } finally {
      _inFlow = false;
    }
  }

  void _add() {
    final key = _editor.add();
    unawaited(_open(key));
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final result = await _editor.save();
    if (!mounted) return;
    switch (result) {
      case PortionSaveResult.saved:
        unawaited(UmoHaptic.success.play());
        _toast(l10n.portionSavedToast);
      case PortionSaveResult.unnamed:
        unawaited(UmoHaptic.error.play());
        _toast(l10n.portionCheckHighlighted, error: true, overBar: true);
      case PortionSaveResult.confirm:
        unawaited(UmoHaptic.warning.play());
      case PortionSaveResult.failed:
        unawaited(UmoHaptic.error.play());
    }
  }

  Future<void> _onPopInvoked(bool didPop, Object? _) async {
    if (didPop) return;
    final discard = await showUmoDiscardPrompt(context);
    if (discard && mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(portionSizesEditorProvider);
    final canEdit =
        ref.watch(allowsProvider(InventoryGates.portionSizesEdit)) == true;
    final rows = state.rows;
    final dirty = state.dirty;

    return PopScope<Object?>(
      canPop: !dirty || state.saving,
      onPopInvokedWithResult: _onPopInvoked,
      child: PushedScaffold(
        title: l10n.portionSizesTitle,
        subtitle: l10n.portionSizesSubtitle,
        subtitleGap: 4,
        tabBar: widget.tabBar,
        backLabel: productSetupBackLabel(context, tabBar: widget.tabBar),
        spacing: 22,
        onRefresh: rows != null && !dirty ? _editor.refresh : null,
        animateBottomBar: true,
        bottomBarBacking: true,
        bottomBar: canEdit && rows != null && dirty
            ? _SaveBar(state: state, onSave: _save)
            : null,
        children: _body(state, canEdit: canEdit),
      ),
    );
  }

  List<Widget> _body(PortionSizesState state, {required bool canEdit}) {
    final l10n = context.l10n;
    final rows = state.rows;
    if (rows == null) {
      if (state.loadError != null && !state.loading) {
        return [
          ErrorStateView(
            error: state.loadError!,
            onRetry: () => unawaited(_editor.refresh()),
            offlineBody: l10n.portionSizesOfflineBody,
            errorTitle: l10n.portionSizesErrorTitle,
          ),
        ];
      }
      return [
        ListSkeleton(label: l10n.listLoadingA11y, rows: 4, trailing: false),
      ];
    }

    final named = [
      for (final r in rows)
        if (!r.unnamed) r,
    ];
    return [
      if (state.loadError != null && !state.loading)
        InlineNotice(
          lead: isOfflineError(state.loadError)
              ? l10n.listRefreshOfflineLead
              : l10n.listRefreshFailedLead,
          body: l10n.listRefreshStaleBody,
          actionLabel: state.dirty ? null : l10n.tryAgain,
          onAction: state.dirty ? null : () => unawaited(_editor.refresh()),
        ),
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: l10n.portionYourPortions,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            FormSectionHeader(
              title: l10n.portionYourPortions,
              subtitle: l10n.portionYourPortionsHint,
            ),
            UmoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: UmoColors.hairline,
                      ),
                    _PortionRowTile(
                      key: ValueKey(rows[i].key),
                      row: rows[i],
                      highlight: state.tried && rows[i].unnamed,
                      onTap: canEdit && !state.saving
                          ? () => unawaited(_open(rows[i].key))
                          : null,
                    ),
                  ],
                ],
              ),
            ),
            if (canEdit)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: UmoTextButton(
                  label: l10n.portionAdd,
                  icon: Symbols.add_rounded,
                  fontSize: 15,
                  padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 8, 0),
                  onPressed: state.saving ? null : _add,
                ),
              ),
          ],
        ),
      ),
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: l10n.portionGivesTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            FormSectionHeader(
              title: l10n.portionGivesTitle,
              subtitle: l10n.portionGivesHint,
            ),
            UmoSegmentedControl<int>(
              segments: [for (final (ml, label) in _bottles) (ml, label)],
              value: _bottle,
              onChanged: (ml) => setState(() => _bottle = ml),
              semanticLabel: l10n.productBottleSize,
            ),
            if (named.isNotEmpty)
              UmoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < named.length; i++) ...[
                      if (i > 0)
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: UmoColors.hairline,
                        ),
                      _GivesRow(row: named[i], bottle: _bottle),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    ];
  }
}

/// The sticky bar while something is unsaved: the notice of a save that
/// stopped part-way, the amber confirm line, then "Save changes".
class _SaveBar extends StatelessWidget {
  const _SaveBar({required this.state, required this.onSave});

  final PortionSizesState state;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = state.saveError;
    final used = state.usedChanges;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (error != null)
          InlineNotice(
            lead: l10n.portionSavePartialLead,
            body: switch (error) {
              // Sent but unanswered: it may have saved (critic 52).
              TimeoutException() => l10n.formUnknownOutcome,
              _ when isOfflineError(error) => l10n.formOfflineNotSaved,
              ApiException(:final message?) when error is! ServerException =>
                message,
              _ => l10n.formCouldntSave,
            },
          ),
        if (state.confirmArmed && used.isNotEmpty)
          AmberLine(
            text: l10n.portionUsedConfirm(
              used.fold<int>(0, (t, r) => t + r.linked),
              used.map((r) => r.name.trim()).join(', '),
            ),
          ),
        UmoButton(
          label: l10n.saveChanges,
          loading: state.saving,
          onPressed: onSave,
        ),
      ],
    );
  }
}

/// ".orow": the name (or "New portion", red after a Save with it unnamed),
/// its description, "Used by N products", the blue "Not saved" chip on new
/// rows, and a chevron when it opens its sheet (UPDATE).
class _PortionRowTile extends StatelessWidget {
  const _PortionRowTile({
    super.key,
    required this.row,
    required this.highlight,
    this.onTap,
  });

  final PortionRow row;
  final bool highlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = row.unnamed ? l10n.portionNew : row.name.trim();
    final description = describePortion(l10n, row);
    final used = row.linked > 0 ? l10n.portionUsedBy(row.linked) : null;
    final large = umoLargeText(context);
    final chip = StatusChip(label: l10n.portionNotSaved, tone: ChipTone.info);
    final content = Padding(
      padding: EdgeInsets.fromLTRB(16, 12, onTap == null ? 16 : 10, 12),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(
                  name,
                  style: UmoType.bodyStrong.copyWith(
                    color: highlight ? UmoColors.danger : null,
                  ),
                ),
                Text(description, style: UmoType.meta),
                if (used != null)
                  Text(
                    used,
                    style: UmoType.caption.copyWith(
                      fontSize: 13,
                      height: 18 / 13,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                if (row.isNew && large) chip,
              ],
            ),
          ),
          if (row.isNew && !large) chip,
          if (onTap != null) const UmoChevron(),
        ],
      ),
    );
    final label = [
      name,
      description,
      ?used,
      if (row.isNew) l10n.portionNotSaved,
    ].join(', ');
    if (onTap == null) {
      return Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: content,
      );
    }
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: label,
      excludeSemantics: true,
      child: content,
    );
  }
}

/// One "What this gives you" row for [bottle] ml: the name, then how many
/// per bottle over the ml each (amber when the size is missing or bigger
/// than the bottle).
class _GivesRow extends StatelessWidget {
  const _GivesRow({required this.row, required this.bottle});

  final PortionRow row;
  final int bottle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (String top, String bottom, bool warn) = switch (row.measure) {
      PortionMeasure.whole => (
        l10n.portionOnePerBottle,
        formatMl(bottle),
        false,
      ),
      PortionMeasure.share when (row.shareParts ?? 0) > 0 => (
        l10n.productPortionPerBottle(formatCount(row.shareParts!)),
        l10n.portionMlEach(formatCount((bottle / row.shareParts!).round())),
        false,
      ),
      PortionMeasure.fixed when row.sizeMl != null && row.sizeMl! > bottle => (
        l10n.pfBiggerThanBottle,
        formatMl(row.sizeMl!),
        true,
      ),
      PortionMeasure.fixed when (row.sizeMl ?? 0) > 0 => (
        l10n.productPortionPerBottle(
          formatCount((bottle / row.sizeMl! + 1e-9).floor()),
        ),
        l10n.portionMlEach(mlFigure(row.sizeMl!)),
        false,
      ),
      _ => (l10n.portionAddSize, l10n.portionSetMlAbove, true),
    };
    final name = row.name.trim();
    final tabular = const [FontFeature.tabularFigures()];
    return Semantics(
      container: true,
      label: [name, top, bottom].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Wrap(
          spacing: 12,
          runSpacing: 4,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 120),
              child: Text(
                name,
                style: UmoType.bodyStrong.copyWith(fontFeatures: tabular),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 2,
              children: [
                Text(
                  top,
                  textAlign: TextAlign.end,
                  style: UmoType.amount.copyWith(
                    color: warn ? UmoColors.glyphAmber : null,
                  ),
                ),
                Text(
                  bottom,
                  textAlign: TextAlign.end,
                  style: UmoType.hint.copyWith(
                    fontSize: 13,
                    height: 18 / 13,
                    fontFeatures: tabular,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
