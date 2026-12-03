import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/count.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_query.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';

export 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';

/// The subscription service's lists, all taking the JSON `query` header.
/// Filter fields are entity paths (critic 6): `customer.id` (EQUALS, or IN
/// with one comma-joined value), `status.name` on subscriptions and
/// invoices, `paymentStatus.name` on payments, `accountStatus.name` and
/// `currency.code` on customers. Date filters are left out (owner decision
/// 2: the service can't filter by date).
abstract final class SubscriptionPaths {
  static const customers = '/subscription/customer';
  static const subscriptions = '/subscription/subscription';
  static const invoices = '/subscription/invoice';
  static const payments = '/subscription/payment';
  static const plans = '/subscription/plan';

  static String customer(String id) => '$customers/${Uri.encodeComponent(id)}';
  static String plan(String id) => '$plans/${Uri.encodeComponent(id)}';
}

/// The subscription lookups (`/subscription/lookup/<path>`), in server
/// order.
enum SubscriptionLookup {
  planTypes('plan-types'),
  billingCycles('billing-cycles'),
  currencies('currencies'),
  planStatuses('plan-statuses'),
  planFeatureTypes('plan-feature-types'),
  subscriptionStatuses('subscription-statuses'),
  accountStatuses('customer-account-statuses');

  const SubscriptionLookup(this.path);
  final String path;
}

class _PagedQueryRequest<T> extends ApiRequest<Paged<T>> {
  _PagedQueryRequest(
    String path,
    ListQuery query,
    T Function(JsonMap json) fromJson, {
    super.cancelToken,
  }) : super(
         path: path,
         method: HttpMethod.get,
         headers: query.toHeaders(),
         decoder: (body) => Paged.fromJson(body, fromJson),
       );
}

/// GET /subscription/customer: records without contacts or payment methods.
class CustomersRequest extends _PagedQueryRequest<CustomerRecord> {
  CustomersRequest(ListQuery query, {super.cancelToken})
    : super(SubscriptionPaths.customers, query, CustomerRecord.fromJson);
}

/// GET /subscription/customer/{id}: one record with contacts and payment
/// methods.
class CustomerRequest extends ApiRequest<CustomerRecord> {
  CustomerRequest(String id, {super.cancelToken})
    : super(
        path: SubscriptionPaths.customer(id),
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, CustomerRecord.fromJson),
      );
}

class SubscriptionsRequest extends _PagedQueryRequest<StaffSubscription> {
  SubscriptionsRequest(ListQuery query, {super.cancelToken})
    : super(SubscriptionPaths.subscriptions, query, StaffSubscription.fromJson);
}

class InvoicesRequest extends _PagedQueryRequest<StaffInvoice> {
  InvoicesRequest(ListQuery query, {super.cancelToken})
    : super(SubscriptionPaths.invoices, query, StaffInvoice.fromJson);
}

class PaymentsRequest extends _PagedQueryRequest<StaffPayment> {
  PaymentsRequest(ListQuery query, {super.cancelToken})
    : super(SubscriptionPaths.payments, query, StaffPayment.fromJson);
}

/// GET /subscription/plan (every plan, zero-priced ones included).
class StaffPlansRequest extends _PagedQueryRequest<StaffPlan> {
  StaffPlansRequest(ListQuery query, {super.cancelToken})
    : super(SubscriptionPaths.plans, query, StaffPlan.fromJson);
}

class StaffPlanRequest extends ApiRequest<StaffPlan> {
  StaffPlanRequest(String id, {super.cancelToken})
    : super(
        path: SubscriptionPaths.plan(id),
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, StaffPlan.fromJson),
      );
}

/// POST /subscription/plan/with-details.
class CreatePlanRequest extends ApiRequest<String?> {
  CreatePlanRequest(PlanInput input)
    : super(
        path: '${SubscriptionPaths.plans}/with-details',
        method: HttpMethod.post,
        body: input.toJson(),
        decoder: decodeAck,
      );
}

/// PUT /subscription/plan/{id}/with-details (existing child rows keep their
/// ids, critic 9).
class UpdatePlanRequest extends ApiRequest<String?> {
  UpdatePlanRequest(String id, PlanInput input)
    : super(
        path: '${SubscriptionPaths.plan(id)}/with-details',
        method: HttpMethod.put,
        body: input.toJson(),
        decoder: decodeAck,
      );
}

