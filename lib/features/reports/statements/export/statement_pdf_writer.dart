import 'dart:async';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:umo_bars_portal/core/export/export_sheet.dart'
    show ExportCancelled;
import 'package:umo_bars_portal/core/export/export_table.dart';
import 'package:umo_bars_portal/core/export/pdf_table_writer.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/features/reports/shared/data/report_labels.dart';
import 'package:umo_bars_portal/features/reports/statements/data/statement_data.dart';
import 'package:umo_bars_portal/features/reports/statements/data/statement_labels.dart';

/// A label and an amount (as the API wrote it).
typedef PdfFigure = (String label, String value);

/// A group of the PDF: [name] null for cash flow's headless group.
@immutable
class StatementPdfGroup {
  const StatementPdfGroup({
    required this.name,
    required this.total,
    required this.subs,
  });

  final String? name;
  final String total;
  final List<(String name, String total, List<PdfFigure> lines)> subs;
}

@immutable
class StatementPdfCategory {
  const StatementPdfCategory({
    required this.name,
    required this.total,
    required this.groups,
  });

  final String name;
  final String total;
  final List<StatementPdfGroup> groups;
}

/// What the statement PDF prints, translated on the main isolate: plain
/// strings only, so it can go to the writer's isolate.
@immutable
class StatementPdfDoc {
  const StatementPdfDoc({
    required this.title,
    required this.subtitle,
    required this.figures,
    required this.categories,
    required this.results,
    required this.net,
  });

  /// The screen title ("Balance sheet"): the PDF title and the file name.
  final String title;

  /// Business · period · filters ("Umo Bar · As of Sun 29/11 · 2026 · Bar").
  final String subtitle;

  /// The balance sheet's Total assets and Liabilities + equity.
  final List<PdfFigure> figures;
  final List<StatementPdfCategory> categories;

  /// The income statement's Gross and Operating rows.
  final List<PdfFigure> results;

  /// The Net row (income statement and cash flow).
  final PdfFigure? net;
}

/// [data] as the PDF prints it: every group open, the server's fixed words
/// translated, names and amounts as sent.
StatementPdfDoc statementPdfDoc(
  AppLocalizations l10n,
  StatementData data, {
  required String title,
  required String subtitle,
}) {
  final results = data.results;
  final withNet = data.kind != StatementKind.balance && results.isNotEmpty;
  return StatementPdfDoc(
    title: title,
    subtitle: subtitle,
    figures: [
      if (data.kind == StatementKind.balance) ...[
        (l10n.repTotalAssets, data.totalAssets ?? ''),
        (l10n.repLiabilitiesEquity, data.liabilitiesPlusEquity ?? ''),
      ],
    ],
    categories: [
      for (final c in data.categories)
        StatementPdfCategory(
          name: statementLabel(l10n, c.name),
          total: c.total,
          groups: [
            for (final g in c.groups)
              StatementPdfGroup(
                name: g.headless ? null : statementGroupLabel(l10n, g.name),
                total: g.total,
                subs: [
                  for (final s in g.subs)
                    (
                      statementFixedLine(l10n, s.name, groupRaw: g.name),
                      s.total,
                      [
                        for (final line in s.lines)
                          (
                            statementFixedLine(
                              l10n,
                              line.name,
                              groupRaw: g.name,
                            ),
                            line.amount,
                          ),
                      ],
                    ),
                ],
              ),
          ],
        ),
    ],
    results: [
      for (final r
          in withNet ? results.sublist(0, results.length - 1) : results)
        (statementLabel(l10n, r.label), r.total),
    ],
    net: withNet
        ? (statementLabel(l10n, results.last.label), results.last.total)
        : null,
  );
}

/// Draws [doc] in a background isolate (Inter embedded) and returns the
/// file to share ("Balance sheet.pdf"). Cancelling [cancelToken] stops the
/// isolate and fails with [ExportCancelled].
Future<ExportFile> writeStatementPdf(
  StatementPdfDoc doc, {
  CancelToken? cancelToken,
}) async {
  final fonts = await loadPdfTableFonts();
  if (cancelToken?.isCancelled ?? false) throw const ExportCancelled();
  final bytes = await _runCancellable(_job(doc, fonts), cancelToken);
  return ExportFile(title: doc.title, format: ExportFormat.pdf, bytes: bytes);
}

// A top-level function, so the closure carries only plain values into the
// isolate.
FutureOr<Uint8List> Function() _job(StatementPdfDoc doc, PdfTableFonts fonts) =>
    () => statementPdfBytes(doc, fonts);

// A4 portrait, 15 mm margins; the app's ink, greys and blue.
const _mm = PdfPageFormat.mm;
final _page = PdfPageFormat.a4.copyWith(
  marginLeft: 15 * _mm,
  marginRight: 15 * _mm,
  marginTop: 15 * _mm,
  marginBottom: 15 * _mm,
);
const _ink = PdfColor.fromInt(0xFF09090B);
const _muted = PdfColor.fromInt(0xFF3F3F46);
const _secondary = PdfColor.fromInt(0xFF52525B);
const _tertiary = PdfColor.fromInt(0xFF71717A);
const _hairline = PdfColor.fromInt(0xFFE4E4E7);
const _blue = PdfColor.fromInt(0xFF2563EB);

