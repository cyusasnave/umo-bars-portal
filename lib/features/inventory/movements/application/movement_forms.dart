import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/ids.dart';
import 'package:umo_bars_portal/features/home/application/out_of_stock.dart';
import 'package:umo_bars_portal/features/inventory/movements/data/movement_models.dart';
import 'package:umo_bars_portal/features/inventory/movements/data/movement_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_selection.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/movement_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/open_bottle_counter.dart';

/// A 6-decimal stock figure without float noise.
num roundStock(num value) => (value * 1e6).round() / 1e6;

/// One card of New stock adjustment. Plain and variant products count a
/// [physical] figure; portion products count [sealed] bottles and at most
/// one [open] bottle.
@immutable
class CountEntry {
  const CountEntry({
    required this.id,
    required this.pick,
    this.physical = 0,
    this.sealed = 0,
    this.open,
    this.reason = '',
  });

  /// A new card for [pick]: the physical figure starts at the system's
  /// whole stock (portal), a portion product at its sealed bottles plus the
  /// open one the system expects.
  factory CountEntry.start(SelectedProduct pick) {
    if (pick.isPortion) {
      final (sealed, open) = startingBottleCount(pick.product);
      return CountEntry(
        id: newRecordId(),
        pick: pick,
        sealed: sealed,
        open: open,
      );
    }
    final system = pick.stockQuantity;
    return CountEntry(
      id: newRecordId(),
      pick: pick,
      physical: system <= 0 ? 0 : (system + stockEpsilon).floor(),
    );
  }

  final String id;
  final SelectedProduct pick;
  final int physical;
  final int sealed;
  final OpenBottle? open;
  final String reason;

  bool get isPortion => pick.isPortion;
  String get key => pick.key;
  String get unit => pick.unit;
  num get system => pick.stockQuantity;

  List<OpenBottle> get openBottles => [?open];

  /// What was counted: the figure, or sealed + the valid open bottle's
  /// share (0 while it is blank or out of bounds).
  num get counted =>
      isPortion ? countedBottles(pick.product, sealed, openBottles) : physical;

  num get change => roundStock(counted - system);

  bool get reasonMissing => reason.trim().isEmpty;

  /// Every open bottle filled in and within bounds.
  bool get bottlesValid =>
      !isPortion || openBottlesValid(pick.product, openBottles);

  CountEntry copyWith({
    int? physical,
    int? sealed,
    OpenBottle? Function()? open,
    String? reason,
  }) => CountEntry(
    id: id,
    pick: pick,
    physical: physical ?? this.physical,
    sealed: sealed ?? this.sealed,
    open: open == null ? this.open : open(),
    reason: reason ?? this.reason,
  );

  /// Plain or variant: the physical figure. Portion: `count` with full and
  /// open units, never a variant (the server refuses one with a count).
  Map<String, Object?> toJson(DateTime date) => {
    'date': isoDate(date),
    'productId': pick.productId,
    if (isPortion)
      'count': bottleCountJson(sealed, openBottles)
    else ...{
      'productVariantId': ?pick.variantId,
      'quantity': physical,
    },
    'description': reason.trim(),
  };
}

/// One card of Record a damage / theft or loss / sample or gift: a whole
/// [quantity] ≥ 1 (whole bottles for portion products) and an optional
/// [reason].
@immutable
class RemovalEntry {
  const RemovalEntry({
    required this.id,
    required this.pick,
    this.quantity = 1,
    this.reason = '',
  });

  factory RemovalEntry.start(SelectedProduct pick) =>
      RemovalEntry(id: newRecordId(), pick: pick);

  final String id;
  final SelectedProduct pick;
  final int quantity;
  final String reason;

  String get key => pick.key;

  /// The name the server's "Insufficient stock for {name}" uses: the
  /// variant's, else the product's.
  String get apiName => pick.variant?.name ?? pick.product.name;

  RemovalEntry copyWith({int? quantity, String? reason}) => RemovalEntry(
    id: id,
    pick: pick,
    quantity: quantity ?? this.quantity,
    reason: reason ?? this.reason,
  );

