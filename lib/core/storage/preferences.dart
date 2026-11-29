import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'preferences.g.dart';

/// Loaded in main() and overridden there, so reads stay synchronous.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) =>
    throw UnimplementedError('Override sharedPreferencesProvider in main().');

abstract final class PrefKeys {
  static const languageCode = 'language_code';
  static const seenWelcome = 'seen_welcome';
  static const passcodeFailures = 'passcode_failures';
}
