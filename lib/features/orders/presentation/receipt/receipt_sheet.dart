import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:printing/printing.dart';
import 'package:umo_bars_portal/core/export/export_table.dart';
import 'package:umo_bars_portal/core/export/share_file.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';
import 'package:umo_bars_portal/features/orders/presentation/receipt/receipt_download.dart';

/// Canvas 3 Receipt: the body is padded 4 28 8 28, so the slip is 337 pt
/// wide on a 393 pt phone.
const _bodyPadding = EdgeInsets.fromLTRB(28, 4, 28, 0);

const _slipRadius = BorderRadius.all(Radius.circular(6));
const _slipShadow = [
  BoxShadow(color: UmoColors.hairline, spreadRadius: 1),
  BoxShadow(color: Color(0x1409090B), offset: Offset(0, 6), blurRadius: 20),
];

/// The grey Receipt sheet over the sale screen: the sale's own receipt PDF
/// (`sale.preview`, the server's English slip, never redrawn or translated)
/// with Share (`Sale-SV-1047.pdf`) and Print (the system print dialog, at
/// the PDF's own page size). Without a preview it says "This sale has no
/// receipt yet." and has no buttons. Closes by itself if the business
/// changes underneath it.
Future<void> showReceiptSheet(BuildContext context, {required Sale sale}) {
  final title = context.l10n.receiptTitle;
  final url = sale.preview?.trim() ?? '';
  if (url.isEmpty) {
    return showUmoSheet<void>(
      context,
      title: title,
      grey: true,
      padding: _bodyPadding,
      child: const _CloseOnBusinessSwitch(child: _NoReceipt()),
    );
  }
  final ReceiptRequest request = (url: url, pixelWidth: _pixelWidth(context));
  return showUmoSheet<void>(
    context,
    title: title,
    grey: true,
    padding: _bodyPadding,
    child: _CloseOnBusinessSwitch(
      child: _ReceiptSlip(sale: sale, request: request),
    ),
    footer: _ReceiptActions(sale: sale, request: request),
  );
}

/// The slip's width in device pixels, capped so a long receipt on a tablet
/// stays a reasonable bitmap.
int _pixelWidth(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width - _bodyPadding.horizontal;
  final pixels = width * MediaQuery.devicePixelRatioOf(context);
  return pixels.clamp(320.0, 1400.0).round();
}

/// The shared and printed file's name: English, like the slip.
String _fileTitle(Sale sale) => sale.no.isEmpty ? 'Sale' : 'Sale-${sale.no}';

class _ReceiptSlip extends ConsumerWidget {
  const _ReceiptSlip({required this.sale, required this.request});

  final Sale sale;
  final ReceiptRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final receipt = ref.watch(receiptPdfProvider(request));
    final pdf = receipt.value;
    if (receipt.isLoading) {
      return Semantics(
        label: l10n.receiptLoadingA11y,
        liveRegion: true,
        child: const ExcludeSemantics(
          child: Skeleton(width: double.infinity, height: 420, radius: 6),
        ),
      );
    }
    if (receipt.hasError || pdf == null) {
      final offline = receiptIssueOf(receipt.error) == ReceiptIssue.offline;
      return InlineNotice(
        icon: offline ? Symbols.wifi_off_rounded : null,
        lead: offline ? l10n.listRefreshOfflineLead : l10n.receiptLoadFailed,
        body: offline ? l10n.receiptLoadFailed : null,
        actionLabel: l10n.tryAgain,
        onAction: () => ref.invalidate(receiptPdfProvider(request)),
      );
    }
    final currency = ref.watch(currencyCodeProvider);
    return FadeInRise(
      rise: 0,
      child: Semantics(
        image: true,
        label: l10n.receiptA11y(
          sale.no,
          formatMoney(sale.amount, currency: currency),
        ),
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: UmoColors.surface,
              borderRadius: _slipRadius,
              boxShadow: _slipShadow,
            ),
            child: ClipRRect(
              borderRadius: _slipRadius,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final page in pdf.pages)
                    AspectRatio(
                      aspectRatio: page.width / page.height,
                      child: RawImage(
                        image: page,
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoReceipt extends StatelessWidget {
  const _NoReceipt();

  @override
  Widget build(BuildContext context) {
    return StateCard(
      variant: StateCardVariant.list,
      icon: Symbols.receipt_long_rounded,
      title: context.l10n.receiptNone,
    );
  }
}

enum _Action { share, print }

/// Share (secondary) and Print (primary), off until the PDF is in. At the
/// largest text sizes they stack, Print first.
class _ReceiptActions extends ConsumerStatefulWidget {
  const _ReceiptActions({required this.sale, required this.request});

  final Sale sale;
  final ReceiptRequest request;

  @override
  ConsumerState<_ReceiptActions> createState() => _ReceiptActionsState();
}

class _ReceiptActionsState extends ConsumerState<_ReceiptActions> {
  _Action? _busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final receipt = ref.watch(receiptPdfProvider(widget.request));
    final pdf = receipt.isLoading || receipt.hasError ? null : receipt.value;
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

  Future<void> _share(BuildContext buttonContext, ReceiptPdf pdf) async {
    if (_busy != null) return;
    final failed = context.l10n.receiptShareFailed;
    final origin = shareOriginOf(buttonContext);
    setState(() => _busy = _Action.share);
    try {
      await shareFile(
        ExportFile(
          title: _fileTitle(widget.sale),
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

  Future<void> _print(ReceiptPdf pdf) async {
    if (_busy != null) return;
    final failed = context.l10n.receiptPrintFailed;
    setState(() => _busy = _Action.print);
    try {
      await Printing.layoutPdf(
        onLayout: (_) async => pdf.bytes,
        name: _fileTitle(widget.sale),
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

/// Closes the sheet when the active business changes (a switch, a lock or a
/// sign-out): the receipt belongs to the business it was opened in.
class _CloseOnBusinessSwitch extends ConsumerStatefulWidget {
  const _CloseOnBusinessSwitch({required this.child});

  final Widget child;

  @override
  ConsumerState<_CloseOnBusinessSwitch> createState() =>
      _CloseOnBusinessSwitchState();
}

class _CloseOnBusinessSwitchState
    extends ConsumerState<_CloseOnBusinessSwitch> {
  ModalRoute<Object?>? _route;

  @override
  void initState() {
    super.initState();
    ref.listenManual(activeBusinessIdProvider, (previous, next) {
      if (previous != next) _close();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  void _close() {
    final route = _route;
    if (route == null || !route.isActive) return;
    if (route.isCurrent) {
      route.navigator?.pop();
    } else {
      route.navigator?.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
