import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/ids.dart';
import 'package:umo_bars_portal/core/utils/text.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/data/portion_size_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/portion_sizes.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_repository.dart';

/// One row of Portion sizes as edited on the phone. [original] is the saved
/// size, null for a row added since the last save ("Not saved").
@immutable
class PortionRow {
  const PortionRow({
    required this.key,
    required this.name,
    required this.measure,
    this.original,
    this.sizeMl,
    this.shareParts,
    this.addToNew = false,
  });

  factory PortionRow.of(PortionSize s) => PortionRow(
    key: s.id,
    original: s,
    name: s.name,
    measure: s.measureType,
    sizeMl: s.sizeMl,
    shareParts: s.shareParts,
    addToNew: s.addToNewProducts,
  );

  factory PortionRow.blank() =>
      PortionRow(key: newRecordId(), name: '', measure: PortionMeasure.fixed);

  final String key;
  final PortionSize? original;
  final String name;
  final PortionMeasure measure;

  /// FIXED: ml (null while unmeasured).
  final num? sizeMl;

  /// SHARE: 2–100 (the sheet offers 2, 3 and 4).
  final int? shareParts;
  final bool addToNew;

  bool get isNew => original == null;
  bool get isWhole => measure == PortionMeasure.whole;
  int get linked => original?.linkedProductsCount ?? 0;
  bool get unnamed => name.trim().isEmpty;

  /// Differs from the saved size (or is new).
  bool get changed {
    final o = original;
    if (o == null) return true;
    return name.trim() != o.name ||
        measure != o.measureType ||
        addToNew != o.addToNewProducts ||
        _measureDiffers(o);
  }

  bool _measureDiffers(PortionSize o) =>
      measure != o.measureType ||
      (measure == PortionMeasure.fixed && sizeMl != o.sizeMl) ||
      (measure == PortionMeasure.share && shareParts != o.shareParts);

  /// The measure of a size products use changed: Save asks again first.
  bool get usedMeasureChanged {
    final o = original;
    return o != null && o.linkedProductsCount > 0 && _measureDiffers(o);
  }

  PortionSizeInput get input => (
    name: name.trim(),
    measure: measure,
    sizeMl: sizeMl,
    shareParts: shareParts,
    addToNewProducts: addToNew,
  );

  PortionRow copyWith({
    String? name,
    PortionMeasure? measure,
    num? sizeMl,
    bool clearSize = false,
    int? shareParts,
    bool clearShare = false,
    bool? addToNew,
  }) => PortionRow(
    key: key,
    original: original,
    name: name ?? this.name,
    measure: measure ?? this.measure,
    sizeMl: clearSize ? null : sizeMl ?? this.sizeMl,
    shareParts: clearShare ? null : shareParts ?? this.shareParts,
    addToNew: addToNew ?? this.addToNew,
  );

  /// [changes] (an edited copy of this row) laid over [base], a fresh read
  /// of the same size.
  PortionRow over(PortionSize base) => PortionRow(
    key: base.id,
    original: base,
    name: name,
    measure: measure,
    sizeMl: sizeMl,
    shareParts: shareParts,
    addToNew: addToNew,
  );
}

@immutable
class PortionSizesState {
  const PortionSizesState({
    this.businessId,
    this.rows,
    this.removed = const [],
    this.loading = false,
    this.loadError,
    this.saving = false,
    this.confirmArmed = false,
    this.tried = false,
    this.saveError,
  });

  final String? businessId;

  /// In list order (Full bottle last); null until the first read lands.
  final List<PortionRow>? rows;

  /// Saved sizes removed since the last save (deleted first on Save).
  final List<PortionSize> removed;
  final bool loading;

  /// The last failed read; with rows on screen they stay.
  final Object? loadError;
  final bool saving;

  /// The amber "Press Save changes again to confirm." line is up.
  final bool confirmArmed;

  /// Save was pressed with unnamed rows: their names show in red.
  final bool tried;

  /// What stopped the last save part-way (shown as a notice).
  final Object? saveError;

  bool get dirty =>
      removed.isNotEmpty || (rows?.any((r) => r.changed) ?? false);

  /// Used sizes whose measure changed, for the confirm line.
  List<PortionRow> get usedChanges => [
    for (final r in rows ?? const <PortionRow>[])
      if (r.usedMeasureChanged) r,
  ];

