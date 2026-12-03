import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/permissions/menu_resource.dart';
import 'package:umo_bars_portal/core/permissions/permissions_providers.dart';

/// A portal route and the scope a button or screen needs on it.
typedef Gate = ({String route, String scope});

/// True when [Gate.route] grants [Gate.scope]; null, which hides the action
/// (fail closed), while the scopes load or after they failed. Actions without
/// their scope are left out, never shown disabled.
///
/// ```dart
/// if (ref.watch(allowsProvider(OrdersGates.export)) == true) ExportButton()
/// ```
final allowsProvider = NotifierProvider.autoDispose.family<Allows, bool?, Gate>(
  Allows.new,
);

class Allows extends Notifier<bool?> {
  Allows(this.gate);

  final Gate gate;

  @override
  bool? build() {
    final scopes = ref.watch(routeScopesProvider(gate.route));
    if (scopes.hasError) return null;
    // While the scopes reload after a business switch, a gate that already
    // answered keeps its answer. A new one (a screen just opened, maybe for
    // another user) never trusts the value still being replaced.
    if (scopes.isLoading) return stateOrNull;
    return scopes.value?.contains(gate.scope);
  }
}

/// What a button that opens a create form needs: READ on the alias, since
/// the router sends every route under a list without it to the hub, and
/// CREATE.
typedef CreateGates = ({Gate read, Gate create});

/// True when both [CreateGates] scopes are granted; null (hide) while either
/// loads or after it failed.
///
/// ```dart
/// if (ref.watch(allowsCreateProvider(InventoryGates.newPurchase)) == true)
/// ```
final allowsCreateProvider = Provider.autoDispose.family<bool?, CreateGates>((
  ref,
  gates,
) {
  final read = ref.watch(allowsProvider(gates.read));
  final create = ref.watch(allowsProvider(gates.create));
  if (read == false || create == false) return false;
  if (read == null || create == null) return null;
  return true;
});

/// What gates Orders and Clients (the portal's aliases). Core checks no
/// scopes, so hiding the action and guarding the route are the only
/// protection.
abstract final class OrdersGates {
  /// The Inventory row, the route, Home's Open tabs and its count, all three
  /// tabs.
  static const Gate orders = (route: '/orders', scope: Scope.read);

  /// Export, only while the current list has a row.
  static const Gate export = (route: '/orders', scope: Scope.export);

  /// The Clients button and route.
  static const Gate clients = (route: '/orders/clients', scope: Scope.read);

  /// "+ New client".
  static const Gate clientCreate = (
    route: '/orders/clients',
    scope: Scope.create,
  );

  /// Edit client (never for a system-generated client).
  static const Gate clientUpdate = (
    route: '/orders/clients',
    scope: Scope.update,
  );

  /// Delete client (never for a system-generated client).
  static const Gate clientDelete = (
    route: '/orders/clients',
    scope: Scope.delete,
  );
}

/// What the MENU tree (the portal sidebar's source, loaded at sign-in) says
/// about reading [alias]: null while it loads for this owner or after it
/// failed (hide the row). The Inventory hub builds its rows from it, so they
/// never pop in one by one; buttons and routes use [allowsProvider].
///
/// ```dart
/// if (ref.watch(menuCanReadProvider(InventoryGates.products.route)) == true)
/// ```
final menuCanReadProvider = Provider.autoDispose.family<bool?, String>((
  ref,
  alias,
) {
  final owner = ref.watch(permissionsOwnerProvider);
  if (owner == null) return null;
  final menu = ref.watch(menuTreeProvider(owner));
  if (menu.hasError) return null;
  return menu.value?.canRead(alias);
});

/// The four scopes a portal alias grants, as gates.
typedef AliasGates = ({Gate read, Gate create, Gate update, Gate delete});

/// READ / CREATE / UPDATE / DELETE on [route].
AliasGates aliasGates(String route) => _aliasGates(route);

AliasGates _aliasGates(String route) => (
  read: (route: route, scope: Scope.read),
  create: (route: route, scope: Scope.create),
  update: (route: route, scope: Scope.update),
  delete: (route: route, scope: Scope.delete),
);

