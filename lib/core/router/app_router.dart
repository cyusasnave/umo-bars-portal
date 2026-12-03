import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/permissions/permissions_providers.dart';
import 'package:umo_bars_portal/core/router/placeholder_screens.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/record_activity/record_activity_screen.dart';
import 'package:umo_bars_portal/core/widgets/tab_shell.dart';
import 'package:umo_bars_portal/features/auth/presentation/account_locked/account_locked_screen.dart';
import 'package:umo_bars_portal/features/auth/presentation/first_sign_in/first_sign_in_flow.dart';
import 'package:umo_bars_portal/features/auth/presentation/forgot_password/forgot_password_flow.dart';
import 'package:umo_bars_portal/features/auth/presentation/no_business/no_business_screen.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_flow.dart';
import 'package:umo_bars_portal/features/auth/presentation/sign_in/sign_in_screen.dart';
import 'package:umo_bars_portal/features/auth/presentation/sign_up/sign_up_flow.dart';
import 'package:umo_bars_portal/features/auth/presentation/splash/splash_screen.dart';
import 'package:umo_bars_portal/features/auth/presentation/unlock/unlock_screen.dart';
import 'package:umo_bars_portal/features/auth/presentation/welcome/welcome_screen.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/clients/presentation/clients_screen.dart';
import 'package:umo_bars_portal/features/home/presentation/home_screen.dart';
import 'package:umo_bars_portal/features/inventory/hub/inventory_hub_screen.dart';
import 'package:umo_bars_portal/features/inventory/movements/presentation/movement_list_screen.dart';
import 'package:umo_bars_portal/features/inventory/movements/presentation/removal_form_screen.dart';
import 'package:umo_bars_portal/features/inventory/movements/presentation/stock_count_form_screen.dart';
import 'package:umo_bars_portal/features/inventory/product_form/presentation/product_form_screen.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/presentation/categories_screen.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/presentation/opening_stock_screen.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/presentation/portion_sizes_screen.dart';
import 'package:umo_bars_portal/features/inventory/products/presentation/product_detail_screen.dart';
import 'package:umo_bars_portal/features/inventory/products/presentation/products_screen.dart';
import 'package:umo_bars_portal/features/inventory/purchase_form/presentation/purchase_form_screen.dart';
import 'package:umo_bars_portal/features/inventory/purchases/presentation/purchase_detail_screen.dart';
import 'package:umo_bars_portal/features/inventory/purchases/presentation/purchases_screen.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/presentation/new_return_screen.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/presentation/supplier_returns_screen.dart';
import 'package:umo_bars_portal/features/inventory/suppliers/presentation/suppliers_screen.dart';
import 'package:umo_bars_portal/features/orders/presentation/orders_screen.dart';
import 'package:umo_bars_portal/features/orders/presentation/sale/sale_screen.dart';
import 'package:umo_bars_portal/features/settings/presentation/change_password_screen.dart';
import 'package:umo_bars_portal/features/settings/presentation/settings_screen.dart';
import 'package:umo_bars_portal/features/staff/apps/presentation/app_versions_screen.dart';
import 'package:umo_bars_portal/features/staff/apps/presentation/applications_screen.dart';
import 'package:umo_bars_portal/features/staff/apps/versions/version_form_screen.dart';
import 'package:umo_bars_portal/features/staff/customers/presentation/customer_detail_screen.dart';
import 'package:umo_bars_portal/features/staff/customers/presentation/customers_screen.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/staff_home_screen.dart';
import 'package:umo_bars_portal/features/staff/permission_types/permission_types_screen.dart';
import 'package:umo_bars_portal/features/staff/plans/form/plan_form_screen.dart';
import 'package:umo_bars_portal/features/staff/plans/presentation/plan_detail_screen.dart';
import 'package:umo_bars_portal/features/staff/plans/presentation/plans_screen.dart';
import 'package:umo_bars_portal/features/staff/resources/presentation/resources_screen.dart';
import 'package:umo_bars_portal/features/staff/resources/presentation/switch_policy_type_screen.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/version_kind.dart';

