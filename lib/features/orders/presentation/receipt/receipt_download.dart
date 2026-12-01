import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';

/// The server renders the receipt on a 90 mm roll.
const _receiptWidthMm = 90.0;
const _timeout = Duration(seconds: 20);

/// A client with no interceptors for `sale.preview`: the PDF lives on the
/// file service's host, outside the gateway, and the portal loads it without
/// a token, so no bearer token, refresh or language header goes there.
final receiptHttpProvider = Provider<Dio>((ref) {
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

/// The receipt to load: the sale's `preview` URL and the width in device
/// pixels to draw it at (the slip's width × the pixel ratio).
typedef ReceiptRequest = ({String url, int pixelWidth});

/// The receipt PDF, downloaded and drawn. The [pages] belong to the provider
/// and are disposed with it, so only paint them while watching it.
@immutable
class ReceiptPdf {
  const ReceiptPdf({
    required this.bytes,
    required this.pages,
    required this.format,
  });

  /// The server's PDF, untouched, for Share and Print.
  final Uint8List bytes;

  /// Each page drawn at the requested width (normally one).
  final List<ui.Image> pages;

  /// The first page's own size, for the print dialog.
  final PdfPageFormat format;
}

/// Downloads and draws a receipt. Nothing is kept once the sheet closes
/// (online only); "Try again" is `ref.invalidate(receiptPdfProvider(r))`.
/// Map a failure with [receiptIssueOf].
final receiptPdfProvider = FutureProvider.autoDispose
    .family<ReceiptPdf, ReceiptRequest>((ref, request) async {
      final cancel = CancelToken();
      final pages = <ui.Image>[];
      ref.onDispose(() {
        cancel.cancel();
        for (final page in pages) {
          page.dispose();
        }
        pages.clear();
      });

      final bytes = await downloadReceipt(
        ref.read(receiptHttpProvider),
        request.url,
        cancelToken: cancel,
      );
      if (!ref.mounted) throw const ReceiptUnreadable();

      final dpi = request.pixelWidth * 25.4 / _receiptWidthMm;
      PdfPageFormat? format;
      await for (final raster in Printing.raster(bytes, dpi: dpi)) {
        format ??= PdfPageFormat(
          raster.width * PdfPageFormat.inch / dpi,
          raster.height * PdfPageFormat.inch / dpi,
        );
        final image = await raster.toImage();
        if (!ref.mounted) {
          image.dispose();
          throw const ReceiptUnreadable();
        }
        pages.add(image);
      }
      if (pages.isEmpty || format == null) throw const ReceiptUnreadable();
      return ReceiptPdf(
        bytes: bytes,
        pages: List.unmodifiable(pages),
        format: format,
      );
    }, retry: noProviderRetry);

/// GETs [url] as bytes with [receiptHttpProvider]'s client. Throws
/// [ReceiptUnreadable] when the URL isn't an absolute http(s) one or the
/// answer isn't a PDF, and the [DioException] when the download fails.
Future<Uint8List> downloadReceipt(
  Dio dio,
  String url, {
  CancelToken? cancelToken,
}) async {
  final uri = _absoluteUri(url);
  if (uri == null) throw const ReceiptUnreadable();
  final response = await dio.getUri<List<int>>(
    uri,
    cancelToken: cancelToken,
    options: Options(responseType: ResponseType.bytes),
  );
  final data = response.data;
  final bytes = data is Uint8List ? data : Uint8List.fromList(data ?? []);
  if (!_isPdf(bytes)) throw const ReceiptUnreadable();
  return bytes;
}

Uri? _absoluteUri(String url) {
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

/// The preview URL or its answer can't be shown as a receipt.
class ReceiptUnreadable implements Exception {
  const ReceiptUnreadable();
}

enum ReceiptIssue {
  /// No answer from the file host: "No internet connection." first.
  offline,

  /// Anything else: "Couldn’t load the receipt."
  failed,
}

ReceiptIssue receiptIssueOf(Object? error) =>
    isOfflineError(error) ? ReceiptIssue.offline : ReceiptIssue.failed;
