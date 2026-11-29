import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// From umo-pos-bars-app: Flutter ships no Kinyarwanda Material/Cupertino strings,
// so rw falls back to English for system widgets while app strings stay rw.

class FallbackMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    if (locale.languageCode == 'rw') {
      return GlobalMaterialLocalizations.delegate.load(const Locale('en'));
    }
    try {
      return await GlobalMaterialLocalizations.delegate.load(locale);
    } catch (_) {
      return GlobalMaterialLocalizations.delegate.load(const Locale('en'));
    }
  }

  @override
  bool shouldReload(FallbackMaterialLocalizationsDelegate old) => false;
}

class FallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) async {
    if (locale.languageCode == 'rw') {
      return GlobalCupertinoLocalizations.delegate.load(const Locale('en'));
    }
    try {
      return await GlobalCupertinoLocalizations.delegate.load(locale);
    } catch (_) {
      return GlobalCupertinoLocalizations.delegate.load(const Locale('en'));
    }
  }

  @override
  bool shouldReload(FallbackCupertinoLocalizationsDelegate old) => false;
}
