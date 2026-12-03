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

/// What gates Reports (M6, critic 2 and 45): hidden, never dimmed, failing
/// closed. Core checks no scopes on /report/** or /loan-charge/**, so hiding
/// and the router's redirects are the only protection. Each route is the
/// portal alias the MENU tree uses; charged loans, the charge form and the
/// ledger transactions translate to their parent's alias, as the portal does.
abstract final class ReportsGates {
  static const inventoryReportRoute = '/reports/inventory-report';
  static const businessLoansRoute = '/reports/business-loans';
  static const clientLoansRoute = '/reports/client-loans';
  static const balanceSheetRoute = '/reports/financial-reports/balance-sheet';
  static const incomeStatementRoute =
      '/reports/financial-reports/income-statement';
  static const cashFlowRoute = '/reports/financial-reports/cash-flow-statement';
  static const trialBalanceRoute = '/reports/financial-reports/trial-balance';
  static const generalLedgerRoute = '/reports/financial-reports/general-ledger';

  /// The hub's rows in the portal sidebar's order: three, then the five
  /// under "Financial reports".
  static const stockAndLoansAliases = [
    inventoryReportRoute,
    clientLoansRoute,
    businessLoansRoute,
  ];
  static const financialAliases = [
    balanceSheetRoute,
    incomeStatementRoute,
    cashFlowRoute,
    generalLedgerRoute,
    trialBalanceRoute,
  ];

  static const Gate inventoryReport = (
    route: inventoryReportRoute,
    scope: Scope.read,
  );
  static const Gate inventoryReportExport = (
    route: inventoryReportRoute,
    scope: Scope.export,
  );

  static const Gate businessLoans = (
    route: businessLoansRoute,
    scope: Scope.read,
  );
  static const Gate businessLoansExport = (
    route: businessLoansRoute,
    scope: Scope.export,
  );

  /// Client loans, Home's Client loans action and "All client loans".
  static const Gate clientLoans = (route: clientLoansRoute, scope: Scope.read);
  static const Gate clientLoansExport = (
    route: clientLoansRoute,
    scope: Scope.export,
  );

  /// Charged loans and its details (the Client loans row needs nothing more).
  static const Gate chargedLoans = clientLoans;
  static const Gate chargedLoansExport = clientLoansExport;

  /// "+ Charge to employee" and the charge form's route. Portal parity
  /// (owner, 2/12): reading Client loans is enough.
  static const Gate charge = clientLoans;

  /// "Revert charge" on an active charge. Portal parity (owner, 2/12).
  static const Gate revert = clientLoans;

  static const Gate balanceSheet = (
    route: balanceSheetRoute,
    scope: Scope.read,
  );
  static const Gate balanceSheetExport = (
    route: balanceSheetRoute,
    scope: Scope.export,
  );

  static const Gate incomeStatement = (
    route: incomeStatementRoute,
    scope: Scope.read,
  );
  static const Gate incomeStatementExport = (
    route: incomeStatementRoute,
    scope: Scope.export,
  );

  static const Gate cashFlow = (route: cashFlowRoute, scope: Scope.read);
  static const Gate cashFlowExport = (
    route: cashFlowRoute,
    scope: Scope.export,
  );

  /// No export at all.
  static const Gate trialBalance = (
    route: trialBalanceRoute,
    scope: Scope.read,
  );

  static const Gate generalLedger = (
    route: generalLedgerRoute,
    scope: Scope.read,
  );
  static const Gate generalLedgerExport = (
    route: generalLedgerRoute,
    scope: Scope.export,
  );

  /// A ledger's transactions and their PDF use the general ledger's alias.
  static const Gate ledgerTransactions = generalLedger;
  static const Gate ledgerTransactionsExport = generalLedgerExport;

  /// The READ gate of one of the eight aliases (the hub's rows); null for
  /// any other route.
  static Gate? readOn(String alias) => switch (alias) {
    inventoryReportRoute => inventoryReport,
    businessLoansRoute => businessLoans,
    clientLoansRoute => clientLoans,
    balanceSheetRoute => balanceSheet,
    incomeStatementRoute => incomeStatement,
    cashFlowRoute => cashFlow,
    trialBalanceRoute => trialBalance,
    generalLedgerRoute => generalLedger,
    _ => null,
  };
}