  PortionSizesState copyWith({
    List<PortionRow>? rows,
    List<PortionSize>? removed,
    bool? loading,
    Object? loadError,
    bool clearLoadError = false,
    bool? saving,
    bool? confirmArmed,
    bool? tried,
    Object? saveError,
    bool clearSaveError = false,
  }) => PortionSizesState(
    businessId: businessId,
    rows: rows ?? this.rows,
    removed: removed ?? this.removed,
    loading: loading ?? this.loading,
    loadError: clearLoadError ? null : loadError ?? this.loadError,
    saving: saving ?? this.saving,
    confirmArmed: confirmArmed ?? this.confirmArmed,
    tried: tried ?? this.tried,
    saveError: clearSaveError ? null : saveError ?? this.saveError,
  );
}

enum PortionSaveResult {
  saved,

  /// A row has no name: "Check the highlighted portions before saving."
  unnamed,

  /// The confirm line is now up; nothing was sent.
  confirm,

  /// Stopped part-way: [PortionSizesState.saveError], the list read again
  /// with what didn't go through applied on top.
  failed,
}

/// Portion sizes as the screen edits them: every change stays on the phone
/// until Save changes, which then runs the portal's sequence one call at a
/// time (DELETE removed, PUT changed, POST new), stopping at the first
/// failure (critic 50).
final portionSizesEditorProvider =
    NotifierProvider.autoDispose<PortionSizesEditor, PortionSizesState>(
      PortionSizesEditor.new,
    );

class PortionSizesEditor extends Notifier<PortionSizesState> {
  int _epoch = 0;
  CancelToken? _cancel;

  @override
  PortionSizesState build() {
    final businessId = ref.watch(activeBusinessIdProvider);
    ref.onDispose(() {
      _epoch++;
      _cancel?.cancel();
    });
    if (businessId == null) return const PortionSizesState(loading: true);
    unawaited(_load());
    return PortionSizesState(businessId: businessId, loading: true);
  }

  Future<List<PortionSize>> _read() {
    _cancel?.cancel();
    final cancel = _cancel = CancelToken();
    return ref
        .read(productRepositoryProvider)
        .portionSizes(cancelToken: cancel);
  }

  Future<void> _load() async {
    final epoch = ++_epoch;
    try {
      final sizes = await _read();
      if (!_current(epoch)) return;
      state = PortionSizesState(
        businessId: state.businessId,
        rows: [for (final s in sizes) PortionRow.of(s)],
      );
    } catch (error) {
      if (!_current(epoch)) return;
      state = state.copyWith(loading: false, loadError: error);
    }
  }

  bool _current(int epoch) => ref.mounted && epoch == _epoch;

  /// Try again (no rows yet), or pull to refresh with nothing unsaved.
  Future<void> refresh() {
    if (state.saving || state.dirty) return Future.value();
    state = state.copyWith(loading: true, clearLoadError: true);
    return _load();
  }

  PortionRow? row(String key) {
    for (final r in state.rows ?? const <PortionRow>[]) {
      if (r.key == key) return r;
    }
    return null;
  }

  /// A new unnamed row just before Full bottle; its key opens its sheet.
  String add() {
    final rows = [...?state.rows];
    final blank = PortionRow.blank();
    final whole = rows.indexWhere((r) => r.isWhole);
    rows.insert(whole < 0 ? rows.length : whole, blank);
    state = state.copyWith(
      rows: rows,
      confirmArmed: false,
      clearSaveError: true,
    );
    return blank.key;
  }

  /// The sheet's Done: the draft replaces its row (no request).
  void apply(PortionRow draft) {
    final rows = state.rows;
    if (rows == null) return;
    state = state.copyWith(
      rows: [for (final r in rows) r.key == draft.key ? draft : r],
      confirmArmed: false,
      clearSaveError: true,
    );
  }

  /// Remove portion: gone from the list, deleted on Save when it was saved.
  void remove(String key) {
    final rows = state.rows;
    final target = row(key);
    if (rows == null || target == null || target.isWhole) return;
    state = state.copyWith(
      rows: [
        for (final r in rows)
          if (r.key != key) r,
      ],
      removed: [...state.removed, ?target.original],
      confirmArmed: false,
      clearSaveError: true,
    );
  }

  /// Another row (not [key]) already has [name], case-insensitive.
  bool nameTaken(String key, String name) => (state.rows ?? const []).any(
    (r) => r.key != key && !r.unnamed && sameName(r.name, name),
  );

