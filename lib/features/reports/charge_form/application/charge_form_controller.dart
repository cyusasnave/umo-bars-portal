import 'dart:async';
import 'dart:io' show HttpException;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/features/reports/shared/data/client_loans_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/loan_charges_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_changed.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_repository.dart';

/// One open loan on the form, with its client (the answer is grouped by
/// client; the form lists loans).
@immutable
class ChargeLoan {
  const ChargeLoan({
    required this.loan,
    required this.clientName,
    this.clientPhone,
  });

  final ClientLoan loan;
  final String clientName;
  final String? clientPhone;

  String get id => loan.id;
}

/// Why the last charge left the form open: shown above the button until
/// the form changes.
sealed class ChargeNotice {
  const ChargeNotice();
}

/// The server refused the whole request; nothing was charged.
final class ChargeRefusedNotice extends ChargeNotice {
  const ChargeRefusedNotice(this.message);

  /// The server's text; null shows the generic error.
  final String? message;
}

/// The answer was lost after sending.
final class ChargeUnknownNotice extends ChargeNotice {
  const ChargeUnknownNotice();
}

const _unset = Object();

@immutable
class ChargeFormState {
  const ChargeFormState({
    this.employee,
    this.from,
    this.to,
    this.quick,
    this.loans,
    this.unticked = const {},
    this.loading = false,
    this.error,
    this.submitting = false,
    this.notice,
  });

  final Employee? employee;
  final DateTime? from;
  final DateTime? to;

  /// The quick chip whose month is applied, until a wheel changes it.
  final PeriodPreset? quick;

  /// The employee's open loans for the period (exact match), server order;
  /// null until the first answer for the current choice.
  final List<ChargeLoan>? loans;

  /// Loans the user unticked (every loan starts ticked).
  final Set<String> unticked;
  final bool loading;
  final Object? error;
  final bool submitting;
  final ChargeNotice? notice;

  bool get hasChoice => employee != null && from != null && to != null;

  List<ChargeLoan> get ticked => [
    for (final l in loans ?? const <ChargeLoan>[])
      if (!unticked.contains(l.id)) l,
  ];

  num get total => ticked.fold<num>(0, (t, l) => t + l.loan.outstandingAmount);

  /// Select all: true when every loan is ticked, null when some are, false
  /// when none are.
  bool? get allTicked {
    final all = loans?.length ?? 0;
    final n = ticked.length;
    if (all > 0 && n == all) return true;
    return n == 0 ? false : null;
  }

  bool get ready =>
      hasChoice &&
      loans != null &&
      !loading &&
      error == null &&
      !submitting &&
      ticked.isNotEmpty;

  ChargeFormState copyWith({
    Object? employee = _unset,
    Object? from = _unset,
    Object? to = _unset,
    Object? quick = _unset,
    Object? loans = _unset,
    Set<String>? unticked,
    bool? loading,
    Object? error = _unset,
    bool? submitting,
    Object? notice = _unset,
  }) => ChargeFormState(
    employee: employee == _unset ? this.employee : employee as Employee?,
    from: from == _unset ? this.from : from as DateTime?,
    to: to == _unset ? this.to : to as DateTime?,
    quick: quick == _unset ? this.quick : quick as PeriodPreset?,
    loans: loans == _unset ? this.loans : loans as List<ChargeLoan>?,
    unticked: unticked ?? this.unticked,
    loading: loading ?? this.loading,
    error: error == _unset ? this.error : error,
    submitting: submitting ?? this.submitting,
    notice: notice == _unset ? this.notice : notice as ChargeNotice?,
  );
}

/// How one `POST /core/loan-charge` ended.
sealed class ChargeAttempt {
  const ChargeAttempt();
}

/// A 200: some, all or none of the loans were charged.
final class ChargeAnswered extends ChargeAttempt {
  const ChargeAnswered(this.result);

  final LoanChargeResult result;
}

/// The server refused the whole request (rolled back).
final class ChargeRefused extends ChargeAttempt {
  const ChargeRefused(this.message);

  final String? message;
}

