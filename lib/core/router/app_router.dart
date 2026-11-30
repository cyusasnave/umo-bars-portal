import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/placeholder_screens.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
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
  static const orders = '/inventory/orders';
  static const finance = '/finance';
  static const admin = '/admin';
  static const reports = '/reports';

  static const staffHome = '/staff/home';
  static const staffCustomers = '/staff/customers';
  static const staffPlans = '/staff/plans';
  static const staffApps = '/staff/apps';
  static const staffResources = '/staff/resources';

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

List<UmoTab> _businessTabs(BuildContext context) {
  final l10n = context.l10n;
  return [
    UmoTab(icon: Symbols.home_rounded, label: l10n.tabHome),
    UmoTab(icon: Symbols.inventory_2_rounded, label: l10n.tabInventory),
    UmoTab(icon: Symbols.account_balance_wallet_rounded, label: l10n.tabFinance),
    UmoTab(icon: Symbols.shield_person_rounded, label: l10n.tabAdmin),
    UmoTab(icon: Symbols.bar_chart_rounded, label: l10n.tabReports),
  ];
}

List<UmoTab> _staffTabs(BuildContext context) {
  final l10n = context.l10n;
  return [
    UmoTab(icon: Symbols.home_rounded, label: l10n.tabHome),
    UmoTab(icon: Symbols.group_rounded, label: l10n.tabCustomers),
    UmoTab(icon: Symbols.workspace_premium_rounded, label: l10n.tabPlans),
    UmoTab(icon: Symbols.apps_rounded, label: l10n.tabApps),
    UmoTab(icon: Symbols.tune_rounded, label: l10n.tabResources),
  ];
}

StatefulShellBranch _branch(String path, Widget Function(BuildContext) root, {List<RouteBase> routes = const []}) =>
    StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, _) => root(context), routes: routes)],
    );

/// Auth screens replace each other with a cross-fade (the splash hand-off is
/// a fade on the same blue).
GoRoute _authRoute(String path, Widget Function(GoRouterState state) build) =>
    GoRoute(
      path: path,
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        transitionDuration: UmoMotion.close,
        reverseTransitionDuration: UmoMotion.close,
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        child: build(state),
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
      if (Routes.authRoutes.contains(location) || location.startsWith('/staff')) {
        return Routes.home;
      }
      return null;
    case SessionStage.staff:
      return location.startsWith('/staff') ? null : Routes.staffHome;
  }
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refresh = _SessionListenable();
  ref.onDispose(refresh.dispose);
  ref.listen(
    sessionControllerProvider.select((s) => (s.stage, s.splashDone)),
    (_, _) => refresh.notify(),
  );

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionControllerProvider);
      return sessionRedirect(
        session,
        state,
        seenWelcome: ref.read(sessionControllerProvider.notifier).hasSeenWelcome,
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
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            UmoTabShell(navigationShell: shell, tabs: _businessTabs(context)),
        branches: [
          _branch(Routes.home, (c) => PlaceholderTabRoot(title: c.l10n.tabHome)),
          _branch(
            Routes.inventory,
            (c) => const PlaceholderInventoryRoot(),
            routes: [
              GoRoute(path: 'orders', builder: (_, _) => const PlaceholderPushed(title: 'Orders')),
            ],
          ),
          _branch(Routes.finance, (c) => PlaceholderTabRoot(title: c.l10n.tabFinance)),
          _branch(Routes.admin, (c) => PlaceholderTabRoot(title: c.l10n.titleAdministration)),
          _branch(Routes.reports, (c) => PlaceholderTabRoot(title: c.l10n.tabReports)),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            UmoTabShell(navigationShell: shell, tabs: _staffTabs(context)),
        branches: [
          _branch(Routes.staffHome, (c) => PlaceholderTabRoot(title: c.l10n.tabHome)),
          _branch(Routes.staffCustomers, (c) => PlaceholderTabRoot(title: c.l10n.tabCustomers)),
          _branch(Routes.staffPlans, (c) => PlaceholderTabRoot(title: c.l10n.tabPlans)),
          _branch(Routes.staffApps, (c) => PlaceholderTabRoot(title: c.l10n.tabApps)),
          _branch(Routes.staffResources, (c) => PlaceholderTabRoot(title: c.l10n.tabResources)),
        ],
      ),
    ],
  );
}
