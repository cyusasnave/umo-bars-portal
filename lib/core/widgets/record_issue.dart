import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';

// Kept out of state_views.dart: inventory screens import that file next to
// their own `RecordIssue` (product_detail.dart), and one name in both would
// not compile. Inventory can move to this one by dropping its enum.

/// What a failed record read means for a details screen.
enum RecordIssue {
  /// 404 (or the record isn't what the route expects): "This … is no longer
  /// available." with Back.
  notFound,

  /// 403 or a business switch: pop to the list.
  leave,

  /// No connection: the offline card, or the inline notice over the record.
  offline,

  /// Anything else: couldn't load.
  failed;

  /// Offline or failed: an error view without a record, an inline notice
  /// over one.
  bool get isError => this == offline || this == failed;
}

/// [error] as a [RecordIssue]. A feature's own errors join in through
/// [notFoundWhen] (`NotThisVoucherKind`) and [leaveWhen]
/// (`VoucherLeftBusiness`).
RecordIssue recordIssueOf(
  Object? error, {
  bool Function(Object? error)? notFoundWhen,
  bool Function(Object? error)? leaveWhen,
}) {
  if (error is NotFoundException || (notFoundWhen?.call(error) ?? false)) {
    return RecordIssue.notFound;
  }
  if (error is ForbiddenException || (leaveWhen?.call(error) ?? false)) {
    return RecordIssue.leave;
  }
  if (isOfflineError(error)) return RecordIssue.offline;
  return RecordIssue.failed;
}
