import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// What an export holds: the file title (also its name), the column headers
/// and one list of cells per row. Cells are [String], [num] or null; numbers
/// stay numbers (CSV and Excel write them as numbers, the PDF prints them
/// grouped). [moneyColumns] are the indexes of [headers] the PDF prints as
/// money in full ("RWF 1,284,500").
///
/// Everything in it is sent to the isolate that writes the file, so keep it
/// to plain values.
@immutable
class ExportTable {
  const ExportTable({
    required this.title,
    required this.headers,
    required this.rows,
    this.moneyColumns = const {},
  });

  /// "Paid Orders": the PDF title and the file name, in the app language.
  final String title;
  final List<String> headers;
  final List<List<Object?>> rows;
  final Set<int> moneyColumns;

  /// [row]'s cells, padded or cut to the header count.
  List<Object?> cellsOf(List<Object?> row) => [
    for (var i = 0; i < headers.length; i++) i < row.length ? row[i] : null,
  ];
}

enum ExportFormat {
  pdf('pdf', 'application/pdf'),
  excel(
    'xlsx',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  ),
  csv('csv', 'text/csv');

  const ExportFormat(this.extension, this.mimeType);

  final String extension;
  final String mimeType;
}

/// A written export, ready for [shareFile].
@immutable
class ExportFile {
  const ExportFile({
    required this.title,
    required this.format,
    required this.bytes,
  });

  final String title;
  final ExportFormat format;
  final Uint8List bytes;

  /// "Paid Orders.pdf", without the characters file systems refuse.
  String get name {
    final safe = title.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '-').trim();
    return '${safe.isEmpty ? 'Export' : safe}.${format.extension}';
  }

  String get mimeType => format.mimeType;
}

/// A finite number as it should be written: whole doubles become ints (no
/// "12000.0"); NaN and infinities become null (an empty cell).
num? exportNumber(num value) {
  if (!value.isFinite) return null;
  if (value is double &&
      value == value.truncateToDouble() &&
      value.abs() < 1e15) {
    return value.toInt();
  }
  return value;
}

final _plainGrouped = NumberFormat('#,##0.###', 'en');

/// One line of an items cell, as the portal writes it:
/// `2 pc x Primus 72 cl = 3,000` (no ` = …` without a total). Join a sale's
/// lines with [exportItemsCell].
String exportItemLine({
  required num quantity,
  String? unit,
  required String name,
  num? total,
}) {
  final qty = exportNumber(quantity) ?? '';
  final u = unit == null || unit.trim().isEmpty ? '' : ' ${unit.trim()}';
  final line = '$qty$u x $name';
  if (total == null || !total.isFinite) return line.trim();
  return '$line = ${_plainGrouped.format(total)}';
}

/// The portal's items cell: lines joined with ", ".
String exportItemsCell(Iterable<String> lines) =>
    lines.where((l) => l.isNotEmpty).join(', ');
