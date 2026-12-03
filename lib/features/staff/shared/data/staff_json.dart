import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';

/// Lenient readers for the staff services' JSON. The subscription service
/// drops null keys and authz drops empty ones, so every field may be absent.
abstract final class StaffJson {
  /// Trimmed text, or null when missing or blank.
  static String? text(Object? value) {
    final text = value == null ? '' : '$value'.trim();
    return text.isEmpty ? null : text;
  }

  static String id(Object? value) => value == null ? '' : '$value';

  static num number(Object? value) => parseAmount(value);

  static num? numberOrNull(Object? value) =>
      value == null || '$value'.trim().isEmpty ? null : parseAmount(value);

  static int integer(Object? value) => parseAmount(value).round();

  static int? integerOrNull(Object? value) => numberOrNull(value)?.round();

  static bool flag(Object? value, {bool fallback = false}) => switch (value) {
    bool v => v,
    String v when v.toLowerCase() == 'true' => true,
    String v when v.toLowerCase() == 'false' => false,
    _ => fallback,
  };

  /// A subscription-service instant (ISO, UTC) as the phone's local time.
  static DateTime? instant(Object? value) {
    final text = StaffJson.text(value);
    if (text == null) return null;
    return DateTime.tryParse(text)?.toLocal() ?? parseApiDateTime(text);
  }

  /// A `yyyy-MM-dd` LocalDate as is (a timestamp's date part is used).
  static DateTime? localDate(Object? value) => parseIsoDate(text(value));

  /// A dm/authz wall-clock date-time ('yyyy-MM-dd HH:mm:ss' in the user's
  /// zone): never converted.
  static DateTime? wallClock(Object? value) => parseApiDateTime(text(value));

  /// The `name` of a nested `{id, name}` object, or the value itself when it
  /// is already a string.
  static String? nameOf(Object? value) => value is Map
      ? text(value['name']) ?? text(value['label']) ?? text(value['code'])
      : text(value);

  /// The `id` of a nested object, or null.
  static String? idOf(Object? value) => value is Map ? text(value['id']) : null;

  static List<T> list<T>(Object? value, T Function(JsonMap json) fromJson) =>
      value is List
      ? value.map((e) => fromJson(asJsonMap(e))).toList(growable: false)
      : const [];
}
