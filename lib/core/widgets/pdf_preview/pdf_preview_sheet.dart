import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:printing/printing.dart';
import 'package:umo_bars_portal/core/export/export_table.dart';
import 'package:umo_bars_portal/core/export/share_file.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/pdf_preview/pdf_download.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

/// Canvas 3 Receipt / Canvas 4 Preview: the body is padded 4 28 8 28, so the
/// document is 337 pt wide on a 393 pt phone.
const _bodyPadding = EdgeInsets.fromLTRB(28, 4, 28, 0);

const _pageRadius = BorderRadius.all(Radius.circular(6));
const _pageShadow = [
  BoxShadow(color: UmoColors.hairline, spreadRadius: 1),
  BoxShadow(color: Color(0x1409090B), offset: Offset(0, 6), blurRadius: 20),
];
const _pageGap = 12.0;

/// What shows while the PDF loads.
enum PdfPlaceholder {
  /// A blank A4 page with the ring spinner (Canvas 4 purchase document).
  page,

  /// A 420 pt pulsing slip (Canvas 3 receipt).
  slip,
}

/// The grey document sheet: a server PDF (`preview`, English, never redrawn
/// or translated) drawn page by page at the sheet's width, with Share
/// ([fileTitle] + ".pdf") and Print (the system print dialog at the PDF's own
/// page size), both off until the PDF is in. Without a [url] it shows
/// [emptyTitle] and has no buttons. Closes by itself if the business changes
/// underneath it.
///
/// [documentLabel] names the document for screen readers ("Purchase PUV-43
/// from Bralirwa, RWF 79,200"); a document of several pages reads each page
/// as "Page 1 of 3". Pass [pageWidthMm] when the paper width is known (a
/// 90 mm receipt roll); otherwise the first page is measured. Pass [asset]
/// (a bundled PDF's key) instead of [url] for a document shipped with the
/// app, such as the ledger-groups guide.
///
/// ```dart
/// showPdfPreviewSheet(
///   context,
///   title: purchase.no,
///   url: purchase.preview,
///   fileTitle: 'Purchase-${purchase.no}',
///   documentLabel: l10n.purchaseDocumentA11y(no, supplier, total),
///   emptyTitle: l10n.purchaseDocumentNone,
/// );
/// ```
Future<void> showPdfPreviewSheet(
  BuildContext context, {
  required String title,
  String? url,
  String? asset,
  required String fileTitle,
  required String documentLabel,
  required String emptyTitle,
  IconData emptyIcon = Symbols.description_rounded,
  String? loadingLabel,
  String? loadFailed,
  double? pageWidthMm,
  PdfPlaceholder placeholder = PdfPlaceholder.page,
}) {
  final bundled = asset?.trim() ?? '';
  final link = bundled.isNotEmpty ? bundled : url?.trim() ?? '';
  if (link.isEmpty) {
    return showUmoSheet<void>(
      context,
      title: title,
      grey: true,
      padding: _bodyPadding,
      child: CloseOnBusinessSwitch(
        child: StateCard(
          variant: StateCardVariant.list,
          icon: emptyIcon,
          title: emptyTitle,
        ),
      ),
    );
  }
  final l10n = context.l10n;
  final PdfRequest request = (
    url: link,
    pixelWidth: _pixelWidth(context),
    pageWidthMm: pageWidthMm,
    asset: bundled.isNotEmpty,
  );
  return showUmoSheet<void>(
    context,
    title: title,
    grey: true,
    padding: _bodyPadding,
    child: CloseOnBusinessSwitch(
      child: _Document(
        request: request,
        label: documentLabel,
        loadingLabel: loadingLabel ?? l10n.documentLoadingA11y,
        loadFailed: loadFailed ?? l10n.documentLoadFailed,
        placeholder: placeholder,
      ),
    ),
    footer: _DocumentActions(request: request, fileTitle: fileTitle),
  );
}

/// The page's width in device pixels, capped so a long document on a tablet
/// stays a reasonable bitmap.
int _pixelWidth(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width - _bodyPadding.horizontal;
  final pixels = width * MediaQuery.devicePixelRatioOf(context);
  return pixels.clamp(320.0, 1400.0).round();
}

class _Document extends ConsumerWidget {
  const _Document({
    required this.request,
    required this.label,
    required this.loadingLabel,
    required this.loadFailed,
    required this.placeholder,
  });

