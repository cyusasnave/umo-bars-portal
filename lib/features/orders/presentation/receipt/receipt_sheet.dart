import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/pdf_preview/pdf_preview_sheet.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';
import 'package:umo_bars_portal/features/orders/presentation/receipt/receipt_download.dart';

/// The grey Receipt sheet over the sale screen: the sale's own receipt PDF
/// (`sale.preview`, the server's English slip on a 90 mm roll) with Share
/// (`Sale-SV-1047.pdf`) and Print. Without a preview it says "This sale has
/// no receipt yet." and has no buttons.
Future<void> showReceiptSheet(BuildContext context, {required Sale sale}) {
  final l10n = context.l10n;
  final currency = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(currencyCodeProvider);
  return showPdfPreviewSheet(
    context,
    title: l10n.receiptTitle,
    url: sale.preview,
    fileTitle: receiptFileTitle(sale),
    documentLabel: l10n.receiptA11y(
      sale.no,
      formatMoney(sale.amount, currency: currency),
    ),
    emptyTitle: l10n.receiptNone,
    emptyIcon: Symbols.receipt_long_rounded,
    loadingLabel: l10n.receiptLoadingA11y,
    loadFailed: l10n.receiptLoadFailed,
    pageWidthMm: receiptWidthMm,
    placeholder: PdfPlaceholder.slip,
  );
}
