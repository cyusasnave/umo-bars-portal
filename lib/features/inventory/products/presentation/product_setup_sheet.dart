import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

/// Products' ⋯ "Product setup" sheet (grey): Categories and Portion sizes.
/// A row closes the sheet, then pushes its screen (tab bar kept). Both need
/// only READ on /inventory/products, which Products already requires.
Future<void> showProductSetupSheet(BuildContext context) async {
  final l10n = context.l10n;
  final route = await showWhileSameBusiness<String>(
    context,
    () => showUmoSheet<String>(
      context,
      title: l10n.productsSetupTitle,
      grey: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Builder(
        builder: (context) => UmoGroupedCard(
          children: [
            _SetupRow(
              icon: Symbols.category_rounded,
              title: l10n.categoriesTitle,
              subtitle: l10n.productsSetupCategoriesHint,
              onTap: () => Navigator.of(context).pop(Routes.categories),
            ),
            _SetupRow(
              icon: Symbols.liquor_rounded,
              title: l10n.portionSizesTitle,
              subtitle: l10n.productsSetupPortionsHint,
              onTap: () => Navigator.of(context).pop(Routes.portionSizes),
            ),
          ],
        ),
      ),
    ),
  );
  if (route == null || !context.mounted) return;
  await umoSheetsClosed();
  if (!context.mounted) return;
  unawaited(context.push(route));
}

class _SetupRow extends StatelessWidget {
  const _SetupRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return UmoListRow(
      leading: RowIcon.tile(icon),
      title: title,
      subtitle: subtitle,
      titleWeight: FontWeight.w500,
      chevron: true,
      minHeight: 60,
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      onTap: onTap,
    );
  }
}
