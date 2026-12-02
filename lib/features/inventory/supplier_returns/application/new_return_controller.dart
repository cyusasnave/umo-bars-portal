import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/data/return_models.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/data/return_requests.dart';

/// Why a lookup found nothing to return against.
sealed class LookupProblem {
  const LookupProblem();
}

final class LookupNotFound extends LookupProblem {
  const LookupNotFound();
}

/// Found, but not a purchase (a sale number).
final class LookupNotAPurchase extends LookupProblem {
  const LookupNotAPurchase(this.no);
  final String no;
}

final class LookupOffline extends LookupProblem {
  const LookupOffline();
}

/// The server's own refusal, or null for the generic one.
final class LookupFailed extends LookupProblem {
  const LookupFailed(this.message);
  final String? message;
}

/// How a submit ended when it didn't save.
sealed class SubmitProblem {
  const SubmitProblem();
}

/// Nothing was sent (no connection).
final class SubmitOffline extends SubmitProblem {
  const SubmitOffline();
}

/// Sent, but no answer came back: it may have been saved (critic 52).
final class SubmitUnknown extends SubmitProblem {
  const SubmitUnknown();
}

/// The server refused it ("Insufficient stock…", "Return window of 7 days
/// has expired."); null for the generic message.
final class SubmitRefused extends SubmitProblem {
  const SubmitRefused(this.message);
  final String? message;
}

@immutable
class NewReturnState {
  const NewReturnState({
    this.lookingUp = false,
    this.problem,
    this.purchase,
    this.selected = const {},
    this.paymentMethodId,
    this.saving = false,
    this.submitProblem,
  });

  final bool lookingUp;
  final LookupProblem? problem;

  /// The purchase found by number.
  final ReturnLookup? purchase;

  /// Ticked voucher item ids and how many of each go back.
  final Map<String, int> selected;
  final String? paymentMethodId;
  final bool saving;
  final SubmitProblem? submitProblem;

  /// Σ ticked quantity × unit price.
  num get value {
    final purchase = this.purchase;
    if (purchase == null) return 0;
    num sum = 0;
    for (final item in purchase.items) {
      sum += (selected[item.id] ?? 0) * item.unitPrice;
    }
    return sum;
  }

  bool get needsPayment =>
      selected.isNotEmpty && (purchase?.needsPaymentFor(value) ?? false);

  /// A purchase within its window with something left to return.
  bool get canReturn {
    final purchase = this.purchase;
    return purchase != null &&
        !purchase.returnWindowExpired &&
        !purchase.everythingReturned;
  }

  NewReturnState copyWith({
    bool? lookingUp,
    LookupProblem? problem,
    bool clearProblem = false,
    ReturnLookup? purchase,
    bool clearPurchase = false,
    Map<String, int>? selected,
    String? paymentMethodId,
    bool clearPayment = false,
    bool? saving,
    SubmitProblem? submitProblem,
    bool clearSubmitProblem = false,
  }) => NewReturnState(
    lookingUp: lookingUp ?? this.lookingUp,
    problem: clearProblem ? null : problem ?? this.problem,
    purchase: clearPurchase ? null : purchase ?? this.purchase,
    selected: selected ?? this.selected,
    paymentMethodId: clearPayment
        ? null
        : paymentMethodId ?? this.paymentMethodId,
    saving: saving ?? this.saving,
    submitProblem: clearSubmitProblem
        ? null
        : submitProblem ?? this.submitProblem,
  );
}

/// The New return form's lookup, picks and submit. One per open form.
final newReturnControllerProvider =
    NotifierProvider.autoDispose<NewReturnController, NewReturnState>(
      NewReturnController.new,
    );

class NewReturnController extends Notifier<NewReturnState> {
  CancelToken? _cancel;
  int _epoch = 0;

  @override
  NewReturnState build() {
    ref.onDispose(() {
      _epoch++;
      _cancel?.cancel();
    });
    return const NewReturnState();
  }

  /// [no] as typed; trimmed and uppercased here. A new search clears the
  /// ticks, the payment mode and any error.
  Future<void> lookup(String no) async {
    final number = no.trim().toUpperCase();
    if (number.isEmpty || state.saving) return;
    final epoch = ++_epoch;
    _cancel?.cancel();
    final cancel = _cancel = CancelToken();
    state = const NewReturnState(lookingUp: true);
    try {
      final found = await ref
          .read(supplierReturnRepositoryProvider)
          .lookup(number, cancelToken: cancel);
      if (!_current(epoch)) return;
      state = found.isPurchase
          ? NewReturnState(purchase: found)
          : NewReturnState(problem: LookupNotAPurchase(number));
    } catch (error) {
      if (!_current(epoch) || error is CancelledException) return;
      state = NewReturnState(problem: _lookupProblem(error));
    }
  }