/// No connection: the request never left the phone.
final class ChargeNotSent extends ChargeAttempt {
  const ChargeNotSent();
}

/// The request may have reached the server but no answer came back.
final class ChargeUnknown extends ChargeAttempt {
  const ChargeUnknown();
}

/// The charge form's state (Canvas 6 Charge to employee). Lives while the
/// form is open; a business switch starts it over (the form closes then).
final chargeFormProvider =
    NotifierProvider.autoDispose<ChargeFormController, ChargeFormState>(
      ChargeFormController.new,
    );

class ChargeFormController extends Notifier<ChargeFormState> {
  CancelToken? _cancel;
  Timer? _debounce;
  int _epoch = 0;

  static const _wheelDelay = Duration(milliseconds: 300);

  /// The portal reads every loan in one page; a later page only when the
  /// server says there is one.
  static const _pageSize = 10000;
  static const _maxPages = 20;

  @override
  ChargeFormState build() {
    ref.watch(activeBusinessIdProvider);
    ref.onDispose(() {
      _debounce?.cancel();
      _cancel?.cancel();
    });
    _epoch++;
    return const ChargeFormState();
  }

  /// Picking an employee re-ticks every loan; without dates yet the period
  /// becomes This month (the board), dates already set are kept.
  void pickEmployee(Employee employee, DateTime today) {
    var next = state.copyWith(employee: employee, notice: null);
    if (state.from == null || state.to == null) {
      final month = PeriodPreset.thisMonth.rangeFor(today)!;
      next = next.copyWith(
        from: month.from,
        to: month.to,
        quick: PeriodPreset.thisMonth,
      );
    }
    state = next;
    _reload();
  }

  /// A Last month / This month chip.
  void applyQuick(PeriodPreset preset, DateTime today) {
    final range = preset.rangeFor(today);
    if (range == null || state.employee == null) return;
    state = state.copyWith(
      from: range.from,
      to: range.to,
      quick: preset,
      notice: null,
    );
    _reload();
  }

  /// A wheel tick: applied at once, the loans follow 300 ms after the last.
  void setRange(DateTime from, DateTime to) {
    if (state.employee == null) return;
    if (state.from != null &&
        state.to != null &&
        isSameDay(state.from!, from) &&
        isSameDay(state.to!, to)) {
      return;
    }
    state = state.copyWith(from: from, to: to, quick: null, notice: null);
    _reload(delay: _wheelDelay);
  }

  void toggle(String id, bool ticked) {
    final unticked = {...state.unticked};
    ticked ? unticked.remove(id) : unticked.add(id);
    state = state.copyWith(unticked: unticked, notice: null);
  }

  /// Select all: every loan, or none.
  void tickAll(bool ticked) {
    state = state.copyWith(
      unticked: ticked
          ? const {}
          : {for (final l in state.loans ?? const <ChargeLoan>[]) l.id},
      notice: null,
    );
  }

  /// Try again, and the reload after a charge: every loan ticked again.
  void reload() => _reload();

  /// [keepTicks] keeps the user's exclusions (the reload after a refused or
  /// unconfirmed charge, as the portal does).
  void _reload({Duration delay = Duration.zero, bool keepTicks = false}) {
    _debounce?.cancel();
    _cancel?.cancel();
    final epoch = ++_epoch;
    if (!state.hasChoice) {
      state = state.copyWith(loans: null, loading: false, error: null);
      return;
    }
    state = state.copyWith(
      loading: true,
      error: null,
      unticked: keepTicks ? null : const {},
    );
    if (delay == Duration.zero) {
      unawaited(_load(epoch, keepTicks: keepTicks));
    } else {
      _debounce = Timer(
        delay,
        () => unawaited(_load(epoch, keepTicks: keepTicks)),
      );
    }
  }