  Future<PortionSaveResult> save() async {
    final rows = state.rows;
    if (rows == null || state.saving) return PortionSaveResult.failed;
    if (rows.any((r) => r.unnamed)) {
      state = state.copyWith(tried: true);
      return PortionSaveResult.unnamed;
    }
    if (state.usedChanges.isNotEmpty && !state.confirmArmed) {
      state = state.copyWith(confirmArmed: true);
      return PortionSaveResult.confirm;
    }

    final removed = [...state.removed];
    final changed = [
      for (final r in rows)
        if (!r.isNew && r.changed) r,
    ];
    final created = [
      for (final r in rows)
        if (r.isNew) r,
    ];
    state = state.copyWith(saving: true, clearSaveError: true);
    final repository = ref.read(portionSizeRepositoryProvider);
    // Outlives this editor when Portion sizes is left mid-save.
    final container = ref.container;
    final epoch = ++_epoch;
    Object? failure;
    var deleted = 0, updated = 0, posted = 0;
    try {
      for (final s in removed) {
        await repository.delete(s.id);
        deleted++;
      }
      for (final r in changed) {
        await repository.update(r.original!.id, r.input);
        updated++;
      }
      for (final r in created) {
        await repository.create(r.input);
        posted++;
      }
    } catch (error) {
      failure = error;
    }
    // Whatever went through is what the product form reads from now on,
    // also when the screen has closed in the meantime. A timed-out POST
    // may have gone through too.
    final uncertainPost =
        failure is TimeoutException &&
        deleted == removed.length &&
        updated == changed.length &&
        posted < created.length;
    if (deleted + updated + posted > 0 || uncertainPost) {
      container.invalidate(portionSizesProvider);
    }
    if (!ref.mounted) return PortionSaveResult.failed;

    final pendingRemoved = removed.sublist(deleted);
    final pendingChanged = changed.sublist(updated);
    var pendingCreated = created.sublist(posted);
    try {
      final sizes = await _read();
      if (!_current(epoch)) return PortionSaveResult.failed;
      // The timed-out size is already on the server: not a second row.
      if (uncertainPost &&
          sizes.any((s) => sameName(s.name, pendingCreated.first.name))) {
        pendingCreated = pendingCreated.sublist(1);
      }
      state = PortionSizesState(
        businessId: state.businessId,
        rows: _reapply(sizes, pendingRemoved, pendingChanged, pendingCreated),
        removed: [
          for (final s in pendingRemoved)
            if (sizes.any((x) => x.id == s.id)) s,
        ],
        saveError: failure,
      );
    } catch (readError) {
      if (!_current(epoch)) return PortionSaveResult.failed;
      // The read failed too: keep the screen as typed, minus what saved
      // (new sizes that saved leave it), under the stale-list notice.
      final done = {for (final r in changed.take(updated)) r.key};
      final posts = {for (final r in created.take(posted)) r.key};
      state = state.copyWith(
        saving: false,
        rows: [
          for (final r in state.rows!)
            if (!posts.contains(r.key))
              done.contains(r.key) ? PortionRow.of(_saved(r)) : r,
        ],
        removed: pendingRemoved,
        loadError: readError,
        saveError: failure,
        clearSaveError: failure == null,
      );
    }
    return failure == null ? PortionSaveResult.saved : PortionSaveResult.failed;
  }

  /// [r] as the server now holds it.
  static PortionSize _saved(PortionRow r) => PortionSize(
    id: r.original!.id,
    name: r.name.trim(),
    measureType: r.measure,
    sizeMl: r.measure == PortionMeasure.fixed ? r.sizeMl : null,
    shareParts: r.measure == PortionMeasure.share ? r.shareParts : null,
    addToNewProducts: r.addToNew,
    sortOrder: r.original!.sortOrder,
    linkedProductsCount: r.original!.linkedProductsCount,
    createdOn: r.original!.createdOn,
  );

  /// A fresh list with the changes that didn't go through laid over it, so
  /// the screen still shows them as unsaved.
  static List<PortionRow> _reapply(
    List<PortionSize> sizes,
    List<PortionSize> removed,
    List<PortionRow> changed,
    List<PortionRow> created,
  ) {
    final gone = {for (final s in removed) s.id};
    final edits = {for (final r in changed) r.original!.id: r};
    final rows = <PortionRow>[
      for (final s in sizes)
        if (!gone.contains(s.id)) edits[s.id]?.over(s) ?? PortionRow.of(s),
    ];
    final whole = rows.indexWhere((r) => r.isWhole);
    rows.insertAll(whole < 0 ? rows.length : whole, created);
    return rows;
  }
}