/// What gates Inventory (critic 49): hidden, never dimmed, failing closed.
/// Core checks no scopes, so hiding and the router's redirects are the only
/// protection. Each [Gate.route] is the portal alias the MENU tree uses.
abstract final class InventoryGates {
  static const productsRoute = '/inventory/products';
  static const purchasesRoute = '/inventory/purchases';
  static const supplierReturnsRoute = '/inventory/supplier-returns';
  static const stockAdjustmentsRoute = '/inventory/stock-adjustments';
  static const damagesRoute = '/inventory/damages';
  static const lossesRoute = '/inventory/thefts-or-losses';
  static const samplesRoute = '/inventory/sample-or-gift';

  /// Products, its details, the forms, Opening stock, Categories and Portion
  /// sizes.
  static const Gate products = (route: productsRoute, scope: Scope.read);

  /// Products + and "Add a product". Shortcuts from outside the list use
  /// [newProduct].
  static const Gate productCreate = (route: productsRoute, scope: Scope.create);

  /// Edit product and the for-sale switch.
  static const Gate productUpdate = (route: productsRoute, scope: Scope.update);
  static const Gate productDelete = (route: productsRoute, scope: Scope.delete);
  static const Gate productActivity = (
    route: productsRoute,
    scope: Scope.viewActivityLogs,
  );

  /// Set opening stock (the details button, the prompt and its route).
  static const Gate openingStock = productCreate;

  /// Categories +.
  static const Gate categoryCreate = productCreate;

  /// The category sheet's Save; without it or [categoryDelete] rows are
  /// plain.
  static const Gate categoryUpdate = productUpdate;
  static const Gate categoryDelete = productDelete;

  /// Add portion size, the row sheets and Save changes.
  static const Gate portionSizesEdit = productUpdate;

  /// Both Purchases tabs, details and Suppliers.
  static const Gate purchases = (route: purchasesRoute, scope: Scope.read);

  /// Purchases + and Complete (pending sheet, refused sheet). Shortcuts from
  /// outside the list use [newPurchase].
  static const Gate purchaseCreate = (
    route: purchasesRoute,
    scope: Scope.create,
  );
  static const Gate purchaseUpdate = (
    route: purchasesRoute,
    scope: Scope.update,
  );

  /// Delete purchase and Discard (pending).
  static const Gate purchaseDelete = (
    route: purchasesRoute,
    scope: Scope.delete,
  );

  /// Export, only while the list has a row.
  static const Gate purchaseExport = (
    route: purchasesRoute,
    scope: Scope.export,
  );
  static const Gate purchaseActivity = (
    route: purchasesRoute,
    scope: Scope.viewActivityLogs,
  );

  /// Suppliers live under the purchases alias (portal path translation).
  static const Gate suppliers = purchases;

  /// Suppliers + and the purchase picker's New supplier.
  static const Gate supplierCreate = purchaseCreate;
  static const Gate supplierUpdate = purchaseUpdate;
  static const Gate supplierDelete = purchaseDelete;

  /// The list, details and the Return window button (read-only value).
  static const Gate supplierReturns = (
    route: supplierReturnsRoute,
    scope: Scope.read,
  );

  /// New return, and the purchase details' "Return to supplier".
  static const Gate supplierReturnCreate = (
    route: supplierReturnsRoute,
    scope: Scope.create,
  );
  static const Gate supplierReturnDelete = (
    route: supplierReturnsRoute,
    scope: Scope.delete,
  );

  /// The return window sheet's Save.
  static const Gate returnWindowUpdate = (
    route: supplierReturnsRoute,
    scope: Scope.update,
  );

  static const Gate stockAdjustments = (
    route: stockAdjustmentsRoute,
    scope: Scope.read,
  );

  /// The hub's New adjustment and the list's +.
  static const Gate stockAdjustmentCreate = (
    route: stockAdjustmentsRoute,
    scope: Scope.create,
  );
  static const Gate stockAdjustmentDelete = (
    route: stockAdjustmentsRoute,
    scope: Scope.delete,
  );

  static const Gate damages = (route: damagesRoute, scope: Scope.read);

  /// The hub's Record damage and the list's +.
  static const Gate damageCreate = (route: damagesRoute, scope: Scope.create);
  static const Gate damageDelete = (route: damagesRoute, scope: Scope.delete);

  static const Gate losses = (route: lossesRoute, scope: Scope.read);
  static const Gate lossCreate = (route: lossesRoute, scope: Scope.create);
  static const Gate lossDelete = (route: lossesRoute, scope: Scope.delete);

