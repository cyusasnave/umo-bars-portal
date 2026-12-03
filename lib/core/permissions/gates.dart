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
    if (scopes.hasError) {
      // A failed reload for the same owner (after a permission change) keeps
      // the scopes already held; another owner's are never trusted.
      final held = scopes.value;
      final current = ref.watch(permissionsOwnerProvider);
      return held != null && held.owner != null && held.owner == current
          ? held.contains(gate.scope)
          : null;
    }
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
/// about reading [alias]: null while it loads for this owner or after its
/// first load failed (hide the row); a failed reload keeps the last tree.
/// The Inventory hub builds its rows from it, so they never pop in one by
/// one; buttons and routes use [allowsProvider].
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
  if (menu.hasError && !menu.hasValue) return null;
  return menu.value?.canRead(alias);
});

/// The four scopes a portal alias grants, as gates.
typedef AliasGates = ({Gate read, Gate create, Gate update, Gate delete});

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

// ---- Administration (M7) ----

/// What gates Administration (critic 51): hidden, never dimmed, failing
/// closed. The servers check none of these, so hiding and adminRedirect are
/// the only protection. Roles live under the employees alias, as the portal
/// translates `/administration/employees/roles*`.
abstract final class AdminGates {
  static const businessProfileRoute = '/administration/business-profile';
  static const employeesRoute = '/administration/employees';
  static const permissionsRoute = '/administration/permissions';
  static const activityLogsRoute = '/administration/activity-logs';

  /// The four hub rows in portal order; the Admin tab shows when any is
  /// readable with its ancestors ([menuCanReadPathProvider]).
  static const hubRoutes = [
    businessProfileRoute,
    employeesRoute,
    permissionsRoute,
    activityLogsRoute,
  ];

  static const Gate businessProfile = (
    route: businessProfileRoute,
    scope: Scope.read,
  );

  /// The profile pencil, the hub's Edit business and the form route.
  static const Gate businessUpdate = (
    route: businessProfileRoute,
    scope: Scope.update,
  );

  /// Employees, the Role permissions row and every roles route.
  static const Gate employees = (route: employeesRoute, scope: Scope.read);
  static const Gate employeeCreate = (
    route: employeesRoute,
    scope: Scope.create,
  );

  /// Edit and Manage business access.
  static const Gate employeeUpdate = (
    route: employeesRoute,
    scope: Scope.update,
  );
  static const Gate employeeDelete = (
    route: employeesRoute,
    scope: Scope.delete,
  );

  /// Lock and Unlock account.
  static const Gate employeeLock = (
    route: employeesRoute,
    scope: Scope.lockAndUnlock,
  );

  static const Gate roles = employees;
  static const Gate roleCreate = employeeCreate;
  static const Gate roleUpdate = employeeUpdate;
  static const Gate roleDelete = employeeDelete;

  /// Permissions, its routes and the role ⋯ menu's Change permissions.
  static const Gate permissions = (route: permissionsRoute, scope: Scope.read);

  /// Assign role and every scope switch: anyone who can open Permissions,
  /// as on the portal (owner, 2/12, answer 1).
  static const Gate permissionsEdit = permissions;

  /// Canvas 8's "Only on {resource}" slot under the switches (M8).
  static const Gate permissionTypesAdd = (
    route: permissionsRoute,
    scope: Scope.addPermission,
  );
  static const Gate permissionTypesRemove = (
    route: permissionsRoute,
    scope: Scope.removePermission,
  );

  /// The global list (not VIEW_ACTIVITY_LOGS, which stays on M4's record
  /// Activity).
  static const Gate activityLogs = (
    route: activityLogsRoute,
    scope: Scope.read,
  );

  /// The hub's New employee and the list's person_add.
  static const CreateGates newEmployee = (
    read: employees,
    create: employeeCreate,
  );

  /// The hub's Edit business (READ for the route, UPDATE for the form).
  static const CreateGates editBusiness = (
    read: businessProfile,
    create: businessUpdate,
  );

  /// Role permissions' + New role.
  static const CreateGates newRole = (read: roles, create: roleCreate);
}

/// [MenuTree.canReadPath] for the owner on screen: READ on [alias] and on
/// every menu above it. Null while the menu first loads or after that failed
/// (hide).
/// The Admin tab and the Admin hub rows use it; other hubs keep
/// [menuCanReadProvider].
///
/// ```dart
/// if (ref.watch(menuCanReadPathProvider(AdminGates.employeesRoute)) == true)
/// ```
final menuCanReadPathProvider = Provider.autoDispose.family<bool?, String>((
  ref,
  alias,
) {
  final owner = ref.watch(permissionsOwnerProvider);
  if (owner == null) return null;
  // A failed reload keeps this owner's menu already held (keyed by owner).
  return ref.watch(menuTreeProvider(owner)).value?.canReadPath(alias);
});