  Map<String, Object?> toJson(DateTime date) {
    final reason = this.reason.trim();
    return {
      'date': isoDate(date),
      'productId': pick.productId,
      'productVariantId': ?pick.variantId,
      'quantity': quantity,
      if (reason.isNotEmpty) 'description': reason,
    };
  }
}

/// How a bulk save ended.
sealed class MovementSave {
  const MovementSave();
}

final class MovementSaved extends MovementSave {
  const MovementSaved(this.rows);

  final List<StockMovement> rows;
}

/// The server refused it (nothing saved): its [message], and the product
/// or variant name an "Insufficient stock for …" refusal names.
final class MovementRefused extends MovementSave {
  const MovementRefused(this.message, {this.insufficientFor});

  final String message;
  final String? insufficientFor;
}

/// A 500 or an unreadable refusal: "Couldn't save. Check the entries and
/// try again." (critic 48).
final class MovementFailed extends MovementSave {
  const MovementFailed();
}

/// No connection: nothing left the phone.
final class MovementOffline extends MovementSave {
  const MovementOffline();
}

/// Sent, but no answer came back (critic 52): it may have been saved.
final class MovementUnknown extends MovementSave {
  const MovementUnknown();
}

final _insufficient = RegExp(
  r"^Insufficient stock for (?:product |variant )?'?(.+?)'?\. "
  r'(?:Available|Current stock):',
);

/// The name in "Insufficient stock for Mützig 33 cl. Available: 7,
/// Requested: 9" (or the "for product '…'. Current stock" form); null for
/// any other message.
@visibleForTesting
String? insufficientStockName(String message) =>
    _insufficient.firstMatch(message.trim())?.group(1)?.trim();

/// POSTs every entry of [kind] at once (ApiRun.run, never retried) and says
/// how it ended. Never throws.
Future<MovementSave> saveMovements(
  MovementRepository repository,
  MovementKind kind,
  List<Map<String, Object?>> entries,
) async {
  try {
    return MovementSaved(await repository.create(kind, entries));
  } catch (error) {
    return _outcome(error);
  }
}

MovementSave _outcome(Object error) {
  if (_sentWithoutAnswer(error)) return const MovementUnknown();
  if (isOfflineError(error)) return const MovementOffline();
  final message = switch (error) {
    BadRequestException(:final message) ||
    ValidationException(:final message) ||
    ConflictException(:final message) ||
    ForbiddenException(:final message) ||
    NotFoundException(:final message) => message?.trim(),
    _ => null,
  };
  if (message == null || message.isEmpty) return const MovementFailed();
  return MovementRefused(
    message,
    insufficientFor: insufficientStockName(message),
  );
}

/// The request left the phone but no readable answer came back (timeouts,
/// a connection dropped mid-request): the entries may be saved. Only a
/// connection that never opened counts as offline.
bool _sentWithoutAnswer(Object error) {
  final cause = switch (error) {
    TimeoutException(:final cause) => cause,
    NetworkException(:final cause) => cause,
    _ => null,
  };
  if (cause is! DioException) return false;
  return switch (cause.type) {
    DioExceptionType.sendTimeout || DioExceptionType.receiveTimeout => true,
    // Dio files "Connection closed before full header was received" (the
    // request was already sent) under connectionError.
    DioExceptionType.connectionError => cause.error is HttpException,
    DioExceptionType.badResponse || DioExceptionType.unknown =>
      cause.response == null
          ? cause.error is SocketException || cause.error is HttpException
          : (cause.response!.statusCode ?? 0) < 300,
    _ => false,
  };
}

/// After a save or delete of [kind] (or an unknown outcome): that list,
/// the Products lists and Home's out-of-stock bell refresh (critic 57).
/// Takes the container so it still works once the form has closed.
void movementsChanged(ProviderContainer container, MovementKind kind) {
  for (final topic in {
    InventoryTopic.movement(kind),
    InventoryTopic.products,
  }) {
    container.read(inventoryChangedProvider(topic).notifier).bump();
  }
  if (container.exists(outOfStockProvider)) {
    container.invalidate(outOfStockProvider);
  }
}

/// [movementsChanged] from a widget.
extension MovementsChangedX on WidgetRef {
  void movementsChanged(MovementKind kind) => inventoryChanged({
    InventoryTopic.movement(kind),
    InventoryTopic.products,
  }, stockMoved: true);
}
