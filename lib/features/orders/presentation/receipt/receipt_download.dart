import 'package:umo_bars_portal/features/orders/data/orders_models.dart';

/// The server renders the receipt on a 90 mm roll.
const receiptWidthMm = 90.0;

/// The shared and printed file's name: English, like the slip.
String receiptFileTitle(Sale sale) =>
    sale.no.isEmpty ? 'Sale' : 'Sale-${sale.no}';