  final PdfRequest request;
  final String label;
  final String loadingLabel;
  final String loadFailed;
  final PdfPlaceholder placeholder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final document = ref.watch(previewPdfProvider(request));
    final pdf = document.value;
    if (document.isLoading) {
      return Semantics(
        label: loadingLabel,
        liveRegion: true,
        child: ExcludeSemantics(
          child: switch (placeholder) {
            PdfPlaceholder.slip => const Skeleton(
              width: double.infinity,
              height: 420,
              radius: 6,
            ),
            PdfPlaceholder.page => const _BlankPage(),
          },
        ),
      );
    }
    if (document.hasError || pdf == null) {
      final offline = pdfIssueOf(document.error) == PdfIssue.offline;
      return InlineNotice(
        icon: offline ? Symbols.wifi_off_rounded : null,
        lead: offline ? l10n.listRefreshOfflineLead : loadFailed,
        body: offline ? loadFailed : null,
        actionLabel: l10n.tryAgain,
        onAction: () => ref.invalidate(previewPdfProvider(request)),
      );
    }
    final pages = pdf.pages;
    if (pages.length == 1) {
      return FadeInRise(
        rise: 0,
        child: Semantics(
          image: true,
          label: label,
          child: ExcludeSemantics(child: _Page(image: pages.single)),
        ),
      );
    }
    return FadeInRise(
      rise: 0,
      child: Semantics(
        container: true,
        label: label,
        explicitChildNodes: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _pageGap,
          children: [
            for (var i = 0; i < pages.length; i++)
              Semantics(
                image: true,
                label: l10n.pageOf(i + 1, pages.length),
                child: ExcludeSemantics(child: _Page(image: pages[i])),
              ),
          ],
        ),
      ),
    );
  }
}

/// One drawn page: white, radius 6, the hairline ring and a soft drop.
class _Page extends StatelessWidget {
  const _Page({required this.image});

  final ui.Image image;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: UmoColors.surface,
        borderRadius: _pageRadius,
        boxShadow: _pageShadow,
      ),
      child: ClipRRect(
        borderRadius: _pageRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: image.width / image.height,
              child: RawImage(
                image: image,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlankPage extends StatelessWidget {
  const _BlankPage();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: UmoColors.surface,
        borderRadius: _pageRadius,
        boxShadow: _pageShadow,
      ),
      child: AspectRatio(
        aspectRatio: 210 / 297,
        child: Center(child: UmoSpinner(size: 24)),
      ),
    );
  }
}

enum _Action { share, print }

/// Share (secondary) and Print (primary), off until the PDF is in. At the
/// largest text sizes they stack, Print first.
class _DocumentActions extends ConsumerStatefulWidget {
  const _DocumentActions({required this.request, required this.fileTitle});

  final PdfRequest request;
  final String fileTitle;

  @override
  ConsumerState<_DocumentActions> createState() => _DocumentActionsState();
}

class _DocumentActionsState extends ConsumerState<_DocumentActions> {
  _Action? _busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final document = ref.watch(previewPdfProvider(widget.request));
    final pdf = document.isLoading || document.hasError ? null : document.value;
    final shareButton = Builder(
      builder: (buttonContext) => UmoButton(
        label: l10n.receiptShare,
        icon: Symbols.ios_share_rounded,
        kind: UmoButtonKind.secondary,
        loading: _busy == _Action.share,
        onPressed: pdf == null ? null : () => _share(buttonContext, pdf),
      ),
    );
    final printButton = UmoButton(
      label: l10n.receiptPrint,
      icon: Symbols.print_rounded,
      loading: _busy == _Action.print,
      onPressed: pdf == null ? null : () => _print(pdf),
    );
    if (umoLargeText(context)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [printButton, shareButton],
      );
    }
    return Row(
      spacing: 10,
      children: [
        Expanded(child: shareButton),
        Expanded(child: printButton),
      ],
    );
  }

  Future<void> _share(BuildContext buttonContext, PreviewPdf pdf) async {
    if (_busy != null) return;
    final failed = context.l10n.receiptShareFailed;
    final origin = shareOriginOf(buttonContext);
    setState(() => _busy = _Action.share);
    try {
      await shareFile(
        ExportFile(
          title: widget.fileTitle,
          format: ExportFormat.pdf,
          bytes: pdf.bytes,
        ),
        origin: origin,
      );
    } catch (_) {
      if (mounted) showUmoToast(context, failed, error: true);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _print(PreviewPdf pdf) async {
    if (_busy != null) return;
    final failed = context.l10n.receiptPrintFailed;
    setState(() => _busy = _Action.print);
    try {
      await Printing.layoutPdf(
        onLayout: (_) async => pdf.bytes,
        name: widget.fileTitle,
        format: pdf.format,
        dynamicLayout: false,
      );
    } catch (_) {
      if (mounted) showUmoToast(context, failed, error: true);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }
}
