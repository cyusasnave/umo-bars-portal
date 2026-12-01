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
}
