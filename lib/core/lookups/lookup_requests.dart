import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/ledger/ledger_models.dart';

String? _text(Object? value) {
  final text = value == null ? '' : '$value'.trim();
  return text.isEmpty ? null : text;
}

String _id(Object? value) => value == null ? '' : '$value';

num _num(Object? value) =>
    value is num ? value : num.tryParse('${value ?? ''}'.trim()) ?? 0;

List<T> _dedupe<T>(Iterable<T> items, String Function(T item) keyOf) {
  final seen = <String>{};
  return items.where((i) => seen.add(keyOf(i))).toList(growable: false);
}

/// A sales account (GET /core/ledger/sales-accounts): the Closed filter's
/// payment modes. The filter sends [ledgerName]; the balance the server
/// computes is never read.
@immutable
class PaymentMode {
  const PaymentMode({required this.id, required this.ledgerName});

  factory PaymentMode.fromJson(JsonMap json) => PaymentMode(
    id: _id(json['id']),
    ledgerName: _text(json['ledgerName']) ?? '',
  );

  final String id;
  final String ledgerName;
}

/// A product category (GET /core/product-category, unpaged). Filters send
/// the [name].
@immutable
class ProductCategory {
  const ProductCategory({required this.id, required this.name});

  factory ProductCategory.fromJson(JsonMap json) =>
      ProductCategory(id: _id(json['id']), name: _text(json['name']) ?? '');

  final String id;
  final String name;
}

/// A user of the business (GET /administration/user?size=10000) as the
/// Server filter offers them: "First Last", else the username. The filter
/// sends [name] (a contains match on the sale's creator name).
@immutable
class Seller {
  const Seller({required this.id, required this.name});

  factory Seller.fromJson(JsonMap json) {
    final full = [
      _text(json['firstName']),
      _text(json['lastName']),
    ].whereType<String>().join(' ');
    return Seller(
      id: _id(json['id']),
      name: full.isNotEmpty ? full : (_text(json['username']) ?? ''),
    );
  }

  final String id;
  final String name;
}

@immutable
class ProductVariantOption {
  const ProductVariantOption({
    required this.id,
    required this.name,
    this.code,
    this.barcode,
  });

  factory ProductVariantOption.fromJson(JsonMap json) => ProductVariantOption(
    id: _id(json['id']),
    name: _text(json['name']) ?? '',
    code: _text(json['code']),
    barcode: _text(json['barcode']),
  );

  final String id;
  final String name;
  final String? code;
  final String? barcode;
}

/// A product from GET /core/product, with what a picker needs.
@immutable
class ProductOption {
  const ProductOption({
    required this.id,
    required this.name,
    this.code,
    this.barcode,
    this.hasVariants = false,
    this.variants = const [],
  });

  factory ProductOption.fromJson(JsonMap json) {
    final variants = json['variants'];
    return ProductOption(
      id: _id(json['id']),
      name: _text(json['name']) ?? '',
      code: _text(json['code']),
      barcode: _text(json['barcode']),
      hasVariants: json['hasVariants'] == true,
      variants: variants is List
          ? variants
                .map((v) => ProductVariantOption.fromJson(asJsonMap(v)))
                .toList(growable: false)
          : const [],
    );
  }

  final String id;
  final String name;
  final String? code;
  final String? barcode;
  final bool hasVariants;
  final List<ProductVariantOption> variants;

  /// The rows a product filter offers (portal buildProductFilterOptions): one
  /// per variant for a product with variants, else the product itself.
  /// Nameless entries are skipped.
  List<ProductPick> get picks {
    if (hasVariants) {
      return [
        for (final v in variants)
          if ((v.name.isNotEmpty ? v.name : name).isNotEmpty)
            ProductPick(
              id: v.id,
              name: v.name.isNotEmpty ? v.name : name,
              productName: name.isEmpty ? null : name,
              code: v.code,
            ),
      ];
    }
    if (name.isEmpty) return const [];
    return [ProductPick(id: id, name: name, code: code)];
  }
}

/// One row of the Product picker: a variant or a simple product. The sales
/// filter sends [name] (`product=`).
@immutable
class ProductPick {
  const ProductPick({
    required this.id,
    required this.name,
    this.productName,
    this.code,
  });

  /// The variant's id, or the product's for a simple product.
  final String id;
  final String name;

  /// The product a variant belongs to; null for a simple product.
  final String? productName;
  final String? code;
}

/// GET /core/ledger/sales-accounts: not paged. Names are de-duplicated (the
/// filter sends the name).
class SalesAccountsRequest extends ApiRequest<List<PaymentMode>> {
  SalesAccountsRequest({super.cancelToken})
    : super(
        path: '/core/ledger/sales-accounts',
        method: HttpMethod.get,
        decoder: (body) => _dedupe(
          decodeList(
            body,
            PaymentMode.fromJson,
          ).where((m) => m.ledgerName.isNotEmpty),
          (m) => m.ledgerName,
        ),
      );
}

