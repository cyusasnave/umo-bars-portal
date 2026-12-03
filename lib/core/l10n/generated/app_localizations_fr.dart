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

  @override
  String get accountLockedTitle => 'Votre compte est verrouillé';

  @override
  String accountLockedBody(String phone) {
    return 'Cela arrive après trop d’essais incorrects, ou quand votre entreprise le verrouille. Nous pouvons envoyer un code par SMS au $phone pour le déverrouiller.';
  }

  @override
  String get accountLockedYourPhone => 'numéro enregistré';

  @override
  String get accountLockedCardTitle => 'Verrouillé par votre entreprise ?';

  @override
  String get accountLockedCardBody =>
      'Le code ne fonctionnera pas dans ce cas. Demandez au propriétaire ou à un gérant de vous déverrouiller depuis Administration › Employés.';

  @override
  String get accountLockedSendCode => 'Envoyer le code de déverrouillage';

  @override
  String get accountLockedNoConnectionBody =>
      'Umo a besoin d’une connexion pour envoyer le code. Vérifiez le Wi-Fi ou les données mobiles.';

  @override
  String accountLockedCodeSubtitle(String phone) {
    return 'Saisissez le code à 6 chiffres envoyé au $phone pour déverrouiller votre compte.';
  }

  @override
  String firstSignInCodeSubtitle(String phone) {
    return 'Première connexion à ce compte ? Nous avons envoyé un code à 6 chiffres au $phone pour confirmer que c’est bien vous.';
  }

  @override
  String get firstSignInCodeNotSent =>
      'Nous n’avons pas pu envoyer votre code.';

  @override
  String get firstSignInCodeNotSentOffline =>
      'Nous n’avons pas pu envoyer votre code. Vérifiez le Wi-Fi ou les données mobiles, puis réessayez.';

  @override
  String get firstSignInPasswordTitle => 'Choisissez votre mot de passe';

  @override
  String get firstSignInPasswordSubtitle =>
      'Il remplace le mot de passe temporaire donné par votre établissement.';

  @override
  String get firstSignInSavePassword => 'Enregistrer le mot de passe';

  @override
  String get firstSignInSavingPassword => 'Enregistrement';

  @override
  String get firstSignInPasswordOffline =>
      'Votre nouveau mot de passe n’est pas encore enregistré. Vérifiez le Wi-Fi ou les données mobiles, puis réessayez.';

  @override
  String get firstSignInPasscodeOffline =>
      'Pas de connexion Internet. Votre code n’est pas encore enregistré.';

  @override
  String get forgotPasswordTitle => 'Mot de passe oublié ?';

  @override
  String get forgotPasswordSubtitle =>
      'Nous enverrons un code par SMS au numéro de votre compte.';

  @override
  String get forgotPasswordSendCode => 'Envoyer le code';

  @override
  String get forgotPasswordNoConnectionBody =>
      'Umo a besoin d’une connexion pour réinitialiser votre mot de passe. Vérifiez le Wi-Fi ou les données mobiles.';

  @override
  String forgotPasswordCodeSubtitle(String phone) {
    return 'Saisissez le code à 6 chiffres envoyé au $phone.';
  }

  @override
  String get forgotPasswordNewTitle => 'Choisissez un nouveau mot de passe';

  @override
  String get forgotPasswordNewSubtitle =>
      'Vous l’utiliserez désormais pour vous connecter. Votre code secret ne change pas.';

  @override
  String get forgotPasswordSave => 'Enregistrer le nouveau mot de passe';

  @override
  String get forgotPasswordDoneTitle => 'Mot de passe modifié';

  @override
  String get forgotPasswordDoneBody =>
      'Connectez-vous avec votre nouveau mot de passe. Les autres téléphones connectés à ce compte devront se reconnecter.';

  @override
  String get noBusinessTitle => 'Vous n’êtes pas encore dans un établissement';

  @override
  String noBusinessBody(String phone) {
    return 'Demandez au propriétaire ou au gérant d’ajouter le $phone comme employé dans Umo. Revenez ensuite vérifier ici.';
  }

  @override
  String noBusinessSignedInAs(String name) {
    return 'Connecté en tant que $name';
  }

  @override
  String get noBusinessCheckAgain => 'Vérifier à nouveau';

  @override
  String get noBusinessChecking => 'Vérification';

  @override
  String get noBusinessStillNone =>
      'Vous n’êtes toujours dans aucun établissement. Vérifiez à nouveau une fois ajouté.';

  @override
  String get noBusinessOffline =>
      'Pas de connexion Internet. Vérifiez le Wi-Fi ou les données mobiles, puis réessayez.';

  @override
  String get sessionExpirySheetLabel => 'Votre connexion va prendre fin';

  @override
  String get sessionExpiryTitle => 'Toujours là ?';

  @override
  String sessionExpiryBody(String time) {
    return 'Votre connexion prend fin dans $time par sécurité. Restez connecté pour continuer ; rien de ce que vous avez saisi n’est perdu.';
  }

  @override
  String get sessionExpiryProgressLabel => 'Temps restant';

  @override
  String sessionExpirySecondsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secondes restantes',
      one: '1 seconde restante',
    );
    return '$_temp0';
  }

  @override
  String get sessionExpiryStay => 'Rester connecté';

  @override
  String get sessionExpiryNoConnectionBody =>
      'Umo a besoin d’une connexion pour vous garder connecté. Vérifiez le Wi-Fi ou les données mobiles.';

  @override
  String get setupBusinessTitleFirst => 'Votre établissement';

  @override
  String get setupAddAnotherBusiness => 'Ajouter un autre établissement';

  @override
  String get setupBusinessTitleEdit => 'Modifier l’établissement';

  @override
  String get setupLogoTitleEmpty => 'Ajoutez votre logo';

  @override
  String get setupLogoTitleAdded => 'Logo ajouté';

  @override
  String get setupLogoSubtitleEmpty =>
      'Facultatif. Affiché sur les reçus et le POS ; en attendant, nous utilisons vos initiales.';

  @override
  String get setupLogoSubtitleAdded =>
      'Affiché sur les reçus et le POS. Touchez-le pour le changer ou le supprimer.';

  @override
  String get setupLogoUploading => 'Envoi de votre logo…';

  @override
  String get setupLogoFailed =>
      'Le logo n’a pas pu être envoyé. Touchez-le pour réessayer.';

  @override
  String get setupLogoA11yAdd => 'Ajouter un logo, facultatif';

  @override
  String get setupLogoA11yChange => 'Changer le logo';

  @override
  String get setupLogoSheetHeader =>
      'Les images carrées rendent mieux. Jusqu’à 2 Mo ; nous réduisons les photos plus grandes pour vous.';

  @override
  String get setupLogoTakePhoto => 'Prendre une photo';

  @override
  String get setupLogoChoosePhoto => 'Choisir dans Photos';

  @override
  String get setupLogoRemove => 'Supprimer le logo';

  @override
  String get setupBusinessNameLabel => 'Nom de l’établissement';

  @override
  String get setupTinLabel => 'TIN ou numéro d’enregistrement';

  @override
  String get setupTinHelp =>
      'Le TIN à 9 chiffres de la RRA, ou votre numéro d’enregistrement RDB.';

  @override
  String setupTinDuplicate(String name) {
    return '$name utilise déjà ce numéro. Chaque établissement doit avoir le sien.';
  }

  @override
  String get setupRemoveBusiness => 'Retirer cet établissement';

  @override
  String get setupNextContact => 'Suivant : contact et paiements';

  @override
  String get setupContactTitle => 'Contact et paiements';

  @override
  String get setupContactSubtitle =>
      'Imprimé sur les reçus pour que les clients puissent vous joindre et vous payer.';

  @override
  String setupCopyFrom(String name) {
    return 'Copier depuis $name';
  }

  @override
  String setupCopiedFrom(String name) {
    return 'Copié depuis $name';
  }

  @override
  String get setupCopyFromBody =>
      'Téléphone, devise et MoMo. L’adresse et l’e-mail restent propres à cet établissement.';

  @override
  String get setupCopiedBody => 'Modifiez ce qui est différent ici.';

  @override
  String get setupAddressLabel => 'Adresse';

  @override
  String get setupBusinessPhoneLabel => 'Téléphone de l’établissement';

  @override
  String get setupEmailLabel => 'E-mail';

  @override
  String get setupEmailPlaceholder => 'nom@etablissement.rw';

  @override
  String get setupEmailHelp =>
      'Chaque établissement doit avoir son propre e-mail.';

  @override
  String setupEmailDuplicate(String name) {
    return '$name utilise déjà cet e-mail. Chaque établissement doit avoir le sien.';
  }

  @override
  String get setupCurrencyLabel => 'Devise';

  @override
  String get setupCurrencyMore => 'Plus';

  @override
  String get setupCurrencySheetTitle => 'Choisir une devise';

  @override
  String get setupCurrencyFailed => 'Les devises ne se sont pas chargées.';

  @override
  String get setupMomoTitle => 'Mobile money (MoMo)';

  @override
  String get setupMomoCodeLabel => 'Code de paiement MoMo';

  @override
  String get setupMomoCodePlaceholder => 'ex. 182345';

  @override
  String get setupMomoNameLabel => 'Nom du compte MoMo';

  @override
  String get setupMomoNamePlaceholder => 'Tel qu’enregistré chez MTN ou Airtel';

  @override
  String get setupMomoHelp =>
      'Imprimé sur les reçus pour que les clients puissent vous payer par MoMo.';

  @override
  String get setupSaveBusiness => 'Enregistrer l’établissement';

  @override
  String get setupListTitle => 'Vos établissements';

  @override
  String get setupListSubtitle =>
      'Ajoutez chaque bar que vous gérez. Votre formule est calculée pour tous.';

  @override
  String setupListMeta(String tin, String address) {
    return 'TIN $tin · $address';
  }

  @override
  String setupListEditA11y(String name) {
    return 'Modifier $name';
  }

  @override
  String get setupListFooter =>
      'Touchez un établissement pour le modifier. Après la configuration, vous passez de l’un à l’autre depuis votre profil.';

  @override
  String setupRemoved(String name) {
    return '$name retiré';
  }

  @override
  String get setupUndo => 'Annuler';

  @override
  String get setupChoosePlan => 'Choisir une formule';

  @override
  String get setupSaveFailedLead => 'Pas encore enregistré.';

  @override
  String get setupSaveFailedBody =>
      'Rien de ce que vous avez saisi n’est perdu. Vérifiez votre connexion et réessayez.';

  @override
  String get setupPlanSubtitle =>
      'Vous pourrez changer de formule plus tard depuis Administration.';

  @override
  String setupPricedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Prix pour $count établissements',
      one: 'Prix pour 1 établissement',
    );
    return '$_temp0';
  }

  @override
  String get setupEdit => 'Modifier';

  @override
  String get setupEditBusinessesA11y => 'Modifier les établissements';

  @override
  String get setupPlansA11y => 'Formules';

  @override
  String setupPlanPrice(String amount, String cycle) {
    return '$amount / $cycle';
  }

  @override
  String setupPerBusiness(String amount, int count) {
    return '$amount × $count';
  }

  @override
  String setupTrialBadge(int days) {
    return 'Essai gratuit de $days jours';
  }

  @override
  String get setupCycleDay => 'jour';

  @override
  String get setupCycleWeek => 'semaine';

  @override
  String get setupCycleMonth => 'mois';

  @override
  String get setupCycleQuarter => 'trimestre';

  @override
  String get setupCycleYear => 'an';

  @override
  String get setupSelectPlan => 'Choisissez une formule';

  @override
  String setupContinueWith(String plan) {
    return 'Continuer avec $plan';
  }

  @override
  String get setupNoPlans =>
      'Aucune formule n’est disponible pour le moment. Réessayez plus tard.';

  @override
  String get setupPriceFailed => 'Le prix ne s’est pas chargé.';

  @override
  String get setupReviewTrialTitle => 'Commencez votre essai gratuit';

  @override
  String get setupReviewPayTitle => 'Vérifier et payer';

  @override
  String get setupReviewSubtitle => 'Vérifiez tout avant de commencer.';

  @override
  String setupReviewBusinessCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count établissements',
      one: 'Établissement',
    );
    return '$_temp0';
  }

  @override
  String get setupReviewPlan => 'Formule';

  @override
  String get setupDueToday => 'À payer aujourd’hui';

  @override
  String get setupTotalToday => 'Total aujourd’hui';

  @override
  String get setupWhatNext => 'Et ensuite';

  @override
  String get setupTimelineToday => 'Aujourd’hui';

  @override
  String get setupTimelineTodayRest => ' · accès complet, sans paiement';

  @override
  String get setupTimelineTrialEndRest => ' · fin de l’essai';

  @override
  String get setupTimelineAfterLead => 'Ensuite, ';

  @override
  String setupTimelineAfterPriceMany(String price, int count) {
    return '$price pour $count établissements';
  }

  @override
  String get setupTimelineAfterRest => ' via IremboPay pour continuer';

  @override
  String get setupStartTrial => 'Commencer l’essai gratuit';

  @override
  String setupPay(String amount) {
    return 'Payer $amount';
  }

  @override
  String get setupPayFallback => 'Payer';

  @override
  String setupPayNowInstead(String amount) {
    return 'Payer $amount maintenant';
  }

  @override
  String get setupIremboNote =>
      'Vous paierez en toute sécurité avec IremboPay.';

  @override
  String get setupPaymentNotConfirmedLead => 'Paiement non confirmé.';

  @override
  String get setupPaymentNotConfirmedBody =>
      'Si vous avez payé, attendez une minute puis touchez Payer pour vérifier.';

  @override
  String get setupStartFailedLead => 'Pas encore commencé.';

  @override
  String get setupStartFailedBody =>
      'Rien n’a été débité. Vérifiez votre connexion et réessayez.';

  @override
  String get setupIremboA11y => 'Paiement IremboPay';

  @override
  String get setupIremboTitle => 'IremboPay';

  @override
  String get setupIremboSecure => 'Page sécurisée';

  @override
  String get setupIremboLoading => 'Ouverture d’IremboPay';

  @override
  String get setupIremboLoadFailedTitle => 'IremboPay ne s’est pas ouvert';

  @override
  String get setupIremboLoadFailedBody =>
      'Vérifiez le Wi-Fi ou les données mobiles, puis réessayez. Vous n’avez pas été débité.';

  @override
  String get setupConfirmingTitle => 'Confirmation de votre paiement';

  @override
  String get setupConfirmingBody =>
      'IremboPay répond généralement en quelques secondes. Ne payez pas une deuxième fois.';

  @override
  String get setupPayFailedTitle => 'Le paiement n’a pas abouti';

  @override
  String setupPayFailedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vous n’avez pas été débité. Vos $count établissements sont enregistrés : vous pouvez réessayer ou choisir une autre formule.',
      one: 'Vous n’avez pas été débité. Les informations de votre établissement sont enregistrées : vous pouvez réessayer ou choisir une autre formule.',
    );
    return '$_temp0';
  }

  @override
  String setupTryAgainAmount(String amount) {
    return 'Réessayer · $amount';
  }

  @override
  String get setupChooseAnotherPlan => 'Choisir une autre formule';

  @override
  String get setupActCompleting => 'Finalisation de votre inscription';

  @override
  String setupActCreating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Création et activation de vos $count établissements',
      one: 'Création et activation de votre établissement',
    );
    return '$_temp0';
  }

  @override
  String get setupActSubscription => 'Activation de votre abonnement';

  @override
  String get setupActOptimizing => 'Optimisation de votre tableau de bord';

  @override
  String get setupActReady => 'Nous préparons tout pour vous';

  @override
  String get setupActFailedLead => 'La configuration n’est pas terminée.';

  @override
  String get setupActFailedBody =>
      'Rien n’a été perdu. Vérifiez votre connexion et réessayez.';

  @override
  String get setupActPaidFailedLead =>
      'Paiement reçu ; la configuration n’est pas terminée.';

  @override
  String get setupActPaidFailedBody =>
      'Vous n’aurez pas à payer de nouveau. Vérifiez votre connexion et réessayez.';

  @override
  String get setupToastTrialTitle => 'Essai gratuit commencé';

  @override
  String setupToastTrialBody(String date) {
    return 'Accès complet jusqu’au $date.';
  }

  @override
  String setupToastPaidTitle(String amount) {
    return 'Paiement reçu · $amount';
  }

  @override
  String setupToastPaidBody(String number) {
    return 'La facture $number est dans Administration.';
  }

  @override
  String setupStepA11y(int step, int total) {
    return 'Configuration de l’établissement · étape $step sur $total';
  }

  @override
  String setupBusinessStepA11y(int number, int step, int total) {
    return 'Établissement $number · étape $step sur $total';
  }

  @override
  String get setupLoading => 'Chargement de votre configuration';

  @override
  String get setupOfflineBody =>
      'Umo a besoin d’une connexion pour configurer votre établissement. Vérifiez le Wi-Fi ou les données mobiles.';

  @override
  String get signInSubtitle =>
      'Utilisez le numéro de téléphone et le mot de passe que votre établissement a créés pour vous.';

  @override
  String get signInForgotPassword => 'Mot de passe oublié ?';

  @override
  String get signInResetPassword => 'Réinitialiser le mot de passe';

  @override
  String get signInSigningIn => 'Connexion en cours';

  @override
  String get signInWrongPassword =>
      'Ce mot de passe ne correspond pas à ce numéro. Réessayez ou réinitialisez-le.';

  @override
  String get signInFailedLead => 'Connexion impossible.';

  @override
  String get signInNewToUmo => 'Nouveau sur Umo ?';

  @override
  String get signInCreateAccount => 'Créer un compte';

  @override
  String signInOpening(String business) {
    return 'Ouverture de $business';
  }

  @override
  String get signInOpeningUmo => 'Ouverture d’Umo';

  @override
  String get signInOpenFailedTitle => 'Impossible d’ouvrir Umo';

  @override
  String get signUpNameTitle => 'Comment vous appelez-vous ?';

  @override
  String get signUpFirstNameLabel => 'Prénom';

  @override
  String get signUpLastNameLabel => 'Nom';

  @override
  String get signUpNameHelp =>
      'Prénom et nom, tels que votre équipe vous connaît.';

  @override
  String signUpNamePreview(String name) {
    return 'Vous apparaîtrez sous le nom $name.';
  }

  @override
  String get signUpNextPhone => 'Suivant : numéro de téléphone';

  @override
  String get signUpPhoneTitle => 'Votre numéro de téléphone';

  @override
  String get signUpPhoneSubtitle =>
      'Vous l’utiliserez pour vous connecter. Nous vous enverrons un code par SMS pour vérifier qu’il est bien à vous.';

  @override
  String get signUpPhoneHint =>
      'Un numéro mobile rwandais, par exemple 0788 123 456.';

  @override
  String get signUpNextPassword => 'Suivant : créer un mot de passe';

  @override
  String get signUpPhoneTaken => 'Ce numéro a déjà un compte Umo.';

  @override
  String get signUpSignInInstead => 'Se connecter plutôt';

  @override
  String get signUpForgotPassword => 'Mot de passe oublié ?';

  @override
  String get signUpPasswordTitle => 'Choisissez un mot de passe';

  @override
  String get signUpPasswordSubtitle =>
      'Vous l’utiliserez sur cette application et sur le portail web.';

  @override
  String get signUpTerms =>
      'En continuant, vous acceptez les Conditions d’utilisation et la Politique de confidentialité.';

  @override
  String get signUpAgree => 'Accepter et continuer';

  @override
  String get signUpCreating => 'Création de votre compte';

  @override
  String get signUpNoConnectionBody =>
      'Umo a besoin d’une connexion pour créer votre compte. Vérifiez le Wi-Fi ou les données mobiles.';

  @override
  String signUpCodeSubtitle(String phone) {
    return 'Saisissez le code à 6 chiffres envoyé au $phone pour activer votre compte.';
  }

  @override
  String get signUpChangeNumber => 'Changer de numéro';

  @override
  String get signUpNotSavedLead => 'Pas encore enregistré.';

  @override
  String get signUpNotSavedBody =>
      'Rien de ce que vous avez saisi n’a été perdu. Réessayez dans un instant.';

  @override
  String get signUpOpenFailedLead => 'Impossible d’ouvrir votre compte.';

  @override
  String get signUpOpenFailedBody =>
      'Votre code secret est enregistré. Réessayez dans un instant.';

  @override
  String get signUpOpenOfflineBody =>
      'Votre code secret est enregistré. Vérifiez le Wi-Fi ou les données mobiles, puis réessayez.';

  @override
  String get splashLoading => 'Chargement de votre compte';

  @override
  String get splashErrorTitle => 'Impossible d’ouvrir votre compte';

  @override
  String unlockWelcomeBack(String name) {
    return 'Bon retour, $name';
  }

  @override
  String get unlockWelcomeBackNoName => 'Bon retour';

  @override
  String unlockSubtitle(String place) {
    return '$place · votre code secret du POS';
  }

  @override
  String get unlockSubtitleNoPlace => 'Votre code secret du POS';

  @override
  String unlockWrongPasscode(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Code incorrect. Il reste $count essais.',
      one: 'Code incorrect. Il reste 1 essai.',
    );
    return '$_temp0';
  }

  @override
  String get unlockTooManyTries => 'Trop d’essais incorrects.';

  @override
  String get unlockLockedOutBody =>
      'Pour votre sécurité, le code secret est désactivé jusqu’à ce que vous vous connectiez avec votre mot de passe.';

  @override
  String get unlockSignInWithPassword => 'Se connecter avec le mot de passe';

  @override
  String get unlockForgotPasscode => 'Code oublié ?';

  @override
  String get unlockUsePassword => 'Utiliser le mot de passe';

  @override
  String get unlockChecking => 'Vérification de votre code';

  @override
  String get unlockNoConnectionBody =>
      'Umo a besoin d’une connexion pour vérifier votre code. Vérifiez le Wi-Fi ou les données mobiles.';

  @override
  String get unlockResetSheetLabel => 'Réinitialiser votre code secret';

  @override
  String get unlockResetSheetTitle => 'Réinitialiser votre code secret ?';

  @override
  String unlockResetSheetBody(String phone) {
    return 'Nous enverrons un code à 6 chiffres par SMS au $phone. Votre mot de passe ne change pas.';
  }

  @override
  String get unlockSendCode => 'Envoyer le code';

  @override
  String get unlockSendNoConnectionBody =>
      'Umo a besoin d’une connexion pour envoyer le code. Vérifiez le Wi-Fi ou les données mobiles.';

  @override
  String unlockOtpSubtitle(String phone) {
    return 'Saisissez le code à 6 chiffres envoyé au $phone pour choisir un nouveau code secret.';
  }

  @override
  String get unlockNewPasscodeTitle => 'Choisissez un nouveau code secret';

  @override
  String get unlockNewPasscodeSubtitle =>
      '4 chiffres que vous n’avez pas encore utilisés ici.';

  @override
  String get unlockPasscodeMismatch =>
      'Les codes ne correspondent pas. Choisissez à nouveau votre nouveau code.';

  @override
  String get unlockUnlockedTitle => 'Déverrouillé';

  @override
  String get unlockPasscodeChangedTitle => 'Code secret modifié';

  @override
  String unlockOpening(String place) {
    return 'Ouverture de $place';
  }

  @override
  String get unlockOpeningNoPlace => 'Ouverture d’Umo';

  @override
  String get unlockLoadFailedLead => 'Impossible d’ouvrir Umo.';

  @override
  String get unlockLoadNoConnectionBody =>
      'Umo a besoin d’une connexion pour terminer le déverrouillage. Vérifiez le Wi-Fi ou les données mobiles.';

  @override
  String get unlockYourPhone => 'numéro enregistré';

  @override
  String get welcomeHeadline => 'Votre bar, dans votre poche.';

  @override
  String get welcomeSubtitle =>
      'Ventes, stock, argent et rapports de votre entreprise, où que vous soyez.';

  @override
  String get welcomeGetStarted => 'Commencer';

  @override
  String welcomeLanguageButtonA11y(String language) {
    return 'Langue : $language';
  }

  @override
  String get welcomeLanguageTitle => 'Langue';

  @override
  String setupActPaidServerBody(String message) {
    return '$message Vous n’aurez pas à payer de nouveau.';
  }

  @override
  String get authKeyboardDone => 'OK';

  @override
  String get authPreviousField => 'Champ précédent';

  @override
  String get authNextField => 'Champ suivant';

  @override
  String get signUpPasscodeOfflineBody =>
      'Votre code secret n’est pas encore enregistré. Vérifiez le Wi-Fi ou les données mobiles, puis réessayez.';

  @override
  String labelValueA11y(String label, String value) {
    return '$label, $value';
  }

  @override
  String get retry => 'Réessayer';

  @override
  String get listLoadingMore => 'Chargement de la suite';

  @override
  String get listLoadMoreFailed => 'Impossible de charger la suite.';

  @override
  String get discardPrompt => 'Vous avez des modifications non enregistrées.';

  @override
  String get discardChanges => 'Abandonner les modifications';

  @override
  String get keepEditing => 'Continuer à modifier';

  @override
  String get tabBarA11y => 'Navigation principale';

  @override
  String get titleNewPurchase => 'Nouvel achat';

  @override
  String get titlePaymentMade => 'Paiement effectué';

  @override
  String get titleClientLoans => 'Crédits clients';

  @override
  String get homeGreetingMorning => 'Bonjour';

  @override
  String get homeGreetingAfternoon => 'Bon après-midi';

  @override
  String get homeGreetingEvening => 'Bonsoir';

  @override
  String homeGreetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String homeSwitchBusinessA11y(String business) {
    return '$business. Changer d’établissement';
  }

  @override
  String homeOutOfStockButtonA11y(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rupture de stock, $count produits',
      one: 'Rupture de stock, 1 produit',
    );
    return '$_temp0';
  }

  @override
  String get homeQuickActionsA11y => 'Actions rapides';

  @override
  String get homeQuickOpenTabsFirst => 'Notes';

  @override
  String get homeQuickOpenTabsSecond => 'ouvertes';

  @override
  String get homeQuickNewPurchaseFirst => 'Nouvel';

  @override
  String get homeQuickNewPurchaseSecond => 'achat';

  @override
  String get homeQuickPaymentMadeFirst => 'Paiement';

  @override
  String get homeQuickPaymentMadeSecond => 'effectué';

  @override
  String get homeQuickClientLoansFirst => 'Crédits';

  @override
  String get homeQuickClientLoansSecond => 'clients';

  @override
  String get homeQuickOpenTabsA11y => 'Notes ouvertes';

  @override
  String homeQuickOpenTabsCountA11y(int count) {
    return 'Notes ouvertes, $count';
  }

  @override
  String get homeQuickNewPurchaseA11y => 'Nouvel achat';

  @override
  String get homeQuickPaymentMadeA11y => 'Enregistrer un paiement effectué';

  @override
  String get homeQuickClientLoansA11y => 'Crédits clients';

  @override
  String get homeSalesTitleToday => 'Ventes du jour';

  @override
  String get homeSalesTitleYesterday => 'Ventes d’hier';

  @override
  String get homeSalesTitle => 'Ventes';

  @override
  String get homeTotalSales => 'Total des ventes';

  @override
  String get homePaid => 'Payé';

  @override
  String get homeCredits => 'Crédits';

  @override
  String get homeCreditPayments => 'Remboursements';

  @override
  String homeFigureA11y(String label, String amount) {
    return '$label, $amount. Afficher le détail';
  }

  @override
  String get homePaymentMethods => 'Modes de paiement';

  @override
  String homeShareOfPaid(String share) {
    return '$share du payé';
  }

  @override
  String homePaymentMethodsListA11y(String items) {
    return 'Par mode de paiement : $items';
  }

  @override
  String homePaymentMethodRowA11y(String name, String amount, String share) {
    return '$name, $amount, $share du payé. Afficher les catégories';
  }

  @override
  String get homeNoPayments => 'Aucun paiement reçu sur cette période';

  @override
  String get homeServers => 'Serveurs';

  @override
  String homeServerCredits(String amount) {
    return 'Crédits $amount';
  }

  @override
  String homeServerSales(String amount) {
    return 'Ventes $amount';
  }

  @override
  String get homeNoSalesRecorded =>
      'Aucune vente enregistrée sur cette période';

  @override
  String homeMinusA11y(String amount) {
    return 'moins $amount';
  }

  @override
  String homePlusA11y(String amount) {
    return 'plus $amount';
  }

  @override
  String get homeNoneA11y => 'aucun';

  @override
  String get homeLoadingA11y => 'Chargement des chiffres';

  @override
  String get homeEmptyTitleToday => 'Pas encore de ventes aujourd’hui';

  @override
  String get homeEmptyTitlePeriod => 'Aucune vente sur cette période';

  @override
  String get homeEmptyBody =>
      'Les ventes s’affichent ici dès que vos serveurs les enregistrent sur le POS : totaux, modes de paiement et recette de chaque serveur.';

  @override
  String get homeAddProducts => 'Ajoutez vos produits';

  @override
  String get homeOfflineBody =>
      'Umo a besoin d’une connexion pour afficher vos chiffres. Les anciens chiffres ne sont pas gardés sur ce téléphone, pour ne jamais agir sur des chiffres dépassés.';

  @override
  String get homeErrorTitle => 'Impossible de charger vos chiffres';

  @override
  String get homeErrorBody =>
      'Le serveur n’a pas répondu. Vos ventes sont en sécurité sur le POS ; rien n’a été perdu.';

  @override
  String get homeRefreshFailedLead => 'Impossible d’actualiser vos chiffres.';

  @override
  String get homeRefreshOfflineLead => 'Pas de connexion Internet.';

  @override
  String get homeRefreshStaleBody =>
      'Les chiffres ci-dessous ne sont peut-être pas à jour.';

  @override
  String get homeCreditsServerTag => 'Serveur';

  @override
  String get homeCreditsClientTag => 'Client';

  @override
  String get homeAllClientLoans => 'Tous les crédits clients';

  @override
  String homeCreditLine(String server, String note) {
    return '$server · $note';
  }

  @override
  String get homeNoCredits => 'Aucun crédit sur cette période';

  @override
  String get homeOutOfStockTitle => 'Rupture de stock';

  @override
  String homeOutOfStockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits sont en rupture.',
      one: '1 produit est en rupture.',
    );
    return '$_temp0';
  }

  @override
  String get homePurchase => 'Acheter';

  @override
  String homePurchaseA11y(String product) {
    return 'Acheter $product';
  }

  @override
  String get homeOutOfStockEmpty => 'Aucun produit en rupture de stock.';

  @override
  String get homeOutOfStockLoadFailed =>
      'Impossible de charger les produits en rupture';

  @override
  String get periodSheetTitle => 'Période';

  @override
  String get periodQuickA11y => 'Périodes rapides';

  @override
  String get periodCustomRange => 'Période personnalisée';

  @override
  String get periodPickADate => 'Choisir une date';

  @override
  String get periodFrom => 'Du';

  @override
  String get periodTo => 'Au';

  @override
  String get periodDate => 'Date';

  @override
  String get periodYear => 'Année';

  @override
  String get periodMonth => 'Mois';

  @override
  String get periodDay => 'Jour';

  @override
  String get periodAnyYear => 'Toutes les années';

  @override
  String get periodAnyDay => 'Toutes les dates';

  @override
  String get periodFromDateA11y => 'Date de début';

  @override
  String get periodToDateA11y => 'Date de fin';

  @override
  String periodUnavailableA11y(String value) {
    return '$value, indisponible';
  }

  @override
  String periodLabel(String name, String span) {
    return '$name · $span';
  }

  @override
  String periodRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String periodButtonA11y(String name, String span) {
    return 'Période : $name, $span. Changer de période';
  }

  @override
  String periodButtonCustomA11y(String span) {
    return 'Période : $span. Changer de période';
  }

  @override
  String periodShowRange(String span, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return 'Afficher $span · $_temp0';
  }

  @override
  String periodUseDate(String date) {
    return 'Utiliser le $date';
  }

  @override
  String get periodApplyFilters => 'Appliquer les filtres';

  @override
  String get periodToday => 'Aujourd’hui';

  @override
  String get periodYesterday => 'Hier';

  @override
  String get periodLast7Days => '7 derniers jours';

  @override
  String get periodLast30Days => '30 derniers jours';

  @override
  String get periodThisWeek => 'Cette semaine';

  @override
  String get periodThisMonth => 'Ce mois-ci';

  @override
  String get periodLastMonth => 'Mois dernier';

  @override
  String get periodThisYear => 'Cette année';

  @override
  String get periodLastYear => 'L’année dernière';

  @override
  String get periodAllTime => 'Toute la période';

  @override
  String get periodAll => 'Tout';

  @override
  String dateWeekdayShort(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'Lun',
      'tue': 'Mar',
      'wed': 'Mer',
      'thu': 'Jeu',
      'fri': 'Ven',
      'sat': 'Sam',
      'sun': 'Dim',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dateWeekdayLong(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'Lundi',
      'tue': 'Mardi',
      'wed': 'Mercredi',
      'thu': 'Jeudi',
      'fri': 'Vendredi',
      'sat': 'Samedi',
      'sun': 'Dimanche',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dateMonthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'jan': 'janv.',
      'feb': 'févr.',
      'mar': 'mars',
      'apr': 'avr.',
      'may': 'mai',
      'jun': 'juin',
      'jul': 'juil.',
      'aug': 'août',
      'sep': 'sept.',
      'oct': 'oct.',
      'nov': 'nov.',
      'dec': 'déc.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dateMonthLong(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'jan': 'Janvier',
      'feb': 'Février',
      'mar': 'Mars',
      'apr': 'Avril',
      'may': 'Mai',
      'jun': 'Juin',
      'jul': 'Juillet',
      'aug': 'Août',
      'sep': 'Septembre',
      'oct': 'Octobre',
      'nov': 'Novembre',
      'dec': 'Décembre',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dateDayLabel(String weekday, String date) {
    return '$weekday $date';
  }

  @override
  String dateDayMonthYear(String day, String month, String year) {
    return '$day $month $year';
  }

  @override
  String get settingsBackToHome => 'Retour à l’accueil';

  @override
  String get settingsBusiness => 'Établissement';

  @override
  String settingsActiveBusinesses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Actif · $count établissements',
      one: 'Actif · 1 établissement',
    );
    return '$_temp0';
  }

  @override
  String get settingsSwitch => 'Changer';

  @override
  String get settingsYourBusiness => 'Votre établissement';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsAppVersion => 'Version de l’app';

  @override
  String get settingsSecurity => 'Sécurité';

  @override
  String get settingsChangePassword => 'Changer le mot de passe';

  @override
  String get settingsChangePasscode => 'Changer le code secret';

  @override
  String get settingsLockNow => 'Verrouiller';

  @override
  String settingsRoleLine(String role, String phone) {
    return '$role · $phone';
  }

  @override
  String get signOutTitle => 'Se déconnecter ?';

  @override
  String get signOutBody =>
      'Il vous faudra votre numéro de téléphone et votre mot de passe pour vous reconnecter sur ce téléphone.';

  @override
  String get roleBusinessOwner => 'Propriétaire';

  @override
  String get roleManager => 'Gérant';

  @override
  String get roleCashier => 'Caissier';

  @override
  String get roleSuperAdministrator => 'Super administrateur';

  @override
  String get roleSupportStaff => 'Équipe d’assistance';

  @override
  String get switchBusinessTitle => 'Changer d’établissement';

  @override
  String get switchBusinessListA11y => 'Établissements';

  @override
  String switchBusinessToast(String name) {
    return 'Affichage de $name';
  }

  @override
  String switchBusinessFailed(String name) {
    return 'Impossible de passer à $name. Réessayez.';
  }

  @override
  String switchBusinessOffline(String name) {
    return 'Pas de connexion Internet. Toujours sur $name.';
  }

  @override
  String switchBusinessUnavailable(String name) {
    return '$name ne vous est plus accessible.';
  }

  @override
  String get switchBusinessLoadFailed =>
      'Impossible de charger vos établissements';

  @override
  String languageToast(String language) {
    return 'Umo s’affiche maintenant en $language';
  }

  @override
  String get changePasswordBackA11y => 'Retour aux paramètres';

  @override
  String get changePasswordSubtitle =>
      'Saisissez votre mot de passe actuel, puis choisissez-en un nouveau.';

  @override
  String get changePasswordCurrentLabel => 'Mot de passe actuel';

  @override
  String get changePasswordWrongCurrent =>
      'Ce n’est pas votre mot de passe actuel. Vérifiez-le et réessayez.';

  @override
  String get changePasswordSave => 'Enregistrer le nouveau mot de passe';

  @override
  String get changePasswordSaving => 'Enregistrement';

  @override
  String get changePasswordDone => 'Terminé';

  @override
  String get changePasswordToast =>
      'Mot de passe modifié. Utilisez-le à votre prochaine connexion.';

  @override
  String get changePasswordOffline =>
      'Votre nouveau mot de passe n’est pas encore enregistré. Vérifiez le Wi-Fi ou les données mobiles, puis réessayez.';

  @override
  String get changePasscodeCurrentTitle => 'Saisissez votre code secret';

  @override
  String get changePasscodeCurrentSubtitle =>
      'Les 4 chiffres que vous utilisez aujourd’hui, sur cette app et sur le POS.';

  @override
  String get changePasscodeNewTitle => 'Choisissez un nouveau code secret';

  @override
  String get changePasscodeNewSubtitle =>
      'Il change aussi sur le POS, pour vous seulement.';

  @override
  String get changePasscodeToast =>
      'Code secret modifié. Utilisez-le aussi sur le POS.';

  @override
  String get changePasscodeWrongCurrent =>
      'Ce n’est pas votre code secret actuel. Saisissez-le à nouveau.';

  @override
  String get changePasscodeSameAsOld =>
      'Choisissez un code différent de celui que vous utilisez.';

  @override
  String get changePasscodeFailed =>
      'Impossible de changer votre code secret. Réessayez.';

  @override
  String get changePasscodeOffline =>
      'Pas de connexion Internet. Votre code n’est pas encore enregistré.';

  @override
  String get passcodeConfirmA11y => 'Confirmer avec votre code secret';

  @override
  String get passcodeWrong => 'Code secret incorrect. Veuillez réessayer.';

  @override
  String get homeServerSalesLine => 'Ventes';

  @override
  String get homeOutOfStockLoadingA11y =>
      'Chargement des produits en rupture de stock';

  @override
  String get switchBusinessNoConnectionBody =>
      'Umo a besoin d’une connexion pour charger vos établissements. Vérifiez le Wi-Fi ou les données mobiles.';

  @override
  String get switchBusinessLoadingA11y => 'Chargement de vos établissements';

  @override
  String authPasswordRuleNotMet(String rule) {
    return '$rule, pas encore';
  }

  @override
  String get changePasswordFailedLead =>
      'Impossible de changer votre mot de passe.';

  @override
  String get changePasswordFailedBody => 'Rien n’a été modifié. Réessayez.';

  @override
  String get homeOutOfStockRefreshFailedLead =>
      'Impossible d’actualiser les produits en rupture.';

  @override
  String get homeOutOfStockStaleBody =>
      'Cette liste n’est peut-être pas à jour.';

  @override
  String get ordersTitle => 'Commandes';

  @override
  String get ordersBackToInventory => 'Retour à l’inventaire';

  @override
  String ordersOpenCount(int count) {
    return '$count ouvertes';
  }

  @override
  String get ordersTabOpen => 'Ouvertes';

  @override
  String get ordersTabPaid => 'Payées';

  @override
  String get ordersTabClosed => 'Clôturées';

  @override
  String textTabA11y(String label, int index, int count) {
    return '$label, onglet, $index sur $count';
  }

  @override
  String get ordersExportOpenTitle => 'Exporter les notes ouvertes';

  @override
  String get ordersExportPaidTitle => 'Exporter les additions';

  @override
  String get ordersExportClosedTitle => 'Exporter les ventes';

  @override
  String get ordersSearchTabs => 'Rechercher une note, un numéro ou un serveur';

  @override
  String get ordersSearchSales => 'Rechercher un numéro de vente ou un client';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get filterButtonA11y => 'Filtrer';

  @override
  String filterButtonCountA11y(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtrer, $count appliqués',
      one: 'Filtrer, $count appliqué',
    );
    return '$_temp0';
  }

  @override
  String removeFilterA11y(String filter) {
    return 'Retirer le filtre $filter';
  }

  @override
  String get clearAll => 'Tout effacer';

  @override
  String ordersChipServer(String name) {
    return 'Serveur : $name';
  }

  @override
  String ordersChipPaymentMode(String mode) {
    return 'Mode de paiement : $mode';
  }

  @override
  String get ordersChipSoldOnCreditYes => 'Vendu à crédit : Oui';

  @override
  String get ordersChipSoldOnCreditNo => 'Vendu à crédit : Non';

  @override
  String ordersChipProduct(String name) {
    return 'Produit : $name';
  }

  @override
  String get ordersEarlierDay => 'Jour précédent';

  @override
  String ordersEarlierDayOn(String date) {
    return 'Jour précédent · $date';
  }

  @override
  String ordersEarlierDayA11y(String date) {
    return 'jour précédent $date';
  }

  @override
  String ordersTabNo(String no) {
    return 'N° $no';
  }

  @override
  String ordersItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '$count article',
    );
    return '$_temp0';
  }

  @override
  String get ordersCredit => 'Crédit';

  @override
  String get ordersPlusLoanPayment => '+ Remboursement de crédit';

  @override
  String get ordersPlusLoanPaymentA11y => 'plus remboursement de crédit';

  @override
  String get ordersDeclared => 'Déclarée';

  @override
  String get ordersNotDeclared => 'Non déclarée';

  @override
  String ordersNoResults(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get ordersSearchHintTabs =>
      'Les notes se trouvent par nom, numéro ou serveur.';

  @override
  String get ordersSearchHintSales =>
      'Les ventes clôturées se trouvent par numéro de vente, client ou mode de paiement.';

  @override
  String get ordersEmptyOpenTitle => 'Aucune note ouverte';

  @override
  String get ordersEmptyOpenBody =>
      'Toutes les notes sont payées ou clôturées.';

  @override
  String get ordersEmptyPaidTitle => 'Aucune addition en attente';

  @override
  String get ordersEmptyPaidBody =>
      'Les additions payées s’affichent ici jusqu’à leur clôture.';

  @override
  String get ordersEmptyClosedTitle => 'Pas encore de ventes';

  @override
  String get ordersTryLast7Days => 'Essayer les 7 derniers jours';

  @override
  String get ordersEmptyFilteredTitle =>
      'Aucune vente ne correspond à ces filtres';

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get ordersLoadingA11y => 'Chargement des commandes';

  @override
  String get ordersOfflineBody =>
      'Les commandes ont besoin d’une connexion. Rien n’est gardé sur ce téléphone : vous n’agissez jamais sur d’anciens chiffres.';

  @override
  String get ordersErrorTitle => 'Impossible de charger les commandes';

  @override
  String get listRefreshOfflineLead => 'Pas de connexion Internet.';

  @override
  String get listRefreshFailedLead => 'Impossible de charger.';

  @override
  String get listRefreshStaleBody => 'Cette liste n’est peut-être pas à jour.';

  @override
  String get ordersFilterTitle => 'Filtrer les ventes';

  @override
  String get ordersFilterCategory => 'Catégorie';

  @override
  String get ordersFilterServer => 'Serveur';

  @override
  String get ordersFilterPaymentMode => 'Mode de paiement';

  @override
  String get ordersFilterSoldOnCredit => 'Vendu à crédit';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get ordersFilterCreditStatus => 'Statut du paiement du crédit';

  @override
  String get ordersFilterProduct => 'Produit';

  @override
  String get ordersFilterAnyProduct => 'Tous les produits';

  @override
  String ordersFilterShowSales(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count ventes',
      one: 'Afficher $count vente',
    );
    return '$_temp0';
  }

  @override
  String get ordersFilterShowSalesNoCount => 'Afficher les ventes';

  @override
  String get ordersFilterNoMatch => 'Aucune vente ne correspond';

  @override
  String get filterOptionsLoadFailed => 'Impossible de charger ces options.';

  @override
  String get ordersProductSearch => 'Rechercher des produits';

  @override
  String ordersProductNoMatch(String query) {
    return 'Aucun produit ne correspond à « $query »';
  }

  @override
  String get ordersProductsLoadingA11y => 'Chargement des produits';

  @override
  String ordersOpenTabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes ouvertes',
      one: '$count note ouverte',
    );
    return '$_temp0';
  }

  @override
  String ordersBillCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count additions',
      one: '$count addition',
    );
    return '$_temp0';
  }

  @override
  String ordersSaleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ventes',
      one: '$count vente',
    );
    return '$_temp0';
  }

  @override
  String ordersExportSubtitle(String period, String count) {
    return '$period · $count';
  }

  @override
  String get exportFormatA11y => 'Format';

  @override
  String get exportPdf => 'PDF';

  @override
  String get exportExcel => 'Excel';

  @override
  String get exportCsv => 'CSV';

  @override
  String get exportAsPdf => 'Exporter en PDF';

  @override
  String get exportAsExcel => 'Exporter en Excel';

  @override
  String get exportAsCsv => 'Exporter en CSV';

  @override
  String get exportPreparing => 'Préparation';

  @override
  String get exportFailedLead => 'Impossible de préparer l’export.';

  @override
  String get exportFailedBody => 'Rien n’a été partagé.';

  @override
  String get ordersExportFileOpen => 'Commandes ouvertes';

  @override
  String get ordersExportFilePaid => 'Commandes payées';

  @override
  String get ordersExportFileClosed => 'Commandes clôturées';

  @override
  String get exportColNo => 'N°';

  @override
  String get exportColDate => 'Date';

  @override
  String get exportColTab => 'Note';

  @override
  String get exportColItems => 'Articles';

  @override
  String get exportColTotalAmount => 'Montant total';

  @override
  String get exportColServer => 'Serveur';

  @override
  String get exportColPaymentMode => 'Mode de paiement';

  @override
  String get exportColItemsSold => 'Articles vendus';

  @override
  String get exportColAmountHandedOver => 'Montant remis';

  @override
  String get exportColDeclared => 'Déclarée';

  @override
  String get ordersPaymentMode => 'Mode de paiement';

  @override
  String get ordersPaidBy => 'Payé par';

  @override
  String get ordersLoanRegisteredTo => 'Crédit enregistré au nom de';

  @override
  String ordersItemsCount(int count) {
    return 'Articles ($count)';
  }

  @override
  String get ordersDiscount => 'Remise';

  @override
  String get ordersBill => 'Addition';

  @override
  String get ordersPayment => 'Paiement';

  @override
  String get ordersTip => 'Pourboire';

  @override
  String ordersLoanPaymentLine(String client) {
    return 'Remboursement de crédit · $client';
  }

  @override
  String ordersLoanPaymentFor(String sale) {
    return 'pour $sale';
  }

  @override
  String get ordersOnCredit => 'À crédit';

  @override
  String get ordersPaidWith => 'Payé avec';

  @override
  String ordersPaidByName(String name) {
    return 'Payé par $name';
  }

  @override
  String ordersTipAmount(String amount) {
    return 'Pourboire $amount';
  }

  @override
  String get ordersHandedOver => 'Remis';

  @override
  String get ordersComment => 'Commentaire';

  @override
  String get ordersToday => 'Aujourd’hui';

  @override
  String amountPlusA11y(String amount) {
    return 'plus $amount';
  }

  @override
  String amountMinusA11y(String amount) {
    return 'moins $amount';
  }

  @override
  String saleTitle(String no) {
    return 'Vente $no';
  }

  @override
  String get saleBackToOrders => 'Retour aux commandes';

  @override
  String get saleTotal => 'Total';

  @override
  String saleStillToPay(String amount) {
    return '$amount restent à payer';
  }

  @override
  String get saleDetails => 'Détails';

  @override
  String get saleTab => 'Note';

  @override
  String get saleServer => 'Serveur';

  @override
  String saleReceivedBy(String name) {
    return 'Reçu par $name';
  }

  @override
  String saleItemsUnits(int lines, int units) {
    String _temp0 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units unités',
      one: '$units unité',
    );
    return 'Articles ($lines) · $_temp0';
  }

  @override
  String get saleReturned => 'Retourné';

  @override
  String saleNReturned(String quantity) {
    return 'Retourné : $quantity';
  }

  @override
  String get salePartiallyReturned => 'Partiellement retourné';

  @override
  String get salePaid => 'Payée';

  @override
  String get salePartiallyPaid => 'Partiellement payée';

  @override
  String get saleUnpaid => 'Impayée';

  @override
  String get saleReceipt => 'Reçu';

  @override
  String get saleNotFound => 'Cette vente n’est plus disponible';

  @override
  String get saleLoadingA11y => 'Chargement de la vente';

  @override
  String get receiptTitle => 'Reçu';

  @override
  String get receiptShare => 'Partager';

  @override
  String get receiptPrint => 'Imprimer';

  @override
  String get receiptNone => 'Cette vente n’a pas encore de reçu.';

  @override
  String receiptA11y(String no, String amount) {
    return 'Reçu de la vente $no, $amount';
  }

  @override
  String get receiptLoadingA11y => 'Chargement du reçu';

  @override
  String get receiptLoadFailed => 'Impossible de charger le reçu.';

  @override
  String get clientsTitle => 'Clients';

  @override
  String get clientsBackToOrders => 'Retour aux commandes';

  @override
  String get clientsNew => 'Nouveau client';

  @override
  String get clientsSearchPlaceholder =>
      'Rechercher nom, téléphone, e-mail ou NIF';

  @override
  String clientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients',
      one: '$count client',
    );
    return '$_temp0';
  }

  @override
  String clientsNoMatch(String query) {
    return 'Aucun client ne correspond à « $query »';
  }

  @override
  String get clientsClearSearch => 'Effacer la recherche';

  @override
  String clientsRowLabel(String name, String last4) {
    return '$name, téléphone se terminant par $last4';
  }

  @override
  String get clientsLoading => 'Chargement des clients';

  @override
  String get clientsOfflineBody =>
      'Les clients ont besoin d’une connexion. Rien n’est gardé sur ce téléphone.';

  @override
  String get clientsEmptyTitle => 'Pas encore de clients';

  @override
  String get clientPhone => 'Téléphone';

  @override
  String get clientTin => 'NIF';

  @override
  String get clientEmail => 'E-mail';

  @override
  String get clientAddress => 'Adresse';

  @override
  String get clientNotAdded => 'Non renseigné';

  @override
  String get clientEdit => 'Modifier le client';

  @override
  String get clientDelete => 'Supprimer le client';

  @override
  String get clientFormNewTitle => 'Nouveau client';

  @override
  String get clientFormEditTitle => 'Modifier le client';

  @override
  String get clientFormAdd => 'Ajouter le client';

  @override
  String get clientFormSave => 'Enregistrer les modifications';

  @override
  String get clientFieldName => 'Nom';

  @override
  String get clientFieldPhone => 'Numéro de téléphone';

  @override
  String get clientFieldTin => 'NIF (facultatif)';

  @override
  String get clientFieldEmail => 'E-mail (facultatif)';

  @override
  String get clientFieldAddress => 'Adresse (facultatif)';

  @override
  String get clientPhNamePlaceholder => 'Aline Uwase';

  @override
  String get clientPhPhonePlaceholder => '0788 123 456';

  @override
  String get clientPhTinPlaceholder => '108 442 917';

  @override
  String get clientPhEmailPlaceholder => 'nom@exemple.com';

  @override
  String get clientPhAddressPlaceholder => 'Kimihurura, Kigali';

  @override
  String get clientErrName => 'Saisissez le nom du client.';

  @override
  String get clientErrPhoneEmpty =>
      'Saisissez un numéro de téléphone, par exemple 0788 123 456.';

  @override
  String get clientErrPhoneDigits =>
      'Utilisez uniquement des chiffres, par exemple 0788 123 456.';

  @override
  String get clientErrPhoneShort =>
      'Saisissez les 10 chiffres, par exemple 0788 123 456.';

  @override
  String clientErrPhoneTaken(String phone) {
    return 'Un client avec le $phone existe déjà.';
  }

  @override
  String get clientErrEmail =>
      'Vérifiez l’e-mail, par exemple nom@exemple.com.';

  @override
  String clientAddedToast(String name) {
    return '$name a été ajouté à vos clients.';
  }

  @override
  String clientSavedToast(String name) {
    return 'Modifications de $name enregistrées.';
  }

  @override
  String clientDeletedToast(String name) {
    return '$name supprimé.';
  }

  @override
  String clientDeleteTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get clientDeleteBody =>
      'Ses ventes passées gardent son nom. Saisissez votre code secret pour supprimer.';

  @override
  String get clientDeleting => 'Suppression';

  @override
  String get clientDeleteOffline =>
      'Pas de connexion Internet. Le client n’est pas supprimé.';

  @override
  String get clientGone => 'Ce client a été supprimé sur un autre appareil.';

  @override
  String listNoResults(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get listPickerEmpty => 'Rien à choisir pour l’instant.';

  @override
  String get listLoadingA11y => 'Chargement';

  @override
  String get ordersLoanPayment => 'Remboursement de crédit';

  @override
  String get receiptShareFailed => 'Impossible d’ouvrir le partage. Réessayez.';

  @override
  String get receiptPrintFailed =>
      'Impossible d’ouvrir l’impression. Réessayez.';

  @override
  String get saleRefreshStaleBody => 'Cette vente n’est peut-être pas à jour.';

  @override
  String backTo(String name) {
    return 'Retour à $name';
  }

  @override
  String get moreActionsA11y => 'Plus d’actions';

  @override
  String get edit => 'Modifier';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get saving => 'Enregistrement…';

  @override
  String get deleting => 'Suppression';

  @override
  String get deletingEllipsis => 'Suppression…';

  @override
  String get done => 'Terminé';

  @override
  String get valueNone => 'Aucun';

  @override
  String get total => 'Total';

  @override
  String get filterAny => 'Tous';

  @override
  String get optionalTag => 'facultatif';

  @override
  String deleteNameTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String deletedNameToast(String name) {
    return '$name supprimé.';
  }

  @override
  String removeNameA11y(String name) {
    return 'Retirer $name';
  }

  @override
  String fewerNameA11y(String name) {
    return '$name : un de moins';
  }

  @override
  String moreNameA11y(String name) {
    return '$name : un de plus';
  }

  @override
  String get stepperFewer => 'Un de moins';

  @override
  String get stepperMore => 'Un de plus';

  @override
  String get tryAnotherName => 'Essayez un autre nom.';

  @override
  String get addProduct => 'Ajouter un produit';

  @override
  String get searchNameOrCode => 'Rechercher un nom ou un code';

  @override
  String get atLeastOneItem => 'Au moins un article est requis.';

  @override
  String get formUnknownOutcome =>
      'Impossible de confirmer l’enregistrement. Vérifiez la liste avant de réessayer.';

  @override
  String get formCouldntSave =>
      'Enregistrement impossible. Vérifiez les saisies et réessayez.';

  @override
  String formNothingSaved(String message) {
    return '$message Rien n’a été enregistré.';
  }

  @override
  String get formOfflineNotSaved =>
      'Pas de connexion internet. Rien n’a été enregistré.';

  @override
  String get activityTitle => 'Activité';

  @override
  String stockComesBackOut(String items) {
    return 'Son stock ressort : $items. Saisissez votre code secret.';
  }

  @override
  String itemsMore(int count) {
    return '+$count de plus';
  }

  @override
  String itemsLine(String quantity, String name) {
    return '$quantity × $name';
  }

  @override
  String get fileTooBig => 'Le fichier doit faire moins de 2 Mo.';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get noneSelected => 'aucun choix';

  @override
  String fieldA11y(String label, String value) {
    return '$label, $value. Modifier';
  }

  @override
  String pageOf(int page, int count) {
    return 'Page $page sur $count';
  }

  @override
  String get invNewProductFirst => 'Nouveau';

  @override
  String get invNewProductSecond => 'produit';

  @override
  String get invNewProductA11y => 'Nouveau produit';

  @override
  String get invNewAdjustmentFirst => 'Nouvel';

  @override
  String get invNewAdjustmentSecond => 'ajustement';

  @override
  String get invNewAdjustmentA11y => 'Nouvel ajustement de stock';

  @override
  String get invRecordDamageFirst => 'Enregistrer';

  @override
  String get invRecordDamageSecond => 'un dégât';

  @override
  String get invRecordDamageA11y => 'Enregistrer un dégât';

  @override
  String get invNoAccessTitle => 'Pas d’accès à l’inventaire';

  @override
  String get invNoAccessBody =>
      'Demandez au propriétaire de l’entreprise de donner à votre rôle l’accès à l’inventaire.';

  @override
  String get productsTitle => 'Produits';

  @override
  String get productsSetupTitle => 'Réglages des produits';

  @override
  String get productsSetupCategoriesHint =>
      'Où les produits apparaissent sur la caisse';

  @override
  String get productsSetupPortionsHint =>
      'Doses et parts vendues d’une bouteille';

  @override
  String get productsChipAll => 'Tous';

  @override
  String get productsChipLow => 'Stock bas';

  @override
  String get productsChipOut => 'Rupture de stock';

  @override
  String get productsChipNotForSale => 'Pas en vente';

  @override
  String get productsChipNoOpening => 'Sans stock initial';

  @override
  String productsChipCountA11y(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '$count produit',
    );
    return '$label, $_temp0';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '$count produit',
    );
    return '$_temp0';
  }

  @override
  String get productsForSale => 'En vente';

  @override
  String get productsFilterTitle => 'Filtrer les produits';

  @override
  String get productsFilterCategory => 'Catégorie';

  @override
  String get productsFilterForSale => 'Disponible à la vente';

  @override
  String productsFilterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count produits',
      one: 'Afficher $count produit',
    );
    return '$_temp0';
  }

  @override
  String get productsFilterShowNoCount => 'Afficher les produits';

  @override
  String get productsFilterNoMatch => 'Aucun produit ne correspond';

  @override
  String get productsEmptyTitle => 'Pas encore de produits';

  @override
  String get productsEmptyBody =>
      'Ajoutez ce que vous vendez. Les articles en stock sont comptés ; les plats et cafés préparés à la commande ne le sont pas.';

  @override
  String get productsAddProduct => 'Ajouter un produit';

  @override
  String productsNoMatchTitle(String query) {
    return 'Rien ne correspond à « $query »';
  }

  @override
  String get productsSearchHint =>
      'La recherche porte sur les noms et codes des produits.';

  @override
  String get productsViewEmptyTitle => 'Aucun produit ici';

  @override
  String get productsViewEmptyBody =>
      'Rien ne correspond à cette vue et à vos filtres.';

  @override
  String get productsNothingInView => 'Rien dans cette vue';

  @override
  String get productsShowAll => 'Afficher tous les produits';

  @override
  String get productsOfflineBody =>
      'Les produits ont besoin d’une connexion : le stock n’est jamais affiché depuis une ancienne copie.';

  @override
  String get productsErrorTitle => 'Impossible de charger les produits';

  @override
  String get productsLoadingA11y => 'Chargement des produits';

  @override
  String productPriceFrom(String price) {
    return 'À partir de $price';
  }

  @override
  String productPromotionOn(String category) {
    return 'Promotion · dans $category';
  }

  @override
  String get productNoOpeningYet => 'Pas encore de stock initial';

  @override
  String get productKindStock => 'Article en stock';

  @override
  String get productKindMadeToOrder => 'Préparé à la commande';

  @override
  String get productKindPromotion => 'Promotion';

  @override
  String get productPricingFixed => 'Prix fixe';

  @override
  String get productPricingVariable => 'Prix variables';

  @override
  String get productPricingPortion => 'Prix par dose';

  @override
  String get productInStock => 'En stock';

  @override
  String get productInStockByVariant => 'En stock, par variante';

  @override
  String productOpenBottleHint(String grams) {
    return 'La bouteille ouverte devrait peser $grams g sur la balance.';
  }

  @override
  String get productCanStillSell => 'Peut encore être vendu en';

  @override
  String get productSetOpeningFirst =>
      'Définissez son stock initial avant de pouvoir l’acheter ou le compter.';

  @override
  String get productMadeToOrderNote =>
      'Préparé à la commande : il n’est pas compté en stock.';

  @override
  String get productPrice => 'Prix';

  @override
  String get productPortionsAndPrices => 'Doses et prix';

  @override
  String get productVariantsAndPrices => 'Variantes et prix';

  @override
  String get productUnitPrice => 'Prix unitaire';

  @override
  String get productUnitCost => 'Coût unitaire';

  @override
  String productUnitCostHint(String unit) {
    return 'Par $unit, selon les achats';
  }

  @override
  String get productBottleCostHint => 'Par bouteille, selon les achats';

  @override
  String productVariantCostHint(String cost) {
    return 'Coût $cost';
  }

  @override
  String productPortionPerBottle(String count) {
    return '$count par bouteille';
  }

  @override
  String productPortionMlPerBottle(String ml, String count) {
    return '$ml ml · $count par bouteille';
  }

  @override
  String get productWholeBottle => 'la bouteille entière';

  @override
  String get productPromotionPrice => 'Prix de la promotion';

  @override
  String get productInThisPromotion => 'Dans cette promotion';

  @override
  String productItemInStock(String quantity) {
    return '$quantity en stock';
  }

  @override
  String productItemTimes(String quantity) {
    return '× $quantity';
  }

  @override
  String get productBottle => 'Bouteille';

  @override
  String get productBottleSize => 'Taille de la bouteille';

  @override
  String get productFullBottle => 'Bouteille pleine';

  @override
  String get productEmptyBottle => 'Bouteille vide';

  @override
  String get productEstimated => 'estimé';

  @override
  String get productDetails => 'Détails';

  @override
  String get productCategory => 'Catégorie';

  @override
  String get productShowsOnPosUnder => 'Apparaît sur la caisse dans';

  @override
  String get productCode => 'Code';

  @override
  String get productUnit => 'Unité';

  @override
  String get productDescription => 'Description';

  @override
  String get productSetOpening => 'Définir le stock initial';

  @override
  String get productBackToProducts => 'Retour aux produits';

  @override
  String get productMarkNotForSale => 'Retirer de la vente';

  @override
  String get productMakeForSale => 'Remettre en vente';

  @override
  String get productDelete => 'Supprimer le produit';

  @override
  String productStopSellingTitle(String name) {
    return 'Arrêter de vendre $name ?';
  }

  @override
  String get productStopSellingBody =>
      'Il disparaît aussitôt de la caisse. Son stock et son historique restent, et vous pouvez le revendre à tout moment.';

  @override
  String productSellAgainTitle(String name) {
    return 'Revendre $name ?';
  }

  @override
  String productSellAgainBody(String category) {
    return 'Il apparaît aussitôt sur la caisse dans $category.';
  }

  @override
  String get productSellAgainBodyPlain => 'Il apparaît aussitôt sur la caisse.';

  @override
  String productNoLongerForSaleToast(String name) {
    return '$name n’est plus en vente.';
  }

  @override
  String productOnPosAgainToast(String name) {
    return '$name est de nouveau sur la caisse.';
  }

  @override
  String productForSaleFailed(String name) {
    return 'Impossible de modifier $name. Rien n’a changé.';
  }

  @override
  String get productDeleteBody =>
      'Il quitte la caisse et votre liste de produits. Saisissez votre code secret pour supprimer.';

  @override
  String get productDeleteBodyPortions =>
      'Il quitte la caisse et votre liste de produits, avec toutes ses doses. Saisissez votre code secret pour supprimer.';

  @override
  String get productDeleteBodySizes =>
      'Il quitte la caisse et votre liste de produits, avec toutes ses tailles. Saisissez votre code secret pour supprimer.';

  @override
  String get productNotFound => 'Ce produit n’est plus disponible.';

  @override
  String get productLoadingA11y => 'Chargement du produit';

  @override
  String get productRefreshStaleBody =>
      'Ce produit n’est peut-être pas à jour.';

  @override
  String get productFormNewTitle => 'Nouveau produit';

  @override
  String get productFormEditTitle => 'Modifier le produit';

  @override
  String get pfCategory => 'Catégorie';

  @override
  String get pfChooseCategoryTitle => 'Choisissez une catégorie';

  @override
  String pfChangeCategoryA11y(String name) {
    return 'Changer de catégorie, actuellement $name';
  }

  @override
  String get pfCategoryStepStart =>
      'Commencez ici. Chaque produit prend le type de sa catégorie.';

  @override
  String pfCategoryStepKeep(String name) {
    return 'Choisissez-en une autre, ou gardez $name. Chaque produit prend le type de sa catégorie.';
  }

  @override
  String get pfTypeStockHint =>
      'Compté en stock : bouteilles, canettes, packs.';

  @override
  String get pfTypeServiceHint => 'Non compté : plats, café et autres.';

  @override
  String get pfTypePromotionHint =>
      'Plusieurs produits vendus ensemble à un seul prix.';

  @override
  String get pfManage => 'Gérer';

  @override
  String get pfPromotions => 'Promotions';

  @override
  String get pfPromotionsHint =>
      'Les promotions ont aussi leur propre onglet sur la caisse.';

  @override
  String get pfSameTypeOnly => 'Seulement les catégories du même type.';

  @override
  String get pfChooseCategory => 'Choisissez une catégorie.';

  @override
  String get pfTypeLocked =>
      'Le type ne peut plus changer une fois le produit enregistré.';

  @override
  String pfTypePricing(String type, String pricing) {
    return '$type · $pricing';
  }

  @override
  String get pfName => 'Nom';

  @override
  String get pfNamePlaceholder => 'Saisissez le nom';

  @override
  String get pfNameRequired => 'Donnez un nom au produit.';

  @override
  String get pfChooseShowsUnder => 'Choisissez où il apparaît sur la caisse.';

  @override
  String get pfPricing => 'Structure de prix';

  @override
  String get pfPricingRequired => 'Choisissez une structure de prix.';

  @override
  String pfTileA11y(String label, String hint) {
    return '$label. $hint';
  }

  @override
  String get pfFixedHint =>
      'Un seul prix pour l’article entier, comme une bière ou un soda vendu à la bouteille.';

  @override
  String get pfVariableHint =>
      'Même boisson, tailles ou packs différents, chacun à son prix : une bouteille, un pack de six, un casier.';

  @override
  String get pfPortionHint =>
      'Une bouteille vendue en petites doses, comme des verres de whisky. Le stock reste sur la bouteille et baisse à chaque service.';

  @override
  String get pfFixedHintService => 'Un seul prix pour ce produit.';

  @override
  String get pfVariableHintService =>
      'Différentes options, chacune à son prix, comme petit et grand.';

  @override
  String get pfPrice => 'Prix';

  @override
  String pfInRwfA11y(String label) {
    return '$label en RWF';
  }

  @override
  String get pfPriceAboveZero => 'Saisissez un prix supérieur à 0.';

  @override
  String get pfVariants => 'Variantes';

  @override
  String get pfVariantsHintStock =>
      'Chaque variante a son prix, son coût et son stock.';

  @override
  String get pfVariantsHintService => 'Chaque variante a son prix.';

  @override
  String get pfVariantName => 'Nom de la variante';

  @override
  String pfPriceOf(String name) {
    return 'Prix de $name';
  }

  @override
  String get pfPriceOfVariant => 'Prix de cette variante';

  @override
  String get pfRemoveVariant => 'Retirer cette variante';

  @override
  String get pfAddVariant => 'Ajouter une variante';

  @override
  String get pfAddOneVariant => 'Ajoutez au moins une variante.';

  @override
  String get pfVariantsIncomplete =>
      'Donnez à chaque variante un nom et un prix supérieur à 0.';

  @override
  String get pfBottleSizeOther => 'Autre';

  @override
  String get pfBottleSizeOtherLabel => 'Taille indiquée sur la bouteille (ml)';

  @override
  String get pfBottleSizePlaceholder => 'ex. 375';

  @override
  String get pfPortions => 'Doses';

  @override
  String get pfPortionName => 'Nom de la dose';

  @override
  String get pfPriceOfPortion => 'Prix de cette dose';

  @override
  String get pfRemovePortion => 'Retirer cette dose';

  @override
  String get pfFullBottleHint => '1 par bouteille · la bouteille entière';

  @override
  String pfPortionCountHint(String count) {
    return '$count par bouteille · selon vos tailles de dose';
  }

  @override
  String pfPortionCountMlHint(String count, String ml) {
    return '$count par bouteille · $ml ml, selon vos tailles de dose';
  }

  @override
  String get pfPickBottleSize =>
      'Choisissez la taille de la bouteille ci-dessus';

  @override
  String get pfBiggerThanBottle => 'Plus grand que cette bouteille';

  @override
  String get pfSetSizeFirst =>
      'Définissez d’abord sa taille dans Tailles des doses.';

  @override
  String get pfFewerPerBottle => 'Un de moins par bouteille';

  @override
  String get pfMorePerBottle => 'Un de plus par bouteille';

  @override
  String pfInOne(String name) {
    return 'dans un(e) $name';
  }

  @override
  String get pfBottleWord => 'bouteille';

  @override
  String get pfPortionsIncomplete =>
      'Donnez à chaque dose un nom et un prix supérieur à 0.';

  @override
  String get pfAddFromSizes => 'Ajouter depuis vos tailles de dose :';

  @override
  String get pfAddPortion => 'Ajouter une dose';

  @override
  String get pfBottleWeight => 'Poids de la bouteille';

  @override
  String get pfBottleWeightHint =>
      'Permet de compter une bouteille ouverte sur une balance.';

  @override
  String get pfFullWeight => 'Poids d’une bouteille pleine (g)';

  @override
  String get pfFullWeightPlaceholder => 'Pesez une bouteille scellée, ex. 1150';

  @override
  String get pfEmptyWeight => 'Poids d’une bouteille vide (g)';

  @override
  String pfEmptyWeightEstimated(String grams) {
    return 'Estimé $grams';
  }

  @override
  String get pfEmptyWeightPlaceholder => 'ex. 400';

  @override
  String get pfEmptyWeightHelp =>
      'Laissez le poids à vide en blanc : il est estimé d’après la taille de la bouteille.';

  @override
  String pfContent(String grams) {
    return 'Contenu d’une bouteille pleine : $grams g';
  }

  @override
  String pfContentEstimated(String grams) {
    return 'Contenu d’une bouteille pleine : $grams g (bouteille vide estimée)';
  }

  @override
  String pfContentPortion(String portion, String grams) {
    return '$portion ≈ $grams g';
  }

  @override
  String get pfAddFullWeight =>
      'Ajoutez aussi le poids d’une bouteille pleine.';

  @override
  String get pfEmptyHeavier =>
      'La bouteille vide doit peser moins que la bouteille pleine.';

  @override
  String get pfPromotionPriceMin => 'Saisissez un prix d’au moins 1 RWF.';

  @override
  String get pfPromotionItems => 'Articles de la promotion';

  @override
  String get pfPromotionItemsHint =>
      'Choisissez des produits de n’importe quelle catégorie.';

  @override
  String pfItemStockSub(String category, String quantity) {
    return '$category · stock : $quantity';
  }

  @override
  String pfItemMadeToOrderSub(String category) {
    return '$category · préparé à la commande';
  }

  @override
  String get pfAddOneProduct => 'Ajoutez au moins un produit.';

  @override
  String get pfAvailableForSale => 'Disponible à la vente';

  @override
  String get pfDescriptionOptional => 'Description · facultatif';

  @override
  String get pfDescriptionPlaceholder => 'Saisissez la description du produit';

  @override
  String get pfSave => 'Enregistrer le produit';

  @override
  String pfSavedToast(String name) {
    return '$name enregistré.';
  }

  @override
  String get pfLoadingA11y => 'Chargement du formulaire produit';

  @override
  String get pickerAddProductTitle => 'Ajouter un produit';

  @override
  String get pickerSearchProducts => 'Rechercher des produits';

  @override
  String get pickerNoProductsToAdd => 'Aucun produit à ajouter';

  @override
  String get pickerAdded => 'Ajouté';

  @override
  String get openingPromptTitle => 'Définir le stock initial de ce produit ?';

  @override
  String get openingPromptA11y => 'Définir son stock initial maintenant ?';

  @override
  String openingPromptBody(String name) {
    return '$name est enregistré. Tant qu’il n’a pas de stock initial, il ne peut être ni acheté ni compté.';
  }

  @override
  String get openingPromptLater => 'Plus tard';

  @override
  String openingPromptLaterToast(String name) {
    return '$name enregistré. Définissez son stock initial depuis Produits.';
  }

  @override
  String get openingPromptVariantsTitle =>
      'Définir le stock initial des nouvelles variantes ?';

  @override
  String get openingPromptVariantsBody =>
      'Vous avez ajouté des variantes. Tant qu’elles n’ont pas de stock initial, elles ne peuvent être ni achetées ni comptées.';

  @override
  String get openingTitle => 'Stock initial';

  @override
  String get openingSubtitle =>
      'Définissez la quantité initiale et le coût unitaire.';

  @override
  String get openingPortions => 'Doses';

  @override
  String get openingFullWeight => 'Poids de la bouteille pleine';

  @override
  String get openingEmptyWeight => 'Poids de la bouteille vide';

  @override
  String openingEstimatedGrams(String grams) {
    return '$grams g · Estimé';
  }

  @override
  String get openingVariants => 'Variantes';

  @override
  String openingMeta(String category, String pricing) {
    return '$category · Article en stock · $pricing';
  }

  @override
  String openingFullSealed(String unit) {
    return '$unit plein(e)s (scellé(e)s)';
  }

  @override
  String get openingFullSealedHint =>
      'Les bouteilles que personne n’a ouvertes.';

  @override
  String get openingFewerSealed => 'Une scellée de moins';

  @override
  String get openingMoreSealed => 'Une scellée de plus';

  @override
  String openingOpenUnit(String unit) {
    return '$unit ouvert(e)s';
  }

  @override
  String get openingOpenHint => 'Celles dont on a déjà servi.';

  @override
  String openingOpenN(int n) {
    return 'Ouverte $n';
  }

  @override
  String openingRemoveOpenN(int n) {
    return 'Retirer l’ouverte $n';
  }

  @override
  String openingHowToCount(int n) {
    return 'Comment compter l’ouverte $n';
  }

  @override
  String get weighIt => 'La peser';

  @override
  String get countPortionsLeft => 'Compter les doses restantes';

  @override
  String openingWeightLabel(int n) {
    return 'Ouverte $n : poids sur la balance (g)';
  }

  @override
  String get openingWeightPlaceholder => 'ex. 700';

  @override
  String openingCountedIn(int n) {
    return 'Ouverte $n : comptée en';
  }

  @override
  String get openingPortion => 'Dose';

  @override
  String get openingHowManyLeft => 'Combien il en reste';

  @override
  String get openingFewerLeft => 'Un de moins restant';

  @override
  String get openingMoreLeft => 'Un de plus restant';

  @override
  String get openingWeighWithCap =>
      'Pesez la bouteille ouverte avec son bouchon.';

  @override
  String bottlePercent(int percent, String grams) {
    return '$percent % d’une pleine · $grams g de contenu';
  }

  @override
  String bottleTooHeavy(String grams) {
    return 'Plus lourd qu’une pleine ($grams g). Vérifiez le nombre.';
  }

  @override
  String bottleTooLight(String grams) {
    return 'Plus léger qu’une vide ($grams g). Vérifiez le nombre.';
  }

  @override
  String get bottleTooManyPortions =>
      'C’est plus qu’une pleine. Vérifiez le nombre.';

  @override
  String bottlePortionsLeft(int count, String portion) {
    return '$count $portion restant(s)';
  }

  @override
  String bottlePortionLeftLabel(String portion) {
    return '$portion restant(s)';
  }

  @override
  String get fillOrRemove => 'Remplissez ce champ, ou retirez la ligne.';

  @override
  String get openingNoFullWeight =>
      'Pour compter les ouvertes sur une balance, ajoutez au produit le poids d’une pleine.';

  @override
  String addOpenUnit(String unit) {
    return 'Ajouter un(e) $unit ouvert(e)';
  }

  @override
  String addAnotherOpenUnit(String unit) {
    return 'Ajouter un(e) autre $unit ouvert(e)';
  }

  @override
  String get openingCounted => 'Compté';

  @override
  String openingCountedSummary(
    String total,
    String unit,
    String sealed,
    String open,
  ) {
    return '$total $unit · $sealed scellé(s) + $open ouvert(s)';
  }

  @override
  String openingPortionsInAll(int count, String portion) {
    return '$count $portion en tout';
  }

  @override
  String openingQuantity(String unit) {
    return 'Quantité initiale ($unit)';
  }

  @override
  String get openingEnterQuantity => 'Saisissez la quantité';

  @override
  String get openingQuantityRequired => 'Saisissez la quantité initiale.';

  @override
  String get openingEveryVariant =>
      'Saisissez la quantité initiale de chaque variante.';

  @override
  String get openingVariantsWithout => 'Variantes sans stock initial';

  @override
  String get openingVariantsHint => 'Chacune a sa quantité et son coût.';

  @override
  String get openingCostInfo => 'Informations sur le coût';

  @override
  String get openingCostHintBottle =>
      'Ce que vous avez payé lors d’un achat récent de cette bouteille.';

  @override
  String get openingCostHint => 'Ce que vous avez payé lors d’un achat récent.';

  @override
  String get openingCostForQuantity => 'Coût pour la quantité achetée';

  @override
  String get openingCostForQuantityA11y =>
      'Coût pour la quantité achetée en RWF';

  @override
  String get openingPurchaseQuantity => 'Quantité achetée';

  @override
  String get openingCostHelp =>
      'Saisissez ce que vous avez payé et pour combien, afin de calculer le coût unitaire.';

  @override
  String openingUnitCost(String money) {
    return 'Coût unitaire : $money par unité';
  }

  @override
  String get openingDoneTitle => 'Stock initial défini';

  @override
  String get openingAlreadyTitle => 'Ce produit a déjà un stock initial';

  @override
  String get openingAlreadyBody =>
      'Le stock initial se définit une seule fois. Les changements suivants viennent des achats et des ajustements de stock.';

  @override
  String get openingBackToProducts => 'Retour aux produits';

  @override
  String openingSetToast(String name) {
    return 'Stock initial défini pour $name.';
  }

  @override
  String get openingOnlyStockItems =>
      'Le stock initial ne concerne que les articles en stock.';

  @override
  String get openingLoadingA11y => 'Chargement du stock initial';

  @override
  String get categoriesTitle => 'Catégories';

  @override
  String get categoriesSubtitle =>
      'Les produits s’ajoutent par catégorie. Chaque produit prend le type de sa catégorie.';

  @override
  String get categoriesSearch => 'Rechercher des catégories';

  @override
  String get categoryAdd => 'Ajouter une catégorie';

  @override
  String get categoryUpdate => 'Modifier la catégorie';

  @override
  String categoryRowA11y(String name, String label, String title) {
    return '$name, $label, $title';
  }

  @override
  String get categoryTypeStandard => 'Standard';

  @override
  String get categoryTypeService => 'Service';

  @override
  String get categoryTypeOtherIncome => 'Autres revenus';

  @override
  String get categoryTitleNotASale => 'Pas une vente';

  @override
  String get categoryHintStandard =>
      'Compté en stock. Bouteilles, canettes, packs.';

  @override
  String get categoryHintService =>
      'Préparé à la commande, sans comptage de stock. Plats, café.';

  @override
  String get categoryHintOtherIncome =>
      'Argent reçu qui n’est pas une vente. Ne contient aucun produit.';

  @override
  String categoryTypeLine(String label, String title) {
    return '$label · $title';
  }

  @override
  String get categoriesEmptyTitle => 'Pas encore de catégories';

  @override
  String get categoriesEmptyBody =>
      'Chaque produit va dans une catégorie. Créez votre première catégorie pour commencer à ajouter des produits.';

  @override
  String categoriesNoMatch(String query) {
    return 'Aucune catégorie ne correspond à « $query »';
  }

  @override
  String get categoriesOfflineBody =>
      'Les catégories ont besoin d’une connexion. Rien n’est gardé sur ce téléphone.';

  @override
  String get categoriesErrorTitle => 'Impossible de charger les catégories';

  @override
  String get categoryName => 'Nom';

  @override
  String get categoryNamePlaceholder => 'ex. Bar, Cuisine, Café';

  @override
  String get categoryNameRequired => 'Donnez un nom à la catégorie.';

  @override
  String get categoryNameTaken => 'Une autre catégorie porte déjà ce nom.';

  @override
  String get categoryType => 'Type';

  @override
  String get categoryTypeHint =>
      'Choisissez le type des produits de cette catégorie.';

  @override
  String get categoryOtherIncomeLocked =>
      'Une catégorie d’autres revenus ne peut pas devenir une catégorie de produits.';

  @override
  String get categoryProductLocked =>
      'Une catégorie de produits ne peut pas devenir une catégorie d’autres revenus. Passer de Standard à Service ne marche que si elle ne contient aucun produit de l’autre type.';

  @override
  String get categoryDelete => 'Supprimer la catégorie';

  @override
  String categoryAddedToast(String name) {
    return '$name ajouté.';
  }

  @override
  String get categoryUpdatedToast => 'Catégorie modifiée.';

  @override
  String get categoryDeleteBody =>
      'On ne pourra plus y ajouter de produits. Saisissez votre code secret pour supprimer.';

  @override
  String categoryCantDeleteTitle(String name) {
    return 'Impossible de supprimer $name';
  }

  @override
  String get categoryCantDeleteA11y =>
      'Impossible de supprimer cette catégorie';

  @override
  String categoryCantDeleteBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '$count produit',
    );
    return '« $name » contient encore $_temp0. Déplacez-les vers une autre catégorie ou supprimez-les d’abord. Rien n’a été supprimé.';
  }

  @override
  String get categorySeeProducts => 'Voir les produits';

  @override
  String get portionSizesTitle => 'Tailles des doses';

  @override
  String get portionSizesSubtitle =>
      'Réglez-les une fois pour votre bar. Chaque bouteille ajoutée les utilise.';

  @override
  String get portionYourPortions => 'Vos doses';

  @override
  String get portionYourPortionsHint =>
      'Indiquez comment chaque dose se mesure. Inutile de compter combien tiennent dans une bouteille.';

  @override
  String get portionNew => 'Nouvelle dose';

  @override
  String get portionNotSaved => 'Non enregistré';

  @override
  String portionUsedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '$count produit',
    );
    return 'Utilisée par $_temp0';
  }

  @override
  String get portionAdd => 'Ajouter une taille de dose';

  @override
  String get portionFullBottleHint =>
      'La bouteille entière. Toujours 1 par bouteille, et toujours ajoutée.';

  @override
  String get portionFixedNoSize => 'Quantité fixe · ajoutez une taille';

  @override
  String get portionHalf => 'La moitié de la bouteille';

  @override
  String get portionThird => 'Un tiers de la bouteille';

  @override
  String get portionQuarter => 'Un quart de la bouteille';

  @override
  String get portionShare => 'Une part de la bouteille';

  @override
  String get portionAddedToNew => 'ajoutée aux nouvelles bouteilles';

  @override
  String get portionGivesTitle => 'Ce que cela donne';

  @override
  String get portionGivesHint =>
      'Calculé d’après les tailles ci-dessus. Choisissez une bouteille pour le voir.';

  @override
  String get portionOnePerBottle => '1 par bouteille';

  @override
  String portionMlEach(String ml) {
    return '$ml ml chacune';
  }

  @override
  String get portionAddSize => 'Ajouter une taille';

  @override
  String get portionSetMlAbove => 'Indiquez ses ml ci-dessus';

  @override
  String portionUsedConfirm(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '$count produit',
    );
    return 'Cela modifie $_temp0 qui utilisent $names. Appuyez de nouveau sur Enregistrer les modifications pour confirmer.';
  }

  @override
  String get portionCheckHighlighted =>
      'Vérifiez les doses en surbrillance avant d’enregistrer.';

  @override
  String get portionSavedToast =>
      'Tailles des doses enregistrées. Les nouvelles bouteilles les utiliseront.';

  @override
  String get portionName => 'Nom de la dose';

  @override
  String get portionNamePlaceholder => 'ex. Verre';

  @override
  String get portionNameRequired => 'Le nom de la dose est requis.';

  @override
  String get portionNameTaken => 'Une autre dose porte déjà ce nom.';

  @override
  String get portionHowMeasured => 'Comment elle se mesure';

  @override
  String get portionFixedAmount =>
      'Une quantité fixe, la même pour chaque bouteille';

  @override
  String get portionSizeMl => 'Taille (ml)';

  @override
  String get portionSizePlaceholder => 'ex. 30';

  @override
  String get portionNotSure => 'Pas sûr ?';

  @override
  String get portionSizeAboveZero =>
      'La taille de la dose doit être supérieure à 0.';

  @override
  String get portionSizeNeeded =>
      'Des produits utilisent cette dose : elle a besoin d’une taille.';

  @override
  String get portionShareOfBottle => 'Part de la bouteille';

  @override
  String get portionShareHalf => 'Moitié';

  @override
  String get portionShareThird => 'Tiers';

  @override
  String get portionShareQuarter => 'Quart';

  @override
  String get portionShareRequired =>
      'Choisissez comment elle divise la bouteille.';

  @override
  String get portionAddToNew => 'Ajouter à chaque nouvelle bouteille';

  @override
  String get portionAddToNewHint =>
      'Les nouvelles bouteilles commencent avec cette dose.';

  @override
  String portionUsedByHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '$count produit',
    );
    return 'Utilisée par $_temp0. Les changements s’appliquent à l’enregistrement.';
  }

  @override
  String get portionRemove => 'Retirer la dose';

  @override
  String portionWillBeRemoved(String name) {
    return '$name sera retirée à l’enregistrement.';
  }

  @override
  String portionWillBeRemovedUsed(String name) {
    return '$name sera retirée à l’enregistrement. Les produits qui l’utilisent gardent leur dose.';
  }

  @override
  String get portionSizesOfflineBody =>
      'Les tailles des doses ont besoin d’une connexion. Rien n’est gardé sur ce téléphone.';

  @override
  String get portionSizesErrorTitle =>
      'Impossible de charger les tailles des doses';

  @override
  String helperTitle(String name) {
    return 'Trouver la taille de votre $name';
  }

  @override
  String get helperPortionWord => 'dose';

  @override
  String get helperHowTo => 'Comment la trouver';

  @override
  String get helperWeigh => 'La peser avec de l’eau';

  @override
  String get helperCount => 'Compter sur une bouteille';

  @override
  String get helperStep1 =>
      'Posez un verre vide sur la balance et remettez-la à zéro.';

  @override
  String helperStep2(String portion) {
    return 'Versez une $portion d’eau, comme vous la serviriez.';
  }

  @override
  String get helperStep3 => 'Saisissez le nombre affiché par la balance.';

  @override
  String get helperScale => 'Ce qu’affiche la balance (g)';

  @override
  String get helperScalePlaceholder => 'ex. 25';

  @override
  String get helperBottle => 'Bouteille utilisée pour compter';

  @override
  String get helperHowMany => 'Combien en donne une bouteille pleine';

  @override
  String helperResult(String size) {
    return 'Cela fait $size ml';
  }

  @override
  String helperWaterNote(String grams) {
    return 'L’eau pèse 1 g par ml : $grams g sur la balance font $grams ml.';
  }

  @override
  String helperShareNote(String bottle, int count, String size) {
    return '$bottle ml partagés entre $count font $size ml chacun.';
  }

  @override
  String get helperOutOfRange =>
      'La plupart des doses font entre 15 et 100 ml. Vérifiez le nombre.';

  @override
  String helperUse(String size) {
    return 'Utiliser $size ml';
  }

  @override
  String get helperUseThis => 'Utiliser cette taille';

  @override
  String get purchasesTitle => 'Achats';

  @override
  String get purchasesTabPurchases => 'Achats';

  @override
  String get purchasesTabPending => 'En attente de l’app';

  @override
  String purchasesPendingCountA11y(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en attente',
      one: '$count en attente',
    );
    return '$_temp0';
  }

  @override
  String get purchasesExportTitle => 'Exporter les achats';

  @override
  String get purchasesSearch => 'Rechercher des achats';

  @override
  String purchasesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count achats',
      one: '$count achat',
    );
    return '$_temp0';
  }

  @override
  String get purchasesExportFiltered => 'filtré';

  @override
  String get purchasesExportFile => 'Achats';

  @override
  String get exportColSupplier => 'Fournisseur';

  @override
  String get exportColItemsPurchased => 'Articles achetés';

  @override
  String get exportReturnedTag => 'Retourné';

  @override
  String get exportPartiallyReturnedTag => 'Partiellement retourné';

  @override
  String get purchasesEmptyTitle => 'Aucun achat ici';

  @override
  String get purchasesEmptyBody =>
      'Rien n’a été acheté sur cette période avec ces filtres.';

  @override
  String purchasesNoMatch(String query) {
    return 'Aucun achat ne correspond à « $query »';
  }

  @override
  String get purchasesOfflineBody =>
      'Les achats ont besoin d’une connexion. Rien n’est gardé sur ce téléphone.';

  @override
  String get purchasesErrorTitle => 'Impossible de charger les achats';

  @override
  String get purchasesLoadingA11y => 'Chargement des achats';

  @override
  String get purchasesFilterTitle => 'Filtrer les achats';

  @override
  String get purchasesFilterSupplier => 'Fournisseur';

  @override
  String purchasesFilterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count achats',
      one: 'Afficher $count achat',
    );
    return '$_temp0';
  }

  @override
  String get purchasesFilterShowNoCount => 'Afficher les achats';

  @override
  String get purchasesFilterNoMatch => 'Aucun achat ne correspond';

  @override
  String pendingPeriodLabel(String period) {
    return 'Reçus $period';
  }

  @override
  String get pendingPeriodAll => 'Reçus · Toutes les dates';

  @override
  String get pendingPeriodSheetTitle => 'Reçus entre';

  @override
  String pendingPeriodA11y(String period) {
    return 'Reçus entre, $period. Modifier';
  }

  @override
  String get pendingSearch => 'Rechercher en attente';

  @override
  String pendingRowMeta(String when, String name) {
    return '$when · enregistré par $name';
  }

  @override
  String get pendingEmptyTitle => 'Aucun achat en attente';

  @override
  String get pendingEmptyBody =>
      'Les achats enregistrés dans l’app du bar apparaissent ici.';

  @override
  String get pendingPeriodEmptyTitle => 'Rien de reçu sur cette période';

  @override
  String get pendingShowAnyDay => 'Afficher tous les jours';

  @override
  String pendingNoMatch(String query) {
    return 'Aucun achat en attente ne correspond à « $query »';
  }

  @override
  String get draftSheetNote =>
      'Le stock a été ajouté lors de l’enregistrement dans l’app du bar. Complétez-le pour ajouter le fournisseur et le mode de paiement.';

  @override
  String get draftComplete => 'Compléter l’achat';

  @override
  String get draftDiscard => 'Annuler';

  @override
  String quantityTimesPrice(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String draftDiscardTitle(String reference) {
    return 'Annuler $reference ?';
  }

  @override
  String get draftDiscardedToast => 'Achat annulé et stock rétabli.';

  @override
  String draftRefusedTitle(String reference) {
    return 'Impossible d’annuler $reference';
  }

  @override
  String get draftRefusedA11y => 'Impossible d’annuler cette livraison';

  @override
  String draftRefusedBody(String message) {
    return '$message Complétez-le plutôt. Rien n’a changé.';
  }

  @override
  String get draftGoneToast =>
      'Cet achat en attente a déjà été complété ou retiré.';

  @override
  String get purchaseBackToPurchases => 'Retour aux achats';

  @override
  String get purchaseDetails => 'Détails';

  @override
  String get purchaseDate => 'Date';

  @override
  String get purchaseSupplier => 'Fournisseur';

  @override
  String get purchasePaidFrom => 'Payé depuis';

  @override
  String get purchaseAmount => 'Montant';

  @override
  String get purchaseDescription => 'Description';

  @override
  String purchaseItems(int count) {
    return 'Articles ($count)';
  }

  @override
  String purchaseItemsReturned(int count, int returned) {
    return 'Articles ($count) · $returned retourné(s)';
  }

  @override
  String get purchaseAttachments => 'Pièces jointes';

  @override
  String get attachmentView => 'Voir';

  @override
  String get attachmentsNone => 'Aucune pièce jointe.';

  @override
  String get purchasePreview => 'Aperçu';

  @override
  String get purchaseReturnToSupplier => 'Retourner au fournisseur';

  @override
  String get purchaseDelete => 'Supprimer l’achat';

  @override
  String get purchaseDeletedToast => 'Achat supprimé. Son stock est ressorti.';

  @override
  String get purchaseNotFound => 'Cet achat n’est plus disponible.';

  @override
  String get purchaseLoadingA11y => 'Chargement de l’achat';

  @override
  String get purchaseRefreshStaleBody =>
      'Cet achat n’est peut-être pas à jour.';

  @override
  String get purchaseDocumentTitle => 'Document d’achat';

  @override
  String purchaseDocumentA11y(String no, String supplier, String total) {
    return 'Achat $no de $supplier, $total';
  }

  @override
  String get purchaseDocumentNone => 'Cet achat n’a pas encore de document.';

  @override
  String get documentLoadFailed => 'Impossible de charger le document.';

  @override
  String get documentLoadingA11y => 'Chargement du document';

  @override
  String get attachmentOpenFailed => 'Impossible d’ouvrir ce fichier.';

  @override
  String get purchaseFormCompleteTitle => 'Compléter l’achat';

  @override
  String get purchaseFormEditTitle => 'Modifier l’achat';

  @override
  String draftNotice(String reference, String name) {
    return 'Achat $reference en cours, enregistré dans l’app du bar par $name. Le stock a déjà été ajouté ; seules les modifications faites ici l’ajusteront.';
  }

  @override
  String draftNoticePlain(String reference) {
    return 'Achat $reference en cours, enregistré dans l’app du bar. Le stock a déjà été ajouté ; seules les modifications faites ici l’ajusteront.';
  }

  @override
  String get voucherDate => 'Date de la pièce';

  @override
  String get supplierField => 'Fournisseur';

  @override
  String get selectSupplier => 'Choisir un fournisseur';

  @override
  String get paidFrom => 'Payé depuis';

  @override
  String get selectAccount => 'Choisir un compte';

  @override
  String currentBalance(String money) {
    return 'Solde actuel $money';
  }

  @override
  String get purchaseItemsSection => 'Articles';

  @override
  String get scan => 'Scanner';

  @override
  String get overallAmountPaid => 'Montant total payé';

  @override
  String quantityUnit(String unit) {
    return 'Quantité ($unit)';
  }

  @override
  String get totalAmountPaid => 'Montant total payé';

  @override
  String totalPaidForA11y(String name) {
    return 'Montant total payé pour $name';
  }

  @override
  String currentUnitCost(String money) {
    return 'Coût unitaire actuel $money';
  }

  @override
  String get countedInFullBottles => 'Compté en bouteilles pleines';

  @override
  String unitCostSame(String money) {
    return 'Coût unitaire $money, comme maintenant';
  }

  @override
  String unitCostNew(String money, String was) {
    return 'Nouveau coût unitaire $money · avant $was';
  }

  @override
  String get updateUnitCost => 'Mettre à jour le coût unitaire';

  @override
  String updateUnitCostA11y(String name) {
    return 'Mettre à jour le coût unitaire de $name';
  }

  @override
  String get narrationOptional => 'Libellé · facultatif';

  @override
  String get narration => 'Libellé';

  @override
  String get narrationPlaceholder => 'Saisissez un libellé';

  @override
  String get attachmentsOptional => 'Pièces jointes · facultatif';

  @override
  String get attachmentsHint =>
      'Factures ou bons de livraison. Jusqu’à 2 Mo chacun.';

  @override
  String get attachCamera => 'Appareil photo';

  @override
  String get attachPhotos => 'Photos';

  @override
  String get attachFiles => 'Fichiers';

  @override
  String get attachUploadFailed => 'Impossible d’envoyer ce fichier.';

  @override
  String get attachUploadFailedNotice =>
      'Un fichier n’a pas pu être envoyé. Rien n’a été enregistré.';

  @override
  String purchaseCtaAdd(String amount) {
    return 'Ajouter l’achat · $amount';
  }

  @override
  String get purchaseCtaAddPlain => 'Ajouter l’achat';

  @override
  String purchaseCtaComplete(String amount) {
    return 'Compléter l’achat · $amount';
  }

  @override
  String purchaseCtaUpdate(String amount) {
    return 'Mettre à jour l’achat · $amount';
  }

  @override
  String get purchaseCtaUpdatePlain => 'Mettre à jour l’achat';

  @override
  String get purchaseCreatedToast => 'Achat créé.';

  @override
  String get purchaseCompletedToast => 'Achat complété.';

  @override
  String get purchaseUpdatedToast => 'Achat mis à jour.';

  @override
  String get supplierRequired => 'Le fournisseur est requis.';

  @override
  String get accountRequired => 'Le compte est requis.';

  @override
  String get amountPaidRequired => 'Saisissez le montant payé.';

  @override
  String get draftNotFoundTitle => 'Achat introuvable';

  @override
  String draftAlreadyCompleted(String voucherNo) {
    return 'Cet achat a déjà été complété sous $voucherNo';
  }

  @override
  String get viewPurchase => 'Voir l’achat';

  @override
  String get backToPendingPurchases => 'Retour aux achats en attente';

  @override
  String get purchaseFormLoadingA11y => 'Chargement de l’achat';

  @override
  String get searchSuppliers => 'Rechercher des fournisseurs';

  @override
  String get newSupplier => 'Nouveau fournisseur';

  @override
  String get searchAccounts => 'Rechercher des comptes';

  @override
  String get newAccount => 'Nouveau compte';

  @override
  String accountRowSub(String group, String money) {
    return '$group · solde $money';
  }

  @override
  String productRowUnitCost(String category, String money) {
    return '$category · coût unitaire $money';
  }

  @override
  String productRowVariants(String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count variantes',
      one: '$count variante',
    );
    return '$category · $_temp0';
  }

  @override
  String productRowInStock(String category, String stock) {
    return '$category · En stock $stock';
  }

  @override
  String variantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count variantes',
      one: '$count variante',
    );
    return '$_temp0';
  }

  @override
  String get searchVariants => 'Rechercher des variantes';

  @override
  String variantRowSub(String money) {
    return 'Coût unitaire $money · a un stock initial';
  }

  @override
  String variantLineName(String product, String variant) {
    return '$product · $variant';
  }

  @override
  String inStockValue(String stock) {
    return 'En stock $stock';
  }

  @override
  String get pickerAllAdded => 'Tous les produits sont déjà dans cette liste.';

  @override
  String get pickerNoStock => 'Aucun produit n’a de stock à retirer.';

  @override
  String get pickerNoStockedProducts => 'Aucun produit en stock';

  @override
  String get scannerTitle => 'Scanner un code-barres';

  @override
  String get scannerHint => 'Visez le code-barres avec l’appareil photo.';

  @override
  String get scannerTorchOn => 'Allumer la lampe';

  @override
  String get scannerTorchOff => 'Éteindre la lampe';

  @override
  String get scannerCameraDenied =>
      'Autorisez l’accès à l’appareil photo dans les réglages pour scanner les codes-barres.';

  @override
  String scanAlreadyOnPurchase(String name) {
    return '$name figure déjà sur cet achat.';
  }

  @override
  String scanNoMatch(String code) {
    return 'Aucun produit avec le code « $code ».';
  }

  @override
  String get suppliersTitle => 'Fournisseurs';

  @override
  String get suppliersSearch => 'Rechercher un nom, téléphone, NIF ou e-mail';

  @override
  String supplierRowTin(String phone, String tin) {
    return '$phone · NIF $tin';
  }

  @override
  String suppliersNoMatch(String query) {
    return 'Aucun fournisseur ne correspond à « $query »';
  }

  @override
  String get suppliersEmptyTitle => 'Pas encore de fournisseurs';

  @override
  String get suppliersEmptyBody =>
      'Ajoutez les fournisseurs chez qui vous achetez.';

  @override
  String get suppliersOfflineBody =>
      'Les fournisseurs ont besoin d’une connexion. Rien n’est gardé sur ce téléphone.';

  @override
  String get suppliersErrorTitle => 'Impossible de charger les fournisseurs';

  @override
  String get suppliersLoadingA11y => 'Chargement des fournisseurs';

  @override
  String get supplierPhone => 'Téléphone';

  @override
  String get supplierTin => 'NIF';

  @override
  String get supplierEmail => 'E-mail';

  @override
  String get supplierAddress => 'Adresse';

  @override
  String get supplierEdit => 'Modifier le fournisseur';

  @override
  String get supplierDelete => 'Supprimer le fournisseur';

  @override
  String get supplierFormAdd => 'Ajouter un fournisseur';

  @override
  String get supplierFormUpdate => 'Modifier le fournisseur';

  @override
  String get supplierName => 'Nom';

  @override
  String get supplierNamePlaceholder => 'Saisissez le nom du fournisseur';

  @override
  String get supplierPhonePlaceholder => 'ex. 0788 123 456';

  @override
  String get supplierTinOptional => 'NIF · facultatif';

  @override
  String get supplierTinPlaceholder => 'Saisissez le NIF';

  @override
  String get supplierEmailOptional => 'E-mail · facultatif';

  @override
  String get supplierEmailPlaceholder => 'Saisissez l’adresse e-mail';

  @override
  String get supplierAddressOptional => 'Adresse · facultatif';

  @override
  String get supplierAddressPlaceholder => 'Saisissez l’adresse';

  @override
  String get supplierNameRequired => 'Le nom est requis.';

  @override
  String get supplierPhoneRequired => 'Le téléphone est requis.';

  @override
  String get supplierPhoneInvalid =>
      'Saisissez un numéro avec des chiffres uniquement, comme 0788 123 456.';

  @override
  String get supplierEmailInvalid =>
      'Vérifiez l’e-mail, comme nom@exemple.com.';

  @override
  String get supplierCreatedToast => 'Fournisseur créé.';

  @override
  String get supplierUpdatedToast => 'Fournisseur modifié.';

  @override
  String get supplierDeleteBody =>
      'Il ne pourra plus être choisi sur de nouveaux achats. Saisissez votre code secret pour supprimer.';

  @override
  String get activityLoadingA11y => 'Chargement de l’activité';

  @override
  String get activityEmptyTitle => 'Aucun journal d’activité';

  @override
  String get activityEmptyBody =>
      'Les changements de cet élément apparaissent ici.';

  @override
  String get activityErrorTitle =>
      'Impossible de charger les journaux d’activité';

  @override
  String get activityErrorBody =>
      'Un problème est survenu pendant le chargement des journaux d’activité.';

  @override
  String get activityOfflineBody =>
      'L’activité a besoin d’une connexion. Rien n’est gardé sur ce téléphone.';

  @override
  String get activityEnd => 'Vous avez atteint la fin des journaux d’activité';

  @override
  String get activityOperationType => 'Type d’opération';

  @override
  String get activityUser => 'Utilisateur';

  @override
  String get activityRequestTime => 'Heure de la requête';

  @override
  String get activityIpAddress => 'Adresse IP';

  @override
  String get activityUserAgent => 'Agent utilisateur';

  @override
  String get activityStatus => 'Statut';

  @override
  String get activityPrevious => 'Avant';

  @override
  String get activityNew => 'Après';

  @override
  String get activityCreate => 'Création';

  @override
  String get activityUpdate => 'Modification';

  @override
  String get activityDelete => 'Suppression';

  @override
  String get activitySystem => 'Système';

  @override
  String activityAllChanges(int count) {
    return 'Tous les changements ($count)';
  }

  @override
  String get activityViewMore => 'Voir plus';

  @override
  String get movTitleCount => 'Ajustements de stock';

  @override
  String get movTitleDamage => 'Dégâts';

  @override
  String get movTitleLoss => 'Vols et pertes';

  @override
  String get movTitleSample => 'Échantillons et cadeaux';

  @override
  String get movNewCount => 'Nouvel ajustement de stock';

  @override
  String get movNewDamage => 'Enregistrer un dégât';

  @override
  String get movNewLoss => 'Enregistrer un vol ou une perte';

  @override
  String get movNewSample => 'Enregistrer un échantillon ou un cadeau';

  @override
  String get movSearch => 'Rechercher un produit ou un motif';

  @override
  String get movFilterByDate => 'Filtrer par date';

  @override
  String movEmptyCount(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'today': 'Aucun ajustement de stock aujourd’hui',
      'yesterday': 'Aucun ajustement de stock hier',
      'other': 'Aucun ajustement de stock sur cette période',
    });
    return '$_temp0';
  }

  @override
  String movEmptyDamage(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'today': 'Aucun dégât aujourd’hui',
      'yesterday': 'Aucun dégât hier',
      'other': 'Aucun dégât sur cette période',
    });
    return '$_temp0';
  }

  @override
  String movEmptyLoss(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'today': 'Aucun vol ni perte aujourd’hui',
      'yesterday': 'Aucun vol ni perte hier',
      'other': 'Aucun vol ni perte sur cette période',
    });
    return '$_temp0';
  }

  @override
  String movEmptySample(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'today': 'Aucun échantillon ni cadeau aujourd’hui',
      'yesterday': 'Aucun échantillon ni cadeau hier',
      'other': 'Aucun échantillon ni cadeau sur cette période',
    });
    return '$_temp0';
  }

  @override
  String get movEmptyBodyCanAdd =>
      'Essayez une autre période, ou enregistrez-en un avec +.';

  @override
  String get movEmptyBody => 'Essayez une autre période.';

  @override
  String get movSearchHint => 'Les entrées se trouvent par produit ou motif.';

  @override
  String get movOfflineBody =>
      'Les mouvements de stock ont besoin d’une connexion. Rien n’est gardé sur ce téléphone.';

  @override
  String get movErrorTitle => 'Impossible de charger les mouvements de stock';

  @override
  String get movLoadingA11y => 'Chargement des mouvements de stock';

  @override
  String get movDetailDate => 'Date';

  @override
  String get movDetailProduct => 'Produit';

  @override
  String get movDetailChange => 'Écart';

  @override
  String get movDetailCounted => 'Compté';

  @override
  String get movDetailChangeValue => 'Valeur de l’écart';

  @override
  String get movDetailQuantity => 'Quantité';

  @override
  String get movDetailQuantityValue => 'Valeur de la quantité';

  @override
  String get movDetailReason => 'Motif';

  @override
  String movCountedFull(int count) {
    return '$count plein(e)s';
  }

  @override
  String movCountedWeighed(String grams, int percent) {
    return '$grams g ($percent %)';
  }

  @override
  String movCountedPortions(int count, String portion, int percent) {
    return '$count $portion ($percent %)';
  }

  @override
  String get movDeleteAdjustment => 'Supprimer cet ajustement';

  @override
  String get movDeleteEntry => 'Supprimer cette entrée';

  @override
  String get movDeleteAdjustmentTitle => 'Supprimer cet ajustement ?';

  @override
  String get movDeleteEntryTitle => 'Supprimer cette entrée ?';

  @override
  String get movDeleteBody =>
      'Saisissez votre code secret pour confirmer la suppression.';

  @override
  String get movSavedCount => 'Ajustement de stock enregistré.';

  @override
  String get movSavedDamage => 'Dégât enregistré.';

  @override
  String get movSavedLoss => 'Vol ou perte enregistré.';

  @override
  String get movSavedSample => 'Échantillon ou cadeau enregistré.';

  @override
  String get movDeletedCount => 'Ajustement de stock supprimé.';

  @override
  String get movDeletedDamage => 'Dégât supprimé.';

  @override
  String get movDeletedLoss => 'Vol ou perte supprimé.';

  @override
  String get movDeletedSample => 'Échantillon ou cadeau supprimé.';

  @override
  String get movPendingToast =>
      'Enregistré. Le stock changera une fois approuvé par un responsable.';

  @override
  String get movFormSubCount =>
      'Saisissez ce qui est en rayon. L’écart est enregistré comme ajustement.';

  @override
  String get movFormSubDamage =>
      'Stock cassé ou abîmé. Il sort du stock et est comptabilisé en charge de dégâts.';

  @override
  String get movFormSubLoss =>
      'Stock disparu. Il sort du stock et est comptabilisé en perte.';

  @override
  String get movFormSubSample =>
      'Stock donné gratuitement. Il sort du stock et est comptabilisé en charge de cadeaux.';

  @override
  String get movFormDate => 'Date';

  @override
  String get movAddEntry => 'Ajouter une entrée';

  @override
  String movTotalEntries(int count) {
    return 'Total des entrées : $count';
  }

  @override
  String countSystemQuantity(String quantity) {
    return 'Quantité système $quantity';
  }

  @override
  String get countPhysicalQuantity => 'Quantité physique';

  @override
  String countWhatYouCounted(String unit) {
    return 'Ce que vous avez compté, en $unit';
  }

  @override
  String countCounted(String quantity) {
    return 'Compté $quantity';
  }

  @override
  String countChange(String change) {
    return 'Écart $change';
  }

  @override
  String get countReason => 'Motif';

  @override
  String get countReasonPlaceholder => 'ex. Cassé, non enregistré';

  @override
  String get countReasonRequired => 'Le motif est requis.';

  @override
  String countMissingOpen(String remainder) {
    return 'Le système attend une bouteille ouverte avec $remainder restant. Ajoutez-la, ou laissez-la de côté si elle est finie : elle sera alors retirée du stock.';
  }

  @override
  String get countFinishCounting =>
      'Finissez de compter les unités pleines et ouvertes avant d’enregistrer.';

  @override
  String get countPickerHint =>
      'Ouvre la liste des produits. Chaque produit se compte une fois par comptage.';

  @override
  String countFullOpen(String full) {
    return '$full plein(e)s + 1 ouverte';
  }

  @override
  String countFullOpenWith(String full, String remainder) {
    return '$full plein(e)s + 1 ouverte ($remainder)';
  }

  @override
  String countCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajuster le stock · $count produits',
      one: 'Ajuster le stock · $count produit',
      zero: 'Ajuster le stock',
    );
    return '$_temp0';
  }

  @override
  String get removalQuantity => 'Quantité';

  @override
  String removalInUnit(String unit) {
    return 'En $unit';
  }

  @override
  String get removalWholeBottles => 'Bouteilles entières uniquement';

  @override
  String get removalReasonOptional => 'Motif · facultatif';

  @override
  String get removalReasonPlaceholderDamage => 'ex. Casier tombé';

  @override
  String get removalReasonPlaceholderLoss => 'ex. Manquant après l’événement';

  @override
  String get removalReasonPlaceholderSample => 'ex. Pour le DJ';

  @override
  String removalCtaDamage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistrer le dégât · $count entrées',
      one: 'Enregistrer le dégât · $count entrée',
      zero: 'Enregistrer le dégât',
    );
    return '$_temp0';
  }

  @override
  String removalCtaLoss(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistrer la perte · $count entrées',
      one: 'Enregistrer la perte · $count entrée',
      zero: 'Enregistrer la perte',
    );
    return '$_temp0';
  }

  @override
  String removalCtaSample(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistrer le cadeau · $count entrées',
      one: 'Enregistrer le cadeau · $count entrée',
      zero: 'Enregistrer le cadeau',
    );
    return '$_temp0';
  }

  @override
  String get removalPickerHint => 'Ouvre la liste des produits en stock.';

  @override
  String get removalQuantityRequired => 'Saisissez une quantité d’au moins 1.';

  @override
  String get returnsTitle => 'Retours fournisseurs';

  @override
  String get returnsSearch => 'Rechercher dans les notes';

  @override
  String returnsWindowButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Délai de retour, $count jours',
      one: 'Délai de retour, $count jour',
    );
    return '$_temp0';
  }

  @override
  String get returnsNew => 'Nouveau retour fournisseur';

  @override
  String returnsRowTitle(String no) {
    return 'Retour pour $no';
  }

  @override
  String get returnsRowTitleFallback => 'Retour fournisseur';

  @override
  String returnsRowMeta(String date, String name) {
    return '$date · par $name';
  }

  @override
  String get returnsEmptyTitle => 'Aucun retour sur cette période';

  @override
  String get returnsEmptyBody =>
      'Les marchandises renvoyées à un fournisseur apparaissent ici.';

  @override
  String get returnsSearchHint => 'Les retours se trouvent par leurs notes.';

  @override
  String get returnsOfflineBody =>
      'Les retours fournisseurs ont besoin d’une connexion. Rien n’est gardé sur ce téléphone.';

  @override
  String get returnsErrorTitle =>
      'Impossible de charger les retours fournisseurs';

  @override
  String get returnsLoadingA11y => 'Chargement des retours fournisseurs';

  @override
  String get returnDetailsA11y => 'Détails du retour fournisseur';

  @override
  String get returnDetailDate => 'Date';

  @override
  String get returnDetailReference => 'N° d’achat de référence';

  @override
  String get returnDetailTotal => 'Montant total du retour';

  @override
  String get returnDetailNotes => 'Notes';

  @override
  String get returnDetailCreator => 'Créé par';

  @override
  String get returnDetailItems => 'Articles retournés';

  @override
  String get returnDelete => 'Supprimer le retour';

  @override
  String get returnDeleteTitle => 'Supprimer ce retour ?';

  @override
  String returnDeleteBody(String items) {
    return 'Les $items retournent en stock. Saisissez votre code secret pour supprimer.';
  }

  @override
  String get returnDeletedToast =>
      'Retour fournisseur supprimé. Ses articles sont de nouveau en stock.';

  @override
  String get returnWindowTitle => 'Délai de retour';

  @override
  String get returnWindowDays => 'Jours du délai de retour';

  @override
  String get returnWindowRule => 'Jours entiers, au moins 1.';

  @override
  String get returnWindowHelp =>
      'Combien de temps après un achat ses marchandises peuvent retourner au fournisseur. Le même réglage couvre les retours clients.';

  @override
  String get returnWindowFewer => 'Un jour de moins';

  @override
  String get returnWindowMore => 'Un jour de plus';

  @override
  String get returnWindowSave => 'Mettre à jour le délai de retour';

  @override
  String returnWindowSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Délai de retour fixé à $count jours.',
      one: 'Délai de retour fixé à $count jour.',
    );
    return '$_temp0';
  }

  @override
  String get returnNewTitle => 'Nouveau retour';

  @override
  String get returnFindReceipt => 'Trouver le reçu d’achat';

  @override
  String get returnPurchaseNumber => 'Numéro d’achat';

  @override
  String get returnPurchasePlaceholder => 'ex. PUV-43';

  @override
  String get returnSearch => 'Rechercher';

  @override
  String get returnEnterNumber => 'Saisissez un numéro d’achat.';

  @override
  String get returnNotFound =>
      'Achat introuvable. Vérifiez le numéro et réessayez.';

  @override
  String returnNotAPurchase(String no) {
    return 'Aucun achat avec le numéro $no.';
  }

  @override
  String get returnLookupOffline =>
      'Pas de connexion internet. Vérifiez le Wi-Fi ou les données mobiles, puis recherchez à nouveau.';

  @override
  String get returnEmptyHint =>
      'Saisissez le numéro d’achat du reçu, comme PUV-43, pour voir ce qui peut être retourné.';

  @override
  String get returnPurchaseNo => 'N° d’achat';

  @override
  String get returnPurchaseDate => 'Date d’achat';

  @override
  String get returnSupplier => 'Fournisseur';

  @override
  String get returnTotalAmount => 'Montant total';

  @override
  String get returnIneligible => 'Non éligible au retour';

  @override
  String returnWindowEnded(int days, String day) {
    return 'Le délai de retour de $days jours de cet achat a pris fin le $day.';
  }

  @override
  String get returnWindowEndedUnknown =>
      'Le délai de retour de cet achat a pris fin.';

  @override
  String get returnAllReturned =>
      'Tout ce qui figure sur cet achat a déjà été retourné.';

  @override
  String get returnProductsPurchased => 'Produits achetés';

  @override
  String get returnSelectToReturn => 'Sélectionnez ceux à retourner.';

  @override
  String returnCounts(String purchased, String returned, String available) {
    return 'Acheté $purchased · Retourné $returned · Disponible $available';
  }

  @override
  String returnUnitPrice(String money) {
    return 'Prix unitaire $money';
  }

  @override
  String get returnQuantity => 'Quantité à retourner';

  @override
  String get returnSelectItem =>
      'Sélectionnez au moins un article à retourner.';

  @override
  String get returnPaymentMode => 'Mode de paiement';

  @override
  String get returnPaymentHelp => 'Où va le remboursement du fournisseur.';

  @override
  String get returnSelectPayment => 'Choisissez un mode de paiement.';

  @override
  String get returnNotesOptional => 'Notes · facultatif';

  @override
  String get returnNotesPlaceholder => 'Pourquoi il est retourné';

  @override
  String returnCtaTo(String amount, String supplier) {
    return 'Retourner $amount à $supplier';
  }

  @override
  String returnCtaAmount(String amount) {
    return 'Retourner $amount';
  }

  @override
  String get returnSubmit => 'Envoyer le retour fournisseur';

  @override
  String returnSubmittedToast(String quantity) {
    return 'Retour fournisseur envoyé. Le stock a baissé de $quantity.';
  }

  @override
  String get returnLookupA11y => 'Recherche de l’achat';

  @override
  String get activityJustNow => 'À l’instant';

  @override
  String activityMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count minutes',
      one: 'Il y a 1 minute',
    );
    return '$_temp0';
  }

  @override
  String activityHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count heures',
      one: 'Il y a 1 heure',
    );
    return '$_temp0';
  }

  @override
  String activityDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count jours',
      one: 'Il y a 1 jour',
    );
    return '$_temp0';
  }

  @override
  String activityMoreChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'et $count autres modifications',
      one: 'et 1 autre modification',
    );
    return '$_temp0';
  }

  @override
  String activityRelated(int count) {
    return 'Activités liées ($count)';
  }

  @override
  String get activityUserName => 'Nom';

  @override
  String get activityUserEmail => 'E-mail';

  @override
  String activityChangeA11y(String field, String from, String to) {
    return '$field, de $from à $to';
  }

  @override
  String get scannerCameraFailed => 'Impossible de démarrer l’appareil photo.';

  @override
  String get productDeleteOffline =>
      'Pas de connexion internet. Le produit n’est pas supprimé.';

  @override
  String get productsChipGroupA11y => 'Afficher';

  @override
  String pfMl(String ml) {
    return '$ml ml';
  }

  @override
  String pfSetSizeBeforeUse(String size) {
    return 'Définissez la taille de $size dans Tailles des doses avant de l’utiliser sur un produit.';
  }

  @override
  String pfSizeBiggerThanBottle(String size, String ml, String bottle) {
    return '$size ($ml ml) est plus grand que cette bouteille ($bottle ml).';
  }

  @override
  String get openingCtaHint => 'Remplissez d’abord les champs manquants.';

  @override
  String get categoryDeleteOffline =>
      'Pas de connexion Internet. La catégorie n’est pas supprimée.';

  @override
  String get portionSavePartialLead =>
      'Toutes les modifications n’ont pas été enregistrées.';

  @override
  String purchaseReceivedAt(String time) {
    return 'reçu à $time';
  }

  @override
  String purchaseLineReturned(String line, String returned) {
    return '$line · $returned retourné(s)';
  }

  @override
  String get draftDiscarding => 'Suppression';

  @override
  String get supplierGone =>
      'Ce fournisseur a été supprimé sur un autre appareil.';

  @override
  String get supplierDeleteOffline =>
      'Pas de connexion Internet. Le fournisseur n’est pas supprimé.';

  @override
  String pfItemNoPrice(String name) {
    return '$name n’a pas encore de prix ni de coût : il ne peut pas faire partie d’une promotion.';
  }

  @override
  String get returnLookupFailed =>
      'Impossible de rechercher cet achat. Recherchez à nouveau.';

  @override
  String purchaseRecordedQuantity(String quantity) {
    return 'Enregistré : $quantity';
  }

  @override
  String get staffAppsTitle => 'Applications';

  @override
  String get staffSomethingWrong => 'Une erreur s’est produite. Réessayez.';

  @override
  String get staffOfflineNothingDeleted =>
      'Pas de connexion Internet. Rien n’a été supprimé.';

  @override
  String get staffOfflineNothingChanged =>
      'Pas de connexion Internet. Rien n’a été modifié.';

  @override
  String get staffPasscodeCantUndo =>
      'Cette action est définitive. Saisissez votre code.';

  @override
  String get staffValueTooLong => 'Une des valeurs est trop longue.';

  @override
  String get staffUnknownCustomer => 'Client inconnu';

  @override
  String staffBusinessCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count établissements',
      one: '1 établissement',
    );
    return '$_temp0';
  }

  @override
  String staffDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String staffRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fiches',
      one: '1 fiche',
    );
    return '$_temp0';
  }

  @override
  String staffSheetSub(String sub, int count) {
    return '$sub · $count';
  }

  @override
  String staffDueOn(String date) {
    return 'échéance $date';
  }

  @override
  String staffAmountDue(String amount) {
    return '$amount à payer';
  }

  @override
  String staffLimitLower(String amount) {
    return 'plafond $amount';
  }

  @override
  String staffNextBilling(String date) {
    return 'Prochaine facturation $date';
  }

  @override
  String staffEnded(String date) {
    return 'Terminé le $date';
  }

  @override
  String get staffAutoRenewOn => 'Renouvellement auto activé';

  @override
  String get staffAutoRenewOff => 'Renouvellement auto désactivé';

  @override
  String get staffAutoRenewOnLower => 'renouvellement auto activé';

  @override
  String get staffAutoRenewOffLower => 'renouvellement auto désactivé';

  @override
  String staffRemoveName(String name) {
    return 'Retirer $name';
  }

  @override
  String staffBackTo(String name) {
    return 'Retour à $name';
  }

  @override
  String staffDotJoin(String first, String second) {
    return '$first · $second';
  }

  @override
  String get staffHomeFiguresA11y => 'Umo à ce jour';

  @override
  String get staffHomeFigCustomers => 'Clients';

  @override
  String get staffHomeFigBusinesses => 'Établissements';

  @override
  String get staffHomeFigBusinessesSub => 'Sur Umo';

  @override
  String get staffHomeFigSubscriptions => 'Abonnements';

  @override
  String staffHomeFigSubscriptionsSub(int count) {
    return 'Actifs · $count en essai';
  }

  @override
  String get staffHomeFigPayments => 'Paiements';

  @override
  String staffHomeFigFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count échoués',
      one: '1 échoué',
    );
    return '$_temp0';
  }

  @override
  String get staffHomeFigNoneFailed => 'Aucun échec';

  @override
  String staffHomeFigA11y(String label, String value, String sub) {
    return '$label, $value, $sub';
  }

  @override
  String get staffHomeLoadErrorTitle => 'Impossible de charger les chiffres';

  @override
  String get staffHomeNeedsAttention => 'À traiter';

  @override
  String get staffHomeOverdueInvoices => 'Factures en retard';

  @override
  String get staffHomeFailedPayments => 'Paiements échoués';

  @override
  String get staffHomeSuspendedCustomers => 'Clients suspendus';

  @override
  String staffHomeAttentionA11y(String label, int count) {
    return '$label, $count';
  }

  @override
  String get staffHomeCaughtUpTitle => 'Tout est à jour';

  @override
  String get staffHomeCaughtUpBody =>
      'Aucune facture en retard, aucun paiement échoué, aucun client suspendu.';

  @override
  String get staffHomeSubscriptions => 'Abonnements';

  @override
  String staffHomeStatusA11y(String status, int count) {
    return 'Abonnements $status, $count';
  }

  @override
  String staffHomeStatusSheetTitle(String status) {
    return 'Abonnements : $status';
  }

  @override
  String get staffHomeNewCustomers => 'Nouveaux clients';

  @override
  String get staffHomeSeeAll => 'Tout voir';

  @override
  String staffHomeNewCustomerA11y(String name, String meta, String date) {
    return '$name, $meta, depuis le $date';
  }

  @override
  String get staffHomeLatestPayments => 'Derniers paiements';

  @override
  String get staffHomeOverdueSub => 'Impayées après l’échéance';

  @override
  String get staffHomeFailedSub => 'Paiements non aboutis';

  @override
  String get staffHomeSuspendedSub => 'Comptes en pause';

  @override
  String get staffHomeOpenCustomers => 'Ouvrir Clients';

  @override
  String get staffHomeWontRenew => 'Ne se renouvellera pas seul';

  @override
  String get staffCustomersExport => 'Exporter les clients';

  @override
  String get staffCustomersSearch => 'Rechercher des clients';

  @override
  String get staffCustomersNoMatch => 'Aucun client ne correspond';

  @override
  String get staffCustomersClearSearchFilters =>
      'Effacer la recherche et les filtres';

  @override
  String get staffCustomersEmptyTitle => 'Aucun client pour l’instant';

  @override
  String get staffCustomersErrorTitle => 'Impossible de charger les clients';

  @override
  String get staffCustomersErrorBody =>
      'Un problème est survenu pendant le chargement des clients.';

  @override
  String staffCustomersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients',
      one: '1 client',
    );
    return '$_temp0';
  }

  @override
  String get staffCustomersNoBusinesses => 'Aucun établissement';

  @override
  String get staffCustomersBusinessesUnavailable =>
      'Établissements indisponibles';

  @override
  String staffCustomersBalance(String balances) {
    return 'Solde $balances';
  }

  @override
  String staffCustomerRowA11y(
    String name,
    String status,
    String codes,
    String businesses,
    String balances,
  ) {
    return '$name, $status, $codes, $businesses, solde $balances';
  }

  @override
  String get staffCustomersFilterTitle => 'Filtrer les clients';

  @override
  String get staffCustomersAccountStatus => 'Statut du compte';

  @override
  String get staffCustomersCurrency => 'Devise';

  @override
  String get staffCustomersShowResults => 'Afficher les résultats';

  @override
  String staffCustomerRecordsOneOwner(int count) {
    return '$count fiches client, un seul titulaire';
  }

  @override
  String get staffCustomerNoContactSaved => 'Aucun contact enregistré';

  @override
  String get staffCustomerBalances => 'Soldes';

  @override
  String get staffCustomerBalance => 'Solde';

  @override
  String staffCustomerLimit(String amount) {
    return 'Plafond $amount';
  }

  @override
  String staffCustomerBusinessesTitle(int count) {
    return 'Établissements · $count';
  }

  @override
  String get staffCustomerNoBusinesses => 'Aucun établissement sur ce compte.';

  @override
  String staffCustomerSubscriptionsTitle(int count) {
    return 'Abonnements · $count';
  }

  @override
  String get staffCustomerSubscriptionTitle => 'Abonnement';

  @override
  String get staffCustomerNoSubscriptions => 'Aucun abonnement.';

  @override
  String get staffCustomerLatestInvoices => 'Dernières factures';

  @override
  String get staffCustomerNoInvoices => 'Aucune facture pour l’instant.';

  @override
  String get staffCustomerLatestPayments => 'Derniers paiements';

  @override
  String get staffCustomerNoPayments => 'Aucun paiement pour l’instant.';

  @override
  String get staffCustomerContacts => 'Contacts';

  @override
  String get staffCustomerPrimary => 'Principal';

  @override
  String get staffCustomerNoContacts => 'Aucun contact enregistré.';

  @override
  String get staffCustomerPaymentMethods => 'Moyens de paiement';

  @override
  String get staffCustomerNoPaymentMethods =>
      'Aucun moyen de paiement enregistré.';

  @override
  String get staffCustomerAccount => 'Compte';

  @override
  String get staffCustomerAccountId => 'ID du compte';

  @override
  String get staffCustomerCurrency => 'Devise';

  @override
  String get staffCustomerBillingAddress => 'Adresse de facturation';

  @override
  String get staffCustomerShippingAddress => 'Adresse de livraison';

  @override
  String get staffCustomerSameAsBilling => 'Identique à la facturation';

  @override
  String get staffCustomerSince => 'Client depuis';

  @override
  String staffCustomerNoteFor(String code) {
    return 'Note · $code';
  }

  @override
  String get staffCustomerBack => 'Retour aux clients';

  @override
  String get staffMethodMobileMoney => 'Mobile money';

  @override
  String get staffMethodCard => 'Carte';

  @override
  String get staffMethodBankTransfer => 'Virement bancaire';

  @override
  String staffMethodExpires(String date) {
    return 'expire le $date';
  }

  @override
  String get staffMethodDefault => 'Par défaut';

  @override
  String get staffMethodVerified => 'Vérifié';

  @override
  String get staffPlansSearch => 'Rechercher des forfaits';

  @override
  String get staffPlansNew => 'Nouveau forfait';

  @override
  String staffPlansCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count forfaits',
      one: '1 forfait',
    );
    return '$_temp0';
  }

  @override
  String get staffPlansErrorTitle => 'Impossible de charger les forfaits';

  @override
  String get staffPlansErrorBody =>
      'Un problème est survenu pendant le chargement des forfaits.';

  @override
  String get staffPlansEmptyTitle => 'Aucun forfait pour l’instant';

  @override
  String staffPlanTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Essai de $count jours',
      one: 'Essai de 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get staffPlanNoTrial => 'Sans essai';

  @override
  String staffPlanRowA11y(
    String name,
    String type,
    String cycle,
    String price,
    String status,
    String trial,
  ) {
    return '$name, $type, $cycle, $price, $status, $trial';
  }

  @override
  String get staffPlanBack => 'Retour aux forfaits';

  @override
  String get staffPlanActions => 'Actions du forfait';

  @override
  String get staffPlanPublic => 'Public';

  @override
  String get staffPlanNotPublic => 'Non public';

  @override
  String staffPlanCycleSetupFee(String cycle, String amount) {
    return '$cycle · Frais d’installation $amount';
  }

  @override
  String staffPlanCycleNoSetupFee(String cycle) {
    return '$cycle · Sans frais d’installation';
  }

  @override
  String get staffPlanCode => 'Code du forfait';

  @override
  String get staffPlanType => 'Type de forfait';

  @override
  String get staffPlanBillingCycle => 'Cycle de facturation';

  @override
  String get staffPlanCurrency => 'Devise';

  @override
  String get staffPlanTrialPeriod => 'Période d’essai';

  @override
  String get staffPlanMaxUsers => 'Utilisateurs max.';

  @override
  String get staffPlanMaxStorage => 'Stockage max.';

  @override
  String staffPlanStorageGb(String size) {
    return '$size Go';
  }

  @override
  String get staffPlanOrdering => 'Ordre';

  @override
  String get staffPlanPublicPlan => 'Forfait public';

  @override
  String get staffPlanDescription => 'Description';

  @override
  String get staffPlanTerms => 'Conditions générales';

  @override
  String get staffPlanFeatures => 'Fonctionnalités';

  @override
  String get staffPlanTiers => 'Paliers de prix';

  @override
  String get staffPlanAddOns => 'Options';

  @override
  String staffPlanFeaturesTitle(int count) {
    return 'Fonctionnalités · $count';
  }

  @override
  String staffPlanFeatureMeta(String type, String order) {
    return '$type · Ordre $order';
  }

  @override
  String get staffPlanHighlighted => 'Mis en avant';

  @override
  String staffPlanTiersTitle(int count) {
    return 'Paliers de prix · $count';
  }

  @override
  String staffPlanTierRange(String min, String max) {
    return '$min – $max';
  }

  @override
  String staffPlanTierFrom(String min) {
    return '$min+';
  }

  @override
  String staffPlanTierRangeA11y(String min, String max) {
    return 'De $min à $max';
  }

  @override
  String staffPlanTierFromA11y(String min) {
    return '$min ou plus';
  }

  @override
  String staffPlanAddOnsTitle(int count) {
    return 'Options · $count';
  }

  @override
  String get staffPlanRecurring => 'Récurrent';

  @override
  String get staffPlanOneTime => 'Ponctuel';

  @override
  String get staffPlanActive => 'Actif';

  @override
  String get staffPlanNotActive => 'Inactif';

  @override
  String get staffPlanGone => 'Ce forfait n’existe plus.';

  @override
  String get staffPlanEdit => 'Modifier le forfait';

  @override
  String get staffPlanDelete => 'Supprimer le forfait';

  @override
  String get staffPlanDeletedToast => 'Forfait supprimé.';

  @override
  String get staffPlanFormUpdate => 'Mettre à jour le forfait';

  @override
  String get staffPlanFormParts => 'Parties du formulaire';

  @override
  String get staffPlanPartDetails => 'Détails';

  @override
  String staffPlanPartFeatures(int count) {
    return 'Fonctionnalités $count';
  }

  @override
  String staffPlanPartTiers(int count) {
    return 'Paliers $count';
  }

  @override
  String staffPlanPartAddOns(int count) {
    return 'Options $count';
  }

  @override
  String staffPlanPartHasErrors(String part) {
    return '$part, contient des erreurs';
  }

  @override
  String get staffPlanName => 'Nom du forfait';

  @override
  String get staffPlanNameRequired => 'Le nom du forfait est obligatoire.';

  @override
  String get staffPlanTypeRequired => 'Le type de forfait est obligatoire.';

  @override
  String get staffPlanCycleRequired =>
      'Le cycle de facturation est obligatoire.';

  @override
  String get staffPlanCurrencyRequired => 'La devise est obligatoire.';

  @override
  String get staffPlanBasePrice => 'Prix de base';

  @override
  String staffPlanBasePriceIn(String code) {
    return 'Prix de base en $code';
  }

  @override
  String get staffPlanBasePriceRequired => 'Le prix de base est obligatoire.';

  @override
  String get staffPlanSetupFeeOptional => 'Frais d’installation · facultatif';

  @override
  String staffPlanSetupFeeIn(String code) {
    return 'Frais d’installation en $code';
  }

  @override
  String get staffPlanAmountPlaceholder => 'montant';

  @override
  String get staffPlanTrialOptional => 'Période d’essai · facultatif';

  @override
  String get staffPlanDaysSuffix => 'jours';

  @override
  String get staffPlanMaxUsersOptional => 'Utilisateurs max. · facultatif';

  @override
  String get staffPlanMaxStorageOptional => 'Stockage max. · facultatif';

  @override
  String get staffPlanGbSuffix => 'Go';

  @override
  String get staffPlanStatusOptional => 'Statut · facultatif';

  @override
  String get staffPlanDescriptionPlaceholder => 'À quoi sert ce forfait';

  @override
  String get staffPlanDescriptionRequired => 'La description est obligatoire.';

  @override
  String get staffPlanTermsOptional => 'Conditions générales · facultatif';

  @override
  String get staffPlanTermsPlaceholder => 'Saisissez les conditions générales';

  @override
  String get staffPlanFeatureName => 'Nom';

  @override
  String get staffPlanFeatureNamePlaceholder => 'ex. Employés';

  @override
  String staffPlanFeatureNameA11y(int index) {
    return 'Nom de la fonctionnalité $index';
  }

  @override
  String staffPlanFeatureFallback(int index) {
    return 'fonctionnalité $index';
  }

  @override
  String get staffPlanFeatureType => 'Type';

  @override
  String staffPlanFeatureTypeOf(String name) {
    return 'Type de $name';
  }

  @override
  String get staffPlanFeatureNameRequired =>
      'Le nom de la fonctionnalité est obligatoire.';

  @override
  String get staffPlanFeatureTypeRequired =>
      'Le type de fonctionnalité est obligatoire.';

  @override
  String get staffPlanFeatureValue => 'Valeur';

  @override
  String get staffPlanFeatureValuePlaceholder => 'ex. 10';

  @override
  String staffPlanFeatureValueOf(String name) {
    return 'Valeur de $name';
  }

  @override
  String get staffPlanFeatureOrder => 'Ordre';

  @override
  String staffPlanFeatureOrderOf(String name) {
    return 'Ordre de $name';
  }

  @override
  String get staffPlanFeatureValueRequired =>
      'La valeur de la fonctionnalité est obligatoire.';

  @override
  String staffPlanHighlightName(String name) {
    return 'Mettre en avant $name';
  }

  @override
  String get staffPlanNoFeatures => 'Aucune fonctionnalité pour l’instant.';

  @override
  String get staffPlanAddFeature => 'Ajouter une fonctionnalité';

  @override
  String get staffPlanTierMin => 'Quantité min.';

  @override
  String get staffPlanTierMaxOptional => 'Max. · facultatif';

  @override
  String get staffPlanTierNoLimit => 'Sans limite';

  @override
  String staffPlanTierMinA11y(int index) {
    return 'Quantité min. du palier $index';
  }

  @override
  String staffPlanTierMaxA11y(int index) {
    return 'Quantité max. du palier $index';
  }

  @override
  String staffPlanTierRemove(int index) {
    return 'Retirer le palier $index';
  }

  @override
  String get staffPlanTierMinError =>
      'La quantité min. doit être d’au moins 1.';

  @override
  String get staffPlanTierUnitPrice => 'Prix unitaire';

  @override
  String staffPlanTierUnitPriceA11y(int index, String code) {
    return 'Prix unitaire du palier $index en $code';
  }

  @override
  String get staffPlanTierUnitPriceRequired =>
      'Le prix unitaire est obligatoire.';

  @override
  String get staffPlanDescriptionOptional => 'Description · facultatif';

  @override
  String get staffPlanTierDescriptionPlaceholder => 'À qui s’adresse ce palier';

  @override
  String staffPlanTierDescriptionA11y(int index) {
    return 'Description du palier $index';
  }

  @override
  String get staffPlanNoTiers => 'Aucun palier de prix pour l’instant.';

  @override
  String get staffPlanAddTier => 'Ajouter un palier';

  @override
  String get staffPlanAddOnNamePlaceholder => 'ex. Appareil POS supplémentaire';

  @override
  String staffPlanAddOnNameA11y(int index) {
    return 'Nom de l’option $index';
  }

  @override
  String staffPlanAddOnFallback(int index) {
    return 'option $index';
  }

  @override
  String get staffPlanAddOnNameRequired =>
      'Le nom de l’option est obligatoire.';

  @override
  String get staffPlanAddOnPrice => 'Prix';

  @override
  String staffPlanAddOnPriceA11y(String name, String code) {
    return 'Prix de $name en $code';
  }

  @override
  String get staffPlanAddOnPriceRequired => 'Le prix est obligatoire.';

  @override
  String get staffPlanAddOnDescriptionPlaceholder => 'Ce qu’elle ajoute';

  @override
  String staffPlanAddOnDescriptionA11y(String name) {
    return 'Description de $name';
  }

  @override
  String staffPlanAddOnRecurringA11y(String name) {
    return '$name est récurrente';
  }

  @override
  String staffPlanAddOnActiveA11y(String name) {
    return '$name est active';
  }

  @override
  String get staffPlanNoAddOns => 'Aucune option pour l’instant.';

  @override
  String get staffPlanAddAddOn => 'Ajouter une option';

  @override
  String get staffPlanCreate => 'Créer le forfait';

  @override
  String get staffPlanCreatedToast => 'Forfait créé.';

  @override
  String get staffPlanUpdatedToast => 'Forfait mis à jour.';

  @override
  String get staffAppsSearch => 'Rechercher des applications';

  @override
  String get staffAppsNew => 'Nouvelle application';

  @override
  String staffAppsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications',
      one: '1 application',
    );
    return '$_temp0';
  }

  @override
  String get staffAppsErrorTitle => 'Impossible de charger les applications';

  @override
  String get staffAppsErrorBody =>
      'Un problème est survenu pendant le chargement des applications.';

  @override
  String get staffAppsEmptyTitle => 'Aucune application pour l’instant';

  @override
  String staffAppRowA11y(String name, String code, String platforms) {
    return '$name, code $code, $platforms';
  }

  @override
  String get staffAppCode => 'Code';

  @override
  String get staffAppLinks => 'Liens';

  @override
  String get staffAppOpenLink => 'Ouvrir';

  @override
  String get staffAppVersions => 'Versions';

  @override
  String get staffAppEdit => 'Modifier l’application';

  @override
  String get staffAppDelete => 'Supprimer l’application';

  @override
  String get staffAppName => 'Nom';

  @override
  String get staffAppNameRequired => 'Le nom est obligatoire.';

  @override
  String get staffAppCodeRequired => 'Le code est obligatoire.';

  @override
  String get staffAppPlatform => 'Plateforme';

  @override
  String get staffAppPlatformRequired => 'La plateforme est obligatoire.';

  @override
  String staffAppPlatformForLinkA11y(int index) {
    return 'Plateforme du lien $index';
  }

  @override
  String get staffAppLink => 'Lien';

  @override
  String get staffAppLinkPlaceholder => 'https://';

  @override
  String get staffAppLinkRequired => 'Le lien est obligatoire.';

  @override
  String get staffAppLinkInvalid =>
      'Saisissez un lien qui commence par https://';

  @override
  String get staffAppAddLink => 'Ajouter un lien';

  @override
  String staffAppRemoveLinkA11y(int index) {
    return 'Retirer le lien $index';
  }

  @override
  String get staffAppFormUpdate => 'Mettre à jour l’application';

  @override
  String get staffAppFormAdd => 'Ajouter l’application';

  @override
  String get staffAppCreatedToast => 'Application créée.';

  @override
  String get staffAppUpdatedToast => 'Application mise à jour.';

  @override
  String get staffAppDeletedToast => 'Application supprimée.';

  @override
  String get staffAppDeleteBlocked =>
      'Cette application a des versions ou des appareils et ne peut pas être supprimée.';

  @override
  String get staffAppCodeTaken => 'Une application avec ce code existe déjà.';

  @override
  String get staffAppPlatformTaken =>
      'Chaque plateforme ne peut avoir qu’un lien.';

  @override
  String get staffVersionsSegmentsA11y => 'Règles de version';

  @override
  String get staffVersionPolicy => 'Règle de version';

  @override
  String get staffVersionAllowance => 'Dérogation de version';

  @override
  String get staffVersionsSearch => 'Rechercher des versions';

  @override
  String get staffVersionsBack => 'Retour aux applications';

  @override
  String get staffVersionBackToVersions => 'Retour aux versions';

  @override
  String staffVersionPoliciesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count règles de version',
      one: '1 règle de version',
    );
    return '$_temp0';
  }

  @override
  String staffVersionAllowancesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dérogations de version',
      one: '1 dérogation de version',
    );
    return '$_temp0';
  }

  @override
  String get staffVersionNoPolicies => 'Aucune règle de version pour l’instant';

  @override
  String get staffVersionNoAllowances =>
      'Aucune dérogation de version pour l’instant';

  @override
  String get staffVersionAddPolicy => 'Ajouter une règle de version';

  @override
  String get staffVersionAddAllowance => 'Ajouter une dérogation de version';

  @override
  String get staffVersionNewPolicy => 'Nouvelle règle de version';

  @override
  String get staffVersionNewAllowance => 'Nouvelle dérogation de version';

  @override
  String get staffVersionUpdatePolicy => 'Mettre à jour la règle de version';

  @override
  String get staffVersionUpdateAllowance =>
      'Mettre à jour la dérogation de version';

  @override
  String staffVersionMinVersion(String version) {
    return 'Version min. $version';
  }

  @override
  String staffVersionVersion(String version) {
    return 'Version $version';
  }

  @override
  String staffVersionPolicyLabel(String version) {
    return 'règle de version $version';
  }

  @override
  String staffVersionAllowanceLabel(String version) {
    return 'dérogation de version $version';
  }

  @override
  String staffVersionWhen(String from, String to) {
    return '$from → $to';
  }

  @override
  String get staffVersionNoEnd => 'sans fin';

  @override
  String staffVersionRowA11y(String title, String status, String when) {
    return '$title, $status, $when';
  }

  @override
  String get staffVersionActiveLower => 'active';

  @override
  String get staffVersionInactiveLower => 'inactive';

  @override
  String get staffVersionActive => 'Active';

  @override
  String get staffVersionInactive => 'Inactive';

  @override
  String get staffVersionMandatory => 'Obligatoire';

  @override
  String get staffVersionNotMandatory => 'Facultative';

  @override
  String get staffVersionMinAcceptable => 'Version minimale acceptée';

  @override
  String get staffVersionMinAcceptableRequired =>
      'La version minimale acceptée est obligatoire.';

  @override
  String get staffVersionExpression => 'Expression de version';

  @override
  String get staffVersionExpressionRequired =>
      'L’expression de version est obligatoire.';

  @override
  String get staffVersionExpressionInvalid =>
      'Utilisez une version comme 2.2.4 ou 2.2.*.';

  @override
  String get staffVersionScope => 'Portée';

  @override
  String get staffVersionScopeRequired => 'La portée est obligatoire.';

  @override
  String get staffVersionDevice => 'Appareil';

  @override
  String get staffVersionUser => 'Utilisateur';

  @override
  String get staffVersionPickDevice => 'Choisir un appareil';

  @override
  String get staffVersionPickUser => 'Choisir un utilisateur';

  @override
  String get staffVersionDeviceRequired => 'L’appareil est obligatoire.';

  @override
  String get staffVersionUserRequired => 'L’utilisateur est obligatoire.';

  @override
  String get staffVersionNotPicked => 'non choisi';

  @override
  String get staffVersionSearchDevices => 'Rechercher des appareils';

  @override
  String get staffVersionSearchUsers => 'Rechercher des utilisateurs';

  @override
  String get staffVersionEffectiveFrom => 'En vigueur à partir du';

  @override
  String get staffVersionEffectiveFromRequired =>
      'La date de début est obligatoire.';

  @override
  String get staffVersionEffectiveTo => 'En vigueur jusqu’au';

  @override
  String get staffVersionEffectiveToOptional =>
      'En vigueur jusqu’au · facultatif';

  @override
  String get staffVersionPickDateTime => 'Choisir une date et une heure';

  @override
  String get staffVersionNotSet => 'non défini';

  @override
  String get staffVersionNoEndDate => 'Sans date de fin';

  @override
  String get staffVersionNoEndDateLower => 'sans date de fin';

  @override
  String get staffVersionStatus => 'Statut';

  @override
  String get staffVersionNotes => 'Notes';

  @override
  String get staffVersionReason => 'Motif';

  @override
  String get staffVersionNotesOptional => 'Notes · facultatif';

  @override
  String get staffVersionReasonOptional => 'Motif · facultatif';

  @override
  String get staffVersionNotesPlaceholder => 'Saisissez une note';

  @override
  String get staffVersionReasonPlaceholder => 'Saisissez le motif';

  @override
  String get staffVersionActivate => 'Activer';

  @override
  String get staffVersionDeactivate => 'Désactiver';

  @override
  String get staffVersionDeletePolicy => 'Supprimer la règle de version';

  @override
  String get staffVersionDeleteAllowance =>
      'Supprimer la dérogation de version';

  @override
  String staffVersionActivateTitle(String label) {
    return 'Activer la $label ?';
  }

  @override
  String staffVersionDeactivateTitle(String label) {
    return 'Désactiver la $label ?';
  }

  @override
  String get staffVersionDeactivateBody =>
      'Elle ne s’applique plus jusqu’à ce que vous la réactiviez. Saisissez votre code.';

  @override
  String get staffVersionActivateBody =>
      'Elle s’applique de nouveau selon ses dates. Saisissez votre code.';

  @override
  String get staffVersionPolicyCreatedToast => 'Règle de version créée.';

  @override
  String get staffVersionPolicyUpdatedToast => 'Règle de version mise à jour.';

  @override
  String get staffVersionPolicyDeletedToast => 'Règle de version supprimée.';

  @override
  String get staffVersionPolicyActivatedToast => 'Règle de version activée.';

  @override
  String get staffVersionPolicyDeactivatedToast =>
      'Règle de version désactivée.';

  @override
  String get staffVersionAllowanceCreatedToast =>
      'Dérogation de version créée.';

  @override
  String get staffVersionAllowanceUpdatedToast =>
      'Dérogation de version mise à jour.';

  @override
  String get staffVersionAllowanceDeletedToast =>
      'Dérogation de version supprimée.';

  @override
  String get staffVersionAllowanceActivatedToast =>
      'Dérogation de version activée.';

  @override
  String get staffVersionAllowanceDeactivatedToast =>
      'Dérogation de version désactivée.';

  @override
  String get staffDateTimeQuickDates => 'Dates rapides';

  @override
  String get staffDateTimeTomorrow => 'Demain';

  @override
  String get staffDateTimeKeepsApplying => 'Reste en vigueur';

  @override
  String get staffDateTimeDate => 'Date';

  @override
  String get staffDateTimeTime => 'Heure';

  @override
  String get staffDateTimeHour => 'Heure';

  @override
  String get staffDateTimeMinute => 'Minute';

  @override
  String get staffDateTimeUseNoEnd => 'Sans date de fin';

  @override
  String staffDateTimeValue(String date, String time) {
    return '$date · $time';
  }

  @override
  String staffDateTimeRowA11y(String label, String value) {
    return '$label, $value';
  }

  @override
  String get staffResourcesSearch => 'Rechercher des ressources';

  @override
  String get staffResourcesNew => 'Nouvelle ressource';

  @override
  String get staffResourcesBack => 'Retour aux ressources';

  @override
  String get staffResourcesDateAdded => 'Date d’ajout';

  @override
  String staffResourcesDateAddedA11y(String period) {
    return 'Date d’ajout, $period. Modifier';
  }

  @override
  String get staffResourcesClearSearchDate => 'Effacer la recherche et la date';

  @override
  String get staffResourcesNoneInPeriod =>
      'Aucune ressource ajoutée sur cette période';

  @override
  String get staffResourcesEmptyTitle => 'Aucune ressource pour l’instant';

  @override
  String get staffResourcesErrorTitle => 'Impossible de charger les ressources';

  @override
  String get staffResourcesErrorBody =>
      'Un problème est survenu pendant le chargement des ressources.';

  @override
  String staffResourcesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ressources',
      one: '1 ressource',
    );
    return '$_temp0';
  }

  @override
  String staffResourceChildren(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enfants',
      one: '1 enfant',
    );
    return '$_temp0';
  }

  @override
  String get staffResourceNoLink => 'Sans lien';

  @override
  String get staffResourceNoLinkHash => 'Sans lien (#)';

  @override
  String staffResourceRowA11y(String name, String meta, String policy) {
    return '$name, $meta, $policy';
  }

  @override
  String staffResourceChildA11y(String name, String parent, String meta) {
    return '$name, enfant de $parent, $meta';
  }

  @override
  String staffResourceShowChildren(int count, String name) {
    return 'Afficher les $count ressources enfants de $name';
  }

  @override
  String staffResourceHideChildren(int count, String name) {
    return 'Masquer les $count ressources enfants de $name';
  }

  @override
  String get staffResourceName => 'Nom';

  @override
  String get staffResourceParent => 'Parent';

  @override
  String get staffResourceType => 'Type';

  @override
  String get staffResourceAlias => 'Alias';

  @override
  String get staffResourcePolicyType => 'Type de règle';

  @override
  String get staffResourceIcon => 'Icône';

  @override
  String get staffResourceOrdering => 'Ordre';

  @override
  String get staffResourceDescription => 'Description';

  @override
  String get staffResourcePermissionTypes => 'Types d’autorisation';

  @override
  String get staffResourceEdit => 'Modifier la ressource';

  @override
  String get staffResourceAddChild => 'Ajouter une ressource enfant';

  @override
  String get staffResourceSwitchPolicy => 'Changer le type de règle';

  @override
  String get staffResourceDelete => 'Supprimer la ressource';

  @override
  String get staffResourceFormChild => 'Nouvelle ressource enfant';

  @override
  String get staffResourceFormUpdate => 'Mettre à jour la ressource';

  @override
  String get staffResourceFormAdd => 'Ajouter la ressource';

  @override
  String staffResourceUnder(String parent) {
    return 'Sous $parent';
  }

  @override
  String get staffResourceNameRequired => 'Le nom est obligatoire.';

  @override
  String get staffResourceTypeRequired =>
      'Le type de ressource est obligatoire.';

  @override
  String get staffResourcePolicyTypeRequired =>
      'Le type de règle est obligatoire.';

  @override
  String get staffResourceAliasRequired => 'L’alias est obligatoire.';

  @override
  String get staffResourceIconOptional => 'Icône · facultatif';

  @override
  String get staffResourceOrderingError => 'L’ordre doit être 0 ou plus.';

  @override
  String get staffResourceDescriptionOptional => 'Description · facultatif';

  @override
  String get staffResourceDescriptionPlaceholder => 'Saisissez une description';

  @override
  String get staffResourceAddedToast => 'Ressource ajoutée.';

  @override
  String get staffResourceUpdatedToast => 'Ressource mise à jour.';

  @override
  String get staffResourceDeletedToast => 'Ressource supprimée.';

  @override
  String staffResourceDeleteChildren(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ses $count ressources enfants passent au premier niveau.',
      one: 'Sa ressource enfant passe au premier niveau.',
    );
    return '$_temp0';
  }

  @override
  String staffResourceSwitchTitle(String name, String type) {
    return 'Passer $name en $type ?';
  }

  @override
  String get staffResourceSwitchBody =>
      'Toutes ses autorisations sont remplacées. Saisissez votre code.';

  @override
  String get staffResourceSwitchWarning =>
      'Changer le type de règle remplace toutes les autorisations de cette ressource par celles ci-dessous.';

  @override
  String get staffResourcePermissions => 'Autorisations';

  @override
  String get staffResourceUsersPermissions =>
      'Utilisateurs et leurs autorisations';

  @override
  String get staffResourceRolesPermissions => 'Rôles et leurs autorisations';

  @override
  String get staffResourceAddUser => 'Ajouter un utilisateur';

  @override
  String get staffResourceAddRole => 'Ajouter un rôle';

  @override
  String get staffResourceUser => 'Utilisateur';

  @override
  String get staffResourceRole => 'Rôle';

  @override
  String staffResourceUserN(int index) {
    return 'Utilisateur $index';
  }

  @override
  String staffResourceRoleN(int index) {
    return 'Rôle $index';
  }

  @override
  String staffResourcePermissionsFor(String who) {
    return 'Autorisations de $who';
  }

  @override
  String get staffResourceNothingToAssign => 'Rien à attribuer.';

  @override
  String get staffResourcePolicySwitchedToast => 'Type de règle changé.';

  @override
  String get staffPermTypesTitle => 'Types d’autorisation';

  @override
  String staffPermTypesOnlyOn(String resource) {
    return 'Uniquement sur $resource';
  }

  @override
  String staffPermTypesOnlyOnA11y(String resource) {
    return 'Types d’autorisation uniquement sur $resource';
  }

  @override
  String get staffPermTypesUmoStaff => 'Équipe Umo';

  @override
  String get staffPermTypesNone => 'Aucun pour l’instant.';

  @override
  String get staffPermTypesNew => 'Nouveau type d’autorisation';

  @override
  String staffPermTypesOn(String resource) {
    return 'Sur $resource';
  }

  @override
  String get staffPermTypesName => 'Nom';

  @override
  String get staffPermTypesNameRequired => 'Le nom est obligatoire.';

  @override
  String get staffPermTypesNameTooLong =>
      'Le nom doit compter 45 caractères au plus.';

  @override
  String get staffPermTypesDuplicate => 'Ce type d’autorisation existe déjà.';

  @override
  String staffPermTypesSavedAs(String code) {
    return 'Enregistré sous $code';
  }

  @override
  String get staffPermTypesAdd => 'Ajouter le type d’autorisation';

  @override
  String staffPermTypesRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String staffPermTypesRemoveBody(String resource) {
    return 'Tous les rôles et utilisateurs le perdent sur $resource. Saisissez votre code.';
  }

  @override
  String get staffPermTypesCreatedToast => 'Type d’autorisation créé.';

  @override
  String get staffPermTypesDeletedToast => 'Type d’autorisation supprimé.';

  @override
  String get staffPermTypesErrorTitle =>
      'Impossible de charger les types d’autorisation';

  @override
  String get staffAppsLoadingA11y => 'Chargement des applications';

  @override
  String get staffAppGone => 'Cette application n’existe plus.';

  @override
  String staffAppOpenForA11y(String name, String platform) {
    return 'Ouvrir $name pour $platform';
  }

  @override
  String get staffAppPlatformsError => 'Impossible de charger les plateformes';

  @override
  String staffAppLinkFieldA11y(int index) {
    return 'Lien $index';
  }

  @override
  String get staffVersionsLoadingA11y => 'Chargement des versions';

  @override
  String get staffVersionsErrorTitle => 'Impossible de charger les versions';

  @override
  String staffVersionScopeTarget(String scope, String name) {
    return '$scope · $name';
  }

  @override
  String staffVersionAllowanceRowA11y(
    String title,
    String scope,
    String name,
    String status,
    String when,
  ) {
    return '$title, $scope $name, $status, $when';
  }

  @override
  String get staffVersionPolicyGone => 'Cette règle de version n’existe plus.';

  @override
  String get staffVersionAllowanceGone =>
      'Cette dérogation de version n’existe plus.';

  @override
  String get staffVersionActivating => 'Activation';

  @override
  String get staffVersionDeactivating => 'Désactivation';

  @override
  String get staffVersionDevicesLoadingA11y => 'Chargement des appareils';

  @override
  String get staffVersionUsersLoadingA11y => 'Chargement des utilisateurs';

  @override
  String get staffVersionDevicesError => 'Impossible de charger les appareils';

  @override
  String get staffVersionUsersError => 'Impossible de charger les utilisateurs';

  @override
  String get staffVersionNoDevices => 'Aucun appareil pour l’instant';

  @override
  String get staffVersionNoUsers => 'Aucun utilisateur pour l’instant';

  @override
  String staffVersionDevicesNoMatch(String query) {
    return 'Aucun appareil ne correspond à « $query »';
  }

  @override
  String staffVersionUsersNoMatch(String query) {
    return 'Aucun utilisateur ne correspond à « $query »';
  }

  @override
  String get staffVersionMinAcceptablePlaceholder => 'ex. 2.4.0';

  @override
  String get staffVersionExpressionPlaceholder => 'ex. 2.2.4 ou 2.2.*';

  @override
  String get staffVersionScopesError => 'Impossible de charger les portées';

  @override
  String get staffVersionFormLoadingA11y => 'Chargement de la version';

  @override
  String get staffCustomersLoadingA11y => 'Chargement des clients';

  @override
  String get staffCustomerLoadingA11y => 'Chargement du client';

  @override
  String get staffCustomerBusinesses => 'Établissements';

  @override
  String get staffCustomersColName => 'Nom';

  @override
  String get staffCustomersColCode => 'Code client';

  @override
  String get staffCustomersColCreditLimit => 'Limite de crédit';

  @override
  String get staffCustomersColNote => 'Note';

  @override
  String get staffCustomersColStatus => 'Statut';

  @override
  String get staffPlanFormLoadingA11y => 'Chargement du formulaire du forfait';

  @override
  String get staffPlanFormStatusA11y => 'Statut';

  @override
  String staffPlanCurrencyA11y(String code, String name) {
    return '$code, $name';
  }

  @override
  String staffPlanPartFeaturesA11y(int count) {
    return 'Fonctionnalités, $count';
  }

  @override
  String staffPlanPartTiersA11y(int count) {
    return 'Paliers, $count';
  }

  @override
  String staffPlanPartAddOnsA11y(int count) {
    return 'Options, $count';
  }

  @override
  String get staffPlansLoadingA11y => 'Chargement des forfaits';

  @override
  String get staffPlanLoadingA11y => 'Chargement du forfait';

  @override
  String get staffPlanRefreshStaleBody =>
      'Ce forfait n’est peut-être pas à jour.';

  @override
  String staffPlanSetupFeeLine(String amount) {
    return 'Frais d’installation $amount';
  }

  @override
  String get staffPlanNoSetupFee => 'Sans frais d’installation';

  @override
  String get staffResourceGone => 'Cette ressource n’existe plus.';

  @override
  String get staffResourcesLoadingA11y => 'Chargement des ressources';

  @override
  String get staffResourceSwitching => 'Changement en cours';

  @override
  String get staffResourceSwitchSameHint =>
      'Choisissez un autre type de politique';

  @override
  String get staffResourceNoScopes =>
      'Aucun type de permission sur cette ressource pour l’instant.';

  @override
  String get staffPermTypesRemoving => 'Suppression';

  @override
  String get staffPermTypesGone => 'Ce type de permission n’existe plus.';

  @override
  String get staffPermTypesLoadingA11y => 'Chargement des types de permission';

  @override
  String staffHomeNextBillingLower(String date) {
    return 'prochaine facturation $date';
  }

  @override
  String staffHomeEndsLower(String date) {
    return 'se termine $date';
  }

  @override
  String staffHomeEndedLower(String date) {
    return 'terminé $date';
  }

  @override
  String get staffHomeListLoading => 'Chargement de la liste';

  @override
  String get staffHomeSheetEmpty => 'Rien pour le moment.';

  @override
  String get staffCustomerRefreshStaleBody =>
      'Ce client n’est peut-être pas à jour.';
}
