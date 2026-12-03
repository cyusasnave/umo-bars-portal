import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/export/csv_writer.dart';
import 'package:umo_bars_portal/core/export/export_table.dart';
import 'package:umo_bars_portal/core/export/pdf_table_writer.dart';
import 'package:umo_bars_portal/core/export/share_file.dart';
import 'package:umo_bars_portal/core/export/xlsx_writer.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/range_card.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

/// Gets the rows to export: fetch them with [fetchAllPages] and the list's
/// current query, passing [cancelToken] on (it is cancelled when the sheet
/// closes).
typedef ExportTableBuilder = Future<ExportTable> Function(
  CancelToken cancelToken,
);

/// Gets a finished file instead of a table (a statement PDF drawn on the
/// phone, a PDF the server made) in the picked [format].
typedef ExportFileBuilder = Future<ExportFile> Function(
  CancelToken cancelToken,
  ExportFormat format,
);

/// The Export sheet (Canvas 3): [title] ("Export bills"), [subtitle]
/// ("Today · Sat 28/11 · 6 bills"), the PDF / Excel / CSV choice (kept for
/// the session) and "Export as PDF".
///
/// Export fetches the rows with [build], writes the file in an isolate
/// ("Preparing" on the button), closes the sheet and opens the system share
/// sheet with it. A failure keeps the sheet open with an inline notice and
/// shares nothing. Closing the sheet, or a business switch (which closes
/// it), cancels the work.
///
/// Call it with the Export button's context: the iPad share popover points
/// at that button.
///
/// Canvas 6 additions, all optional: [subtitle] may be left out (no line);
/// [formats] narrows the choice (one format draws its single checked row);
/// [buildFile] replaces [build] when the file is made some other way;
/// [preparingLabel] replaces "Preparing" ("Creating PDF…"); [failureLead]
/// may word a failure itself (null keeps the kit's notice).
///
/// ```dart
/// showExportSheet(
///   context,
///   title: l10n.ordersExportPaidTitle,
///   subtitle: l10n.ordersExportSubtitle(period.label, l10n.ordersBillCount(n)),
///   build: (cancel) async {
///     final rows = await fetchAllPages(…, cancelToken: cancel);
///     return ExportTable(title: l10n.ordersExportFilePaid, …);
///   },
/// );
/// ```
Future<void> showExportSheet(
  BuildContext context, {
  required String title,
  String? subtitle,
  ExportTableBuilder? build,
  ExportFileBuilder? buildFile,
  List<ExportFormat> formats = ExportFormat.values,
  String? preparingLabel,
  String? Function(Object error)? failureLead,
}) async {
  assert(
    (build == null) != (buildFile == null),
    'Pass exactly one of build or buildFile.',
  );
  assert(formats.isNotEmpty, 'Offer at least one format.');
  final origin = shareOriginOf(context);
  final file = await showUmoSheet<ExportFile>(
    context,
    title: title,
    builder: (context, controller) => _ExportSheetBody(
      controller: controller,
      subtitle: subtitle,
      build: build,
      buildFile: buildFile,
      formats: formats,
      preparingLabel: preparingLabel,
      failureLead: failureLead,
    ),
  );
  if (file == null) return;
  await umoSheetsClosed();
  try {
    await shareFile(file, origin: origin);
  } catch (_) {
    if (!context.mounted) return;
    final l10n = context.l10n;
    showUmoToast(
      context,
      '${l10n.exportFailedLead} ${l10n.exportFailedBody}',
      error: true,
    );
  }
}

/// The last format picked, kept in memory until another user signs in.
final exportFormatProvider = NotifierProvider<ExportFormatChoice, ExportFormat>(
  ExportFormatChoice.new,
);

class ExportFormatChoice extends Notifier<ExportFormat> {
  @override
  ExportFormat build() {
    ref.watch(sessionControllerProvider.select((s) => s.user?.id));
    return ExportFormat.pdf;
  }

  void select(ExportFormat format) => state = format;
}

extension ExportFormatLabels on ExportFormat {
  /// PDF · Excel · CSV.
  String label(AppLocalizations l10n) => switch (this) {
    ExportFormat.pdf => l10n.exportPdf,
    ExportFormat.excel => l10n.exportExcel,
    ExportFormat.csv => l10n.exportCsv,
  };