/// GET /core/product-category with no page or size: every product category
/// of the business (other-income ones excluded by the server).
class ProductCategoriesRequest extends ApiRequest<List<ProductCategory>> {
  ProductCategoriesRequest({super.cancelToken})
    : super(
        path: '/core/product-category',
        method: HttpMethod.get,
        decoder: (body) => _dedupe(
          decodeList(
            body,
            ProductCategory.fromJson,
          ).where((c) => c.name.isNotEmpty),
          (c) => c.name,
        ),
      );
}

/// GET /administration/user?size=10000, as the portal asks: every user
/// assigned to the business, in server order.
class SellersRequest extends ApiRequest<List<Seller>> {
  SellersRequest({super.cancelToken})
    : super(
        path: '/administration/user',
        method: HttpMethod.get,
        queryParameters: const {'size': 10000},
        decoder: (body) => _dedupe(
          decodeList(body, Seller.fromJson).where((s) => s.name.isNotEmpty),
          (s) => s.name,
        ),
      );
}

/// GET /core/product?page=&size=&search= (1-based). The server searches the
/// product name and code only, newest first.
class ProductsRequest extends ApiRequest<Paged<ProductOption>> {
  ProductsRequest({
    required int page,
    required int size,
    String? search,
    super.cancelToken,
  }) : super(
         path: '/core/product',
         method: HttpMethod.get,
         queryParameters: {
           'page': page < 1 ? 1 : page,
           'size': size < 1 ? 1 : size,
           if (_text(search) != null) 'search': _text(search),
         },
         decoder: (body) => Paged.fromJson(body, ProductOption.fromJson),
       );
}

/// A supplier (GET /core/supplier): what the Suppliers screen, its sheets,
/// the purchase form's picker and the Purchases filter read. The server
/// omits empty optional fields; an empty string reads as missing.
@immutable
class Supplier {
  const Supplier({
    required this.id,
    required this.name,
    required this.phone,
    this.tin,
    this.email,
    this.address,
  });

  factory Supplier.fromJson(JsonMap json) => Supplier(
    id: _id(json['id']),
    name: _text(json['name']) ?? '',
    phone: _text(json['phone']) ?? '',
    tin: _text(json['tin']),
    email: _text(json['email']),
    address: _text(json['address']),
  );

  final String id;
  final String name;

  /// As stored (spaces and hyphens removed on save).
  final String phone;
  final String? tin;
  final String? email;
  final String? address;

  @override
  bool operator ==(Object other) =>
      other is Supplier &&
      other.id == id &&
      other.name == name &&
      other.phone == phone &&
      other.tin == tin &&
      other.email == email &&
      other.address == address;

  @override
  int get hashCode => Object.hash(id, name, phone, tin, email, address);
}

/// A ledger. From GET /core/ledger/accounts it is an account money can be
/// paid from or refunded to (cash, bank, MoMo and the BOTH groups such as
/// Sundry Creditors) with the server's balance, worked out on each call.
/// From GET /core/ledger/list, /core/ledger and the ledger writes the
/// balance is always 0: never show it.
@immutable
class LedgerAccount {
  const LedgerAccount({
    required this.id,
    required this.name,
    this.code,
    this.groupName,
    this.groupId,
    this.groupType,
    this.balance = 0,
  });

  factory LedgerAccount.fromJson(JsonMap json) {
    final group = asJsonMap(json['ledgerGroup']);
    return LedgerAccount(
      id: _id(json['id']),
      name: _text(json['ledgerName']) ?? '',
      code: _text(json['ledgerCode']),
      groupName: _text(group['name']),
      groupId: _text(group['id']),
      groupType: LedgerGroupType.fromWire(group['type']),
      balance: _num(json['balance']),
    );
  }

  final String id;

  /// `ledgerName`: what a purchase's "Paid from" shows on its details.
  final String name;
  final String? code;
  final String? groupName;
  final String? groupId;
  final LedgerGroupType? groupType;
  final num balance;

  /// "1001 - Cash", as the portal's picker names it; the name alone without
  /// a code.
  String get label => code == null ? name : '$code - $name';
}

/// GET /core/supplier with no page or size: every supplier of the business
/// (name, phone and TIN searchable on the phone), sorted A–Z here because
/// the server gives no order.
class SuppliersRequest extends ApiRequest<List<Supplier>> {
  SuppliersRequest({super.cancelToken})
    : super(
        path: '/core/supplier',
        method: HttpMethod.get,
        decoder: (body) {
          final list = decodeList(
            body,
            Supplier.fromJson,
          ).where((s) => s.id.isNotEmpty && s.name.isNotEmpty).toList();
          list.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
          return List.unmodifiable(list);
        },
      );
}

