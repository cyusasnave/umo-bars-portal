import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:umo_bars_portal/core/export/export_table.dart';

/// The table as UTF-8 CSV with a byte-order mark (so Excel reads accents),
/// CRLF lines, a header row, strings quoted and numbers left bare.
Uint8List csvBytes(ExportTable table) {
  final rows = <List<Object?>>[
    table.headers,
    for (final row in table.rows)
      [
        for (final cell in table.cellsOf(row))
          switch (cell) {
            null => null,
            num n => exportNumber(n),
            String s => s,
            _ => '$cell',
          },
      ],
  ];
  const encoder = CsvEncoder(quoteMode: QuoteMode.strings, addBom: true);
  return utf8.encode(encoder.convert(rows));
}