part 'app_router.g.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const welcome = '/welcome';

  /// `extra` (optional): a phone (String) to prefill, e.g. after a reset.
  static const signIn = '/sign-in';

  /// `extra`: the phone (String) carried over from Sign in.
  static const firstSignIn = '/first-sign-in';

  /// `extra` (optional): a phone (String) to prefill.
  static const forgotPassword = '/forgot-password';
  static const signUp = '/sign-up';
  static const unlock = '/unlock';
  static const accountLocked = '/account-locked';
  static const noBusiness = '/no-business';
  static const setup = '/setup';

  static const home = '/home';
  static const inventory = '/inventory';

  /// Orders, a drill-down that keeps the tab bar with Inventory selected:
  /// `context.go` it (Home's Open tabs, the Inventory row). Query `tab`:
  /// [ordersTabOpen] (the default), [ordersTabPaid] or [ordersTabClosed].
  /// Needs READ on /orders, or the router sends it to [inventory].
  static const orders = '/inventory/orders';
  static const ordersTabOpen = 'open';
  static const ordersTabPaid = 'paid';
  static const ordersTabClosed = 'closed';

  /// Orders on one of its tabs.
  static String ordersOn(String tab) =>
      Uri(path: orders, queryParameters: {'tab': tab}).toString();

  /// A Closed sale, pushed over Orders with the row as `extra` (the seed):
  /// `context.push(Routes.orderSale(sale.id), extra: sale)`. The tab bar
  /// stays.
  static String orderSale(String id) =>
      '$orders/sales/${Uri.encodeComponent(id)}';

  /// Clients, pushed from the Orders top bar; the tab bar stays. Needs READ
  /// on /orders/clients, or the router sends it to [orders].
  static const clients = '/inventory/orders/clients';
  static const finance = '/finance';
  static const admin = '/admin';
  static const reports = '/reports';

  /// Pushed on the root navigator, over the tab bar, from the business and
  /// the staff Home gear. Staff may open it too.
  static const settings = '/settings';
  static const changePassword = '/settings/change-password';

  // ---- Inventory (M4) ----
  // Drill-downs keep the tab bar with Inventory selected. Full-screen forms
  // slide up over the tab bar on the root navigator: `context.push` them, so
  // Cancel and Save slide back down to whatever opened them. Each route
  // needs its scopes (inventoryRedirect).

  /// Products. Query `filter`: [productsFilterLow], [productsFilterOut],
  /// [productsFilterNotForSale] or [productsFilterNoOpening]; none is All.
  static const products = '/inventory/products';
  static const productsFilterLow = 'low';
  static const productsFilterOut = 'out';
  static const productsFilterNotForSale = 'notForSale';
  static const productsFilterNoOpening = 'noOpening';

  /// Products on one quick chip.
  static String productsOn(String filter) =>
      Uri(path: products, queryParameters: {'filter': filter}).toString();

  /// From Products' Product setup sheet (tab bar kept).
  static const categories = '/inventory/products/categories';
  static const portionSizes = '/inventory/products/portion-sizes';

  /// New product, full screen (the hub, Products +, Home's "Add your
  /// products").
  static const productNew = '/inventory/products/new';

  /// A product's details, pushed with the list row as `extra` (the seed).
  static String product(String id) => '$products/${_segment(id)}';

  /// Edit product, full screen.
  static String productEdit(String id) => '${product(id)}/edit';

  /// Opening stock, full screen. The product form's prompt pops the form,
  /// then pushes this with the form's own String `extra` (its opener).
  static String openingStock(String id) => '${product(id)}/opening-stock';

  /// The product's activity, pushed with its name as `extra` (a String).
  static String productActivity(String id) => '${product(id)}/activity';

  /// Categories over the product form (root navigator, no tab bar; the form
  /// keeps its state underneath): New product's, or Edit's with [productId].
  static String formCategories({String? productId}) =>
      '${productId == null ? productNew : productEdit(productId)}/categories';

  /// Portion sizes over the product form, as [formCategories].
  static String formPortionSizes({String? productId}) =>
      '${productId == null ? productNew : productEdit(productId)}'
      '/portion-sizes';

  /// Purchases. Query `tab`: [purchasesTabPending] opens Pending from app.
  static const purchases = '/inventory/purchases';
  static const purchasesTabPending = 'pending';

  /// Purchases on one tab.
  static String purchasesOn(String tab) =>
      Uri(path: purchases, queryParameters: {'tab': tab}).toString();

  /// Suppliers, from the Purchases bar (tab bar kept).
  static const suppliers = '/inventory/purchases/suppliers';

  /// New purchase, full screen (Home, the hub, Purchases +). Prefill it or
  /// complete a pending draft with [purchaseNewFor].
  static const purchaseNew = '/inventory/purchases/new';

  /// A purchase's details, pushed with the list row as `extra`.
  static String purchase(String id) => '$purchases/${_segment(id)}';

  /// Edit purchase, full screen.
  static String purchaseEdit(String id) => '${purchase(id)}/edit';

  /// The purchase's activity, pushed with its number as `extra` (a String).
  static String purchaseActivity(String id) => '${purchase(id)}/activity';

  /// Complete a pending purchase (the draft sheet, the refused sheet).
  static String purchaseComplete(String draftId) =>
      purchaseNewFor(draftId: draftId);

  /// Supplier returns (tab bar kept).
  static const supplierReturns = '/inventory/supplier-returns';

  /// New return, full screen; [supplierReturnNewFor] passes a purchase
  /// number to look up at once.
  static const supplierReturnNew = '/inventory/supplier-returns/new';

  static String supplierReturnNewFor({String? voucherNo}) {
    final no = voucherNo?.trim() ?? '';
    return Uri(
      path: supplierReturnNew,
      queryParameters: no.isEmpty ? null : {'voucherNo': no},
    ).toString();
  }

  /// One of the four movement lists (tab bar kept).
  static String movements(MovementRoute kind) => kind.path;

  /// That list's form, full screen: New stock adjustment, or Record a
  /// damage, a theft or loss, a sample or gift.
  static String movementNew(MovementRoute kind) => '${kind.path}/new';

  static String _segment(String id) => Uri.encodeComponent(id);

  /// Payment made, a full-screen form (over the tab bar): push it.
  /// Placeholder until M5.
  static const paymentMadeNew = '/finance/payments-made/new';

  /// Reports › Client loans, a drill-down that keeps the tab bar with
  /// Reports selected: `context.go` it. Placeholder until M6.
  static const clientLoans = '/reports/client-loans';

  /// New purchase prefilled with one product (query parameters `productId`
  /// and `productVariantId`: one line at quantity 1), or completing the
  /// pending draft `draftId`.
  static String purchaseNewFor({
    String? productId,
    String? productVariantId,
    String? draftId,
  }) {
    final query = {
      if (productId != null && productId.isNotEmpty) 'productId': productId,
      if (productVariantId != null && productVariantId.isNotEmpty)
        'productVariantId': productVariantId,
      if (draftId != null && draftId.isNotEmpty) 'draftId': draftId,
    };
    return Uri(
      path: purchaseNew,
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  // ---- Staff (M8) ----
  // Drill-downs keep the tab bar with their tab selected (push them; from
  // another tab `context.go` them). Full-screen forms rise over the tab bar
  // on the root navigator: `context.push` them so they close to their
  // opener. Each route needs its scopes (staffRedirect).
  static const staffHome = '/staff/home';
  static const staffCustomers = '/staff/customers';
  static const staffPlans = '/staff/plans';
  static const staffApps = '/staff/apps';
  static const staffResources = '/staff/resources';

  /// An owner's details, pushed with the list's OwnerRow as `extra` (the
  /// seed). Home's rows `context.go` it: the Customers tab is selected and
  /// back returns to the Customers list.
  static String staffCustomer(String accountId) =>
      '$staffCustomers/${_segment(accountId)}';

  /// New plan, full screen.
  static const staffPlanNew = '/staff/plans/new';

  /// A plan's details, pushed with the list's StaffPlan as `extra`.
  static String staffPlan(String id) => '$staffPlans/${_segment(id)}';

  /// Update plan, full screen.
  static String staffPlanEdit(String id) => '${staffPlan(id)}/edit';

  /// An application's versions, pushed with its name (a String) as `extra`;
  /// [tab] opens Version policy (the default) or Version allowance.
  static String staffAppVersions(String appId, {VersionKind? tab}) => Uri(
    path: '$staffApps/${_segment(appId)}/versions',
    queryParameters: tab == null ? null : {'tab': tab.segment},
  ).toString();

  /// New version policy / allowance, full screen.
  static String staffVersionNew(String appId, VersionKind kind) =>
      '$staffApps/${_segment(appId)}/versions/${kind.segment}/new';

  /// Update version policy / allowance, full screen, with the VersionRule
  /// as `extra`.
  static String staffVersionEdit(
    String appId,
    VersionKind kind,
    String versionId,
  ) =>
      '$staffApps/${_segment(appId)}/versions/${kind.segment}/'
      '${_segment(versionId)}/edit';

  /// Switch policy type, full screen, with the ResourceNode as `extra`.
  static String staffResourcePolicyType(String id) =>
      '$staffResources/${_segment(id)}/policy-type';

  /// A resource's permission types, pushed with its name (a String) as
  /// `extra`.
  static String staffResourcePermissionTypes(String id) =>
      '$staffResources/${_segment(id)}/permission-types';

  static const signedOutRoutes = {
    welcome,
    signIn,
    signUp,
    forgotPassword,
    firstSignIn,
    accountLocked,
  };

  static const authRoutes = {
    splash,
    ...signedOutRoutes,
    unlock,
    noBusiness,
    setup,
  };

  /// Screens that show their own progress and errors while the
  /// configuration loads after a sign-in, unlock or passcode save.
  static const configLoadingRoutes = {
    splash,
    signIn,
    signUp,
    firstSignIn,
    unlock,
    setup,
    noBusiness,
  };
}

/// The four movement lists as the router knows them: their portal alias is
/// their route. inventory-shared's MovementKind carries the rest (API path,
/// copy, icons).
enum MovementRoute {
  stockAdjustments('stock-adjustments'),
  damages('damages'),
  losses('thefts-or-losses'),
  samples('sample-or-gift');

  const MovementRoute(this.segment);

  /// The path segment under /inventory.
  final String segment;

  /// The list route and portal alias, e.g. `/inventory/damages`.
  String get path => '${Routes.inventory}/$segment';

  /// READ / CREATE / UPDATE / DELETE on this list's alias.
  AliasGates get gates => InventoryGates.on(path);
}

/// The Admin tab needs READ on some /administration route. Watched only in a
/// business session, so the menu is never fetched without a token.
@Riverpod(keepAlive: true)
bool showAdminTab(Ref ref) {
  final ready = ref.watch(
    sessionControllerProvider.select((s) => s.stage == SessionStage.ready),
  );
  final owner = ref.watch(permissionsOwnerProvider);
  if (!ready || owner == null) return false;
  // Only this user's menu for this business: hidden until it first loads and
  // when it fails.
  final menu = ref.watch(menuTreeProvider(owner));
  if (menu.hasError) return false;
  return menu.value?.canReadUnder('/administration') ?? false;
}

/// What the Orders routes may open: READ on /orders and on
/// /orders/clients. False until known (fail closed); a gate keeps its last
/// answer while the scopes reload after a business switch. Watched only in
/// a business session.
final ordersAccessProvider = Provider<({bool orders, bool clients})>((ref) {
  final ready = ref.watch(
    sessionControllerProvider.select((s) => s.stage == SessionStage.ready),
  );
  if (!ready) return (orders: false, clients: false);
  return (
    orders: ref.watch(allowsProvider(OrdersGates.orders)) == true,
    clients: ref.watch(allowsProvider(OrdersGates.clients)) == true,
  );
});

/// The inventory gates the router checks; [InventoryAccess.allows] is false
/// for every other gate.
final _inventoryRouteGates = <Gate>{
  InventoryGates.products,
  InventoryGates.productCreate,
  InventoryGates.productUpdate,
  InventoryGates.productActivity,
  InventoryGates.purchases,
  InventoryGates.purchaseCreate,
  InventoryGates.purchaseUpdate,
  InventoryGates.purchaseActivity,
  InventoryGates.supplierReturns,
  InventoryGates.supplierReturnCreate,
  for (final kind in MovementRoute.values) ...[
    kind.gates.read,
    kind.gates.create,
  ],
};

/// The inventory scopes granted right now, as the router reads them.
@immutable
class InventoryAccess {
  const InventoryAccess(this.granted);

  static const none = InventoryAccess({});

  final Set<Gate> granted;

  bool allows(Gate gate) => granted.contains(gate);

  @override
  bool operator ==(Object other) =>
      other is InventoryAccess && setEquals(other.granted, granted);

  @override
  int get hashCode => Object.hashAllUnordered(granted);
}

/// What the Inventory routes may open (critic 49). Fails closed: nothing
/// until known; a gate keeps its last answer while the scopes reload after
/// a business switch. Watched only in a business session.
final inventoryAccessProvider = Provider<InventoryAccess>((ref) {
  final ready = ref.watch(
    sessionControllerProvider.select((s) => s.stage == SessionStage.ready),
  );
  if (!ready) return InventoryAccess.none;
  return InventoryAccess({
    for (final gate in _inventoryRouteGates)
      if (ref.watch(allowsProvider(gate)) == true) gate,
  });
});

/// Five branches always (indexes stay stable); without Admin its bar item is
/// hidden and /admin redirects to Home.
List<UmoTab> _businessTabs(BuildContext context, {required bool admin}) {
  final l10n = context.l10n;
  return [
    UmoTab(icon: Symbols.home_rounded, label: l10n.tabHome),
    UmoTab(icon: Symbols.inventory_2_rounded, label: l10n.tabInventory),
    UmoTab(
      icon: Symbols.account_balance_wallet_rounded,
      label: l10n.tabFinance,
    ),
    UmoTab(
      icon: Symbols.shield_person_rounded,
      label: l10n.tabAdmin,
      visible: admin,
    ),
    UmoTab(icon: Symbols.bar_chart_rounded, label: l10n.tabReports),
  ];
}

/// The staff gates the router checks; [StaffAccess.allows] is false for
/// every other gate.
final _staffRouteGates = <Gate>{
  StaffGates.customers,
  StaffGates.plans,
  StaffGates.planCreate,
  StaffGates.planUpdate,
  StaffGates.apps,
  StaffGates.appCreate,
  StaffGates.appUpdate,
  StaffGates.resourcesRead,
  StaffGates.resourcesManage,
  StaffGates.resourceUpdate,
};

/// The staff scopes granted right now, as the router and the staff tab bar
/// read them.
@immutable
class StaffAccess {
  const StaffAccess(this.granted);

  static const none = StaffAccess({});

  final Set<Gate> granted;

  bool allows(Gate gate) => granted.contains(gate);

  /// The Resources tab: READ and MANAGE_UI_ELEMENTS.
  bool get resources =>
      allows(StaffGates.resourcesRead) && allows(StaffGates.resourcesManage);

  @override
  bool operator ==(Object other) =>
      other is StaffAccess && setEquals(other.granted, granted);

  @override
  int get hashCode => Object.hashAllUnordered(granted);
}

/// What the staff routes may open (critic 49-50). Fails closed: nothing
/// until known. Watched only in a staff session.
final staffAccessProvider = Provider<StaffAccess>((ref) {
  final staff = ref.watch(
    sessionControllerProvider.select((s) => s.stage == SessionStage.staff),
  );
  if (!staff) return StaffAccess.none;
  return StaffAccess({
    for (final gate in _staffRouteGates)
      if (ref.watch(allowsProvider(gate)) == true) gate,
  });
});

/// Five branches always (indexes stay stable); Home is always there and the
/// other tabs appear once their scopes say so.
List<UmoTab> _staffTabs(BuildContext context, StaffAccess access) {
  final l10n = context.l10n;
  return [
    UmoTab(icon: Symbols.home_rounded, label: l10n.tabHome),
    UmoTab(
      icon: Symbols.groups_rounded,
      label: l10n.tabCustomers,
      visible: access.allows(StaffGates.customers),
    ),
    UmoTab(
      icon: Symbols.workspace_premium_rounded,
      label: l10n.tabPlans,
      visible: access.allows(StaffGates.plans),
    ),
    UmoTab(
      icon: Symbols.apps_rounded,
      label: l10n.tabApps,
      visible: access.allows(StaffGates.apps),
    ),
    UmoTab(
      icon: Symbols.tune_rounded,
      label: l10n.tabResources,
      visible: access.resources,
    ),
  ];
}

StatefulShellBranch _branch(
  String path,
  Widget Function(BuildContext) root,
  TabStackObserver observer, {
  List<RouteBase> routes = const [],
}) => StatefulShellBranch(
  observers: [observer],
  routes: [
    GoRoute(path: path, builder: (context, _) => root(context), routes: routes),
  ],
);

/// A pushed screen with the platform slide and the iOS edge swipe back.
/// go_router 18 looks for `material_ui`'s MaterialApp, not this app's, so a
/// plain `builder:` would get a page with no transition.
GoRoute _pushed(
  String path,
  Widget Function(BuildContext context, GoRouterState state) build, {
  GlobalKey<NavigatorState>? parentNavigatorKey,
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  parentNavigatorKey: parentNavigatorKey,
  routes: routes,
  pageBuilder: (context, state) => MaterialPage<void>(
    key: state.pageKey,
    name: state.name ?? state.path,
    arguments: {...state.pathParameters, ...state.uri.queryParameters},
    restorationId: state.pageKey.value,
    child: build(context, state),
  ),
);

/// A full-screen form on the root navigator (Canvas 9): it rises over the
/// tab bar in 350 ms (ease) and slides back down in 250 ms (ease-in); Reduce
/// Motion cross-fades in 150 ms. No edge swipe: the form's chevron and the
/// Android back button act as Cancel (asking first when something was
/// typed).
GoRoute _fullScreen(
  GlobalKey<NavigatorState> root,
  String path,
  Widget Function(BuildContext context, GoRouterState state) build, {
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  parentNavigatorKey: root,
  routes: routes,
  pageBuilder: (context, state) {
    final reduced = UmoMotion.reduced(context);
    return CustomTransitionPage<void>(
      key: state.pageKey,
      name: state.name ?? state.path,
      arguments: {...state.pathParameters, ...state.uri.queryParameters},
      restorationId: state.pageKey.value,
      fullscreenDialog: true,
      transitionDuration: reduced ? UmoMotion.reducedFade : UmoMotion.formOpen,
      reverseTransitionDuration: reduced
          ? UmoMotion.reducedFade
          : UmoMotion.formClose,
      transitionsBuilder: (context, animation, _, child) {
        if (UmoMotion.reduced(context)) {
          return FadeTransition(opacity: animation, child: child);
        }
        return SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
            CurvedAnimation(
              parent: animation,
              curve: UmoMotion.ease,
              reverseCurve: UmoMotion.easeIn,
            ),
          ),
          child: child,
        );
      },
      child: build(context, state),
    );
  },
);

/// Categories and Portion sizes over the product form: root navigator, no
/// tab bar, the form underneath.
List<RouteBase> _overProductForm(GlobalKey<NavigatorState> root) => [
  _pushed(
    'categories',
    (_, _) => const CategoriesScreen(tabBar: false),
    parentNavigatorKey: root,
  ),
  _pushed(
    'portion-sizes',
    (_, _) => const PortionSizesScreen(tabBar: false),
    parentNavigatorKey: root,
  ),
];

String? _title(Object? extra) => extra is String ? extra : null;

/// A placeholder pushed onto the root navigator, over the tab bar.
GoRoute _fullScreenPlaceholder(
  GlobalKey<NavigatorState> root,
  String path,
  String Function(AppLocalizations) title,
) => _pushed(
  path,
  (context, _) => PlaceholderPushed(title: title(context.l10n)),
  parentNavigatorKey: root,
);

/// Auth screens replace each other with a cross-fade (the splash hand-off is
/// a fade on the same blue). They keep Canvas 1's slate palette: the shared
/// field widgets default to the app's.
GoRoute _authRoute(String path, Widget Function(GoRouterState state) build) =>
    GoRoute(
      path: path,
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        transitionDuration: UmoMotion.close,
        reverseTransitionDuration: UmoMotion.close,
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        child: AuthPaletteScope(palette: AuthPalette.auth, child: build(state)),
      ),
    );

