import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:umo_bars_portal/core/export/export_table.dart';
import 'package:xml/xml.dart';

const _main = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
const _rel =
    'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
const _pkgRel = 'http://schemas.openxmlformats.org/package/2006/relationships';
const _types = 'http://schemas.openxmlformats.org/package/2006/content-types';
const _sheetMime =
    'application/vnd.openxmlformats-officedocument.spreadsheetml';

/// Excel's limit for one cell's text.
const _maxCellText = 32767;

/// The table as a minimal .xlsx written by hand (the excel package clashes
/// with flutter_native_splash): one sheet "Sheet1", the header row, then the
/// rows; numbers are number cells, text goes through shared strings. Column
/// widths follow the portal's ExcelJS file: max(header length + 2, 12).
Uint8List xlsxBytes(ExportTable table) {
  final strings = _SharedStrings();
  final rows = <List<Object?>>[
    table.headers,
    for (final row in table.rows) table.cellsOf(row),
  ];
  final sheet = _sheetXml(table, rows, strings);

  final archive = Archive()
    ..addFile(ArchiveFile.string('[Content_Types].xml', _contentTypesXml()))
    ..addFile(ArchiveFile.string('_rels/.rels', _rootRelsXml()))
    ..addFile(ArchiveFile.string('xl/workbook.xml', _workbookXml()))
    ..addFile(
      ArchiveFile.string('xl/_rels/workbook.xml.rels', _workbookRelsXml()),
    )
    ..addFile(ArchiveFile.string('xl/styles.xml', _stylesXml()))
    ..addFile(ArchiveFile.string('xl/sharedStrings.xml', strings.toXml()))
    ..addFile(
      ArchiveFile.bytes('xl/worksheets/sheet1.xml', utf8.encode(sheet)),
    );
  return ZipEncoder().encodeBytes(archive);
}

String _sheetXml(
  ExportTable table,
  List<List<Object?>> rows,
  _SharedStrings strings,
) {
  final columns = table.headers.length;
  final b = _document();
  b.element(
    'worksheet',
    namespaceUris: {null: _main, 'r': _rel},
    nest: () {
      if (columns > 0) {
        b.element(
          'dimension',
          attributes: {'ref': 'A1:${_column(columns - 1)}${rows.length}'},
        );
      }
      b.element('sheetFormatPr', attributes: {'defaultRowHeight': '15'});
      if (columns > 0) {
        b.element(
          'cols',
          nest: () {
            for (var c = 0; c < columns; c++) {
              final width = math.max(table.headers[c].length + 2, 12);
              b.element(
                'col',
                attributes: {
                  'min': '${c + 1}',
                  'max': '${c + 1}',
                  'width': '$width',
                  'customWidth': '1',
                },
              );
            }
          },
        );
      }
      b.element(
        'sheetData',
        isSelfClosing: false,
        nest: () {
          for (var r = 0; r < rows.length; r++) {
            b.element(
              'row',
              attributes: {'r': '${r + 1}'},
              isSelfClosing: false,
              nest: () {
                final cells = rows[r];
                for (var c = 0; c < cells.length; c++) {
                  _cell(b, '${_column(c)}${r + 1}', cells[c], strings);
                }
              },
            );
          }
        },
      );
    },
  );
  return b.buildDocument().toXmlString();
}

void _cell(XmlBuilder b, String ref, Object? value, _SharedStrings strings) {
  switch (value) {
    case null:
      return;
    case num n:
      final number = exportNumber(n);
      if (number == null) return;
      b.element(
        'c',
        attributes: {'r': ref},
        nest: () => b.element('v', nest: '$number'),
      );
    default:
      final text = '$value';
      if (text.isEmpty) return;
      b.element(
        'c',
        attributes: {'r': ref, 't': 's'},
        nest: () => b.element('v', nest: '${strings.indexOf(text)}'),
      );
  }
}

/// A, B, … Z, AA, AB, … for a 0-based column.
String _column(int index) {
  var name = '';
  for (var n = index + 1; n > 0; n = (n - 1) ~/ 26) {
    name = String.fromCharCode(65 + (n - 1) % 26) + name;
  }
  return name;
}

/// Strips what XML 1.0 can't carry (control characters other than tab and
/// line breaks, lone surrogates) and keeps within Excel's cell limit.
String _clean(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    final ok =
        rune == 0x9 ||
        rune == 0xA ||
        rune == 0xD ||
        (rune >= 0x20 && rune <= 0xD7FF) ||
        (rune >= 0xE000 && rune <= 0xFFFD) ||
        (rune >= 0x10000 && rune <= 0x10FFFF);
    if (ok) out.writeCharCode(rune);
  }
  final clean = out.toString();
  if (clean.length <= _maxCellText) return clean;
  // Never cut a surrogate pair in half.
  final last = clean.codeUnitAt(_maxCellText - 1);
  final cut = last >= 0xD800 && last <= 0xDBFF
      ? _maxCellText - 1
      : _maxCellText;
  return clean.substring(0, cut);
}

