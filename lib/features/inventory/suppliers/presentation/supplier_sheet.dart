import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/suppliers/presentation/delete_supplier.dart';
import 'package:umo_bars_portal/features/inventory/suppliers/presentation/supplier_form_sheet.dart';

/// What the Supplier sheet closed with; null when it was dismissed.
enum SupplierSheetAction { edit, delete }

/// A supplier whose row should leave the list: deleted here, or found gone.
typedef SupplierRemoved = ({Supplier supplier, bool deleted});

sealed class _Step {
  const _Step(this.supplier);
  final Supplier supplier;
}

final class _Details extends _Step {
  const _Details(super.supplier);
}

final class _Edit extends _Step {
  const _Edit(super.supplier);
}

final class _Delete extends _Step {
  const _Delete(super.supplier);
}

/// Supplier sheet → Update supplier or Delete supplier, one sheet at a time
/// (`runSheetFlow`). A save comes back to the Supplier sheet with the new
/// values ([onSaved] lets the list show them at once); Close on the form
/// goes back to the list; Cancel on the passcode brings the Supplier sheet
/// back. A business switch closes whatever is open. Resolves to the
/// supplier whose row should leave, if any.
Future<SupplierRemoved?> runSupplierFlow(
  BuildContext context,
  WidgetRef ref,
  Supplier supplier, {
  ValueChanged<Supplier>? onSaved,
}) {
  final businessId = ref.read(activeBusinessIdProvider);
  return runSheetFlow<_Step, SupplierRemoved>(
    context,
    initial: _Details(supplier),
    step: (step) async {
      if (!context.mounted ||
          ref.read(activeBusinessIdProvider) != businessId) {
        return const SheetStep.done();
      }
      switch (step) {
        case _Details(:final supplier):
          final action = await showWhileSameBusiness(
            context,
            () => showSupplierSheet(context, supplier),
          );
          return switch (action) {
            SupplierSheetAction.edit => SheetStep.next(_Edit(supplier)),
            SupplierSheetAction.delete => SheetStep.next(_Delete(supplier)),
            null => const SheetStep.done(),
          };
        case _Edit(:final supplier):
          // The form guards the business switch and shows its own toast.
          final saved = await showSupplierFormSheet(context, editing: supplier);
          if (saved == null) return const SheetStep.done();
          onSaved?.call(saved);
          return SheetStep.next(_Details(saved));
        case _Delete(:final supplier):
          final result = await showWhileSameBusiness(
            context,
            () => confirmDeleteSupplier(context, ref, supplier),
          );
          return switch (result) {
            SupplierDeleteResult.deleted => SheetStep.done((
              supplier: supplier,
              deleted: true,
            )),
            SupplierDeleteResult.gone => SheetStep.done((
              supplier: supplier,
              deleted: false,
            )),
            null => SheetStep.next(_Details(supplier)),
          };
      }
    },
  );
}

/// The grey Supplier sheet: the name as its title (wrapping), Phone, TIN
/// number, Email and Address ("None" in #71717A when empty), then Edit
/// supplier (UPDATE) and Delete supplier (DELETE), each hidden without its
/// scope. The data comes from the list row.
Future<SupplierSheetAction?> showSupplierSheet(
  BuildContext context,
  Supplier supplier,
) => showUmoSheet<SupplierSheetAction>(
  context,
  title: supplier.name,
  grey: true,
  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
  child: SupplierDetails(supplier: supplier),
);

class SupplierDetails extends ConsumerWidget {
  const SupplierDetails({super.key, required this.supplier});

  final Supplier supplier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final canEdit =
        ref.watch(allowsProvider(InventoryGates.supplierUpdate)) == true;
    final canDelete =
        ref.watch(allowsProvider(InventoryGates.supplierDelete)) == true;

    KeyValueRow row(String label, String? value) => KeyValueRow(
      label: label,
      value: value ?? l10n.valueNone,
      valueColor: value == null ? UmoColors.textTertiary : null,
    );

    final phone = supplier.phone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            DetailCard(
              children: [
                row(
                  l10n.supplierPhone,
                  phone.isEmpty ? null : displayContactPhone(phone),
                ),
                row(l10n.supplierTin, supplier.tin),
                row(l10n.supplierEmail, supplier.email),
                row(l10n.supplierAddress, supplier.address),
              ],
            ),
            if (canEdit)
              UmoButton(
                kind: UmoButtonKind.secondary,
                icon: Symbols.edit_rounded,
                label: l10n.supplierEdit,
                onPressed: () {
                  UmoHaptic.light.play();
                  Navigator.of(context).pop(SupplierSheetAction.edit);
                },
              ),
          ],
        ),
        if (canDelete)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Center(
              child: UmoDestructiveLink(
                icon: Symbols.delete_rounded,
                label: l10n.supplierDelete,
                onPressed: () =>
                    Navigator.of(context).pop(SupplierSheetAction.delete),
              ),
            ),
          ),
      ],
    );
  }
}
