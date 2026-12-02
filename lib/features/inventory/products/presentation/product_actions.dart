import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/products/application/product_commands.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';

/// What the details screen pops with when its product left (deleted here,
/// or found gone): Products lets the row leave, shows the toast and reads
/// everything again.
@immutable
class ProductRemoved {
  const ProductRemoved(this.product, {required this.deleted});

  final Product product;

  /// False when the server no longer had it (404).
  final bool deleted;
}

/// What the details ⋯ sheet may offer (hidden, never dimmed).
typedef ProductActionGates = ({bool forSale, bool activity, bool delete});

enum _Pick { forSale, activity, delete }

sealed class _Step {
  const _Step();
}

final class _Menu extends _Step {
  const _Menu();
}

final class _ForSale extends _Step {
  const _ForSale();
}

final class _Delete extends _Step {
  const _Delete();
}

/// ⋯ More actions → the for-sale confirm, Activity, or Delete with the
/// passcode, one sheet at a time (hand-offs). Cancel on the passcode brings
/// the ⋯ sheet back; Cancel on the confirm closes everything. A business
/// switch closes whatever is open. Resolves to [ProductRemoved] once the
/// product was deleted (or found gone), else null.
Future<ProductRemoved?> runProductActions(
  BuildContext context,
  WidgetRef ref,
  Product product,
  ProductActionGates gates,
) {
  return runSheetFlow<_Step, ProductRemoved>(
    context,
    initial: const _Menu(),
    step: (step) async {
      switch (step) {
        case _Menu():
          final pick = await showWhileSameBusiness(
            context,
            () => _showMoreActions(context, product, gates),
          );
          switch (pick) {
            case null:
              return const SheetStep.done();
            case _Pick.forSale:
              return const SheetStep.next(_ForSale());
            case _Pick.delete:
              return const SheetStep.next(_Delete());
            case _Pick.activity:
              await umoSheetsClosed();
              if (context.mounted) {
                unawaited(
                  context.push(
                    Routes.productActivity(product.id),
                    extra: product.name,
                  ),
                );
              }
              return const SheetStep.done();
          }
        case _ForSale():
          await showWhileSameBusiness(
            context,
            () => _showForSaleConfirm(context, ref, product),
          );
          return const SheetStep.done();
        case _Delete():
          final removed = await _confirmDelete(context, ref, product);
          return removed == null
              ? const SheetStep.next(_Menu())
              : SheetStep.done(removed);
      }
    },
  );
}

/// The grey ⋯ sheet titled with the product's name (it wraps): a card with
/// the availability row and Activity, then "Delete product".
Future<_Pick?> _showMoreActions(
  BuildContext context,
  Product product,
  ProductActionGates gates,
) {
  final l10n = context.l10n;
  final rows = <Widget>[
    if (gates.forSale)
      _ActionRow(
        icon: product.isForSale
            ? Symbols.visibility_off_rounded
            : Symbols.visibility_rounded,
        label: product.isForSale
            ? l10n.productMarkNotForSale
            : l10n.productMakeForSale,
        value: _Pick.forSale,
      ),
    if (gates.activity)
      _ActionRow(
        icon: Symbols.history_rounded,
        label: l10n.activityTitle,
        value: _Pick.activity,
        chevron: true,
      ),
  ];
  return showUmoSheet<_Pick>(
    context,
    title: product.name,
    grey: true,
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (rows.isNotEmpty) UmoGroupedCard(children: rows),
        if (gates.delete) ...[
          if (rows.isNotEmpty) const SizedBox(height: 8),
          Builder(
            builder: (context) => UmoDestructiveLink(
              label: l10n.productDelete,
              icon: Symbols.delete_rounded,
              onPressed: () => Navigator.of(context).pop(_Pick.delete),
            ),
          ),
        ],
      ],
    ),
  );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.value,
    this.chevron = false,
  });

  final IconData icon;
  final String label;
  final _Pick value;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    return UmoListRow(
      leading: RowIcon.plain(icon),
      title: label,
      chevron: chevron,
      minHeight: 60,
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      onTap: () => Navigator.of(context).pop(value),
    );
  }
}

/// A 4xx refusal's own words; null for anything else (a 500 carries Java
/// text).
String? _serverText(Object error) => switch (error) {
  BadRequestException(:final message) ||
  ForbiddenException(:final message) ||
  ConflictException(:final message) ||
  ValidationException(:final message) ||
  NotFoundException(
    :final message,
  ) when (message ?? '').trim().isNotEmpty => message!.trim(),
  _ => null,
};

