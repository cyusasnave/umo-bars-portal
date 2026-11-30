import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umo_bars_portal/app.dart';
import 'package:umo_bars_portal/core/api/retry_policy.dart';
import 'package:umo_bars_portal/core/storage/preferences.dart';

/// Pick the environment with `--dart-define=ENV=prod`; dev is the default.
const _env = String.fromEnvironment('ENV', defaultValue: 'dev');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // White status bar over the blue launch screen while env and prefs load.
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  await dotenv.load(fileName: '.env.$_env');
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      retry: apiRetryPolicy,
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const UmoApp(),
    ),
  );
}