  Future<void> _load(int epoch, {bool keepTicks = false}) async {
    final employee = state.employee;
    final from = state.from;
    final to = state.to;
    if (employee == null || from == null || to == null) return;
    final cancel = _cancel = CancelToken();
    final repository = ref.read(reportsRepositoryProvider);
    try {
      final rows = <ChargeLoan>[];
      for (var page = 1; page <= _maxPages; page++) {
        final answer = await repository.clientLoans(
          ListParams(page: page, size: _pageSize, startDate: from, endDate: to),
          seller: employee.name,
          cancelToken: cancel,
        );
        for (final client in answer.items) {
          for (final loan in client.loans) {
            if (!_madeBy(loan, employee)) continue;
            rows.add(
              ChargeLoan(
                loan: loan,
                clientName: client.clientName,
                clientPhone: client.clientPhone,
              ),
            );
          }
        }
        if (answer.pagination.last || answer.items.isEmpty) break;
      }
      if (!ref.mounted || epoch != _epoch) return;
      state = state.copyWith(
        loans: List<ChargeLoan>.unmodifiable(rows),
        loading: false,
        error: null,
        unticked: keepTicks
            ? {
                for (final r in rows)
                  if (state.unticked.contains(r.id)) r.id,
              }
            : const {},
      );
    } catch (error) {
      if (!ref.mounted || epoch != _epoch) return;
      // No figure for loans that are not on screen.
      state = state.copyWith(
        loans: null,
        loading: false,
        error: error,
        unticked: const {},
      );
    }
  }

  /// The `seller` filter is a contains match on the name stamped on the
  /// sale; only the picked user's own loans may be charged to them
  /// (critic 3): the sale's maker id, else the exact name.
  static bool _madeBy(ClientLoan loan, Employee employee) {
    final by = loan.createdBy;
    if (by != null) return by == employee.id;
    return loan.serverName?.trim() == employee.name.trim();
  }

  /// `POST /core/loan-charge` with the ticked loans, in list order. Sent
  /// once; the form is locked meanwhile. Lists that show charges reload
  /// after any answer that may have charged something.
  Future<ChargeAttempt> charge({String? note}) async {
    final ids = [for (final l in state.ticked) l.id];
    if (ids.isEmpty || state.submitting) return const ChargeNotSent();
    state = state.copyWith(submitting: true, notice: null);
    try {
      final result = await ref
          .read(reportsRepositoryProvider)
          .chargeLoans(voucherIds: ids, note: note);
      if (ref.mounted) {
        ref.reportsChanged(ReportTopic.values);
        state = state.copyWith(submitting: false);
      }
      return ChargeAnswered(result);
    } catch (error) {
      if (!ref.mounted) return _attemptOf(error);
      state = state.copyWith(submitting: false);
      final attempt = _attemptOf(error);
      if (attempt is ChargeUnknown) ref.reportsChanged(ReportTopic.values);
      return attempt;
    }
  }

  /// After a refused or unconfirmed charge: the reason above the button and
  /// the loans read again (some may have been paid or charged since).
  void showNotice(ChargeNotice notice) {
    _reload(keepTicks: true);
    state = state.copyWith(notice: notice);
  }

  static ChargeAttempt _attemptOf(Object error) {
    if (_sentWithoutAnswer(error)) return const ChargeUnknown();
    if (isOfflineError(error)) return const ChargeNotSent();
    // A gateway in front of core may give up after core has committed.
    if (error is ServerException &&
        const {502, 503, 504}.contains(error.statusCode)) {
      return const ChargeUnknown();
    }
    final message = error is ApiException ? error.message?.trim() : null;
    return ChargeRefused(message == null || message.isEmpty ? null : message);
  }

  /// The request left the phone but no readable answer came back: timeouts
  /// after sending, a connection dropped mid-request, or a 2xx whose body
  /// failed to decode. Only a connection that never opened is "not sent".
  static bool _sentWithoutAnswer(Object error) {
    final cause = error is ApiException ? error.cause : error;
    if (error is NetworkException && cause is! DioException) return true;
    if (cause is! DioException) return false;
    return switch (cause.type) {
      DioExceptionType.sendTimeout || DioExceptionType.receiveTimeout => true,
      DioExceptionType.connectionError => cause.error is HttpException,
      DioExceptionType.badResponse || DioExceptionType.unknown =>
        cause.response == null || (cause.response!.statusCode ?? 0) < 300,
      _ => false,
    };
  }
}