  /// "Export as PDF".
  String action(AppLocalizations l10n) => switch (this) {
    ExportFormat.pdf => l10n.exportAsPdf,
    ExportFormat.excel => l10n.exportAsExcel,
    ExportFormat.csv => l10n.exportAsCsv,
  };

  IconData get icon => switch (this) {
    ExportFormat.pdf => Symbols.picture_as_pdf_rounded,
    ExportFormat.excel => Symbols.table_view_rounded,
    ExportFormat.csv => Symbols.description_rounded,
  };
}

/// Writes [table] as [format] in a background isolate (PDF with Inter
/// embedded, money in [currency]). Cancelling [cancelToken] stops the
/// isolate and fails with [ExportCancelled].
Future<ExportFile> buildExportFile(
  ExportTable table,
  ExportFormat format, {
  String currency = 'RWF',
  CancelToken? cancelToken,
}) async {
  final fonts = format == ExportFormat.pdf ? await loadPdfTableFonts() : null;
  if (cancelToken?.isCancelled ?? false) throw const ExportCancelled();
  final bytes = await _runCancellable(
    _writer(table, format, fonts, currency),
    cancelToken,
  );
  return ExportFile(title: table.title, format: format, bytes: bytes);
}

class ExportCancelled implements Exception {
  const ExportCancelled();
}

// A top-level function, so the closure carries only these plain values into
// the isolate.
FutureOr<Uint8List> Function() _writer(
  ExportTable table,
  ExportFormat format,
  PdfTableFonts? fonts,
  String currency,
) {
  return () => switch (format) {
    ExportFormat.pdf => pdfTableBytes(table, fonts!, currency: currency),
    ExportFormat.excel => xlsxBytes(table),
    ExportFormat.csv => csvBytes(table),
  };
}

/// Isolate.run that can be stopped: cancelling kills the isolate.
Future<R> _runCancellable<R>(
  FutureOr<R> Function() job,
  CancelToken? cancelToken,
) {
  final result = Completer<R>();
  final port = RawReceivePort();
  Isolate? isolate;
  port.handler = (Object? message) {
    port.close();
    if (result.isCompleted) return;
    if (message is List && message.length == 1) {
      result.complete(message.single as R);
    } else if (message is List && message.length == 2) {
      final error = RemoteError('${message[0]}', '${message[1]}');
      result.completeError(error, error.stackTrace);
    } else {
      result.completeError(RemoteError('The export ended without a file', ''));
    }
  };
  unawaited(
    cancelToken?.whenCancel.then((_) {
      if (result.isCompleted) return;
      isolate?.kill(priority: Isolate.immediate);
      port.close();
      result.completeError(const ExportCancelled());
    }),
  );
  Isolate.spawn(
    _runJob<R>,
    (job, port.sendPort),
    onError: port.sendPort,
    onExit: port.sendPort,
    errorsAreFatal: true,
    debugName: 'export',
  ).then(
    (spawned) {
      isolate = spawned;
      if (result.isCompleted) spawned.kill(priority: Isolate.immediate);
    },
    onError: (Object error, StackTrace stack) {
      port.close();
      if (!result.isCompleted) result.completeError(error, stack);
    },
  );
  return result.future;
}

Future<void> _runJob<R>((FutureOr<R> Function(), SendPort) message) async {
  final (job, port) = message;
  final value = await job();
  Isolate.exit(port, [value]);
}

class _ExportSheetBody extends ConsumerStatefulWidget {
  const _ExportSheetBody({
    required this.controller,
    required this.subtitle,
    required this.build,
    required this.buildFile,
    required this.formats,
    required this.preparingLabel,
    required this.failureLead,
  });

  final ScrollController controller;
  final String? subtitle;
  final ExportTableBuilder? build;
  final ExportFileBuilder? buildFile;
  final List<ExportFormat> formats;
  final String? preparingLabel;
  final String? Function(Object error)? failureLead;

  @override
  ConsumerState<_ExportSheetBody> createState() => _ExportSheetBodyState();
}

class _ExportSheetBodyState extends ConsumerState<_ExportSheetBody> {
  CancelToken? _cancel;
  bool _failed = false;
  String? _failureLead;

