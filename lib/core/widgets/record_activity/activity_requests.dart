import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';

/// The portal's operation types; anything else is [other].
enum ActivityOperation {
  create,
  update,
  delete,
  other;

  static ActivityOperation parse(Object? value) =>
      switch (value?.toString().trim().toUpperCase()) {
        'CREATE' => create,
        'UPDATE' => update,
        'DELETE' => delete,
        _ => other,
      };

  /// The `operationType` value; null for [other], which is never sent.
  String? get apiValue => switch (this) {
    create => 'CREATE',
    update => 'UPDATE',
    delete => 'DELETE',
    other => null,
  };
}

/// One changed field: its API name ("unitPrice") and the old and new values
/// as the portal prints them (null or '' is "no value").
@immutable
class ActivityChange {
  const ActivityChange({required this.field, this.from, this.to});

  final String field;
  final Object? from;
  final Object? to;

  bool get hasFrom => _present(from);
  bool get hasTo => _present(to);

  static bool _present(Object? value) =>
      value != null && !(value is String && value.trim().isEmpty);

  /// `changes` is `{field: {from, to}}`; fields with neither are dropped.
  static List<ActivityChange> listFrom(Object? value) {
    if (value is! Map) return const [];
    final changes = <ActivityChange>[];
    for (final entry in value.entries) {
      final change = entry.value;
      final from = change is Map ? change['from'] : null;
      final to = change is Map ? change['to'] : change;
      final item = ActivityChange(
        field: entry.key.toString(),
        from: from,
        to: to,
      );
      if (item.hasFrom || item.hasTo) changes.add(item);
    }
    return List.unmodifiable(changes);
  }
}

/// An activity recorded alongside another (portal "Related activities").
@immutable
class RelatedActivity {
  const RelatedActivity({
    required this.id,
    required this.operation,
    required this.description,
    this.at,
  });

  factory RelatedActivity.fromJson(JsonMap json) => RelatedActivity(
    id: json['id']?.toString() ?? '',
    operation: ActivityOperation.parse(json['operationType']),
    description: json['description']?.toString().trim() ?? '',
    at: parseActivityTime(json['operationTime'] ?? json['createdAt']),
  );

  final String id;
  final ActivityOperation operation;
  final String description;
  final DateTime? at;
}

/// One audit log row (GET /audit/activity-log/…), as the portal types it.
@immutable
class ActivityLog {
  const ActivityLog({
    required this.id,
    required this.operation,
    required this.operationType,
    required this.userName,
    required this.description,
    this.userEmail,
    this.at,
    this.requestTime,
    this.changes = const [],
    this.ipAddress,
    this.userAgent,
    this.related = const [],
  });

  factory ActivityLog.fromJson(JsonMap json) {
    final related = json['relatedActivities'];
    return ActivityLog(
      id: json['id']?.toString() ?? '',
      operation: ActivityOperation.parse(json['operationType']),
      operationType: json['operationType']?.toString().trim() ?? '',
      userName: json['userName']?.toString().trim() ?? '',
      userEmail: _text(json['userEmail']),
      description: json['description']?.toString().trim() ?? '',
      at: parseActivityTime(json['operationTime']),
      requestTime: _text(json['requestTime']),
      changes: ActivityChange.listFrom(json['changes']),
      ipAddress: _text(json['ipAddress']),
      userAgent: _text(json['userAgent']),
      related: related is List
          ? List.unmodifiable(
              related.whereType<Map>().map(
                (r) => RelatedActivity.fromJson(asJsonMap(r)),
              ),
            )
          : const [],
    );
  }

  final String id;
  final ActivityOperation operation;

  /// The raw type, shown as is when it isn't one of the three known ones.
  final String operationType;
  final String userName;
  final String? userEmail;
  final String description;
  final DateTime? at;

  /// How long the request took, as audit writes it ("120ms"): shown
  /// verbatim, never read as a time.
  final String? requestTime;
  final List<ActivityChange> changes;
  final String? ipAddress;
  final String? userAgent;
  final List<RelatedActivity> related;
}

