import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:umo_bars_portal/core/export/export_table.dart';
import 'package:umo_bars_portal/core/utils/money.dart';

/// Inter's bytes for the PDF (Helvetica has no −, • or curly quotes). Load
/// them on the main isolate with [loadPdfTableFonts] and pass them in.
class PdfTableFonts {
  const PdfTableFonts({required this.regular, required this.semibold});

  final Uint8List regular;
  final Uint8List semibold;
}

Future<PdfTableFonts> loadPdfTableFonts() async {
  // One after the other: Future.wait mishandles bundles that answer with a
  // SynchronousFuture.
  Future<Uint8List> load(String name) async {
    final d = await rootBundle.load('assets/fonts/$name');
    return d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes);
  }

  return PdfTableFonts(
    regular: await load('Inter-Regular.ttf'),
    semibold: await load('Inter-SemiBold.ttf'),
  );
}

// The portal's jsPDF + autoTable "grid" file, in points: A4 portrait,
// margins 40 (20 mm on top), the title at 14 mm / 15 mm in 15 pt, 10 pt
// cells padded 5, 0.1 mm rgb(200) lines, a rgb(66) header with white text,
// rgb(80) body text.
const _mm = PdfPageFormat.mm;
const _fontSize = 10.0;
const _pad = 5.0;
const _titleSize = 15.0;
final _page = PdfPageFormat.a4.copyWith(
  marginLeft: 40,
  marginRight: 40,
  marginTop: 20 * _mm,
  marginBottom: 40,
);
const _headFill = PdfColor.fromInt(0xFF424242);
const _bodyText = PdfColor.fromInt(0xFF505050);
const _line = pw.BorderSide(
  color: PdfColor.fromInt(0xFFC8C8C8),
  width: 0.1 * _mm,
);

const _rowsPerTable = 20;

final _grouped = NumberFormat('#,##0.##', 'en');

/// The table as an A4 PDF like the portal's: the title at the top of the
/// first page, then a grid with a leading "#" column and a dark header that
/// repeats on every page. Money columns print in full ("RWF 1,284,500").
Future<Uint8List> pdfTableBytes(
  ExportTable table,
  PdfTableFonts fonts, {
  String currency = 'RWF',
}) {
  final regular = pw.Font.ttf(ByteData.sublistView(fonts.regular));
  final semibold = pw.Font.ttf(ByteData.sublistView(fonts.semibold));
  final doc = pw.Document(title: table.title);
  final context = pw.Context(document: doc.document);
  final body = _Measure(regular.getFont(context));
  final head = _Measure(semibold.getFont(context));

  final headers = ['#', ...table.headers];
  final rows = <List<String>>[
    for (var r = 0; r < table.rows.length; r++)
      [
        '${r + 1}',
        for (final (c, cell) in table.cellsOf(table.rows[r]).indexed)
          _text(
            cell,
            money: table.moneyColumns.contains(c),
            currency: currency,
          ),
      ],
  ];
  final widths = _columnWidths(headers, rows, head, body, {
    0,
    for (final c in table.moneyColumns) c + 1,
  });

  final headStyle = pw.TextStyle(
    font: semibold,
    fontSize: _fontSize,
    color: PdfColors.white,
  );
  final bodyStyle = pw.TextStyle(
    font: regular,
    fontSize: _fontSize,
    color: _bodyText,
  );
  final headerHeight = _rowHeight(headers, widths, head);
  final bodyRows = _splitTallRows(rows, widths, body, headerHeight);

  final columnWidths = {
    for (var c = 0; c < widths.length; c++) c: pw.FixedColumnWidth(widths[c]),
  };
  // The header is the page header, so it tops every page; the rows follow
  // in small tables because the pdf package lays a spanning table out again
  // on every page it reaches (one big table makes long exports quadratic).
  pw.Widget header(pw.Context context) => pw.Table(
    columnWidths: columnWidths,
    defaultVerticalAlignment: pw.TableCellVerticalAlignment.full,
    children: [
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: _headFill),
        children: [
          for (final h in headers)
            pw.Padding(
              padding: const pw.EdgeInsets.all(_pad),
              child: pw.Text(h, style: headStyle),
            ),
        ],
      ),
    ],
  );
  final grid = [
    for (var start = 0; start < bodyRows.length; start += _rowsPerTable)
      pw.Table(
        columnWidths: columnWidths,
        defaultVerticalAlignment: pw.TableCellVerticalAlignment.full,
        children: [
          for (final row in bodyRows.skip(start).take(_rowsPerTable))
            pw.TableRow(
              children: [
                for (final (c, text) in row.indexed)
                  pw.Container(
                    padding: const pw.EdgeInsets.all(_pad),
                    decoration: pw.BoxDecoration(
                      border: pw.Border(
                        left: c == 0 ? _line : pw.BorderSide.none,
                        right: _line,
                        bottom: _line,
                      ),
                    ),
                    child: pw.Text(text, style: bodyStyle),
                  ),
              ],
            ),
        ],
      ),
  ];

  final titleStyle = pw.TextStyle(
    font: regular,
    fontSize: _titleSize,
    color: PdfColors.black,
  );
  // jsPDF draws the title on its baseline, 15 mm from the top.
  final titleTop = 15 * _mm - body.font.ascent * _titleSize;
  doc.addPage(
    pw.MultiPage(
      // Every row fits on a page, so more pages than rows means a layout loop.
      maxPages: bodyRows.length + 20,
      pageTheme: pw.PageTheme(
        pageFormat: _page,
        theme: pw.ThemeData.withFont(base: regular, bold: semibold),
        buildBackground: (context) => context.pageNumber != 1
            ? pw.SizedBox()
            : pw.FullPage(
                ignoreMargins: true,
                child: pw.Stack(
                  children: [
                    pw.Positioned(
                      left: 14 * _mm,
                      top: titleTop,
                      child: pw.SizedBox(
                        width: _page.width - 14 * _mm - _page.marginRight,
                        child: pw.Text(table.title, style: titleStyle),
                      ),
                    ),
                  ],
                ),
              ),
      ),
      header: header,
      // MultiPage makes no page for no children; an empty export still
      // carries the title and header, as the portal's does.
      build: (context) => grid.isEmpty ? [pw.SizedBox()] : grid,
    ),
  );
  return doc.save();
}