class _SessionListenable extends ChangeNotifier {
  void notify() => notifyListeners();
}

/// Where the session stage says the user must be, or null to stay (rule 5).
String? sessionRedirect(
  SessionState session,
  GoRouterState state, {
  required bool seenWelcome,
  bool adminAllowed = true,
}) {
  final location = state.matchedLocation;
  String? only(String route) => location == route ? null : route;

  if (session.stage == SessionStage.booting || !session.splashDone) {
    return only(Routes.splash);
  }

  switch (session.stage) {
    case SessionStage.booting:
      return only(Routes.splash);
    case SessionStage.signedOut:
      if (location == Routes.firstSignIn && state.extra is! String) {
        return Routes.signIn;
      }
      if (Routes.signedOutRoutes.contains(location)) return null;
      return seenWelcome ? Routes.signIn : Routes.welcome;
    case SessionStage.accountLocked:
      return only(Routes.accountLocked);
    case SessionStage.locked:
      return only(Routes.unlock);
    case SessionStage.loadingConfig:
      return Routes.configLoadingRoutes.contains(location)
          ? null
          : Routes.splash;
    case SessionStage.needsSetup:
      return only(Routes.setup);
    case SessionStage.noBusiness:
      return only(Routes.noBusiness);
    case SessionStage.ready:
      if (Routes.authRoutes.contains(location) ||
          location.startsWith('/staff')) {
        return Routes.home;
      }
      if (!adminAllowed && _isUnder(location, Routes.admin)) return Routes.home;
      return null;
    case SessionStage.staff:
      if (_isUnder(location, Routes.settings)) return null;
      return location.startsWith('/staff') ? null : Routes.staffHome;
  }
}

