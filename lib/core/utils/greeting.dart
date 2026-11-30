import 'package:umo_bars_portal/core/l10n/l10n.dart';

/// Time of day on the phone's clock: morning before 12:00, afternoon before
/// 18:00, evening after.
String greetingFor(AppLocalizations l10n, DateTime now) {
  if (now.hour < 12) return l10n.homeGreetingMorning;
  if (now.hour < 18) return l10n.homeGreetingAfternoon;
  return l10n.homeGreetingEvening;
}

/// Home's greeting: "Good evening, Aimable" (the name drawn 600), or the
/// greeting alone without a first name.
({String text, String? name}) greetingLine(
  AppLocalizations l10n,
  DateTime now,
  String? firstName,
) {
  final greeting = greetingFor(l10n, now);
  final name = firstName?.trim();
  if (name == null || name.isEmpty) return (text: greeting, name: null);
  return (text: l10n.homeGreetingNamed(greeting, name), name: name);
}