String _text(Object? value, {required bool money, required String currency}) {
  return switch (value) {
    null => '',
    num n when !n.isFinite => '',
    num n when money => formatMoney(n, currency: currency),
    num n => _grouped.format(n),
    _ => '$value',
  };
}

/// autoTable's "auto" widths: every column starts at its widest line, the
/// table then fills the page width in proportion to those widths, or
/// shrinks in proportion down to each column's longest word ([unbroken]
/// columns: their longest value, so "RWF 12,000" stays on one line). A word
/// longer than a fifth of the page doesn't hold its column open (it is
/// split), and when even the words can't fit, every column scales down.
List<double> _columnWidths(
  List<String> headers,
  List<List<String>> rows,
  _Measure head,
  _Measure body,
  Set<int> unbroken,
) {
  final available = _page.availableWidth;
  final n = headers.length;
  final wordMin = List<double>.filled(n, 0);
  final wrapped = List<double>.filled(n, 0);
  final longestKept = available / 5;
  void take(int c, String text, _Measure m, {bool whole = false}) {
    final word = math.min(
      whole ? m.longestLine(text) : m.longestWord(text),
      longestKept,
    );
    wordMin[c] = math.max(wordMin[c], word + 2 * _pad);
    wrapped[c] = math.max(wrapped[c], m.longestLine(text) + 2 * _pad);
  }

  for (var c = 0; c < n; c++) {
    take(c, headers[c], head);
  }
  for (final row in rows) {
    for (var c = 0; c < n; c++) {
      take(c, row[c], body, whole: unbroken.contains(c));
    }
  }

  final total = wrapped.fold(0.0, (a, b) => a + b);
  if (total <= 0) return List.filled(n, available / n);
  if (total <= available) {
    return [for (final w in wrapped) w + (available - total) * w / total];
  }
  final widths = [...wrapped];
  final excess = _shrink(widths, wrapped, wordMin, total - available);
  if (excess > 0.01) {
    final sum = widths.fold(0.0, (a, b) => a + b);
    return [for (final w in widths) w * available / sum];
  }
  return widths;
}