/// Where an Orders route without its READ scope goes, or null to stay.
/// Applied after [sessionRedirect] in a business session.
String? ordersRedirect(
  String location, {
  required bool orders,
  required bool clients,
}) {
  if (_isUnder(location, Routes.orders) && !orders) return Routes.inventory;
  if (_isUnder(location, Routes.clients) && !clients) return Routes.orders;
  return null;
}

/// Where an Inventory route without its scope goes, or null to stay
/// (critic 49). Applied after [ordersRedirect] in a business session:
/// - a route without READ on its alias → [Routes.inventory];
/// - a create form without CREATE → its list;
/// - an edit form without UPDATE, Opening stock without CREATE, Activity
///   without VIEW_ACTIVITY_LOGS → the record's details.
String? inventoryRedirect(String location, InventoryAccess access) {
  final segments = Uri.parse(location).pathSegments;
  // inventory/<list>/<id, new or a static page>/<action>
  String? at(int i) => segments.length > i ? segments[i] : null;
  final id = at(2);

  if (_isUnder(location, Routes.products)) {
    if (!access.allows(InventoryGates.products)) return Routes.inventory;
    if (id == 'new') {
      return access.allows(InventoryGates.productCreate)
          ? null
          : Routes.products;
    }
    if (id == null || id == 'categories' || id == 'portion-sizes') return null;
    final allowed = switch (at(3)) {
      'edit' => access.allows(InventoryGates.productUpdate),
      'opening-stock' => access.allows(InventoryGates.openingStock),
      'activity' => access.allows(InventoryGates.productActivity),
      _ => true,
    };
    return allowed ? null : Routes.product(id);
  }

  if (_isUnder(location, Routes.purchases)) {
    if (!access.allows(InventoryGates.purchases)) return Routes.inventory;
    if (id == 'new') {
      return access.allows(InventoryGates.purchaseCreate)
          ? null
          : Routes.purchases;
    }
    if (id == null || id == 'suppliers') return null;
    final allowed = switch (at(3)) {
      'edit' => access.allows(InventoryGates.purchaseUpdate),
      'activity' => access.allows(InventoryGates.purchaseActivity),
      _ => true,
    };
    return allowed ? null : Routes.purchase(id);
  }

  if (_isUnder(location, Routes.supplierReturns)) {
    if (!access.allows(InventoryGates.supplierReturns)) {
      return Routes.inventory;
    }
    if (id == 'new' && !access.allows(InventoryGates.supplierReturnCreate)) {
      return Routes.supplierReturns;
    }
    return null;
  }

  for (final kind in MovementRoute.values) {
    if (!_isUnder(location, kind.path)) continue;
    if (!access.allows(kind.gates.read)) return Routes.inventory;
    if (id == 'new' && !access.allows(kind.gates.create)) return kind.path;
    return null;
  }
  return null;
}

