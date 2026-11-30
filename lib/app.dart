import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/fallback_localizations.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/l10n/locale_controller.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/app_theme.dart';
import 'package:umo_bars_portal/core/theme/reduce_motion_scope.dart';
import 'package:umo_bars_portal/features/auth/presentation/session_expiry/session_expiry_listener.dart';

class UmoApp extends ConsumerStatefulWidget {
  const UmoApp({super.key});

  @override
  ConsumerState<UmoApp> createState() => _UmoAppState();
}

class _UmoAppState extends ConsumerState<UmoApp> {
  @override
  void initState() {
    super.initState();
    // The splash holds its first frame while the mark decodes; until then iOS
    // would draw the native launch's status bar dark on the brand blue.
    // BrandBackground takes over from the first frame.
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: buildUmoTheme(),
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) => ReduceMotionScope(
        child: SessionExpiryListener(child: child ?? const SizedBox.shrink()),
      ),
      locale: ref.watch(localeControllerProvider),
      supportedLocales: supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
        GlobalWidgetsLocalizations.delegate,
      ],
    );
  }
}
