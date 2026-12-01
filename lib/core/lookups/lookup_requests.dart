import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/paged.dart';

String? _text(Object? value) {
  final text = value == null ? '' : '$value'.trim();
  return text.isEmpty ? null : text;
}

String _id(Object? value) => value == null ? '' : '$value';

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