/// Where a staff route without its scope goes, or null to stay (critic 50).
/// Applied after [sessionRedirect] in a staff session:
/// - a hidden tab's routes → [Routes.staffHome];
/// - New plan / New version without CREATE → the list;
/// - Update plan / Update version without UPDATE → the details or the list;
/// - Switch policy type without UPDATE → [Routes.staffResources].
String? staffRedirect(String location, StaffAccess access) {
  final segments = Uri.parse(location).pathSegments;
  // staff/<tab>/<id or new>/<action>/…
  String? at(int i) => segments.length > i ? segments[i] : null;
  final id = at(2);

  if (_isUnder(location, Routes.staffCustomers)) {
    return access.allows(StaffGates.customers) ? null : Routes.staffHome;
  }
  if (_isUnder(location, Routes.staffPlans)) {
    if (!access.allows(StaffGates.plans)) return Routes.staffHome;
    if (id == 'new') {
      return access.allows(StaffGates.planCreate) ? null : Routes.staffPlans;
    }
    if (id != null &&
        at(3) == 'edit' &&
        !access.allows(StaffGates.planUpdate)) {
      return Routes.staffPlan(id);
    }
    return null;
  }
  if (_isUnder(location, Routes.staffApps)) {
    if (!access.allows(StaffGates.apps)) return Routes.staffHome;
    // staff/apps/<appId>/versions/<kind>/<new | versionId>/edit
    final kind = VersionKind.fromSegment(at(4));
    if (id == null || at(3) != 'versions' || kind == null) return null;
    final allowed = at(5) == 'new'
        ? access.allows(StaffGates.appCreate)
        : at(6) == 'edit'
        ? access.allows(StaffGates.appUpdate)
        : true;
    return allowed ? null : Routes.staffAppVersions(id, tab: kind);
  }
  if (_isUnder(location, Routes.staffResources)) {
    if (!access.resources) return Routes.staffHome;
    if (id != null &&
        at(3) == 'policy-type' &&
        !access.allows(StaffGates.resourceUpdate)) {
      return Routes.staffResources;
    }
    return null;
  }
  return null;
}

