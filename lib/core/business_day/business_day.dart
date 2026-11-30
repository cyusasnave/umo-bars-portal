import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';

/// GET /core/business-day for the active business. A business day runs from
/// the business's cutoff to the same time the next day, so after midnight
/// [date] can still be the evening before.
///
/// The app keeps the server's [date] and [windowEnd] instead of recomputing
/// from [cutoffTime] and [timezone] (no timezone database on the phone).
@immutable
class BusinessDay {
  const BusinessDay({
    required this.date,
    this.businessId,
    this.windowStart,
    this.windowEnd,
    this.cutoffTime,
    this.timezone,
  });

  /// Throws [FormatException] without a valid `currentBusinessDate`.
  factory BusinessDay.fromJson(JsonMap json) {
    final date = parseIsoDate(json['currentBusinessDate']);
    if (date == null) {
      throw FormatException(
        'business-day: no currentBusinessDate',
        json['currentBusinessDate'],
      );
    }
    return BusinessDay(
      date: date,
      windowStart: _instant(json['windowStart']),
      windowEnd: _instant(json['windowEnd']),
      cutoffTime: json['cutoffTime'] as String?,
      timezone: json['timezone'] as String?,
    );
  }

  /// T read back from daily-report's `start_date` when business-day failed:
  /// no window, so the rollover is re-checked on a timer instead.
  const BusinessDay.fallback({required this.date, this.businessId})
    : windowStart = null,
      windowEnd = null,
      cutoffTime = null,
      timezone = null;

  /// T: the current business date (local midnight, date only).
  final DateTime date;

  /// The business it was read for (the cutoff is per business).
  final String? businessId;

  /// UTC instants: [date]'s window is [windowStart, windowEnd).
  final DateTime? windowStart;
  final DateTime? windowEnd;

  /// "HH:mm" in the user's zone; "00:00" means plain calendar days.
  final String? cutoffTime;

  /// The user's IANA zone from the JWT, or "Z" (UTC) without the claim.
  final String? timezone;

  DateTime get yesterday => addDays(date, -1);

  bool get isFallback => windowEnd == null;

  /// True once the phone's clock has passed the end of [date]'s window.
  bool hasEnded(DateTime now) {
    final end = windowEnd;
    return end != null && !now.toUtc().isBefore(end);
  }

  BusinessDay forBusiness(String? id) => BusinessDay(
    date: date,
    businessId: id,
    windowStart: windowStart,
    windowEnd: windowEnd,
    cutoffTime: cutoffTime,
    timezone: timezone,
  );

  static DateTime? _instant(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toUtc() : null;

  @override
  bool operator ==(Object other) =>
      other is BusinessDay &&
      isSameDay(other.date, date) &&
      other.businessId == businessId &&
      other.windowStart == windowStart &&
      other.windowEnd == windowEnd &&
      other.cutoffTime == cutoffTime &&
      other.timezone == timezone;

  @override
  int get hashCode => Object.hash(
    isoDate(date),
    businessId,
    windowStart,
    windowEnd,
    cutoffTime,
    timezone,
  );

  @override
  String toString() =>
      'BusinessDay(${isoDate(date)}, until $windowEnd, business $businessId)';
}