/// DELETE /subscription/plan/{id} (a soft delete).
class DeletePlanRequest extends ApiRequest<String?> {
  DeletePlanRequest(String id, {super.cancelToken})
    : super(
        path: SubscriptionPaths.plan(id),
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}

class SubscriptionLookupRequest extends ApiRequest<List<StaffLookup>> {
  SubscriptionLookupRequest(SubscriptionLookup lookup, {super.cancelToken})
    : super(
        path: '/subscription/lookup/${lookup.path}',
        method: HttpMethod.get,
        decoder: _decodeLookups,
      );
}

/// Lookups come as `data: [...]` or a bare array.
List<StaffLookup> _decodeLookups(Object? body) {
  final data = body is List ? body : envelopeData(body);
  if (data is! List) return const [];
  return [for (final item in data) StaffLookup.fromJson(asJsonMap(item))];
}

final staffSubscriptionRepositoryProvider =
    Provider<StaffSubscriptionRepository>(
      (ref) => StaffSubscriptionRepository(ref.watch(apiClientProvider)),
    );

/// The subscription service for staff screens. Reads retry after a
/// connection error; writes never do. Every call throws [ApiException].
class StaffSubscriptionRepository {
  const StaffSubscriptionRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<Paged<CustomerRecord>> customers(
    ListQuery query, {
    CancelToken? cancelToken,
  }) =>
      _api.runRetrying(() => CustomersRequest(query, cancelToken: cancelToken));

  Future<CustomerRecord> customer(String id, {CancelToken? cancelToken}) =>
      _api.runRetrying(() => CustomerRequest(id, cancelToken: cancelToken));

  /// The records of [ids] in one call (`customer.id` IN, comma-joined): the
  /// customer codes for Home sheets and payments.
  Future<List<CustomerRecord>> customersByIds(
    Iterable<String> ids, {
    CancelToken? cancelToken,
  }) async {
    final unique = ids.where((id) => id.isNotEmpty).toSet();
    if (unique.isEmpty) return const [];
    final page = await customers(
      ListQuery(
        size: unique.length,
        sortField: 'createdOn',
        filters: [ListFilter.inList('id', unique)],
      ),
      cancelToken: cancelToken,
    );
    return page.items;
  }

  Future<Paged<StaffSubscription>> subscriptions(
    ListQuery query, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => SubscriptionsRequest(query, cancelToken: cancelToken),
  );

  Future<Paged<StaffInvoice>> invoices(
    ListQuery query, {
    CancelToken? cancelToken,
  }) =>
      _api.runRetrying(() => InvoicesRequest(query, cancelToken: cancelToken));

  Future<Paged<StaffPayment>> payments(
    ListQuery query, {
    CancelToken? cancelToken,
  }) =>
      _api.runRetrying(() => PaymentsRequest(query, cancelToken: cancelToken));

  /// A size=1 count on [path] with [query]'s filters.
  Future<int> count(String path, ListQuery query, {CancelToken? cancelToken}) =>
      _api.runRetrying(
        () => QueryCountRequest(path, query, cancelToken: cancelToken),
      );

  Future<Paged<StaffPlan>> plans(ListQuery query, {CancelToken? cancelToken}) =>
      _api.runRetrying(
        () => StaffPlansRequest(query, cancelToken: cancelToken),
      );

  Future<StaffPlan> plan(String id, {CancelToken? cancelToken}) =>
      _api.runRetrying(() => StaffPlanRequest(id, cancelToken: cancelToken));

  Future<void> createPlan(PlanInput input) =>
      _api.run(CreatePlanRequest(input));

  Future<void> updatePlan(String id, PlanInput input) =>
      _api.run(UpdatePlanRequest(id, input));

  Future<void> deletePlan(String id, {CancelToken? cancelToken}) =>
      _api.run(DeletePlanRequest(id, cancelToken: cancelToken));

  Future<List<StaffLookup>> lookup(
    SubscriptionLookup lookup, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => SubscriptionLookupRequest(lookup, cancelToken: cancelToken),
  );
}
