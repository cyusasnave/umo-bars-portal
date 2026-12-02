import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';

/// The four stock movements (canvas-movements.json kinds table): one list
/// screen and one form each, parameterised by this.
enum MovementKind {
  /// Stock adjustments (counts): signed changes.
  count('stock-count', 'STOCK_COUNT', MovementRoute.stockAdjustments),
  damage('damage', 'DAMAGE', MovementRoute.damages),
  lost('lost', 'LOST', MovementRoute.losses),
  sample('sample', 'SAMPLE', MovementRoute.samples);

  const MovementKind(this.apiPath, this.category, this.route);

  /// The `{kind}` of /core/stock-adjustment/{kind} and …/{kind}/bulk.
  final String apiPath;

  /// `category` on the rows; never shown.
  final String category;
  final MovementRoute route;

  static MovementKind of(MovementRoute route) =>
      values.firstWhere((k) => k.route == route);

  /// READ / CREATE / DELETE on the kind's own alias.
  AliasGates get gates => route.gates;

  /// The list route (`/inventory/damages`); its form is `Routes.movementNew`.
  String get path => route.path;

  bool get isCount => this == MovementKind.count;

  /// Damages, losses and gifts take stock off.
  bool get isRemoval => !isCount;

  IconData get icon => switch (this) {
    MovementKind.count => Symbols.fact_check_rounded,
    MovementKind.damage => Symbols.heart_broken_rounded,
    MovementKind.lost => Symbols.report_rounded,
    MovementKind.sample => Symbols.redeem_rounded,
  };

  /// "Stock adjustments", "Damages", "Thefts and losses", "Samples and gifts".
  String listTitle(AppLocalizations l10n) => switch (this) {
    MovementKind.count => l10n.movTitleCount,
    MovementKind.damage => l10n.movTitleDamage,
    MovementKind.lost => l10n.movTitleLoss,
    MovementKind.sample => l10n.movTitleSample,
  };

  /// The + button's label and the form's title: "New stock adjustment",
  /// "Record a damage", …
  String formTitle(AppLocalizations l10n) => switch (this) {
    MovementKind.count => l10n.movNewCount,
    MovementKind.damage => l10n.movNewDamage,
    MovementKind.lost => l10n.movNewLoss,
    MovementKind.sample => l10n.movNewSample,
  };

  String formSubtitle(AppLocalizations l10n) => switch (this) {
    MovementKind.count => l10n.movFormSubCount,
    MovementKind.damage => l10n.movFormSubDamage,
    MovementKind.lost => l10n.movFormSubLoss,
    MovementKind.sample => l10n.movFormSubSample,
  };

  /// The form's back chevron: "Back to Damages".
  String formBack(AppLocalizations l10n) => l10n.backTo(listTitle(l10n));

  /// The form's sticky button for [entries] entries.
  String cta(AppLocalizations l10n, int entries) => switch (this) {
    MovementKind.count => l10n.countCta(entries),
    MovementKind.damage => l10n.removalCtaDamage(entries),
    MovementKind.lost => l10n.removalCtaLoss(entries),
    MovementKind.sample => l10n.removalCtaSample(entries),
  };

  String reasonPlaceholder(AppLocalizations l10n) => switch (this) {
    MovementKind.count => l10n.countReasonPlaceholder,
    MovementKind.damage => l10n.removalReasonPlaceholderDamage,
    MovementKind.lost => l10n.removalReasonPlaceholderLoss,
    MovementKind.sample => l10n.removalReasonPlaceholderSample,
  };

  /// The details sheet's destructive link and the passcode sheet's title.
  String deleteLink(AppLocalizations l10n) =>
      isCount ? l10n.movDeleteAdjustment : l10n.movDeleteEntry;

  String deleteTitle(AppLocalizations l10n) =>
      isCount ? l10n.movDeleteAdjustmentTitle : l10n.movDeleteEntryTitle;

  String savedToast(AppLocalizations l10n) => switch (this) {
    MovementKind.count => l10n.movSavedCount,
    MovementKind.damage => l10n.movSavedDamage,
    MovementKind.lost => l10n.movSavedLoss,
    MovementKind.sample => l10n.movSavedSample,
  };

  String deletedToast(AppLocalizations l10n) => switch (this) {
    MovementKind.count => l10n.movDeletedCount,
    MovementKind.damage => l10n.movDeletedDamage,
    MovementKind.lost => l10n.movDeletedLoss,
    MovementKind.sample => l10n.movDeletedSample,
  };

  /// The empty list's title; [period] is 'today', 'yesterday' or anything
  /// else ("in this period").
  String emptyTitle(AppLocalizations l10n, String period) => switch (this) {
    MovementKind.count => l10n.movEmptyCount(period),
    MovementKind.damage => l10n.movEmptyDamage(period),
    MovementKind.lost => l10n.movEmptyLoss(period),
    MovementKind.sample => l10n.movEmptySample(period),
  };
}