/// Every scope a portal alias can grant, as gates.
typedef FullAliasGates = ({
  Gate read,
  Gate create,
  Gate update,
  Gate delete,
  Gate export,
  Gate activity,
});

/// What gates Finance (critic 32): hidden, never dimmed, failing closed.
/// Core checks no scopes, so hiding and financeRedirect are the only
/// protection. Each route is the portal alias the MENU tree uses.
abstract final class FinanceGates {
  static const paymentsMadeRoute = '/finance/payments-made';
  static const paymentsReceivedRoute = '/finance/payments-received';
  static const moneyTransfersRoute = '/finance/money-transfers';
  static const accountsRoute = '/finance/financial-accounts';

  /// The six scopes on any finance alias, e.g. a voucher kind's:
  /// `FinanceGates.on(kind.route).delete`.
  static FullAliasGates on(String route) => (
    read: (route: route, scope: Scope.read),
    create: (route: route, scope: Scope.create),
    update: (route: route, scope: Scope.update),
    delete: (route: route, scope: Scope.delete),
    export: (route: route, scope: Scope.export),
    activity: (route: route, scope: Scope.viewActivityLogs),
  );

  /// READ + CREATE on [route]: every button that opens a create form (hub
  /// quick actions, list +, first-use buttons). Watch it with
  /// [allowsCreateProvider].
  static CreateGates newOn(String route) => (
    read: (route: route, scope: Scope.read),
    create: (route: route, scope: Scope.create),
  );

  static const Gate paymentsMade = (
    route: paymentsMadeRoute,
    scope: Scope.read,
  );

  /// The hub's and Home's Payment made, the list's +.
  static const CreateGates paymentMadeCreate = (
    read: paymentsMade,
    create: (route: paymentsMadeRoute, scope: Scope.create),
  );

  static const Gate paymentsReceived = (
    route: paymentsReceivedRoute,
    scope: Scope.read,
  );
  static const CreateGates paymentReceivedCreate = (
    read: paymentsReceived,
    create: (route: paymentsReceivedRoute, scope: Scope.create),
  );

  static const Gate moneyTransfers = (
    route: moneyTransfersRoute,
    scope: Scope.read,
  );
  static const CreateGates moneyTransferCreate = (
    read: moneyTransfers,
    create: (route: moneyTransfersRoute, scope: Scope.create),
  );

  /// Financial accounts: the list, search and filters.
  static const Gate accounts = (route: accountsRoute, scope: Scope.read);

  /// The list's + and the hub's New account.
  static const CreateGates accountCreate = (
    read: accounts,
    create: (route: accountsRoute, scope: Scope.create),
  );

  /// The editable sheet and "Update account"; without it, DELETE or
  /// VIEW_ACTIVITY_LOGS still open the sheet read-only.
  static const Gate accountUpdate = (route: accountsRoute, scope: Scope.update);
  static const Gate accountDelete = (route: accountsRoute, scope: Scope.delete);

  /// Export, only while the list has a row.
  static const Gate accountExport = (route: accountsRoute, scope: Scope.export);
  static const Gate accountActivity = (
    route: accountsRoute,
    scope: Scope.viewActivityLogs,
  );

  /// "New account" inside a picker (voucher forms, the purchase form's Paid
  /// from): CREATE on Financial accounts only, as the portal's + buttons
  /// (no route opens, so READ isn't needed). Both members are CREATE, so
  /// `allowsCreateProvider(FinanceGates.newAccount)` checks CREATE alone.
  static const CreateGates newAccount = (
    read: (route: accountsRoute, scope: Scope.create),
    create: (route: accountsRoute, scope: Scope.create),
  );

  /// The hub rows in the portal menu's order.
  static const hubRoutes = [
    paymentsMadeRoute,
    paymentsReceivedRoute,
    moneyTransfersRoute,
    accountsRoute,
  ];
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
