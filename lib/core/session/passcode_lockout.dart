import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umo_bars_portal/core/storage/preferences.dart';

part 'passcode_lockout.g.dart';

/// Wrong passcode tries, kept in prefs so killing the app doesn't reset them.
class PasscodeLockout {
  const PasscodeLockout(this._prefs);

  static const maxTries = 5;

  final SharedPreferences _prefs;

  int get failures => _prefs.getInt(PrefKeys.passcodeFailures) ?? 0;

  int get triesLeft => (maxTries - failures).clamp(0, maxTries);

  bool get isLockedOut => failures >= maxTries;

  /// Returns the tries left after this one.
  Future<int> recordFailure() async {
    await _prefs.setInt(PrefKeys.passcodeFailures, failures + 1);
    return triesLeft;
  }

  Future<void> reset() => _prefs.remove(PrefKeys.passcodeFailures);
}

@Riverpod(keepAlive: true)
PasscodeLockout passcodeLockout(Ref ref) =>
    PasscodeLockout(ref.watch(sharedPreferencesProvider));