  bool get _busy => _cancel != null;

  @override
  void dispose() {
    _cancel?.cancel();
    super.dispose();
  }

  void _pick(ExportFormat format) {
    ref.read(exportFormatProvider.notifier).select(format);
  }

  /// The kept choice, or the first offered format when it isn't offered.
  ExportFormat _shown(ExportFormat kept) =>
      widget.formats.contains(kept) ? kept : widget.formats.first;

  Future<void> _export() async {
    if (_busy) return;
    final cancel = CancelToken();
    final format = _shown(ref.read(exportFormatProvider));
    final currency = ref.read(currencyCodeProvider);
    setState(() {
      _cancel = cancel;
      _failed = false;
      _failureLead = null;
    });
    try {
      final ExportFile file;
      if (widget.buildFile case final buildFile?) {
        file = await buildFile(cancel, format);
      } else {
        final table = await widget.build!(cancel);
        file = await buildExportFile(
          table,
          format,
          currency: currency,
          cancelToken: cancel,
        );
      }
      if (!mounted || cancel.isCancelled) return;
      _cancel = null;
      Navigator.of(context).pop(file);
    } catch (error) {
      if (!mounted || cancel.isCancelled) return;
      setState(() {
        _cancel = null;
        _failed = true;
        _failureLead = widget.failureLead?.call(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous != next) Navigator.of(context).maybePop();
    });
    final l10n = context.l10n;
    final format = _shown(ref.watch(exportFormatProvider));
    final subtitle = widget.subtitle;
    final failureLead = _failureLead;
    final reduced = UmoMotion.reduced(context);
    return UmoSheetBody(
      controller: widget.controller,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      // The body ends 8 pt above the footer: 8 + 12 = the board's 20.
      footerPadding: const EdgeInsets.fromLTRB(16, 12, 16, 34),
      footer: UmoButton(
        label: format.action(l10n),
        icon: Symbols.ios_share_rounded,
        loading: _busy,
        loadingLabel: widget.preparingLabel ?? l10n.exportPreparing,
        onPressed: _export,
      ),
      child: AnimatedSize(
        duration: reduced ? Duration.zero : UmoMotion.expand,
        curve: UmoMotion.ease,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(subtitle, style: UmoType.metaTabular),
              ),
            Semantics(
              container: true,
              explicitChildNodes: true,
              role: SemanticsRole.radioGroup,
              label: l10n.exportFormatA11y,
              child: RangeCard(
                children: [
                  for (final option in widget.formats)
                    _FormatRow(
                      format: option,
                      selected: option == format,
                      divider: option != widget.formats.first,
                      onTap: _busy ? null : () => _pick(option),
                    ),
                ],
              ),
            ),
            if (_failed)
              InlineNotice(
                lead: failureLead ?? l10n.exportFailedLead,
                body: failureLead == null ? l10n.exportFailedBody : null,
                actionLabel: l10n.tryAgain,
                onAction: _export,
              ),
          ],
        ),
      ),
    );
  }
}

/// A format row (".rrow"): 52 pt, padding 0 12 0 16, gap 12, the 22 pt
/// #52525B glyph, the 17/22 label, and the 22 pt blue check that fades in
/// over 150 ms on the chosen row. A radio for screen readers.
class _FormatRow extends StatelessWidget {
  const _FormatRow({
    required this.format,
    required this.selected,
    required this.divider,
    required this.onTap,
  });

  final ExportFormat format;
  final bool selected;
  final bool divider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final label = format.label(context.l10n);
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      haptic: UmoHaptic.selection,
      button: false,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      semanticLabel: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: divider
              ? const Border(top: BorderSide(color: UmoColors.hairline))
              : null,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 8),
            child: Row(
              spacing: 12,
              children: [
                Icon(format.icon, size: 22, color: UmoColors.textSecondary),
                Expanded(child: Text(label, style: UmoType.body)),
                AnimatedOpacity(
                  opacity: selected ? 1 : 0,
                  duration: UmoMotion.select,
                  curve: UmoMotion.ease,
                  child: const Icon(
                    Symbols.check_rounded,
                    size: 22,
                    color: UmoColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
