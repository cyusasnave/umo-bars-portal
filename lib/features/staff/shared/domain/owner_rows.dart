import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';

/// One owner: every customer record sharing an `accountId` (Canvas 8 "one
/// owner, one row"). Lists and Home sheets lead with [codesLabel] (owner
/// decision 1); the details screen, which loads each record with its
/// contacts, shows [detailName].
@immutable
class OwnerRow {
  const OwnerRow({required this.accountId, required this.records});

  final String accountId;

  /// In order of first appearance; never empty.
  final List<CustomerRecord> records;

  /// Customer codes, sorted: 'CUS-0124', 'CUS-0131'.
  List<String> get codes =>
      [for (final r in records) r.customerCode]
          .where((c) => c.isNotEmpty)
          .toList()
        ..sort();

  /// The list title: 'CUS-0124 · CUS-0131'.
  String get codesLabel => codes.join(' · ');

  /// ACTIVE when any record is active, else the status of the record with
  /// the lowest customer code (the raw name: format it with `enumLabel`).
  String get status => (records.firstWhere(
    (r) => r.isActive,
    orElse: () => records.reduce(
      (a, b) => b.customerCode.compareTo(a.customerCode) < 0 ? b : a,
    ),
  )).accountStatus;

  /// Customer since: the earliest record's creation.
  DateTime? get since {
    DateTime? first;
    for (final r in records) {
      final at = r.createdOn;
      if (at != null && (first == null || at.isBefore(first))) first = at;
    }
    return first;
  }

  /// Every contact across the records (filled only on records read with
  /// GET /customer/{id}).
  List<CustomerContact> get contacts => [
    for (final r in records) ...r.contacts,
  ];

  /// The primary contact's name, else the first contact's, else the newest
  /// record's code (Customers board nameOf).
  String get detailName {
    final all = contacts;
    final primary = all.where((c) => c.isPrimary && c.name.isNotEmpty);
    if (primary.isNotEmpty) return primary.first.name;
    final named = all.where((c) => c.name.isNotEmpty);
    if (named.isNotEmpty) return named.first.name;
    return records.last.customerCode;
  }

  /// [records] with [incoming] added (same id replaces, keeping its place).
  OwnerRow merge(CustomerRecord incoming) {
    final at = records.indexWhere((r) => r.id == incoming.id);
    final next = [...records];
    if (at >= 0) {
      next[at] = incoming;
    } else {
      next.add(incoming);
    }
    return OwnerRow(accountId: accountId, records: List.unmodifiable(next));
  }
}

/// Groups [records] by `accountId` in order of first appearance; a later
/// record joins its owner's row, which never moves. Records with the same id
/// show once. Records without an account id stay rows of their own.
List<OwnerRow> groupCustomers(Iterable<CustomerRecord> records) {
  final rows = <OwnerRow>[];
  final index = <String, int>{};
  for (final record in records) {
    final key = record.accountId.isEmpty
        ? 'record:${record.id}'
        : record.accountId;
    final at = index[key];
    if (at == null) {
      index[key] = rows.length;
      rows.add(OwnerRow(accountId: record.accountId, records: [record]));
    } else {
      rows[at] = rows[at].merge(record);
    }
  }
  return List.unmodifiable(rows);
}