  static LookupProblem _lookupProblem(Object error) {
    if (isOfflineError(error)) return const LookupOffline();
    if (error is NotFoundException) return const LookupNotFound();
    return LookupFailed(_serverMessage(error));
  }

  /// Ticking sets 1; unticking drops the line. The payment mode goes when
  /// its section hides.
  void toggle(ReturnableItem item, bool on) {
    if (state.saving || (on && !item.returnable)) return;
    final selected = {...state.selected};
    if (on) {
      selected[item.id] = 1;
    } else {
      selected.remove(item.id);
    }
    _setSelected(selected);
  }

  void setQuantity(ReturnableItem item, int quantity) {
    if (state.saving || !state.selected.containsKey(item.id)) return;
    final q = quantity.clamp(1, item.availableUnits);
    _setSelected({...state.selected, item.id: q});
  }

  void _setSelected(Map<String, int> selected) {
    final next = state.copyWith(selected: selected, clearSubmitProblem: true);
    state = next.needsPayment ? next : next.copyWith(clearPayment: true);
  }

  void pickPayment(String id) {
    if (state.saving) return;
    state = state.copyWith(paymentMethodId: id, clearSubmitProblem: true);
  }

  /// Sends the return once (never retried). True when saved: the lists,
  /// the purchases and Home's bell are refreshed. Validation is the form's.
  Future<bool> submit({String? notes}) async {
    final purchase = state.purchase;
    if (purchase == null || state.saving || state.selected.isEmpty) {
      return false;
    }
    final needsPayment = state.needsPayment;
    final lines = <NewReturnLine>[
      for (final item in purchase.items)
        if (state.selected[item.id] case final quantity?)
          (
            voucherItemId: item.id,
            productId: item.productId!,
            productVariantId: item.productVariantId,
            quantity: quantity,
          ),
    ];
    state = state.copyWith(saving: true, clearSubmitProblem: true);
    // The form may close while this is out; the refresh still happens.
    final link = ref.keepAlive();
    try {
      await ref
          .read(supplierReturnRepositoryProvider)
          .create(
            NewReturnInput(
              voucherId: purchase.id,
              lines: lines,
              paymentMethodId: needsPayment ? state.paymentMethodId : null,
              notes: notes,
            ),
          );
      ref.inventoryChanged({
        InventoryTopic.returns,
        InventoryTopic.purchases,
        InventoryTopic.products,
      }, stockMoved: true);
      return true;
    } catch (error) {
      final problem = _submitProblem(error);
      if (problem is SubmitUnknown) {
        ref.inventoryChanged({InventoryTopic.returns});
      }
      if (ref.mounted) {
        state = state.copyWith(saving: false, submitProblem: problem);
      }
      return false;
    } finally {
      link.close();
    }
  }

  static SubmitProblem _submitProblem(Object error) {
    if (isOfflineError(error)) {
      return _nothingSent(error)
          ? const SubmitOffline()
          : const SubmitUnknown();
    }
    return SubmitRefused(_serverMessage(error));
  }

  /// A connection that never opened sent nothing; a timeout or a dropped
  /// connection after that may have saved it. Dio files "Connection closed
  /// before full header was received" (already sent) under connectionError.
  static bool _nothingSent(Object error) {
    final cause = error is ApiException ? error.cause : error;
    if (cause is! DioException) return false;
    return switch (cause.type) {
      DioExceptionType.connectionTimeout => true,
      DioExceptionType.connectionError => cause.error is! HttpException,
      _ => false,
    };
  }

  bool _current(int epoch) => ref.mounted && epoch == _epoch;
}

/// The server's `message` for a refusal it explained; null otherwise.
String? _serverMessage(Object error) {
  if (error is! ApiException) return null;
  final cause = error.cause;
  if (cause is! DioException) return null;
  final data = cause.response?.data;
  if (data is! Map) return null;
  final message = data['message'];
  return message is String && message.trim().isNotEmpty ? message.trim() : null;
}
