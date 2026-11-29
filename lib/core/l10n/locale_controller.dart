import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:umo_bars_portal/core/storage/preferences.dart';

part 'locale_controller.g.dart';

const supportedLocales = [Locale('en'), Locale('fr'), Locale('rw')];

@Riverpod(keepAlive: true)
class LocaleController extends _$LocaleController {
  @override
  Locale build() {
    final saved = ref
        .watch(sharedPreferencesProvider)
        .getString(PrefKeys.languageCode);
    // Until a language is picked, follow the phone when it is en, fr or rw.
    final code =
        saved ?? WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return supportedLocales.firstWhere(
      (l) => l.languageCode == code,
      orElse: () => const Locale('en'),
    );
  }

  Future<void> select(Locale locale) async {
    await ref
        .read(sharedPreferencesProvider)
        .setString(PrefKeys.languageCode, locale.languageCode);
    state = locale;
  }
}
