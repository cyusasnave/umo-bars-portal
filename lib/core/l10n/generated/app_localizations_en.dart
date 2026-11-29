// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Umo Portal';

  @override
  String get tabHome => 'Home';

  @override
  String get tabInventory => 'Inventory';

  @override
  String get tabFinance => 'Finance';

  @override
  String get tabAdmin => 'Admin';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabCustomers => 'Customers';

  @override
  String get tabPlans => 'Plans';

  @override
  String get tabApps => 'Apps';

  @override
  String get tabResources => 'Resources';

  @override
  String get titleAdministration => 'Administration';

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get settings => 'Settings';

  @override
  String get search => 'Search';

  @override
  String get tryAgain => 'Try again';

  @override
  String get noConnectionTitle => 'No internet connection';

  @override
  String get noConnectionBody =>
      'Umo needs a connection to show your figures. Earlier numbers aren’t kept on this phone.';

  @override
  String get errorTitle => 'Couldn’t load this';

  @override
  String get errorBody => 'The server didn’t answer. Nothing was changed.';

  @override
  String get screenComingSoon => 'This screen is built in a later milestone.';
}
