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
    return supportedLocales.firstWhere(
      (l) => l.languageCode == saved,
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