bool _isUnder(String location, String root) =>
    location == root || location.startsWith('$root/');

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refresh = _SessionListenable();
  ref.onDispose(refresh.dispose);
  ref.listen(
    sessionControllerProvider.select((s) => (s.stage, s.splashDone)),
    (_, _) => refresh.notify(),
  );
  ref.listen(showAdminTabProvider, (_, _) => refresh.notify());
  ref.listen(ordersAccessProvider, (_, _) => refresh.notify());
  ref.listen(inventoryAccessProvider, (_, _) => refresh.notify());
  ref.listen(staffAccessProvider, (_, _) => refresh.notify());

  final root = GlobalKey<NavigatorState>(debugLabel: 'root');
  final business = List.generate(5, (_) => TabStackObserver());
  final staff = List.generate(5, (_) => TabStackObserver());

  return GoRouter(
    navigatorKey: root,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionControllerProvider);
      final target = sessionRedirect(
        session,
        state,
        seenWelcome: ref
            .read(sessionControllerProvider.notifier)
            .hasSeenWelcome,
        adminAllowed: ref.read(showAdminTabProvider),
      );
      if (target == null && session.stage == SessionStage.staff) {
        return staffRedirect(
          state.matchedLocation,
          ref.read(staffAccessProvider),
        );
      }
      if (target != null || session.stage != SessionStage.ready) return target;
      final access = ref.read(ordersAccessProvider);
      return ordersRedirect(
            state.matchedLocation,
            orders: access.orders,
            clients: access.clients,
          ) ??
          inventoryRedirect(
            state.matchedLocation,
            ref.read(inventoryAccessProvider),
          );
    },
    routes: [
      _authRoute(Routes.splash, (_) => const SplashScreen()),
      _authRoute(Routes.welcome, (_) => const WelcomeScreen()),
      _authRoute(
        Routes.signIn,
        (state) => SignInScreen(initialPhone: state.extra as String?),
      ),
      _authRoute(
        Routes.firstSignIn,
        (state) => FirstSignInFlow(phone: state.extra as String? ?? ''),
      ),
      _authRoute(
        Routes.forgotPassword,
        (state) => ForgotPasswordFlow(initialPhone: state.extra as String?),
      ),
      _authRoute(Routes.signUp, (_) => const SignUpFlow()),
      _authRoute(Routes.unlock, (_) => const UnlockScreen()),
      _authRoute(Routes.accountLocked, (_) => const AccountLockedScreen()),
      _authRoute(Routes.noBusiness, (_) => const NoBusinessScreen()),
      _authRoute(Routes.setup, (_) => const SetupFlow()),
      _pushed(
        Routes.settings,
        (_, _) => const SettingsScreen(),
        routes: [
          _pushed('change-password', (_, _) => const ChangePasswordScreen()),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => Consumer(
          builder: (context, ref, _) => UmoTabShell(
            navigationShell: shell,
            tabs: _businessTabs(
              context,
              admin: ref.watch(showAdminTabProvider),
            ),
            observers: business,
          ),
        ),
        branches: [
          _branch(Routes.home, (_) => const HomeScreen(), business[0]),
          _branch(
            Routes.inventory,
            (c) => const InventoryHubScreen(),
            business[1],
            routes: [
              _pushed(
                'orders',
                (_, state) =>
                    OrdersScreen(tab: state.uri.queryParameters['tab']),
                routes: [
                  _pushed(
                    'sales/:id',
                    (_, state) => SaleScreen(
                      id: state.pathParameters['id']!,
                      seed: state.extra,
                    ),
                  ),
                  _pushed('clients', (_, _) => const ClientsScreen()),
                ],
              ),
              // Static children before ':id' so they win.
              _pushed(
                'products',
                (_, state) => ProductsScreen(
                  filter: state.uri.queryParameters['filter'],
                  category: state.uri.queryParameters['category'],
                ),
                routes: [
                  _pushed('categories', (_, _) => const CategoriesScreen()),
                  _pushed(
                    'portion-sizes',
                    (_, _) => const PortionSizesScreen(),
                  ),
                  _fullScreen(
                    root,
                    'new',
                    (_, _) => const ProductFormScreen(),
                    routes: _overProductForm(root),
                  ),
                  _pushed(
                    ':id',
                    (_, state) => ProductDetailScreen(
                      id: state.pathParameters['id']!,
                      seed: state.extra,
                    ),
                    routes: [
                      _fullScreen(
                        root,
                        'edit',
                        (_, state) => ProductFormScreen(
                          productId: state.pathParameters['id']!,
                        ),
                        routes: _overProductForm(root),
                      ),
                      _fullScreen(
                        root,
                        'opening-stock',
                        (_, state) => OpeningStockScreen(
                          productId: state.pathParameters['id']!,
                        ),
                      ),
                      _pushed(
                        'activity',
                        (_, state) => RecordActivityScreen(
                          table: 'product',
                          id: state.pathParameters['id']!,
                          title: _title(state.extra),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              _pushed(
                'purchases',
                (_, state) =>
                    PurchasesScreen(tab: state.uri.queryParameters['tab']),
                routes: [
                  _pushed('suppliers', (_, _) => const SuppliersScreen()),
                  _fullScreen(root, 'new', (_, state) {
                    final query = state.uri.queryParameters;
                    return PurchaseFormScreen(
                      draftId: query['draftId'],
                      productId: query['productId'],
                      productVariantId: query['productVariantId'],
                    );
                  }),
                  _pushed(
                    ':id',
                    (_, state) => PurchaseDetailScreen(
                      id: state.pathParameters['id']!,
                      seed: state.extra,
                    ),
                    routes: [
                      _fullScreen(
                        root,
                        'edit',
                        (_, state) => PurchaseFormScreen(
                          purchaseId: state.pathParameters['id']!,
                        ),
                      ),
                      _pushed(
                        'activity',
                        (_, state) => RecordActivityScreen(
                          table: 'voucher',
                          id: state.pathParameters['id']!,
                          title: _title(state.extra),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              _pushed(
                'supplier-returns',
                (_, _) => const SupplierReturnsScreen(),
                routes: [
                  _fullScreen(
                    root,
                    'new',
                    (_, state) => NewReturnScreen(
                      voucherNo: state.uri.queryParameters['voucherNo'],
                    ),
                  ),
                ],
              ),
              for (final kind in MovementRoute.values)
                _pushed(
                  kind.segment,
                  (_, _) => MovementListScreen(kind: kind),
                  routes: [
                    _fullScreen(
                      root,
                      'new',
                      (_, _) => kind == MovementRoute.stockAdjustments
                          ? const StockCountFormScreen()
                          : RemovalFormScreen(kind: kind),
                    ),
                  ],
                ),
            ],
          ),
          _branch(
            Routes.finance,
            (c) => PlaceholderTabRoot(title: c.l10n.tabFinance),
            business[2],
            routes: [
              _fullScreenPlaceholder(
                root,
                'payments-made/new',
                (l10n) => l10n.titlePaymentMade,
              ),
            ],
          ),
          _branch(
            Routes.admin,
            (c) => PlaceholderTabRoot(title: c.l10n.titleAdministration),
            business[3],
          ),
          _branch(
            Routes.reports,
            (c) => PlaceholderTabRoot(title: c.l10n.tabReports),
            business[4],
            routes: [
              _pushed(
                'client-loans',
                (c, _) => PlaceholderPushed(title: c.l10n.titleClientLoans),
              ),
            ],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => Consumer(
          builder: (context, ref, _) => UmoTabShell(
            navigationShell: shell,
            tabs: _staffTabs(context, ref.watch(staffAccessProvider)),
            observers: staff,
          ),
        ),
        branches: [
          _branch(Routes.staffHome, (_) => const StaffHomeScreen(), staff[0]),
          _branch(
            Routes.staffCustomers,
            (_) => const CustomersScreen(),
            staff[1],
            routes: [
              _pushed(
                ':accountId',
                (_, state) => CustomerDetailScreen(
                  accountId: state.pathParameters['accountId']!,
                  seed: state.extra,
                ),
              ),
            ],
          ),
          _branch(
            Routes.staffPlans,
            (_) => const PlansScreen(),
            staff[2],
            routes: [
              // 'new' before ':id' so it wins.
              _fullScreen(root, 'new', (_, _) => const PlanFormScreen()),
              _pushed(
                ':id',
                (_, state) => PlanDetailScreen(
                  id: state.pathParameters['id']!,
                  seed: state.extra,
                ),
                routes: [
                  _fullScreen(
                    root,
                    'edit',
                    (_, state) =>
                        PlanFormScreen(planId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          _branch(
            Routes.staffApps,
            (_) => const ApplicationsScreen(),
            staff[3],
            routes: [
              _pushed(
                ':appId/versions',
                (_, state) => AppVersionsScreen(
                  appId: state.pathParameters['appId']!,
                  tab: VersionKind.fromSegment(
                    state.uri.queryParameters['tab'],
                  ),
                  appName: _title(state.extra),
                ),
                routes: [
                  for (final kind in VersionKind.values) ...[
                    _fullScreen(
                      root,
                      '${kind.segment}/new',
                      (_, state) => VersionFormScreen(
                        appId: state.pathParameters['appId']!,
                        kind: kind,
                      ),
                    ),
                    _fullScreen(
                      root,
                      '${kind.segment}/:versionId/edit',
                      (_, state) => VersionFormScreen(
                        appId: state.pathParameters['appId']!,
                        kind: kind,
                        versionId: state.pathParameters['versionId'],
                        seed: state.extra,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          _branch(
            Routes.staffResources,
            (_) => const ResourcesScreen(),
            staff[4],
            routes: [
              _fullScreen(
                root,
                ':id/policy-type',
                (_, state) => SwitchPolicyTypeScreen(
                  resourceId: state.pathParameters['id']!,
                  seed: state.extra,
                ),
              ),
              _pushed(
                ':id/permission-types',
                (_, state) => PermissionTypesScreen(
                  resourceId: state.pathParameters['id']!,
                  resourceName: _title(state.extra),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
