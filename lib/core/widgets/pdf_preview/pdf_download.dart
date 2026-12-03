import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';

const _timeout = Duration(seconds: 20);

/// A client with no interceptors for server documents (`preview` URLs): the
/// PDF lives on the file service's host, outside the gateway, and the portal
/// loads it without a token, so no bearer token, refresh or language header
/// goes there.
final pdfHttpProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: _timeout,
      receiveTimeout: _timeout,
      responseType: ResponseType.bytes,
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

/// The document to load: its URL (or, with `asset`, a bundled asset's key),
/// the width in device pixels to draw each page at, and the paper's width
/// when the caller knows it (a 90 mm receipt roll). Without [pageWidthMm]
/// the first page is measured.
typedef PdfRequest = ({
  String url,
  int pixelWidth,
  double? pageWidthMm,
  bool asset,
});

/// A server PDF, downloaded and drawn. The [pages] belong to the provider
/// and are disposed with it, so only paint them while watching it.
@immutable
class PreviewPdf {
  const PreviewPdf({
    required this.bytes,
    required this.pages,
    required this.format,
  });

  /// The server's PDF, untouched, for Share and Print.
  final Uint8List bytes;

  /// Every page, drawn at the requested width.
  final List<ui.Image> pages;

  /// The first page's own size, for the print dialog.
  final PdfPageFormat format;
}

/// Downloads and draws a document. Nothing is kept once the sheet closes
/// (online only); "Try again" is `ref.invalidate(previewPdfProvider(r))`.
/// Map a failure with [pdfIssueOf].
final previewPdfProvider = FutureProvider.autoDispose
    .family<PreviewPdf, PdfRequest>((ref, request) async {
      final cancel = CancelToken();
      final pages = <ui.Image>[];
      ref.onDispose(() {
        cancel.cancel();
        for (final page in pages) {
          page.dispose();
        }
        pages.clear();
      });

      final bytes = request.asset
          ? await loadAssetPdf(request.url)
          : await downloadPdf(
              ref.read(pdfHttpProvider),
              request.url,
              cancelToken: cancel,
            );
      if (!ref.mounted) throw const PdfUnreadable();

      final double dpi;
      if (request.pageWidthMm case final mm?) {
        dpi = request.pixelWidth * 25.4 / mm;
      } else {
        final widthPt = await _firstPageWidth(bytes);
        if (!ref.mounted) throw const PdfUnreadable();
        if (widthPt == null || widthPt <= 0) throw const PdfUnreadable();
        dpi = request.pixelWidth * PdfPageFormat.inch / widthPt;
      }
      PdfPageFormat? format;
      await for (final raster in Printing.raster(bytes, dpi: dpi)) {
        format ??= PdfPageFormat(
          raster.width * PdfPageFormat.inch / dpi,
          raster.height * PdfPageFormat.inch / dpi,
        );
        final image = await raster.toImage();
        if (!ref.mounted) {
          image.dispose();
          throw const PdfUnreadable();
        }
        pages.add(image);
      }
      if (pages.isEmpty || format == null) throw const PdfUnreadable();
      return PreviewPdf(
        bytes: bytes,
        pages: List.unmodifiable(pages),
        format: format,
      );
    }, retry: noProviderRetry);

/// The first page's width in points: drawn at 72 dpi, one pixel is a point.
Future<double?> _firstPageWidth(Uint8List bytes) async {
  await for (final raster in Printing.raster(bytes, pages: [0], dpi: 72)) {
    return raster.width.toDouble();
  }
  return null;
}

/// GETs [url] as bytes with [pdfHttpProvider]'s client. Throws
/// [PdfUnreadable] when the URL isn't an absolute http(s) one or the answer
/// isn't a PDF, and the [DioException] when the download fails.
Future<Uint8List> downloadPdf(
  Dio dio,
  String url, {
  CancelToken? cancelToken,
}) async {
  final uri = absoluteHttpUri(url);
  if (uri == null) throw const PdfUnreadable();
  final response = await dio.getUri<List<int>>(
    uri,
    cancelToken: cancelToken,
    options: Options(responseType: ResponseType.bytes),
  );
  final data = response.data;
  final bytes = data is Uint8List ? data : Uint8List.fromList(data ?? []);
  if (!_isPdf(bytes)) throw const PdfUnreadable();
  return bytes;
}

/// A PDF bundled with the app (the ledger-groups guide). Throws
/// [PdfUnreadable] when the asset is missing or isn't a PDF.
Future<Uint8List> loadAssetPdf(String key) async {
  final ByteData data;
  try {
    data = await rootBundle.load(key);
  } catch (_) {
    throw const PdfUnreadable();
  }
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  if (!_isPdf(bytes)) throw const PdfUnreadable();
  return bytes;
}

/// [url] as an absolute http(s) URI, or null.
Uri? absoluteHttpUri(String url) {
  final text = url.trim();
  final uri = Uri.tryParse(text) ?? Uri.tryParse(Uri.encodeFull(text));
  if (uri == null || uri.host.isEmpty) return null;
  return uri.isScheme('https') || uri.isScheme('http') ? uri : null;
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

/// The preview URL or its answer can't be shown as a document.
class PdfUnreadable implements Exception {
  const PdfUnreadable();
}

enum PdfIssue {
  /// No answer from the file host: "No internet connection." first.
  offline,

  /// Anything else: the caller's "Couldn’t load …".
  failed,
}

PdfIssue pdfIssueOf(Object? error) =>
    isOfflineError(error) ? PdfIssue.offline : PdfIssue.failed;
