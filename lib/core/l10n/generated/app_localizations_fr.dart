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

  @override
  String authStepOf(int current, int total) {
    return '$current sur $total';
  }

  @override
  String authStepOfA11y(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get authBackToSignIn => 'Retour à la connexion';

  @override
  String get authSignIn => 'Se connecter';

  @override
  String get authSignOut => 'Se déconnecter';

  @override
  String get authPhoneLabel => 'Numéro de téléphone';

  @override
  String get authPhonePlaceholder => '0788 123 456';

  @override
  String get authPhoneErrorPrefix =>
      'Les numéros mobiles rwandais commencent par 07.';

  @override
  String get authPhoneErrorIncomplete =>
      'Saisissez les 10 chiffres, par exemple 0788 123 456.';

  @override
  String authPhoneDigitsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count chiffres.',
      one: 'Encore 1 chiffre.',
    );
    return '$_temp0';
  }

  @override
  String get authPhoneWrongOperator =>
      'Les numéros mobiles rwandais commencent par 072, 073, 078 ou 079.';

  @override
  String get authPhoneLooksRight => 'C’est bon';

  @override
  String get authPasswordLabel => 'Mot de passe';

  @override
  String get authNewPasswordLabel => 'Nouveau mot de passe';

  @override
  String get authTypeItAgainLabel => 'Saisissez-le à nouveau';

  @override
  String get authShowPassword => 'Afficher le mot de passe';

  @override
  String get authHidePassword => 'Masquer le mot de passe';

  @override
  String authPasswordRuleLength(int count) {
    return 'Au moins $count caractères';
  }

  @override
  String get authPasswordRuleMatch => 'Les deux mots de passe correspondent';

  @override
  String get authCheckMessagesTitle => 'Consultez vos messages';

  @override
  String get authCodeFieldLabel => 'Code à 6 chiffres';

  @override
  String get authCodeWrong =>
      'Ce code n’est pas bon. Vérifiez le message et réessayez.';

  @override
  String get authCodeChecking => 'Vérification du code';

  @override
  String authCodeExpiresIn(String time) {
    return 'Le code expire dans $time';
  }

  @override
  String authResendIn(String time) {
    return 'Renvoyer le code dans $time';
  }

  @override
  String get authResendCode => 'Renvoyer le code';

  @override
  String get authCodeExpiredLead => 'Ce code a expiré.';

  @override
  String authCodeExpiredBody(String phone) {
    return 'Un code dure 5 minutes. Nous en enverrons un nouveau au $phone.';
  }

  @override
  String get authSendNewCode => 'Envoyer un nouveau code';

  @override
  String get authCreatePasscodeTitle => 'Créez un code secret';

  @override
  String get authCreatePasscodeSubtitle =>
      '4 chiffres pour ouvrir Umo sur ce téléphone et confirmer les suppressions et les paiements.';

  @override
  String get authEnterAgainTitle => 'Saisissez-le à nouveau';

  @override
  String get authEnterAgainSubtitle =>
      'Pour être sûr que c’est bien celui que vous vouliez.';

  @override
  String get authPasscodeMismatch =>
      'Les codes ne correspondent pas. Choisissez à nouveau votre code.';

  @override
  String get authSavingPasscode => 'Enregistrement de votre code';

  @override
  String authPasscodeDigitsEntered(int count, int total) {
    return '$count chiffres saisis sur $total';
  }

  @override
  String get authDeleteLastDigit => 'Effacer le dernier chiffre';

  @override
  String get authNoConnectionLead => 'Pas de connexion Internet.';

  @override
  String get authNoConnectionSignInBody =>
      'Umo a besoin d’une connexion pour vous connecter. Vérifiez le Wi-Fi ou les données mobiles.';

  @override
  String get authSessionEnded => 'Votre session a pris fin. Reconnectez-vous.';

  @override
  String get authAccountUnlocked => 'Compte débloqué';
}