class _SharedStrings {
  final _index = <String, int>{};
  final _order = <String>[];
  var _count = 0;

  int indexOf(String text) {
    _count++;
    final clean = _clean(text);
    return _index.putIfAbsent(clean, () {
      _order.add(clean);
      return _order.length - 1;
    });
  }

  String toXml() {
    final b = _document();
    b.element(
      'sst',
      namespaceUris: {null: _main},
      attributes: {'count': '$_count', 'uniqueCount': '${_order.length}'},
      isSelfClosing: false,
      nest: () {
        for (final text in _order) {
          b.element(
            'si',
            nest: () => b.element(
              't',
              attributes: text.trim() != text || text.contains('\n')
                  ? const {'xml:space': 'preserve'}
                  : const {},
              isSelfClosing: false,
              nest: text,
            ),
          );
        }
      },
    );
    return b.buildDocument().toXmlString();
  }
}

XmlBuilder _document() =>
    XmlBuilder()
      ..declaration(encoding: 'UTF-8', attributes: const {'standalone': 'yes'});

String _contentTypesXml() {
  final b = _document();
  b.element(
    'Types',
    namespaceUris: {null: _types},
    nest: () {
      b
        ..element(
          'Default',
          attributes: {
            'Extension': 'rels',
            'ContentType':
                'application/vnd.openxmlformats-package.relationships+xml',
          },
        )
        ..element(
          'Default',
          attributes: {'Extension': 'xml', 'ContentType': 'application/xml'},
        );
      for (final (part, type) in [
        ('/xl/workbook.xml', '$_sheetMime.sheet.main+xml'),
        ('/xl/worksheets/sheet1.xml', '$_sheetMime.worksheet+xml'),
        ('/xl/styles.xml', '$_sheetMime.styles+xml'),
        ('/xl/sharedStrings.xml', '$_sheetMime.sharedStrings+xml'),
      ]) {
        b.element(
          'Override',
          attributes: {'PartName': part, 'ContentType': type},
        );
      }
    },
  );
  return b.buildDocument().toXmlString();
}

String _rootRelsXml() => _relationships([
  (
    'rId1',
    'http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument',
    'xl/workbook.xml',
  ),
]);

String _workbookRelsXml() => _relationships([
  ('rId1', '$_rel/worksheet', 'worksheets/sheet1.xml'),
  ('rId2', '$_rel/styles', 'styles.xml'),
  ('rId3', '$_rel/sharedStrings', 'sharedStrings.xml'),
]);

String _relationships(List<(String, String, String)> rels) {
  final b = _document();
  b.element(
    'Relationships',
    namespaceUris: {null: _pkgRel},
    nest: () {
      for (final (id, type, target) in rels) {
        b.element(
          'Relationship',
          attributes: {'Id': id, 'Type': type, 'Target': target},
        );
      }
    },
  );
  return b.buildDocument().toXmlString();
}

String _workbookXml() {
  final b = _document();
  b.element(
    'workbook',
    namespaceUris: {null: _main, 'r': _rel},
    nest: () => b.element(
      'sheets',
      nest: () => b.element(
        'sheet',
        attributes: {'name': 'Sheet1', 'sheetId': '1', 'r:id': 'rId1'},
      ),
    ),
  );
  return b.buildDocument().toXmlString();
}

/// The one default style Excel expects: Calibri 11, no fill, no border.
String _stylesXml() {
  final b = _document();
  void counted(String name, void Function() items) =>
      b.element(name, attributes: {'count': '1'}, nest: items);
  b.element(
    'styleSheet',
    namespaceUris: {null: _main},
    nest: () {
      counted(
        'fonts',
        () => b.element(
          'font',
          nest: () {
            b
              ..element('sz', attributes: {'val': '11'})
              ..element('name', attributes: {'val': 'Calibri'})
              ..element('family', attributes: {'val': '2'});
          },
        ),
      );
      b.element(
        'fills',
        attributes: {'count': '2'},
        nest: () {
          for (final pattern in ['none', 'gray125']) {
            b.element(
              'fill',
              nest: () => b.element(
                'patternFill',
                attributes: {'patternType': pattern},
              ),
            );
          }
        },
      );
      counted(
        'borders',
        () => b.element(
          'border',
          nest: () {
            for (final side in ['left', 'right', 'top', 'bottom', 'diagonal']) {
              b.element(side);
            }
          },
        ),
      );
      const xf = {
        'numFmtId': '0',
        'fontId': '0',
        'fillId': '0',
        'borderId': '0',
      };
      counted('cellStyleXfs', () => b.element('xf', attributes: xf));
      counted(
        'cellXfs',
        () => b.element('xf', attributes: {...xf, 'xfId': '0'}),
      );
      counted(
        'cellStyles',
        () => b.element(
          'cellStyle',
          attributes: {'name': 'Normal', 'xfId': '0', 'builtinId': '0'},
        ),
      );
    },
  );
  return b.buildDocument().toXmlString();
}