/// GET /core/ledger/accounts: not paged, server order; computes every
/// balance, so load it once per picker opening.
class LedgerAccountsRequest extends ApiRequest<List<LedgerAccount>> {
  LedgerAccountsRequest({super.cancelToken})
    : super(
        path: '/core/ledger/accounts',
        method: HttpMethod.get,
        decoder: (body) => decodeList(
          body,
          LedgerAccount.fromJson,
        ).where((a) => a.id.isNotEmpty && a.name.isNotEmpty).toList(),
      );
}

// ---- Currencies (moved from features/auth in M7) ----

/// GET /core/lookup/currency: global, not per business. Setup and the
/// business form both offer it.
@immutable
class CurrencyOption {
  const CurrencyOption({
    required this.id,
    required this.name,
    required this.code,
  });

  factory CurrencyOption.fromJson(JsonMap json) => CurrencyOption(
    id: _id(json['id']),
    name: _id(json['name']),
    code: _id(json['code']),
  );

  final String id;
  final String name;
  final String code;
}

class CurrenciesRequest extends ApiRequest<List<CurrencyOption>> {
  CurrenciesRequest({super.cancelToken})
    : super(
        path: '/core/lookup/currency',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, CurrencyOption.fromJson),
      );
}

/// GET /core/product-category?kind=ALL, unpaged: every category of the
/// business, product and other-income ones, in server order (the financial
/// reports' Category filter, which sends the [ProductCategory.id]). Rows are
/// kept by id, so two categories with one name both show.
class AllCategoriesRequest extends ApiRequest<List<ProductCategory>> {
  AllCategoriesRequest({super.cancelToken})
    : super(
        path: '/core/product-category',
        method: HttpMethod.get,
        queryParameters: const {'kind': 'ALL'},
        decoder: (body) => _dedupe(
          decodeList(
            body,
            ProductCategory.fromJson,
          ).where((c) => c.id.isNotEmpty && c.name.isNotEmpty),
          (c) => c.id,
        ),
      );
}

/// A user of the business keyed by id (GET /administration/user): the
/// charge form's employee and the charged loans' "Charged by" / "Reverted
/// by". [name] is "First Last", else the username; show [username] under
/// it when two employees share a name.
@immutable
class Employee {
  const Employee({required this.id, required this.name, this.username});

  factory Employee.fromJson(JsonMap json) {
    final full = [
      _text(json['firstName']),
      _text(json['lastName']),
    ].whereType<String>().join(' ');
    final username = _text(json['username']);
    return Employee(
      id: _id(json['id']),
      name: full.isNotEmpty ? full : (username ?? ''),
      username: username,
    );
  }

  final String id;
  final String name;
  final String? username;

  @override
  bool operator ==(Object other) =>
      other is Employee &&
      other.id == id &&
      other.name == name &&
      other.username == username;

  @override
  int get hashCode => Object.hash(id, name, username);
}

/// GET /administration/user?size=10000, as the portal asks: every user of
/// the business, in server order, one row per id. Unlike [SellersRequest]
/// nothing is merged by name (critic 3).
class EmployeesRequest extends ApiRequest<List<Employee>> {
  EmployeesRequest({super.cancelToken})
    : super(
        path: '/administration/user',
        method: HttpMethod.get,
        queryParameters: const {'size': 10000},
        decoder: (body) => _dedupe(
          decodeList(
            body,
            Employee.fromJson,
          ).where((e) => e.id.isNotEmpty && e.name.isNotEmpty),
          (e) => e.id,
        ),
      );
}

/// GET /core/ledger/list: not paged, no order. The Payment for / Payment
/// from ledgers (NOT_ACCOUNT_GROUP and BOTH groups, never inventory ones),
/// balance always 0.
class LedgersRequest extends ApiRequest<List<LedgerAccount>> {
  LedgersRequest({super.cancelToken})
    : super(
        path: '/core/ledger/list',
        method: HttpMethod.get,
        decoder: (body) => decodeList(
          body,
          LedgerAccount.fromJson,
        ).where((a) => a.id.isNotEmpty && a.name.isNotEmpty).toList(),
      );
}

/// GET [LedgerGroupScope.path] with no page or size: every group of that
/// scope, without inventory groups, in the fixed order ([sortLedgerGroups]).
class LedgerGroupsRequest extends ApiRequest<List<LedgerGroup>> {
  LedgerGroupsRequest(LedgerGroupScope scope, {super.cancelToken})
    : super(
        path: scope.path,
        method: HttpMethod.get,
        decoder: (body) =>
            sortLedgerGroups(decodeList(body, LedgerGroup.fromJson), scope),
      );
}
