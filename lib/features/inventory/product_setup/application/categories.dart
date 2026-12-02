import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/text.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/data/category_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

export 'package:umo_bars_portal/features/inventory/product_setup/data/category_requests.dart'
    show CategoryType, categoryTypeOf;

/// Every category of the active business, product and other income, oldest
/// first (GET /core/product-category?kind=ALL, unpaged): the Categories
/// screen, searched on the phone. The product form may watch it too and
/// keep the product categories (`!otherIncome`); [categoriesChanged]
/// reloads it after every save or delete, so a form under Categories sees
/// the change.
final inventoryCategoriesProvider =
    FutureProvider.autoDispose<List<InventoryCategory>>((ref) {
      final businessId = ref.watch(activeBusinessIdProvider);
      if (businessId == null) {
        return Completer<List<InventoryCategory>>().future;
      }
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      return ref.read(categoryRepositoryProvider).all(cancelToken: cancel);
    }, retry: noProviderRetry);

/// After a category save or delete: the Categories list, the product form's
/// toggles and the Products filter's options read again.
void categoriesChanged(ProviderContainer container) {
  container
    ..invalidate(inventoryCategoriesProvider)
    ..invalidate(productCategoriesProvider);
}

/// Case-insensitive "contains" on the name, as typed.
List<InventoryCategory> filterCategories(
  List<InventoryCategory> categories,
  String query,
) {
  final q = query.trim();
  if (q.isEmpty) return categories;
  return [
    for (final c in categories)
      if (matchesSearch(q, [c.name])) c,
  ];
}

/// Another category already has [name] (trimmed, case-insensitive), against
/// the loaded list.
bool categoryNameTaken(
  List<InventoryCategory> categories,
  String name, {
  String? exceptId,
}) => categories.any((c) => c.id != exceptId && sameName(c.name, name));

/// How a category save failed.
sealed class CategorySaveFailure {
  const CategorySaveFailure();
}

/// 409 "already exists": "Another category already has this name." under
/// Name.
final class CategoryNameTaken extends CategorySaveFailure {
  const CategoryNameTaken();
}

/// 409 on a type change ("'Bar' already holds 3 product(s) of its current
/// type …"): the server's sentence under Type.
final class CategoryTypeRefused extends CategorySaveFailure {
  const CategoryTypeRefused(this.message);

  final String message;
}

final class CategoryOffline extends CategorySaveFailure {
  const CategoryOffline();
}

/// Sent but timed out (critic 52).
final class CategoryUnknownOutcome extends CategorySaveFailure {
  const CategoryUnknownOutcome();
}

/// Anything else; null for a generic message.
final class CategoryRefused extends CategorySaveFailure {
  const CategoryRefused(this.message);

  final String? message;
}

CategorySaveFailure categorySaveFailureOf(Object error) {
  if (error is TimeoutException) return const CategoryUnknownOutcome();
  if (isOfflineError(error)) return const CategoryOffline();
  final message = error is ApiException ? error.message : null;
  final lower = message?.toLowerCase() ?? '';
  if (error is ConflictException) {
    if (lower.contains('already holds') && message != null) {
      return CategoryTypeRefused(message);
    }
    return const CategoryNameTaken();
  }
  if (error is BadRequestException && lower.contains('choose what')) {
    return CategoryTypeRefused(message!);
  }
  return CategoryRefused(error is ServerException ? null : message);
}

final _stillHolds = RegExp(r'still holds (\d+)', caseSensitive: false);

/// The product count in a delete refusal ("'Bar' still holds 9 product(s).
/// …"), or null when the message doesn't carry one.
int? stillHoldsCount(String? message) {
  final match = message == null ? null : _stillHolds.firstMatch(message);
  return match == null ? null : int.tryParse(match.group(1)!);
}
