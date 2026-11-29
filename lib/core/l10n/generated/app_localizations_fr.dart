// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Umo Portal';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabInventory => 'Inventaire';

  @override
  String get tabFinance => 'Finance';

  @override
  String get tabAdmin => 'Admin';

  @override
  String get tabReports => 'Rapports';

  @override
  String get tabCustomers => 'Clients';

  @override
  String get tabPlans => 'Plans';

  @override
  String get tabApps => 'Applis';

  @override
  String get tabResources => 'Ressources';

  @override
  String get titleAdministration => 'Administration';

  @override
  String get back => 'Retour';

  @override
  String get cancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String get settings => 'Paramètres';

  @override
  String get search => 'Rechercher';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get noConnectionTitle => 'Pas de connexion Internet';

  @override
  String get noConnectionBody =>
      'Umo a besoin d’une connexion pour afficher vos chiffres. Les anciens chiffres ne sont pas gardés sur ce téléphone.';

  @override
  String get errorTitle => 'Impossible de charger';

  @override
  String get errorBody => 'Le serveur n’a pas répondu. Rien n’a été modifié.';

  @override
  String get screenComingSoon => 'Cet écran sera construit plus tard.';
}