/// "Stop selling {name}?" / "Sell {name} again?": the primary button shows
/// the spinner and the sheet stays until the answer. Success closes it with
/// the toast; a failure keeps it open under an error toast.
Future<void> _showForSaleConfirm(
  BuildContext context,
  WidgetRef ref,
  Product product,
) {
  final l10n = context.l10n;
  final stopping = product.isForSale;
  final category = product.category;
  return showUmoSheet<void>(
    context,
    semanticLabel: stopping
        ? l10n.productStopSellingTitle(product.name)
        : l10n.productSellAgainTitle(product.name),
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
    child: _ForSaleConfirm(
      title: stopping
          ? l10n.productStopSellingTitle(product.name)
          : l10n.productSellAgainTitle(product.name),
      body: stopping
          ? l10n.productStopSellingBody
          : category == null
          ? l10n.productSellAgainBodyPlain
          : l10n.productSellAgainBody(category),
      action: stopping ? l10n.productMarkNotForSale : l10n.productMakeForSale,
      onConfirm: () async {
        await setProductForSale(ref, product, isForSale: !stopping);
        return stopping
            ? l10n.productNoLongerForSaleToast(product.name)
            : l10n.productOnPosAgainToast(product.name);
      },
      failure: (error) => isOfflineError(error)
          ? l10n.formOfflineNotSaved
          : _serverText(error) ?? l10n.productForSaleFailed(product.name),
    ),
  );
}

class _ForSaleConfirm extends StatefulWidget {
  const _ForSaleConfirm({
    required this.title,
    required this.body,
    required this.action,
    required this.onConfirm,
    required this.failure,
  });

  final String title;
  final String body;
  final String action;

  /// Runs the change; resolves to the success toast.
  final Future<String> Function() onConfirm;
  final String Function(Object error) failure;

  @override
  State<_ForSaleConfirm> createState() => _ForSaleConfirmState();
}

class _ForSaleConfirmState extends State<_ForSaleConfirm> {
  bool _busy = false;

  Future<void> _confirm() async {
    if (_busy) return;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    try {
      final toast = await widget.onConfirm();
      if (!mounted) return;
      showUmoToast(context, toast);
      navigator.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      unawaited(UmoHaptic.error.play());
      showUmoToast(context, widget.failure(error), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: !_busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
            child: Semantics(
              header: true,
              child: Text(widget.title, style: UmoType.keypadTitle),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
              widget.body,
              style: UmoType.bodyParagraph.copyWith(
                color: UmoColors.textSecondary,
              ),
            ),
          ),
          UmoButton(
            label: widget.action,
            loading: _busy,
            onPressed: _busy ? null : () => unawaited(_confirm()),
          ),
          UmoButton(
            label: l10n.cancel,
            kind: UmoButtonKind.secondary,
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// "Delete {name}?" on the shared passcode sheet; the DELETE runs in the
/// same sheet under "Deleting". Wrong passcodes, no connection and refusals
/// stay in its error line. Null on Cancel.
Future<ProductRemoved?> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  Product product,
) async {
  final l10n = context.l10n;
  final body = switch (product.kind == ProductKind.promotion
      ? ProductPricing.fixed
      : product.pricing) {
    ProductPricing.fixed => l10n.productDeleteBody,
    ProductPricing.portion => l10n.productDeleteBodyPortions,
    ProductPricing.variable => l10n.productDeleteBodySizes,
  };
  var gone = false;
  Future<PasscodeCheck<bool>>? pending;
  final deleted = await showWhileSameBusiness(
    context,
    () => showPasscodeSheet<bool>(
      context,
      title: l10n.deleteNameTitle(product.name),
      subtitle: body,
      onSubmit: (passcode) => pending = verifyPasscodeThen<bool>(
        ref,
        passcode,
        busyLabel: l10n.deleting,
        () async {
          try {
            await deleteProduct(ref, product.id);
            return const PasscodeCheck.accepted(true);
          } catch (error) {
            if (isOfflineError(error)) {
              return PasscodeCheck.offline(l10n.productDeleteOffline);
            }
            if (error is NotFoundException) {
              gone = true;
              return PasscodeCheck.failed(l10n.productNotFound);
            }
            return PasscodeCheck.failed(_serverText(error));
          }
        },
      ),
    ),
  );
  if (deleted == true) return ProductRemoved(product, deleted: true);
  // A business switch closed the sheet while the delete was out: its answer
  // still decides, so a deleted product never stays on screen.
  if (pending case final check?) {
    try {
      if (await check is PasscodeAccepted<bool>) {
        return ProductRemoved(product, deleted: true);
      }
    } catch (_) {}
  }
  return gone ? ProductRemoved(product, deleted: false) : null;
}
