import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/widgets/pdf_preview/pdf_download.dart';

/// Generating the PDF reads the whole ledger and uploads the file, and its
/// download can be large: both get a minute (critic 43, 48).
const kLedgerPdfTimeout = Duration(seconds: 60);

/// GET /core/report/{ledgerId}/transactions/export-to-pdf with the screen's
/// search, period, year and category (no page or size): JSON whose `data` is
/// the file's URL on the file service, not the PDF itself. Its failures are
/// a 500 with a doubled "Failed to generate PDF: …" message, never shown.
class LedgerPdfRequest extends ApiRequest<String?> {
  LedgerPdfRequest(String ledgerId, ListParams params, {super.cancelToken})
    : super(
        path:
            '/core/report/${Uri.encodeComponent(ledgerId)}'
            '/transactions/export-to-pdf',
        method: HttpMethod.get,
        queryParameters: params.toQuery()
          ..remove('page')
          ..remove('size'),
        decoder: (body) {
          final data = envelopeData(body);
          return data is String && data.trim().isNotEmpty ? data.trim() : null;
        },
      );

  @override
  Options toDioOptions() =>
      super.toDioOptions().copyWith(receiveTimeout: kLedgerPdfTimeout);
}

/// The server answered without a usable PDF URL, or failed to make one.
class LedgerPdfFailed implements Exception {
  const LedgerPdfFailed();
}

/// Downloads the generated PDF from [url] with [dio] (`pdfHttpProvider`: no
/// token, no interceptors; the file service is outside the gateway), with a
/// minute to arrive. Throws [PdfUnreadable] when the URL isn't an absolute
/// http(s) one or the answer isn't a PDF, and the [DioException] when the
/// download fails.
Future<Uint8List> downloadLedgerPdf(
  Dio dio,
  String url, {
  CancelToken? cancelToken,
}) async {
  final uri = absoluteHttpUri(url);
  if (uri == null) throw const PdfUnreadable();
  final response = await dio.getUri<List<int>>(
    uri,
    cancelToken: cancelToken,
    options: Options(
      responseType: ResponseType.bytes,
      receiveTimeout: kLedgerPdfTimeout,
    ),
  );
  final data = response.data;
  final bytes = data is Uint8List ? data : Uint8List.fromList(data ?? []);
  if (!_isPdf(bytes)) throw const PdfUnreadable();
  return bytes;
}

/// "%PDF-" within the first 1 KB, as PDF readers accept it.
bool _isPdf(Uint8List bytes) {
  const magic = [0x25, 0x50, 0x44, 0x46, 0x2D];
  final last = math.min(bytes.length - magic.length, 1024);
  for (var i = 0; i <= last; i++) {
    var match = true;
    for (var j = 0; j < magic.length && match; j++) {
      match = bytes[i + j] == magic[j];
    }
    if (match) return true;
  }
  return false;
}