  static const Gate samples = (route: samplesRoute, scope: Scope.read);
  static const Gate sampleCreate = (route: samplesRoute, scope: Scope.create);
  static const Gate sampleDelete = (route: samplesRoute, scope: Scope.delete);

  /// Shortcuts that open a create form from outside its list (the hub, Home,
  /// the details screens): READ and CREATE, so the router never redirects
  /// them.
  static const CreateGates newProduct = (read: products, create: productCreate);
  static const CreateGates newPurchase = (
    read: purchases,
    create: purchaseCreate,
  );
  static const CreateGates newSupplierReturn = (
    read: supplierReturns,
    create: supplierReturnCreate,
  );
  static const CreateGates newStockAdjustment = (
    read: stockAdjustments,
    create: stockAdjustmentCreate,
  );
  static const CreateGates newDamage = (read: damages, create: damageCreate);

  /// [CreateGates] for any alias, e.g. a movement kind's:
  /// `InventoryGates.newOn(kind.path)`.
  static CreateGates newOn(String route) {
    final gates = _aliasGates(route);
    return (read: gates.read, create: gates.create);
  }

  /// READ / CREATE / UPDATE / DELETE on any alias, e.g. a movement kind's:
  /// `InventoryGates.on(kind.route).delete`.
  static AliasGates on(String route) => _aliasGates(route);
}

/// What gates the staff shell (critic 49): hidden, never dimmed, failing
/// closed. No staff service checks scopes, so these and the router's
/// staffRedirect are the only protection. Home needs only the staff stage.
abstract final class StaffGates {
  static const customersRoute = '/orders/clients';
  static const plansRoute = '/administration/plans-billing/plans';
  static const appsRoute = '/administration/system-settings/applications';
  static const permissionsRoute = '/administration/permissions';

  /// The Customers tab, its details and everything on Home that opens them
  /// (the Customers chevron, See all, Open Customers, New customers rows).
  static const Gate customers = (route: customersRoute, scope: Scope.read);

  /// Customers' Export, only while the list has a row.
  static const Gate customersExport = (
    route: customersRoute,
    scope: Scope.export,
  );

  /// The Plans tab and plan details.
  static const Gate plans = (route: plansRoute, scope: Scope.read);
  static const Gate planCreate = (route: plansRoute, scope: Scope.create);
  static const Gate planUpdate = (route: plansRoute, scope: Scope.update);
  static const Gate planDelete = (route: plansRoute, scope: Scope.delete);

  /// The Apps tab, the application sheet and the versions screen.
  static const Gate apps = (route: appsRoute, scope: Scope.read);

  /// + New application, + New version policy / allowance.
  static const Gate appCreate = (route: appsRoute, scope: Scope.create);

  /// Edit application and versions, Activate / Deactivate.
  static const Gate appUpdate = (route: appsRoute, scope: Scope.update);

  /// Delete application and versions.
  static const Gate appDelete = (route: appsRoute, scope: Scope.delete);

  /// The Resources tab needs both [resourcesRead] and [resourcesManage]: use
  /// [staffResourcesAllowedProvider].
  static const Gate resourcesRead = (
    route: permissionsRoute,
    scope: Scope.read,
  );
  static const Gate resourcesManage = (
    route: permissionsRoute,
    scope: Scope.manageUiElements,
  );

  /// + New resource and Add child resource.
  static const Gate resourceCreate = (
    route: permissionsRoute,
    scope: Scope.create,
  );

  /// Edit resource and Switch policy type.
  static const Gate resourceUpdate = (
    route: permissionsRoute,
    scope: Scope.update,
  );
  static const Gate resourceDelete = (
    route: permissionsRoute,
    scope: Scope.delete,
  );

  /// New permission type.
  static const Gate permTypeAdd = (
    route: permissionsRoute,
    scope: Scope.addPermission,
  );

  /// Remove a permission type (only scopes that carry a resource).
  static const Gate permTypeRemove = (
    route: permissionsRoute,
    scope: Scope.removePermission,
  );
}

/// READ and MANAGE_UI_ELEMENTS on /administration/permissions: the
/// Resources tab and its routes. Null (hide) while either loads or after it
/// failed.
final staffResourcesAllowedProvider = Provider.autoDispose<bool?>((ref) {
  final read = ref.watch(allowsProvider(StaffGates.resourcesRead));
  final manage = ref.watch(allowsProvider(StaffGates.resourcesManage));
  if (read == false || manage == false) return false;
  if (read == null || manage == null) return null;
  return true;
});