String? _text(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

/// An audit time as local wall-clock time: an ISO string with a zone (`Z`,
/// `+02:00`) is converted, one without is taken as written (as the other
/// API timestamps), and a `[y, m, d, h, min, s]` array is read too.
DateTime? parseActivityTime(Object? value) {
  if (value is List && value.length >= 3 && value.every((v) => v is num)) {
    final n = [for (final v in value) (v as num).toInt()];
    return DateTime(
      n[0],
      n[1],
      n[2],
      n.length > 3 ? n[3] : 0,
      n.length > 4 ? n[4] : 0,
      n.length > 5 ? n[5] : 0,
    );
  }
  if (value is! String) return null;
  final text = value.trim();
  final zoned = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(text);
  if (zoned) return DateTime.tryParse(text)?.toLocal();
  return parseApiDateTime(text) ?? DateTime.tryParse(text);
}

/// A change value as text: booleans through [yesNo], whole numbers grouped
/// ("1,500"), lists and objects as JSON, anything else as given.
String activityValueText(Object? value, String Function(bool) yesNo) {
  if (value is bool) return yesNo(value);
  if (value is num) {
    if (value == value.roundToDouble() && value.abs() < 1e15) {
      return _grouped(value.toInt());
    }
    return value.toString();
  }
  if (value is Map || value is List) return jsonEncode(value);
  return value?.toString() ?? '';
}

String _grouped(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// An API field name for people: "unitPrice" or "unit_price" → "Unit
/// price" (the portal title-cases each word; the boards use sentence case).
String activityFieldLabel(String field) {
  final spaced = field
      .replaceAll('_', ' ')
      .replaceAllMapped(RegExp(r'(?<=[a-z0-9])(?=[A-Z])'), (_) => ' ')
      .trim();
  if (spaced.isEmpty) return field;
  final words = spaced.split(RegExp(r'\s+'));
  final out = [
    for (var i = 0; i < words.length; i++)
      // Keep acronyms ("TIN", "ID") as they are.
      words[i] == words[i].toUpperCase() && words[i].length > 1
          ? words[i]
          : i == 0
          ? words[i][0].toUpperCase() + words[i].substring(1).toLowerCase()
          : words[i].toLowerCase(),
  ];
  return out.join(' ');
}

/// GET /audit/activity-log/table/{table}/record/{id}?page=&size=: one
/// record's history, newest first, as the portal's per-record modal loads
/// it (10 a page). Needs VIEW_ACTIVITY_LOGS on the record's route (checked
/// by the app, not the server).
class RecordActivityRequest extends ApiRequest<Paged<ActivityLog>> {
  RecordActivityRequest({
    required String table,
    required String id,
    required int page,
    int size = 10,
    super.cancelToken,
  }) : super(
         path:
             '/audit/activity-log/table/${Uri.encodeComponent(table)}'
             '/record/${Uri.encodeComponent(id)}',
         method: HttpMethod.get,
         queryParameters: ListParams(
           page: page < 1 ? 1 : page,
           size: size,
         ).toQuery(),
         decoder: (body) => Paged.fromJson(body, ActivityLog.fromJson),
       );
}

/// The audited record: its table (`product`, `voucher`) and id.
typedef ActivityRecord = ({String table, String id});

/// One record's activity, 10 a page, for the active business (a switch
/// reloads it). The route guards VIEW_ACTIVITY_LOGS.
final recordActivityProvider = NotifierProvider.autoDispose
    .family<
      RecordActivityController,
      PagedState<ActivityLog, ActivityRecord>,
      ActivityRecord
    >(RecordActivityController.new);

class RecordActivityController
    extends PagedController<ActivityLog, ActivityRecord> {
  RecordActivityController(this.record);

  final ActivityRecord record;

  @override
  ActivityRecord get initialQuery => record;

  @override
  Future<Paged<ActivityLog>> fetch(
    ActivityRecord query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(apiClientProvider)
      .runRetrying(
        () => RecordActivityRequest(
          table: query.table,
          id: query.id,
          page: page,
          cancelToken: cancelToken,
        ),
      );

  @override
  Object? idOf(ActivityLog item) => item.id.isEmpty ? null : item.id;
}

/// Rows per page of the Activity logs list: administration clamps the size
/// to 1–10, as the portal sends it.
const kActivityLogsPageSize = 10;

/// GET /administration/user/activity-logs: everything recorded by the people
/// of the active business, newest first (the portal's Activity Logs page).
/// [operation] null is Any; [startDate]/[endDate] are local calendar dates,
/// sent only together. Never sends userId (administration has no such
/// parameter).
class ActivityLogsRequest extends ApiRequest<Paged<ActivityLog>> {
  ActivityLogsRequest({
    required int page,
    int size = kActivityLogsPageSize,
    String? search,
    ActivityOperation? operation,
    DateTime? startDate,
    DateTime? endDate,
    super.cancelToken,
  }) : super(
         path: '/administration/user/activity-logs',
         method: HttpMethod.get,
         queryParameters: ListParams(
           page: page < 1 ? 1 : page,
           size: size,
           search: search,
           startDate: startDate != null && endDate != null ? startDate : null,
           endDate: startDate != null && endDate != null ? endDate : null,
           filters: {'operationType': operation?.apiValue},
         ).toQuery(),
         decoder: (body) => Paged.fromJson(body, ActivityLog.fromJson),
       );
}
