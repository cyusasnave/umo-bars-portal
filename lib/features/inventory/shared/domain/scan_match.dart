import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

/// A scanned code's product, and its variant when a variant's code matched.
typedef ScanMatch = ({Product product, ProductVariant? variant});

/// Matches a scan against products already loaded (the selection list):
/// every product's `code` first, then every variant's `code`, trimmed and
/// ignoring case. Never `barcode` or `qrcode` (image URLs). Null for a
/// blank scan or no match.
ScanMatch? matchScan(String raw, Iterable<Product> products) {
  final code = raw.trim().toLowerCase();
  if (code.isEmpty) return null;
  bool same(String? c) => c != null && c.trim().toLowerCase() == code;
  for (final p in products) {
    if (same(p.code)) return (product: p, variant: null);
  }
  for (final p in products) {
    for (final v in p.variants) {
      if (same(v.code)) return (product: p, variant: v);
    }
  }
  return null;
}