/// Takes [excess] off [widths] in proportion to [wrapped], never below
/// [floor]; returns what could not be taken.
double _shrink(
  List<double> widths,
  List<double> wrapped,
  List<double> floor,
  double excess,
) {
  var open = [
    for (var i = 0; i < widths.length; i++)
      if (widths[i] > floor[i]) i,
  ];
  while (excess > 0.01 && open.isNotEmpty) {
    final sum = open.fold(0.0, (a, i) => a + wrapped[i]);
    var taken = 0.0;
    for (final i in open) {
      final share = sum <= 0 ? excess / open.length : excess * wrapped[i] / sum;
      final cut = math.min(share, widths[i] - floor[i]);
      widths[i] -= cut;
      taken += cut;
    }
    excess -= taken;
    if (taken < 0.01) break;
    open = [
      for (final i in open)
        if (widths[i] > floor[i] + 0.01) i,
    ];
  }
  return math.max(0, excess);
}

double _rowHeight(List<String> row, List<double> widths, _Measure m) {
  var lines = 1;
  for (var c = 0; c < row.length; c++) {
    lines = math.max(lines, m.lines(row[c], widths[c] - 2 * _pad).length);
  }
  return lines * m.lineHeight + 2 * _pad;
}

/// A table row can't break across pages, so a row taller than a page (a sale
/// with a very long items list) continues on extra rows with the rest of its
/// lines; the "#" cell stays on the first.
List<List<String>> _splitTallRows(
  List<List<String>> rows,
  List<double> widths,
  _Measure m,
  double headerHeight,
) {
  final room = (_page.availableHeight - headerHeight) * 0.85 - 2 * _pad;
  final maxLines = math.max(1, (room / m.lineHeight).floor());
  final out = <List<String>>[];
  for (final row in rows) {
    // Every line holds at least one character.
    final suspect = row.any((t) => t.length >= maxLines);
    if (!suspect) {
      out.add(row);
      continue;
    }
    final lines = [
      for (var c = 0; c < row.length; c++)
        m.lines(row[c], widths[c] - 2 * _pad),
    ];
    final tallest = lines.fold(0, (a, l) => math.max(a, l.length));
    if (tallest <= maxLines) {
      out.add(row);
      continue;
    }
    for (var start = 0; start < tallest; start += maxLines) {
      out.add([
        for (final cell in lines) cell.skip(start).take(maxLines).join('\n'),
      ]);
    }
  }
  return out;
}

class _Measure {
  _Measure(this.font)
    : space = (font.stringMetrics(' ') * _fontSize).advanceWidth,
      lineHeight = (font.ascent - font.descent) * _fontSize;

  final PdfFont font;
  final double space;
  final double lineHeight;

  static final _blank = RegExp(r'\s');

  double _width(String word) => (font.stringMetrics(word) * _fontSize).width;

  double _advance(String word) =>
      (font.stringMetrics(word) * _fontSize).advanceWidth;

  double longestWord(String text) {
    var widest = 0.0;
    for (final word in text.split(_blank)) {
      if (word.isNotEmpty) widest = math.max(widest, _width(word));
    }
    return widest;
  }

  double longestLine(String text) {
    var widest = 0.0;
    for (final line in text.split('\n')) {
      final words = line.split(_blank);
      var x = 0.0;
      for (final word in words) {
        x += (word.isEmpty ? 0 : _advance(word)) + space;
      }
      widest = math.max(widest, x - space);
    }
    return widest;
  }

  /// [text] broken into lines no wider than [width], the way the pdf
  /// package wraps (by spaces, splitting a word that can't fit).
  List<String> lines(String text, double width) {
    final out = <String>[];
    for (final paragraph in text.split('\n')) {
      final line = StringBuffer();
      var x = 0.0;
      final words = paragraph.split(_blank);
      for (var i = 0; i < words.length; i++) {
        final word = words[i];
        if (word.isEmpty) continue;
        final w = _width(word);
        if (x > 0 && x + w > width) {
          out.add(line.toString());
          line.clear();
          x = 0;
        }
        if (x == 0 && w > width && word.length > 1) {
          // The longest start of the word that fits, at least one character.
          var cut = 1;
          var high = word.length - 1;
          while (cut < high) {
            final mid = (cut + high + 1) ~/ 2;
            if (_width(word.substring(0, mid)) <= width) {
              cut = mid;
            } else {
              high = mid - 1;
            }
          }
          out.add(word.substring(0, cut));
          words.insert(i + 1, word.substring(cut));
          continue;
        }
        if (x > 0) line.write(' ');
        line.write(word);
        x += _advance(word) + space;
      }
      out.add(line.toString());
    }
    return out;
  }
}