/// The statement laid out as on the screen, with every group open: the
/// header (title, then business · period · filters) on every page, the check
/// figures, each category with its groups, sub-category caps lines and
/// indented ledger lines, then the results and the blue Net row. Every line
/// is its own block, so pages break between lines.
Future<Uint8List> statementPdfBytes(StatementPdfDoc doc, PdfTableFonts fonts) {
  final regular = pw.Font.ttf(ByteData.sublistView(fonts.regular));
  final semibold = pw.Font.ttf(ByteData.sublistView(fonts.semibold));
  final pdf = pw.Document(
    title: doc.title,
    theme: pw.ThemeData.withFont(base: regular, bold: semibold),
  );

  pw.TextStyle style(
    double size, {
    bool bold = false,
    PdfColor color = _ink,
    double letterSpacing = 0,
  }) => pw.TextStyle(
    font: bold ? semibold : regular,
    fontSize: size,
    color: color,
    letterSpacing: letterSpacing,
  );

  pw.Widget pair(
    String name,
    String amount,
    pw.TextStyle nameStyle,
    pw.TextStyle amountStyle, {
    pw.EdgeInsets padding = pw.EdgeInsets.zero,
  }) => pw.Padding(
    padding: padding,
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(child: pw.Text(name, style: nameStyle)),
        pw.SizedBox(width: 12),
        pw.Text(amount, style: amountStyle),
      ],
    ),
  );

  final body = <pw.Widget>[];

  if (doc.figures.isNotEmpty) {
    body.add(
      pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 8),
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: _hairline, width: 0.8),
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Row(
          children: [
            for (final (label, value) in doc.figures)
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(label, style: style(9, color: _tertiary)),
                    pw.SizedBox(height: 3),
                    pw.Text(value, style: style(13, bold: true)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  for (final category in doc.categories) {
    body.add(
      pw.Container(
        margin: const pw.EdgeInsets.only(top: 14),
        padding: const pw.EdgeInsets.only(bottom: 5),
        decoration: const pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(color: _ink, width: 1)),
        ),
        child: pair(
          category.name,
          category.total,
          style(13, bold: true),
          style(11, bold: true),
        ),
      ),
    );
    for (final group in category.groups) {
      final name = group.name;
      if (name != null) {
        body.add(
          pw.Container(
            padding: const pw.EdgeInsets.only(top: 7, bottom: 5),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(color: _hairline, width: 0.6),
              ),
            ),
            child: pair(
              name,
              group.total,
              style(10.5, bold: true),
              style(10.5, bold: true),
            ),
          ),
        );
      }
      for (final (subName, subTotal, lines) in group.subs) {
        body.add(
          pair(
            subName.toUpperCase(),
            subTotal,
            style(8.5, bold: true, color: _secondary, letterSpacing: 0.3),
            style(8.5, bold: true, color: _muted),
            padding: const pw.EdgeInsets.only(left: 12, top: 6, bottom: 2),
          ),
        );
        for (final (lineName, amount) in lines) {
          body.add(
            pair(
              lineName,
              amount,
              style(9.5, color: _muted),
              style(9.5, color: _muted),
              padding: const pw.EdgeInsets.only(left: 24, top: 2, bottom: 2),
            ),
          );
        }
      }
    }
  }

  if (doc.results.isNotEmpty) {
    body.add(pw.SizedBox(height: 14));
    for (final (i, (label, value)) in doc.results.indexed) {
      body.add(
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 6),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              top: i == 0
                  ? pw.BorderSide.none
                  : const pw.BorderSide(color: _hairline, width: 0.6),
            ),
          ),
          child: pair(
            label,
            value,
            style(10.5, color: _secondary),
            style(10.5, bold: true),
          ),
        ),
      );
    }
  }

  final net = doc.net;
  if (net != null) {
    body.add(
      pw.Container(
        margin: const pw.EdgeInsets.only(top: 12),
        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: pw.BoxDecoration(
          color: _blue,
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pair(
          net.$1,
          net.$2,
          style(11, bold: true, color: PdfColors.white),
          style(11, bold: true, color: PdfColors.white),
        ),
      ),
    );
  }

  pdf.addPage(
    pw.MultiPage(
      pageFormat: _page,
      header: (context) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 10),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(doc.title, style: style(16, bold: true)),
            if (doc.subtitle.isNotEmpty) ...[
              pw.SizedBox(height: 3),
              pw.Text(doc.subtitle, style: style(9.5, color: _secondary)),
            ],
          ],
        ),
      ),
      build: (context) => body,
    ),
  );
  return pdf.save();
}

/// Isolate.run that can be stopped: cancelling kills the isolate (the
/// export kit's own runner is private to it).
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
    debugName: 'statement-pdf',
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
