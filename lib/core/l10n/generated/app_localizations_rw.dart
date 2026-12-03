// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kinyarwanda (`rw`).
class AppLocalizationsRw extends AppLocalizations {
  AppLocalizationsRw([String locale = 'rw']) : super(locale);

  @override
  String get appName => 'Umo Portal';

  @override
  String get tabHome => 'Ahabanza';

  @override
  String get tabInventory => 'Ububiko';

  @override
  String get tabFinance => 'Imari';

  @override
  String get tabAdmin => 'Ubuyobozi';

  @override
  String get tabReports => 'Raporo';

  @override
  String get tabCustomers => 'Abakiriya';

  @override
  String get tabPlans => 'Gahunda';

  @override
  String get tabApps => 'Porogaramu';

  @override
  String get tabResources => 'Imitungo';

  @override
  String get titleAdministration => 'Ubuyobozi';

  @override
  String get back => 'Subira inyuma';

  @override
  String get cancel => 'Funga';

  @override
  String get close => 'Funga';

  @override
  String get settings => 'Igenamiterere';

  @override
  String get search => 'Shakisha';

  @override
  String get tryAgain => 'Ongera ugerageze';

  @override
  String get noConnectionTitle => 'Nta murandasi';

  @override
  String get noConnectionBody =>
      'Umo ikeneye murandasi kugira ngo yerekane imibare yawe. Imibare ya mbere ntibikwa kuri iyi telefoni.';

  @override
  String get errorTitle => 'Ntibyashobotse gufungura';

  @override
  String get errorBody => 'Seriveri ntiyasubije. Nta cyahindutse.';

  @override
  String get screenComingSoon => 'Iyi paji izubakwa nyuma.';

  @override
  String authStepOf(int current, int total) {
    return '$current kuri $total';
  }

  @override
  String authStepOfA11y(int current, int total) {
    return 'Intambwe ya $current kuri $total';
  }

  @override
  String get authBackToSignIn => 'Subira ku kwinjira';

  @override
  String get authSignIn => 'Injira';

  @override
  String get authSignOut => 'Sohoka';

  @override
  String get authPhoneLabel => 'Nimero ya telefoni';

  @override
  String get authPhonePlaceholder => '0788 123 456';

  @override
  String get authPhoneErrorPrefix =>
      'Nimero za telefoni zo mu Rwanda zitangirwa na 07.';

  @override
  String get authPhoneErrorIncomplete =>
      'Andika imibare 10 yose, nka 0788 123 456.';

  @override
  String authPhoneDigitsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hasigaye imibare $count.',
      one: 'Hasigaye umubare 1.',
    );
    return '$_temp0';
  }

  @override
  String get authPhoneWrongOperator =>
      'Nimero za telefoni zo mu Rwanda zitangirwa na 072, 073, 078 cyangwa 079.';

  @override
  String get authPhoneLooksRight => 'Ni byo';

  @override
  String get authPasswordLabel => 'Ijambo ry’ibanga';

  @override
  String get authNewPasswordLabel => 'Ijambo ry’ibanga rishya';

  @override
  String get authTypeItAgainLabel => 'Ryandike nanone';

  @override
  String get authShowPassword => 'Erekana ijambo ry’ibanga';

  @override
  String get authHidePassword => 'Hisha ijambo ry’ibanga';

  @override
  String authPasswordRuleLength(int count) {
    return 'Nibura inyuguti $count';
  }

  @override
  String get authPasswordRuleMatch => 'Amagambo y’ibanga yombi arahuye';

  @override
  String get authCheckMessagesTitle => 'Reba ubutumwa bwawe';

  @override
  String get authCodeFieldLabel => 'Kode y’imibare 6';

  @override
  String get authCodeWrong =>
      'Iyo kode si yo. Reba ubutumwa wongere ugerageze.';

  @override
  String get authCodeChecking => 'Turimo kugenzura kode';

  @override
  String authCodeExpiresIn(String time) {
    return 'Kode irarangira mu $time';
  }

  @override
  String authResendIn(String time) {
    return 'Ongera wohereze kode mu $time';
  }

  @override
  String get authResendCode => 'Ongera wohereze kode';

  @override
  String get authCodeExpiredLead => 'Iyi kode yarangiye.';

  @override
  String authCodeExpiredBody(String phone) {
    return 'Kode imara iminota 5. Turakoherereza indi nshya kuri $phone.';
  }

  @override
  String get authSendNewCode => 'Ohereza kode nshya';

  @override
  String get authCreatePasscodeTitle => 'Shyiraho umubare w’ibanga';

  @override
  String get authCreatePasscodeSubtitle =>
      'Imibare 4 yo gufungura Umo kuri iyi telefoni no kwemeza gusiba no kwishyura.';

  @override
  String get authEnterAgainTitle => 'Ongera uwandike';

  @override
  String get authEnterAgainSubtitle =>
      'Kugira ngo tumenye ko ari wo washakaga.';

  @override
  String get authPasscodeMismatch =>
      'Ntibihuye. Ongera uhitemo umubare w’ibanga.';

  @override
  String get authSavingPasscode => 'Turimo kubika umubare w’ibanga';

  @override
  String authPasscodeDigitsEntered(int count, int total) {
    return 'Imibare $count kuri $total yanditswe';
  }

  @override
  String get authDeleteLastDigit => 'Siba umubare wa nyuma';

  @override
  String get authNoConnectionLead => 'Nta murandasi.';

  @override
  String get authNoConnectionSignInBody =>
      'Umo ikeneye murandasi kugira ngo ikwinjize. Reba Wi-Fi cyangwa data za telefoni.';

  @override
  String get authSessionEnded => 'Igihe cyawe cyarangiye. Ongera winjire.';

  @override
  String get authAccountUnlocked => 'Konti yafunguwe';

  @override
  String get accountLockedTitle => 'Konti yawe irafunze';

  @override
  String accountLockedBody(String phone) {
    return 'Ibi biba iyo wagerageje inshuro nyinshi bitari byo, cyangwa iyo ubucuruzi bwawe buyifunze. Dushobora kohereza kode kuri $phone kugira ngo uyifungure.';
  }

  @override
  String get accountLockedYourPhone => 'telefoni yawe';

  @override
  String get accountLockedCardTitle => 'Yafunzwe n’ubucuruzi bwawe?';

  @override
  String get accountLockedCardBody =>
      'Icyo gihe kode ntizakora. Saba nyir’ubucuruzi cyangwa umuyobozi kugufungurira muri Ubuyobozi › Abakozi.';

  @override
  String get accountLockedSendCode => 'Ohereza kode yo gufungura';

  @override
  String get accountLockedNoConnectionBody =>
      'Umo ikeneye murandasi kugira ngo yohereze kode. Reba Wi-Fi cyangwa data za telefoni.';

  @override
  String accountLockedCodeSubtitle(String phone) {
    return 'Andika kode y’imibare 6 twohereje kuri $phone kugira ngo ufungure konti yawe.';
  }

  @override
  String firstSignInCodeSubtitle(String phone) {
    return 'Ni ubwa mbere kuri iyi konti? Twohereje kode y’imibare 6 kuri $phone kugira ngo twemeze ko ari wowe.';
  }

  @override
  String get firstSignInCodeNotSent => 'Ntitwashoboye kohereza kode yawe.';

  @override
  String get firstSignInCodeNotSentOffline =>
      'Ntitwashoboye kohereza kode yawe. Reba Wi-Fi cyangwa data za telefoni, hanyuma wongere ugerageze.';

  @override
  String get firstSignInPasswordTitle => 'Hitamo ijambo ry’ibanga';

  @override
  String get firstSignInPasswordSubtitle =>
      'Rirasimbura iry’agateganyo ubucuruzi bwawe bwaguhaye.';

  @override
  String get firstSignInSavePassword => 'Bika ijambo ry’ibanga';

  @override
  String get firstSignInSavingPassword => 'Turimo kubika';

  @override
  String get firstSignInPasswordOffline =>
      'Ijambo ry’ibanga rishya ntiriramo kubikwa. Reba Wi-Fi cyangwa data za telefoni, hanyuma wongere ugerageze.';

  @override
  String get firstSignInPasscodeOffline =>
      'Nta murandasi. Umubare w’ibanga ntiwabitswe.';

  @override
  String get forgotPasswordTitle => 'Wibagiwe ijambo ry’ibanga?';

  @override
  String get forgotPasswordSubtitle =>
      'Turakoherereza kode kuri nimero ya telefoni iri kuri konti yawe.';

  @override
  String get forgotPasswordSendCode => 'Ohereza kode';

  @override
  String get forgotPasswordNoConnectionBody =>
      'Umo ikeneye murandasi kugira ngo ihindure ijambo ry’ibanga. Reba Wi-Fi cyangwa data za telefoni.';

  @override
  String forgotPasswordCodeSubtitle(String phone) {
    return 'Andika kode y’imibare 6 twohereje kuri $phone.';
  }

  @override
  String get forgotPasswordNewTitle => 'Hitamo ijambo ry’ibanga rishya';

  @override
  String get forgotPasswordNewSubtitle =>
      'Ni ryo uzajya winjiza guhera ubu. Umubare w’ibanga ntuhinduka.';

  @override
  String get forgotPasswordSave => 'Bika ijambo ry’ibanga rishya';

  @override
  String get forgotPasswordDoneTitle => 'Ijambo ry’ibanga ryahinduwe';

  @override
  String get forgotPasswordDoneBody =>
      'Injira ukoresheje ijambo ry’ibanga rishya. Izindi telefoni zinjiye kuri iyi konti zizasabwa kongera kwinjira.';

  @override
  String get noBusinessTitle => 'Ntabwo uri mu bucuruzi na bumwe';

  @override
  String noBusinessBody(String phone) {
    return 'Saba nyir’ubucuruzi cyangwa umuyobozi kongeramo $phone nk’umukozi muri Umo. Hanyuma wongere urebe hano.';
  }

  @override
  String noBusinessSignedInAs(String name) {
    return 'Winjiye nka $name';
  }

  @override
  String get noBusinessCheckAgain => 'Ongera urebe';

  @override
  String get noBusinessChecking => 'Turimo kureba';

  @override
  String get noBusinessStillNone =>
      'Ntabwo uragera mu bucuruzi. Ongera urebe bamaze kukongeramo.';

  @override
  String get noBusinessOffline =>
      'Nta murandasi. Reba Wi-Fi cyangwa data za telefoni, hanyuma wongere urebe.';

  @override
  String get sessionExpirySheetLabel => 'Kwinjira kwawe kugiye kurangira';

  @override
  String get sessionExpiryTitle => 'Uracyahari?';

  @override
  String sessionExpiryBody(String time) {
    return 'Kwinjira kwawe kurarangira mu $time ku bw’umutekano. Guma winjiye ukomeze akazi; ntacyo wanditse gitakara.';
  }

  @override
  String get sessionExpiryProgressLabel => 'Igihe gisigaye';

  @override
  String sessionExpirySecondsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hasigaye amasegonda $count',
      one: 'Hasigaye isegonda 1',
    );
    return '$_temp0';
  }

  @override
  String get sessionExpiryStay => 'Guma winjiye';

  @override
  String get sessionExpiryNoConnectionBody =>
      'Umo ikeneye murandasi kugira ngo ugume winjiye. Reba Wi-Fi cyangwa data za telefoni.';

  @override
  String get setupBusinessTitleFirst => 'Ibyerekeye ubucuruzi bwawe';

  @override
  String get setupAddAnotherBusiness => 'Ongeraho ubundi bucuruzi';

  @override
  String get setupBusinessTitleEdit => 'Hindura ubucuruzi';

  @override
  String get setupLogoTitleEmpty => 'Ongeraho ikirango cyawe';

  @override
  String get setupLogoTitleAdded => 'Ikirango cyongeweho';

  @override
  String get setupLogoSubtitleEmpty =>
      'Si ngombwa. Kigaragara ku nyemezabuguzi no kuri POS; kugeza icyo gihe dukoresha inyuguti z’izina.';

  @override
  String get setupLogoSubtitleAdded =>
      'Kigaragara ku nyemezabuguzi no kuri POS. Kanda kuri cyo ngo ugihindure cyangwa ugikureho.';

  @override
  String get setupLogoUploading => 'Turimo kohereza ikirango cyawe…';

  @override
  String get setupLogoFailed =>
      'Ikirango nticyoherejwe. Kanda kuri cyo wongere ugerageze.';

  @override
  String get setupLogoA11yAdd => 'Ongeraho ikirango, si ngombwa';

  @override
  String get setupLogoA11yChange => 'Hindura ikirango';

  @override
  String get setupLogoSheetHeader =>
      'Amafoto ya kare agaragara neza. Kugeza kuri MB 2; amafoto manini turayagabanya.';

  @override
  String get setupLogoTakePhoto => 'Fata ifoto';

  @override
  String get setupLogoChoosePhoto => 'Hitamo mu mafoto';

  @override
  String get setupLogoRemove => 'Kuraho ikirango';

  @override
  String get setupBusinessNameLabel => 'Izina ry’ubucuruzi';

  @override
  String get setupTinLabel => 'TIN cyangwa nimero yo kwiyandikisha';

  @override
  String get setupTinHelp =>
      'TIN y’imibare 9 ya RRA, cyangwa nimero yawe yo kwiyandikisha muri RDB.';

  @override
  String setupTinDuplicate(String name) {
    return '$name isanzwe ikoresha iyi nimero. Buri bucuruzi bukenera iyabwo.';
  }

  @override
  String get setupRemoveBusiness => 'Kuraho ubu bucuruzi';

  @override
  String get setupNextContact => 'Ibikurikira: aho ubonekera no kwishyura';

  @override
  String get setupContactTitle => 'Aho ubonekera no kwishyura';

  @override
  String get setupContactSubtitle =>
      'Bicapwa ku nyemezabuguzi kugira ngo abakiriya bakubone kandi bakwishyure.';

  @override
  String setupCopyFrom(String name) {
    return 'Koporora kuri $name';
  }

  @override
  String setupCopiedFrom(String name) {
    return 'Byakuwe kuri $name';
  }

  @override
  String get setupCopyFromBody =>
      'Telefoni, ifaranga na MoMo. Aderesi na imeyili bigumana n’ubu bucuruzi.';

  @override
  String get setupCopiedBody => 'Hindura ibitandukanye hano.';

  @override
  String get setupAddressLabel => 'Aderesi';

  @override
  String get setupBusinessPhoneLabel => 'Telefoni y’ubucuruzi';

  @override
  String get setupEmailLabel => 'Imeyili';

  @override
  String get setupEmailPlaceholder => 'izina@ubucuruzi.rw';

  @override
  String get setupEmailHelp => 'Buri bucuruzi bukenera imeyili yabwo.';

  @override
  String setupEmailDuplicate(String name) {
    return '$name isanzwe ikoresha iyi imeyili. Buri bucuruzi bukenera iyabwo.';
  }

  @override
  String get setupCurrencyLabel => 'Ifaranga';

  @override
  String get setupCurrencyMore => 'Andi';

  @override
  String get setupCurrencySheetTitle => 'Hitamo ifaranga';

  @override
  String get setupCurrencyFailed => 'Amafaranga ntiyabonetse.';

  @override
  String get setupMomoTitle => 'Mobile money (MoMo)';

  @override
  String get setupMomoCodeLabel => 'Kode yo kwishyura MoMo';

  @override
  String get setupMomoCodePlaceholder => 'urugero: 182345';

  @override
  String get setupMomoNameLabel => 'Izina rya konti ya MoMo';

  @override
  String get setupMomoNamePlaceholder =>
      'Nk’uko ryanditse muri MTN cyangwa Airtel';

  @override
  String get setupMomoHelp =>
      'Bicapwa ku nyemezabuguzi kugira ngo abakiriya bakwishyure kuri MoMo.';

  @override
  String get setupSaveBusiness => 'Bika ubucuruzi';

  @override
  String get setupListTitle => 'Ubucuruzi bwawe';

  @override
  String get setupListSubtitle =>
      'Ongeraho buri kabari ucunga. Gahunda yawe ibarirwa kuri byose.';

  @override
  String setupListMeta(String tin, String address) {
    return 'TIN $tin · $address';
  }

  @override
  String setupListEditA11y(String name) {
    return 'Hindura $name';
  }

  @override
  String get setupListFooter =>
      'Kanda ku bucuruzi ngo ubuhindure. Nyuma yo gutunganya, uzajya uhinduranya ubucuruzi uhereye kuri porofayili yawe.';

  @override
  String setupRemoved(String name) {
    return '$name yakuweho';
  }

  @override
  String get setupUndo => 'Subiza';

  @override
  String get setupChoosePlan => 'Hitamo gahunda';

  @override
  String get setupSaveFailedLead => 'Ntibirabikwa.';

  @override
  String get setupSaveFailedBody =>
      'Nta na kimwe wanditse cyatakaye. Reba interineti yawe wongere ugerageze.';

  @override
  String get setupPlanSubtitle =>
      'Uzashobora guhindura gahunda nyuma muri Ubuyobozi.';

  @override
  String setupPricedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Igiciro cy’ubucuruzi $count',
      one: 'Igiciro cy’ubucuruzi 1',
    );
    return '$_temp0';
  }

  @override
  String get setupEdit => 'Hindura';

  @override
  String get setupEditBusinessesA11y => 'Hindura ubucuruzi';

  @override
  String get setupPlansA11y => 'Gahunda';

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
    return 'Igerageza ry’ubuntu ry’iminsi $days';
  }

  @override
  String get setupCycleDay => 'umunsi';

  @override
  String get setupCycleWeek => 'icyumweru';

  @override
  String get setupCycleMonth => 'ukwezi';

  @override
  String get setupCycleQuarter => 'amezi atatu';

  @override
  String get setupCycleYear => 'umwaka';

  @override
  String get setupSelectPlan => 'Hitamo gahunda';

  @override
  String setupContinueWith(String plan) {
    return 'Komeza na $plan';
  }

  @override
  String get setupNoPlans => 'Nta gahunda ihari ubu. Uzongere ugerageze nyuma.';

  @override
  String get setupPriceFailed => 'Igiciro nticyabonetse.';

  @override
  String get setupReviewTrialTitle => 'Tangira igerageza ry’ubuntu';

  @override
  String get setupReviewPayTitle => 'Suzuma maze wishyure';

  @override
  String get setupReviewSubtitle => 'Suzuma byose mbere yo gutangira.';

  @override
  String setupReviewBusinessCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ubucuruzi $count',
      one: 'Ubucuruzi',
    );
    return '$_temp0';
  }

  @override
  String get setupReviewPlan => 'Gahunda';

  @override
  String get setupDueToday => 'Kwishyura uyu munsi';

  @override
  String get setupTotalToday => 'Igiteranyo cy’uyu munsi';

  @override
  String get setupWhatNext => 'Ibikurikiraho';

  @override
  String get setupTimelineToday => 'Uyu munsi';

  @override
  String get setupTimelineTodayRest => ' · ubona byose, nta kwishyura';

  @override
  String get setupTimelineTrialEndRest => ' · igerageza rirarangira';

  @override
  String get setupTimelineAfterLead => 'Nyuma yaho, ';

  @override
  String setupTimelineAfterPriceMany(String price, int count) {
    return '$price ku bucuruzi $count';
  }

  @override
  String get setupTimelineAfterRest =>
      ' unyuze kuri IremboPay kugira ngo ukomeze';

  @override
  String get setupStartTrial => 'Tangira igerageza ry’ubuntu';

  @override
  String setupPay(String amount) {
    return 'Ishyura $amount';
  }

  @override
  String get setupPayFallback => 'Ishyura';

  @override
  String setupPayNowInstead(String amount) {
    return 'Ishyura $amount ubu';
  }

  @override
  String get setupIremboNote => 'Uzishyura mu mutekano ukoresheje IremboPay.';

  @override
  String get setupPaymentNotConfirmedLead => 'Ubwishyu ntibwemejwe.';

  @override
  String get setupPaymentNotConfirmedBody =>
      'Niba wishyuye, tegereza umunota umwe hanyuma ukande Ishyura kugira ngo turebe.';

  @override
  String get setupStartFailedLead => 'Ntibiratangira.';

  @override
  String get setupStartFailedBody =>
      'Nta mafaranga wakaswe. Reba interineti yawe wongere ugerageze.';

  @override
  String get setupIremboA11y => 'Kwishyura kuri IremboPay';

  @override
  String get setupIremboTitle => 'IremboPay';

  @override
  String get setupIremboSecure => 'Paji itekanye';

  @override
  String get setupIremboLoading => 'Turimo gufungura IremboPay';

  @override
  String get setupIremboLoadFailedTitle => 'IremboPay ntiyafunguka';

  @override
  String get setupIremboLoadFailedBody =>
      'Reba Wi-Fi cyangwa interineti ya telefoni, wongere ugerageze. Nta mafaranga wakaswe.';

  @override
  String get setupConfirmingTitle => 'Turimo kwemeza ubwishyu bwawe';

  @override
  String get setupConfirmingBody =>
      'IremboPay isanzwe isubiza mu masegonda make. Ntwongere kwishyura.';

  @override
  String get setupPayFailedTitle => 'Ubwishyu ntibwakunze';

  @override
  String setupPayFailedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Nta mafaranga wakaswe. Ubucuruzi bwawe $count burabitswe, ushobora kongera kugerageza cyangwa ugahitamo indi gahunda.',
      one: 'Nta mafaranga wakaswe. Amakuru y’ubucuruzi bwawe arabitswe, ushobora kongera kugerageza cyangwa ugahitamo indi gahunda.',
    );
    return '$_temp0';
  }

  @override
  String setupTryAgainAmount(String amount) {
    return 'Ongera ugerageze · $amount';
  }

  @override
  String get setupChooseAnotherPlan => 'Hitamo indi gahunda';

  @override
  String get setupActCompleting => 'Turarangiza kwiyandikisha kwawe';

  @override
  String setupActCreating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Turimo gushyiraho no gutangiza ubucuruzi bwawe $count',
      one: 'Turimo gushyiraho no gutangiza ubucuruzi bwawe',
    );
    return '$_temp0';
  }

  @override
  String get setupActSubscription => 'Turimo gutangiza ifatabuguzi ryawe';

  @override
  String get setupActOptimizing =>
      'Turimo gutunganya ikibaho cyawe ngo gikore neza';

  @override
  String get setupActReady => 'Turimo kugutegurira byose';

  @override
  String get setupActFailedLead => 'Gutunganya ntibyarangiye.';

  @override
  String get setupActFailedBody =>
      'Nta kintu cyatakaye. Reba interineti yawe wongere ugerageze.';

  @override
  String get setupActPaidFailedLead =>
      'Ubwishyu bwakiriwe; gutunganya ntibyarangiye.';

  @override
  String get setupActPaidFailedBody =>
      'Ntuzongera gusabwa kwishyura. Reba interineti yawe wongere ugerageze.';

  @override
  String get setupToastTrialTitle => 'Igerageza ry’ubuntu ryatangiye';

  @override
  String setupToastTrialBody(String date) {
    return 'Ubona byose kugeza ku wa $date.';
  }

  @override
  String setupToastPaidTitle(String amount) {
    return 'Ubwishyu bwakiriwe · $amount';
  }

  @override
  String setupToastPaidBody(String number) {
    return 'Inyemezabuguzi $number iri muri Ubuyobozi.';
  }

  @override
  String setupStepA11y(int step, int total) {
    return 'Gutunganya ubucuruzi · intambwe $step kuri $total';
  }

  @override
  String setupBusinessStepA11y(int number, int step, int total) {
    return 'Ubucuruzi $number · intambwe $step kuri $total';
  }

  @override
  String get setupLoading => 'Turimo gufungura gutunganya kwawe';

  @override
  String get setupOfflineBody =>
      'Umo ikenera interineti kugira ngo itunganye ubucuruzi bwawe. Reba Wi-Fi cyangwa interineti ya telefoni.';

  @override
  String get signInSubtitle =>
      'Koresha nimero ya telefoni n’ijambo ry’ibanga ubucuruzi bwawe bwagushyiriyeho.';

  @override
  String get signInForgotPassword => 'Wibagiwe ijambo ry’ibanga?';

  @override
  String get signInResetPassword => 'Hindura ijambo ry’ibanga';

  @override
  String get signInSigningIn => 'Turimo kukwinjiza';

  @override
  String get signInWrongPassword =>
      'Iri jambo ry’ibanga ntirihuye n’iyi nimero. Ongera ugerageze, cyangwa urihindure.';

  @override
  String get signInFailedLead => 'Ntibyashobotse kukwinjiza.';

  @override
  String get signInNewToUmo => 'Uri mushya kuri Umo?';

  @override
  String get signInCreateAccount => 'Fungura konti';

  @override
  String signInOpening(String business) {
    return 'Turafungura $business';
  }

  @override
  String get signInOpeningUmo => 'Turafungura Umo';

  @override
  String get signInOpenFailedTitle => 'Ntibyashobotse gufungura Umo';

  @override
  String get signUpNameTitle => 'Witwa nde?';

  @override
  String get signUpFirstNameLabel => 'Izina ribanza';

  @override
  String get signUpLastNameLabel => 'Izina ry’umuryango';

  @override
  String get signUpNameHelp =>
      'Izina ribanza n’iry’umuryango, nk’uko abakozi bawe bakuzi.';

  @override
  String signUpNamePreview(String name) {
    return 'Uzagaragara nka $name.';
  }

  @override
  String get signUpNextPhone => 'Ibikurikira: nimero ya telefoni';

  @override
  String get signUpPhoneTitle => 'Nimero yawe ya telefoni';

  @override
  String get signUpPhoneSubtitle =>
      'Uzayikoresha winjira. Tuzakoherereza kode muri SMS kugira ngo turebe ko ari iyawe.';

  @override
  String get signUpPhoneHint =>
      'Nimero ya telefoni yo mu Rwanda, nka 0788 123 456.';

  @override
  String get signUpNextPassword => 'Ibikurikira: shyiraho ijambo ry’ibanga';

  @override
  String get signUpPhoneTaken => 'Iyi nimero isanzwe ifite konti ya Umo.';

  @override
  String get signUpSignInInstead => 'Ahubwo injira';

  @override
  String get signUpForgotPassword => 'Wibagiwe ijambo ry’ibanga?';

  @override
  String get signUpPasswordTitle => 'Hitamo ijambo ry’ibanga';

  @override
  String get signUpPasswordSubtitle =>
      'Uzarikoresha kuri iyi porogaramu no ku rubuga rwa interineti.';

  @override
  String get signUpTerms =>
      'Ukomeje, uba wemeye Amabwiriza y’imikoreshereze na Politiki y’ibanga.';

  @override
  String get signUpAgree => 'Emera ukomeze';

  @override
  String get signUpCreating => 'Turimo gufungura konti yawe';

  @override
  String get signUpNoConnectionBody =>
      'Umo ikeneye murandasi kugira ngo ifungure konti yawe. Reba Wi-Fi cyangwa data za telefoni.';

  @override
  String signUpCodeSubtitle(String phone) {
    return 'Andika kode y’imibare 6 twohereje kuri $phone kugira ngo ufungure konti yawe.';
  }

  @override
  String get signUpChangeNumber => 'Hindura nimero';

  @override
  String get signUpNotSavedLead => 'Ntibirabikwa.';

  @override
  String get signUpNotSavedBody =>
      'Nta na kimwe wanditse cyatakaye. Ongera ugerageze mu kanya.';

  @override
  String get signUpOpenFailedLead => 'Ntitwashoboye gufungura konti yawe.';

  @override
  String get signUpOpenFailedBody =>
      'Umubare w’ibanga wabitswe. Ongera ugerageze mu kanya.';

  @override
  String get signUpOpenOfflineBody =>
      'Umubare w’ibanga wabitswe. Reba Wi-Fi cyangwa data za telefoni, hanyuma wongere ugerageze.';

  @override
  String get splashLoading => 'Turimo gufungura konti yawe';

  @override
  String get splashErrorTitle => 'Ntibyashobotse gufungura konti yawe';

  @override
  String unlockWelcomeBack(String name) {
    return 'Ikaze nanone, $name';
  }

  @override
  String get unlockWelcomeBackNoName => 'Ikaze nanone';

  @override
  String unlockSubtitle(String place) {
    return '$place · umubare w’ibanga wa POS';
  }

  @override
  String get unlockSubtitleNoPlace => 'Umubare w’ibanga wa POS';

  @override
  String unlockWrongPasscode(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Umubare w’ibanga si wo. Hasigaye amagerageza $count.',
      one: 'Umubare w’ibanga si wo. Hasigaye igerageza 1.',
    );
    return '$_temp0';
  }

  @override
  String get unlockTooManyTries => 'Wagerageje inshuro nyinshi bitari byo.';

  @override
  String get unlockLockedOutBody =>
      'Ku bw’umutekano wawe, umubare w’ibanga wahagaritswe kugeza winjiye ukoresheje ijambo ry’ibanga.';

  @override
  String get unlockSignInWithPassword => 'Injira ukoresheje ijambo ry’ibanga';

  @override
  String get unlockForgotPasscode => 'Wibagiwe umubare w’ibanga?';

  @override
  String get unlockUsePassword => 'Koresha ijambo ry’ibanga';

  @override
  String get unlockChecking => 'Turimo kugenzura umubare w’ibanga';

  @override
  String get unlockNoConnectionBody =>
      'Umo ikeneye murandasi kugira ngo igenzure umubare w’ibanga. Reba Wi-Fi cyangwa data za telefoni.';

  @override
  String get unlockResetSheetLabel => 'Hindura umubare w’ibanga';

  @override
  String get unlockResetSheetTitle => 'Uhindure umubare w’ibanga?';

  @override
  String unlockResetSheetBody(String phone) {
    return 'Turakoherereza kode y’imibare 6 kuri $phone. Ijambo ry’ibanga ntirihinduka.';
  }

  @override
  String get unlockSendCode => 'Ohereza kode';

  @override
  String get unlockSendNoConnectionBody =>
      'Umo ikeneye murandasi kugira ngo yohereze kode. Reba Wi-Fi cyangwa data za telefoni.';

  @override
  String unlockOtpSubtitle(String phone) {
    return 'Andika kode y’imibare 6 twohereje kuri $phone kugira ngo uhitemo umubare w’ibanga mushya.';
  }

  @override
  String get unlockNewPasscodeTitle => 'Hitamo umubare w’ibanga mushya';

  @override
  String get unlockNewPasscodeSubtitle => 'Imibare 4 utarakoresha hano.';

  @override
  String get unlockPasscodeMismatch =>
      'Ntibihuye. Ongera uhitemo umubare w’ibanga mushya.';

  @override
  String get unlockUnlockedTitle => 'Byafunguwe';

  @override
  String get unlockPasscodeChangedTitle => 'Umubare w’ibanga wahinduwe';

  @override
  String unlockOpening(String place) {
    return 'Turimo gufungura $place';
  }

  @override
  String get unlockOpeningNoPlace => 'Turimo gufungura Umo';

  @override
  String get unlockLoadFailedLead => 'Ntibyashobotse gufungura Umo.';

  @override
  String get unlockLoadNoConnectionBody =>
      'Umo ikeneye murandasi kugira ngo irangize gufungura. Reba Wi-Fi cyangwa data za telefoni.';

  @override
  String get unlockYourPhone => 'telefoni yawe';

  @override
  String get welcomeHeadline => 'Akabari kawe, mu mufuka wawe.';

  @override
  String get welcomeSubtitle =>
      'Ibyagurishijwe, ububiko, amafaranga na raporo by’ubucuruzi bwawe, aho uri hose.';

  @override
  String get welcomeGetStarted => 'Tangira';

  @override
  String welcomeLanguageButtonA11y(String language) {
    return 'Ururimi: $language';
  }

  @override
  String get welcomeLanguageTitle => 'Ururimi';

  @override
  String setupActPaidServerBody(String message) {
    return '$message Ntuzongera gusabwa kwishyura.';
  }

  @override
  String get authKeyboardDone => 'Byarangiye';

  @override
  String get authPreviousField => 'Umwanya ubanza';

  @override
  String get authNextField => 'Umwanya ukurikira';

  @override
  String get signUpPasscodeOfflineBody =>
      'Umubare w’ibanga ntiwabitswe. Reba Wi-Fi cyangwa data za telefoni, hanyuma wongere ugerageze.';

  @override
  String labelValueA11y(String label, String value) {
    return '$label, $value';
  }

  @override
  String get retry => 'Ongera ugerageze';

  @override
  String get listLoadingMore => 'Turimo kuzana ibindi';

  @override
  String get listLoadMoreFailed => 'Ntibyashobotse kuzana ibindi.';

  @override
  String get discardPrompt => 'Hari ibyo wahinduye bitabitswe.';

  @override
  String get discardChanges => 'Reka ibyo wahinduye';

  @override
  String get keepEditing => 'Komeza uhindure';

  @override
  String get tabBarA11y => 'Iyobora rikuru';

  @override
  String get titleNewPurchase => 'Irangura rishya';

  @override
  String get titlePaymentMade => 'Ubwishyu bwatanzwe';

  @override
  String get titleClientLoans => 'Amadeni y’abakiriya';

  @override
  String get homeGreetingMorning => 'Mwaramutse';

  @override
  String get homeGreetingAfternoon => 'Mwiriwe';

  @override
  String get homeGreetingEvening => 'Mwiriwe';

  @override
  String homeGreetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String homeSwitchBusinessA11y(String business) {
    return '$business. Hindura ubucuruzi';
  }

  @override
  String homeOutOfStockButtonA11y(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Byashize mu bubiko, ibicuruzwa $count',
      one: 'Byashize mu bubiko, igicuruzwa 1',
    );
    return '$_temp0';
  }

  @override
  String get homeQuickActionsA11y => 'Ibikorwa byihuse';

  @override
  String get homeQuickOpenTabsFirst => 'Komande';

  @override
  String get homeQuickOpenTabsSecond => 'zifunguye';

  @override
  String get homeQuickNewPurchaseFirst => 'Irangura';

  @override
  String get homeQuickNewPurchaseSecond => 'rishya';

  @override
  String get homeQuickPaymentMadeFirst => 'Ubwishyu';

  @override
  String get homeQuickPaymentMadeSecond => 'bwatanzwe';

  @override
  String get homeQuickClientLoansFirst => 'Amadeni';

  @override
  String get homeQuickClientLoansSecond => 'y’abakiriya';

  @override
  String get homeQuickOpenTabsA11y => 'Komande zifunguye';

  @override
  String homeQuickOpenTabsCountA11y(int count) {
    return 'Komande zifunguye, $count';
  }

  @override
  String get homeQuickNewPurchaseA11y => 'Irangura rishya';

  @override
  String get homeQuickPaymentMadeA11y => 'Andika ubwishyu bwatanzwe';

  @override
  String get homeQuickClientLoansA11y => 'Amadeni y’abakiriya';

  @override
  String get homeSalesTitleToday => 'Ibyagurishijwe uyu munsi';

  @override
  String get homeSalesTitleYesterday => 'Ibyagurishijwe ejo hashize';

  @override
  String get homeSalesTitle => 'Ibyagurishijwe';

  @override
  String get homeTotalSales => 'Igiteranyo cy’ibyagurishijwe';

  @override
  String get homePaid => 'Byishyuwe';

  @override
  String get homeCredits => 'Amadeni';

  @override
  String get homeCreditPayments => 'Amadeni yishyuwe';

  @override
  String homeFigureA11y(String label, String amount) {
    return '$label, $amount. Erekana ibisobanuro';
  }

  @override
  String get homePaymentMethods => 'Uburyo bwo kwishyura';

  @override
  String homeShareOfPaid(String share) {
    return '$share by’ibyishyuwe';
  }

  @override
  String homePaymentMethodsListA11y(String items) {
    return 'Ukurikije uburyo bwo kwishyura: $items';
  }

  @override
  String homePaymentMethodRowA11y(String name, String amount, String share) {
    return '$name, $amount, $share by’ibyishyuwe. Erekana ibyiciro';
  }

  @override
  String get homeNoPayments => 'Nta bwishyu bwakiriwe muri iki gihe';

  @override
  String get homeServers => 'Abaseriveri';

  @override
  String homeServerCredits(String amount) {
    return 'Amadeni $amount';
  }

  @override
  String homeServerSales(String amount) {
    return 'Ibyagurishijwe $amount';
  }

  @override
  String get homeNoSalesRecorded =>
      'Nta byagurishijwe byanditswe muri iki gihe';

  @override
  String homeMinusA11y(String amount) {
    return 'ukuyemo $amount';
  }

  @override
  String homePlusA11y(String amount) {
    return 'wongeyeho $amount';
  }

  @override
  String get homeNoneA11y => 'nta na kimwe';

  @override
  String get homeLoadingA11y => 'Turimo kuzana imibare';

  @override
  String get homeEmptyTitleToday => 'Nta byagurishijwe uyu munsi';

  @override
  String get homeEmptyTitlePeriod => 'Nta byagurishijwe muri iki gihe';

  @override
  String get homeEmptyBody =>
      'Ibyagurishijwe bigaragara hano uko abaseriveri bawe babyandika kuri POS: ibiteranyo, uburyo bwo kwishyura n’ibyo buri museriveri yinjije.';

  @override
  String get homeAddProducts => 'Ongeramo ibicuruzwa byawe';

  @override
  String get homeOfflineBody =>
      'Umo ikeneye murandasi kugira ngo yerekane imibare yawe. Imibare ya mbere ntibikwa kuri iyi telefoni, bityo ntuzigera ukoresha imibare ishaje.';

  @override
  String get homeErrorTitle => 'Ntibyashobotse kuzana imibare yawe';

  @override
  String get homeErrorBody =>
      'Seriveri ntiyasubije. Ibyagurishijwe byawe biri amahoro kuri POS; nta na kimwe cyatakaye.';

  @override
  String get homeRefreshFailedLead => 'Ntibyashobotse kuvugurura imibare yawe.';

  @override
  String get homeRefreshOfflineLead => 'Nta murandasi.';

  @override
  String get homeRefreshStaleBody =>
      'Imibare iri hasi aha ishobora kuba itari iy’ubu.';

  @override
  String get homeCreditsServerTag => 'Umuseriveri';

  @override
  String get homeCreditsClientTag => 'Umukiriya';

  @override
  String get homeAllClientLoans => 'Amadeni yose y’abakiriya';

  @override
  String homeCreditLine(String server, String note) {
    return '$server · $note';
  }

  @override
  String get homeNoCredits => 'Nta madeni muri iki gihe';

  @override
  String get homeOutOfStockTitle => 'Byashize mu bubiko';

  @override
  String homeOutOfStockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ibicuruzwa $count byashize.',
      one: 'Igicuruzwa 1 cyashize.',
    );
    return '$_temp0';
  }

  @override
  String get homePurchase => 'Rangura';

  @override
  String homePurchaseA11y(String product) {
    return 'Rangura $product';
  }

  @override
  String get homeOutOfStockEmpty => 'Nta gicuruzwa cyashize.';

  @override
  String get homeOutOfStockLoadFailed =>
      'Ntibyashobotse kuzana ibicuruzwa byashize';

  @override
  String get periodSheetTitle => 'Igihe';

  @override
  String get periodQuickA11y => 'Ibihe byihuse';

  @override
  String get periodCustomRange => 'Igihe wihitiyemo';

  @override
  String get periodPickADate => 'Hitamo itariki';

  @override
  String get periodFrom => 'Kuva';

  @override
  String get periodTo => 'Kugeza';

  @override
  String get periodDate => 'Itariki';

  @override
  String get periodYear => 'Umwaka';

  @override
  String get periodMonth => 'Ukwezi';

  @override
  String get periodDay => 'Umunsi';

  @override
  String get periodAnyYear => 'Umwaka uwo ari wo wose';

  @override
  String get periodAnyDay => 'Umunsi uwo ari wo wose';

  @override
  String get periodFromDateA11y => 'Itariki itangira';

  @override
  String get periodToDateA11y => 'Itariki irangira';

  @override
  String periodUnavailableA11y(String value) {
    return '$value, ntibishoboka';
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
    return 'Igihe: $name, $span. Hindura igihe';
  }

  @override
  String periodButtonCustomA11y(String span) {
    return 'Igihe: $span. Hindura igihe';
  }

  @override
  String periodShowRange(String span, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'iminsi $count',
      one: 'umunsi 1',
    );
    return 'Erekana $span · $_temp0';
  }

  @override
  String periodUseDate(String date) {
    return 'Koresha $date';
  }

  @override
  String get periodApplyFilters => 'Shyiraho iyungurura';

  @override
  String get periodToday => 'Uyu munsi';

  @override
  String get periodYesterday => 'Ejo hashize';

  @override
  String get periodLast7Days => 'Iminsi 7 ishize';

  @override
  String get periodLast30Days => 'Iminsi 30 ishize';

  @override
  String get periodThisWeek => 'Iki cyumweru';

  @override
  String get periodThisMonth => 'Uku kwezi';

  @override
  String get periodLastMonth => 'Ukwezi gushize';

  @override
  String get periodThisYear => 'Uyu mwaka';

  @override
  String get periodLastYear => 'Umwaka ushize';

  @override
  String get periodAllTime => 'Igihe cyose';

  @override
  String get periodAll => 'Byose';

  @override
  String dateWeekdayShort(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'Mbe',
      'tue': 'Kab',
      'wed': 'Gtu',
      'thu': 'Kan',
      'fri': 'Gnu',
      'sat': 'Gnd',
      'sun': 'Cyu',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dateWeekdayLong(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'Kuwa mbere',
      'tue': 'Kuwa kabiri',
      'wed': 'Kuwa gatatu',
      'thu': 'Kuwa kane',
      'fri': 'Kuwa gatanu',
      'sat': 'Kuwa gatandatu',
      'sun': 'Ku cyumweru',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dateMonthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'jan': 'Mut',
      'feb': 'Gas',
      'mar': 'Wer',
      'apr': 'Mat',
      'may': 'Gic',
      'jun': 'Kam',
      'jul': 'Nya',
      'aug': 'Kan',
      'sep': 'Nze',
      'oct': 'Ukw',
      'nov': 'Ugu',
      'dec': 'Uku',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dateMonthLong(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'jan': 'Mutarama',
      'feb': 'Gashyantare',
      'mar': 'Werurwe',
      'apr': 'Mata',
      'may': 'Gicurasi',
      'jun': 'Kamena',
      'jul': 'Nyakanga',
      'aug': 'Kanama',
      'sep': 'Nzeri',
      'oct': 'Ukwakira',
      'nov': 'Ugushyingo',
      'dec': 'Ukuboza',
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
  String get settingsBackToHome => 'Subira Ahabanza';

  @override
  String get settingsBusiness => 'Ubucuruzi';

  @override
  String settingsActiveBusinesses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Iriho · ubucuruzi $count',
      one: 'Iriho · ubucuruzi 1',
    );
    return '$_temp0';
  }

  @override
  String get settingsSwitch => 'Hindura';

  @override
  String get settingsYourBusiness => 'Ubucuruzi bwawe';

  @override
  String get settingsLanguage => 'Ururimi';

  @override
  String get settingsAppVersion => 'Verisiyo ya porogaramu';

  @override
  String get settingsSecurity => 'Umutekano';

  @override
  String get settingsChangePassword => 'Hindura ijambo ry’ibanga';

  @override
  String get settingsChangePasscode => 'Hindura umubare w’ibanga';

  @override
  String get settingsLockNow => 'Funga ubu';

  @override
  String settingsRoleLine(String role, String phone) {
    return '$role · $phone';
  }

  @override
  String get signOutTitle => 'Gusohoka?';

  @override
  String get signOutBody =>
      'Uzakenera nimero ya telefoni n’ijambo ry’ibanga kugira ngo wongere winjire kuri iyi telefoni.';

  @override
  String get roleBusinessOwner => 'Nyir’ubucuruzi';

  @override
  String get roleManager => 'Umuyobozi';

  @override
  String get roleCashier => 'Kasiye';

  @override
  String get roleSuperAdministrator => 'Umuyobozi mukuru';

  @override
  String get roleSupportStaff => 'Abafasha';

  @override
  String get switchBusinessTitle => 'Hindura ubucuruzi';

  @override
  String get switchBusinessListA11y => 'Ubucuruzi';

  @override
  String switchBusinessToast(String name) {
    return 'Ubu urareba $name';
  }

  @override
  String switchBusinessFailed(String name) {
    return 'Ntibyashobotse kujya kuri $name. Ongera ugerageze.';
  }

  @override
  String switchBusinessOffline(String name) {
    return 'Nta murandasi. Uracyareba $name.';
  }

  @override
  String switchBusinessUnavailable(String name) {
    return '$name ntikikubonekera.';
  }

  @override
  String get switchBusinessLoadFailed =>
      'Ntibyashobotse kuzana ubucuruzi bwawe';

  @override
  String languageToast(String language) {
    return 'Umo ubu iri mu $language';
  }

  @override
  String get changePasswordBackA11y => 'Subira ku Igenamiterere';

  @override
  String get changePasswordSubtitle =>
      'Andika ijambo ry’ibanga ukoresha ubu, hanyuma uhitemo irindi rishya.';

  @override
  String get changePasswordCurrentLabel => 'Ijambo ry’ibanga ukoresha ubu';

  @override
  String get changePasswordWrongCurrent =>
      'Iryo si ijambo ry’ibanga ukoresha ubu. Rirebe wongere ugerageze.';

  @override
  String get changePasswordSave => 'Bika ijambo ry’ibanga rishya';

  @override
  String get changePasswordSaving => 'Turimo kubika';

  @override
  String get changePasswordDone => 'Byarangiye';

  @override
  String get changePasswordToast =>
      'Ijambo ry’ibanga ryahinduwe. Rikoreshe ubutaha winjira.';

  @override
  String get changePasswordOffline =>
      'Ijambo ry’ibanga rishya ntiriramo kubikwa. Reba Wi-Fi cyangwa data za telefoni, hanyuma wongere ugerageze.';

  @override
  String get changePasscodeCurrentTitle => 'Andika umubare w’ibanga';

  @override
  String get changePasscodeCurrentSubtitle =>
      'Imibare 4 ukoresha ubu, kuri iyi porogaramu no kuri POS.';

  @override
  String get changePasscodeNewTitle => 'Hitamo umubare w’ibanga mushya';

  @override
  String get changePasscodeNewSubtitle =>
      'Uhinduka no kuri POS, kuri wowe gusa.';

  @override
  String get changePasscodeToast =>
      'Umubare w’ibanga wahinduwe. Uwukoreshe no kuri POS.';

  @override
  String get changePasscodeWrongCurrent =>
      'Uwo si umubare w’ibanga ukoresha ubu. Ongera uwandike.';

  @override
  String get changePasscodeSameAsOld =>
      'Hitamo umubare w’ibanga utandukanye n’uwo ukoresha ubu.';

  @override
  String get changePasscodeFailed =>
      'Ntibyashobotse guhindura umubare w’ibanga. Ongera ugerageze.';

  @override
  String get changePasscodeOffline =>
      'Nta murandasi. Umubare w’ibanga ntiwabitswe.';

  @override
  String get passcodeConfirmA11y => 'Emeza ukoresheje umubare w’ibanga';

  @override
  String get passcodeWrong => 'Umubare w’ibanga si wo. Ongera ugerageze.';

  @override
  String get homeServerSalesLine => 'Ibyagurishijwe';

  @override
  String get homeOutOfStockLoadingA11y => 'Turimo kuzana ibicuruzwa byashize';

  @override
  String get switchBusinessNoConnectionBody =>
      'Umo ikeneye murandasi kugira ngo izane ubucuruzi bwawe. Reba Wi-Fi cyangwa data za telefoni.';

  @override
  String get switchBusinessLoadingA11y => 'Turimo kuzana ubucuruzi bwawe';

  @override
  String authPasswordRuleNotMet(String rule) {
    return '$rule, ntibiraba';
  }

  @override
  String get changePasswordFailedLead =>
      'Ntibyashobotse guhindura ijambo ry’ibanga.';

  @override
  String get changePasswordFailedBody => 'Nta cyahindutse. Ongera ugerageze.';

  @override
  String get homeOutOfStockRefreshFailedLead =>
      'Ntibyashobotse kuvugurura ibicuruzwa byashize.';

  @override
  String get homeOutOfStockStaleBody =>
      'Uru rutonde rushobora kuba rutari urw’ubu.';

  @override
  String get ordersTitle => 'Komande';

  @override
  String get ordersBackToInventory => 'Subira ku bubiko';

  @override
  String ordersOpenCount(int count) {
    return '$count zifunguye';
  }

  @override
  String get ordersTabOpen => 'Zifunguye';

  @override
  String get ordersTabPaid => 'Zishyuwe';

  @override
  String get ordersTabClosed => 'Zafunzwe';

  @override
  String textTabA11y(String label, int index, int count) {
    return '$label, igice cya $index kuri $count';
  }

  @override
  String get ordersExportOpenTitle => 'Sohora komande zifunguye';

  @override
  String get ordersExportPaidTitle => 'Sohora fagitire';

  @override
  String get ordersExportClosedTitle => 'Sohora ibyagurishijwe';

  @override
  String get ordersSearchTabs => 'Shakisha konti, nimero cyangwa umuseriveri';

  @override
  String get ordersSearchSales =>
      'Shakisha nimero y’igurisha cyangwa umukiriya';

  @override
  String get clearSearch => 'Siba ibyo washakishije';

  @override
  String get filterButtonA11y => 'Yungurura';

  @override
  String filterButtonCountA11y(int count) {
    return 'Yungurura, $count byashyizweho';
  }

  @override
  String removeFilterA11y(String filter) {
    return 'Kuraho iyungurura $filter';
  }

  @override
  String get clearAll => 'Siba byose';

  @override
  String ordersChipServer(String name) {
    return 'Umuseriveri: $name';
  }

  @override
  String ordersChipPaymentMode(String mode) {
    return 'Uburyo bwo kwishyura: $mode';
  }

  @override
  String get ordersChipSoldOnCreditYes => 'Byagurishijwe ku ideni: Yego';

  @override
  String get ordersChipSoldOnCreditNo => 'Byagurishijwe ku ideni: Oya';

  @override
  String ordersChipProduct(String name) {
    return 'Igicuruzwa: $name';
  }

  @override
  String get ordersEarlierDay => 'Umunsi wabanje';

  @override
  String ordersEarlierDayOn(String date) {
    return 'Umunsi wabanje · $date';
  }

  @override
  String ordersEarlierDayA11y(String date) {
    return 'umunsi wabanje $date';
  }

  @override
  String ordersTabNo(String no) {
    return 'No. $no';
  }

  @override
  String ordersItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ibintu $count',
      one: 'Ikintu 1',
    );
    return '$_temp0';
  }

  @override
  String get ordersCredit => 'Ideni';

  @override
  String get ordersPlusLoanPayment => '+ Kwishyura ideni';

  @override
  String get ordersPlusLoanPaymentA11y => 'wongeyeho kwishyura ideni';

  @override
  String get ordersDeclared => 'Yemejwe';

  @override
  String get ordersNotDeclared => 'Ntiyemejwe';

  @override
  String ordersNoResults(String query) {
    return 'Nta bisubizo bya “$query”';
  }

  @override
  String get ordersSearchHintTabs =>
      'Konti zishakishwa hakoreshejwe izina, nimero cyangwa umuseriveri.';

  @override
  String get ordersSearchHintSales =>
      'Ibyagurishijwe byafunzwe bishakishwa hakoreshejwe nimero y’igurisha, umukiriya cyangwa uburyo bwo kwishyura.';

  @override
  String get ordersEmptyOpenTitle => 'Nta komande zifunguye';

  @override
  String get ordersEmptyOpenBody => 'Konti zose zarishyuwe cyangwa zarafunzwe.';

  @override
  String get ordersEmptyPaidTitle => 'Nta fagitire zitegereje';

  @override
  String get ordersEmptyPaidBody =>
      'Fagitire zishyuwe zigaragara hano kugeza zifunzwe.';

  @override
  String get ordersEmptyClosedTitle => 'Nta byagurishijwe biraboneka';

  @override
  String get ordersTryLast7Days => 'Gerageza iminsi 7 ishize';

  @override
  String get ordersEmptyFilteredTitle =>
      'Nta byagurishijwe bihuye n’iyi myungururo';

  @override
  String get clearFilters => 'Kuraho imyungururo';

  @override
  String get ordersLoadingA11y => 'Turimo kuzana komande';

  @override
  String get ordersOfflineBody =>
      'Komande zikeneye murandasi. Nta kibikwa kuri iyi telefoni, bityo ntuzigera ukoresha imibare ishaje.';

  @override
  String get ordersErrorTitle => 'Ntibyashobotse kuzana komande';

  @override
  String get listRefreshOfflineLead => 'Nta murandasi.';

  @override
  String get listRefreshFailedLead => 'Ntibyashobotse gufungura.';

  @override
  String get listRefreshStaleBody =>
      'Uru rutonde rushobora kuba rutari urw’ubu.';

  @override
  String get ordersFilterTitle => 'Yungurura ibyagurishijwe';

  @override
  String get ordersFilterCategory => 'Icyiciro';

  @override
  String get ordersFilterServer => 'Umuseriveri';

  @override
  String get ordersFilterPaymentMode => 'Uburyo bwo kwishyura';

  @override
  String get ordersFilterSoldOnCredit => 'Byagurishijwe ku ideni';

  @override
  String get yes => 'Yego';

  @override
  String get no => 'Oya';

  @override
  String get ordersFilterCreditStatus => 'Uko ideni ryishyuwe';

  @override
  String get ordersFilterProduct => 'Igicuruzwa';

  @override
  String get ordersFilterAnyProduct => 'Igicuruzwa icyo ari cyo cyose';

  @override
  String ordersFilterShowSales(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erekana ibyagurishijwe $count',
      one: 'Erekana igurisha 1',
    );
    return '$_temp0';
  }

  @override
  String get ordersFilterShowSalesNoCount => 'Erekana ibyagurishijwe';

  @override
  String get ordersFilterNoMatch => 'Nta byagurishijwe bihuye';

  @override
  String get filterOptionsLoadFailed => 'Ntibyashobotse kuzana aya mahitamo.';

  @override
  String get ordersProductSearch => 'Shakisha ibicuruzwa';

  @override
  String ordersProductNoMatch(String query) {
    return 'Nta gicuruzwa gihuye na “$query”';
  }

  @override
  String get ordersProductsLoadingA11y => 'Turimo kuzana ibicuruzwa';

  @override
  String ordersOpenTabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Komande $count zifunguye',
      one: 'Komande 1 ifunguye',
    );
    return '$_temp0';
  }

  @override
  String ordersBillCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fagitire $count',
      one: 'Fagitire 1',
    );
    return '$_temp0';
  }

  @override
  String ordersSaleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ibyagurishijwe $count',
      one: 'Igurisha 1',
    );
    return '$_temp0';
  }

  @override
  String ordersExportSubtitle(String period, String count) {
    return '$period · $count';
  }

  @override
  String get exportFormatA11y => 'Imiterere';

  @override
  String get exportPdf => 'PDF';

  @override
  String get exportExcel => 'Excel';

  @override
  String get exportCsv => 'CSV';

  @override
  String get exportAsPdf => 'Sohora nka PDF';

  @override
  String get exportAsExcel => 'Sohora nka Excel';

  @override
  String get exportAsCsv => 'Sohora nka CSV';

  @override
  String get exportPreparing => 'Turimo gutegura';

  @override
  String get exportFailedLead => 'Ntibyashobotse gutegura ibisohorwa.';

  @override
  String get exportFailedBody => 'Nta cyasangijwe.';

  @override
  String get ordersExportFileOpen => 'Komande zifunguye';

  @override
  String get ordersExportFilePaid => 'Komande zishyuwe';

  @override
  String get ordersExportFileClosed => 'Komande zafunzwe';

  @override
  String get exportColNo => 'Nimero';

  @override
  String get exportColDate => 'Itariki';

  @override
  String get exportColTab => 'Konti';

  @override
  String get exportColItems => 'Ibintu';

  @override
  String get exportColTotalAmount => 'Amafaranga yose';

  @override
  String get exportColServer => 'Umuseriveri';

  @override
  String get exportColPaymentMode => 'Uburyo bwo kwishyura';

  @override
  String get exportColItemsSold => 'Ibyagurishijwe';

  @override
  String get exportColAmountHandedOver => 'Amafaranga yatanzwe';

  @override
  String get exportColDeclared => 'Yemejwe';

  @override
  String get ordersPaymentMode => 'Uburyo bwo kwishyura';

  @override
  String get ordersPaidBy => 'Byishyuwe na';

  @override
  String get ordersLoanRegisteredTo => 'Ideni ryanditswe kuri';

  @override
  String ordersItemsCount(int count) {
    return 'Ibintu ($count)';
  }

  @override
  String get ordersDiscount => 'Igabanywa';

  @override
  String get ordersBill => 'Fagitire';

  @override
  String get ordersPayment => 'Ubwishyu';

  @override
  String get ordersTip => 'Agahimbazamusyi';

  @override
  String ordersLoanPaymentLine(String client) {
    return 'Kwishyura ideni · $client';
  }

  @override
  String ordersLoanPaymentFor(String sale) {
    return 'bya $sale';
  }

  @override
  String get ordersOnCredit => 'Ku ideni';

  @override
  String get ordersPaidWith => 'Byishyuwe hakoreshejwe';

  @override
  String ordersPaidByName(String name) {
    return 'Byishyuwe na $name';
  }

  @override
  String ordersTipAmount(String amount) {
    return 'Agahimbazamusyi $amount';
  }

  @override
  String get ordersHandedOver => 'Byatanzwe';

  @override
  String get ordersComment => 'Igitekerezo';

  @override
  String get ordersToday => 'Uyu munsi';

  @override
  String amountPlusA11y(String amount) {
    return 'wongeyeho $amount';
  }

  @override
  String amountMinusA11y(String amount) {
    return 'ukuyemo $amount';
  }

  @override
  String saleTitle(String no) {
    return 'Igurisha $no';
  }

  @override
  String get saleBackToOrders => 'Subira kuri komande';

  @override
  String get saleTotal => 'Igiteranyo';

  @override
  String saleStillToPay(String amount) {
    return '$amount bisigaye kwishyurwa';
  }

  @override
  String get saleDetails => 'Ibisobanuro';

  @override
  String get saleTab => 'Konti';

  @override
  String get saleServer => 'Umuseriveri';

  @override
  String saleReceivedBy(String name) {
    return 'Byakiriwe na $name';
  }

  @override
  String saleItemsUnits(int lines, int units) {
    String _temp0 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: 'ibice $units',
      one: 'igice 1',
    );
    return 'Ibintu ($lines) · $_temp0';
  }

  @override
  String get saleReturned => 'Byasubijwe';

  @override
  String saleNReturned(String quantity) {
    return '$quantity byasubijwe';
  }

  @override
  String get salePartiallyReturned => 'Byasubijwe igice';

  @override
  String get salePaid => 'Yishyuwe';

  @override
  String get salePartiallyPaid => 'Yishyuwe igice';

  @override
  String get saleUnpaid => 'Ntiyishyuwe';

  @override
  String get saleReceipt => 'Inyemezabwishyu';

  @override
  String get saleNotFound => 'Iri gurisha ntirikiboneka';

  @override
  String get saleLoadingA11y => 'Turimo kuzana igurisha';

  @override
  String get receiptTitle => 'Inyemezabwishyu';

  @override
  String get receiptShare => 'Sangiza';

  @override
  String get receiptPrint => 'Capa';

  @override
  String get receiptNone => 'Iri gurisha ntirirabona inyemezabwishyu.';

  @override
  String receiptA11y(String no, String amount) {
    return 'Inyemezabwishyu y’igurisha $no, $amount';
  }

  @override
  String get receiptLoadingA11y => 'Turimo kuzana inyemezabwishyu';

  @override
  String get receiptLoadFailed => 'Ntibyashobotse kuzana inyemezabwishyu.';

  @override
  String get clientsTitle => 'Abakiriya';

  @override
  String get clientsBackToOrders => 'Subira kuri komande';

  @override
  String get clientsNew => 'Umukiriya mushya';

  @override
  String get clientsSearchPlaceholder =>
      'Shakisha izina, telefoni, imeyili cyangwa TIN';

  @override
  String clientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Abakiriya $count',
      one: 'Umukiriya 1',
    );
    return '$_temp0';
  }

  @override
  String clientsNoMatch(String query) {
    return 'Nta mukiriya uhuye na “$query”';
  }

  @override
  String get clientsClearSearch => 'Siba ibyo washakishije';

  @override
  String clientsRowLabel(String name, String last4) {
    return '$name, telefoni irangirwa na $last4';
  }

  @override
  String get clientsLoading => 'Turimo kuzana abakiriya';

  @override
  String get clientsOfflineBody =>
      'Abakiriya bakeneye murandasi. Nta kibikwa kuri iyi telefoni.';

  @override
  String get clientsEmptyTitle => 'Nta bakiriya barahari';

  @override
  String get clientPhone => 'Telefoni';

  @override
  String get clientTin => 'TIN';

  @override
  String get clientEmail => 'Imeyili';

  @override
  String get clientAddress => 'Aderesi';

  @override
  String get clientNotAdded => 'Ntibyongewemo';

  @override
  String get clientEdit => 'Hindura umukiriya';

  @override
  String get clientDelete => 'Siba umukiriya';

  @override
  String get clientFormNewTitle => 'Umukiriya mushya';

  @override
  String get clientFormEditTitle => 'Hindura umukiriya';

  @override
  String get clientFormAdd => 'Ongeraho umukiriya';

  @override
  String get clientFormSave => 'Bika impinduka';

  @override
  String get clientFieldName => 'Izina';

  @override
  String get clientFieldPhone => 'Nimero ya telefoni';

  @override
  String get clientFieldTin => 'TIN (si ngombwa)';

  @override
  String get clientFieldEmail => 'Imeyili (si ngombwa)';

  @override
  String get clientFieldAddress => 'Aderesi (si ngombwa)';

  @override
  String get clientPhNamePlaceholder => 'Aline Uwase';

  @override
  String get clientPhPhonePlaceholder => '0788 123 456';

  @override
  String get clientPhTinPlaceholder => '108 442 917';

  @override
  String get clientPhEmailPlaceholder => 'name@example.com';

  @override
  String get clientPhAddressPlaceholder => 'Kimihurura, Kigali';

  @override
  String get clientErrName => 'Andika izina ry’umukiriya.';

  @override
  String get clientErrPhoneEmpty =>
      'Andika nimero ya telefoni, nka 0788 123 456.';

  @override
  String get clientErrPhoneDigits => 'Koresha imibare gusa, nka 0788 123 456.';

  @override
  String get clientErrPhoneShort => 'Andika imibare 10 yose, nka 0788 123 456.';

  @override
  String clientErrPhoneTaken(String phone) {
    return 'Umukiriya ufite $phone asanzweho.';
  }

  @override
  String get clientErrEmail => 'Reba imeyili, nka name@example.com.';

  @override
  String clientAddedToast(String name) {
    return '$name yongewe mu bakiriya bawe.';
  }

  @override
  String clientSavedToast(String name) {
    return 'Impinduka kuri $name zabitswe.';
  }

  @override
  String clientDeletedToast(String name) {
    return '$name yasibwe.';
  }

  @override
  String clientDeleteTitle(String name) {
    return 'Gusiba $name?';
  }

  @override
  String get clientDeleteBody =>
      'Ibyo yaguze mbere bigumana izina rye. Andika umubare w’ibanga kugira ngo usibe.';

  @override
  String get clientDeleting => 'Turimo gusiba';

  @override
  String get clientDeleteOffline => 'Nta murandasi. Umukiriya ntiyasibwe.';

  @override
  String get clientGone => 'Uyu mukiriya yasibiwe ku kindi gikoresho.';

  @override
  String listNoResults(String query) {
    return 'Nta bisubizo bya “$query”';
  }

  @override
  String get listPickerEmpty => 'Nta cyo guhitamo kirahari.';

  @override
  String get listLoadingA11y => 'Turimo kuzana amakuru';

  @override
  String get ordersLoanPayment => 'Kwishyura ideni';

  @override
  String get receiptShareFailed =>
      'Ntibyashobotse gufungura uburyo bwo gusangiza. Ongera ugerageze.';

  @override
  String get receiptPrintFailed =>
      'Ntibyashobotse gufungura uburyo bwo gucapa. Ongera ugerageze.';

  @override
  String get saleRefreshStaleBody =>
      'Iri gurisha rishobora kuba ritari iry’ubu.';

  @override
  String backTo(String name) {
    return 'Subira kuri $name';
  }

  @override
  String get moreActionsA11y => 'Ibindi bikorwa';

  @override
  String get edit => 'Hindura';

  @override
  String get saveChanges => 'Bika impinduka';

  @override
  String get saving => 'Turimo kubika…';

  @override
  String get deleting => 'Turimo gusiba';

  @override
  String get deletingEllipsis => 'Turimo gusiba…';

  @override
  String get done => 'Byarangiye';

  @override
  String get valueNone => 'Nta na kimwe';

  @override
  String get total => 'Igiteranyo';

  @override
  String get filterAny => 'Icyo ari cyo cyose';

  @override
  String get optionalTag => 'si ngombwa';

  @override
  String deleteNameTitle(String name) {
    return 'Gusiba $name?';
  }

  @override
  String deletedNameToast(String name) {
    return '$name yasibwe.';
  }

  @override
  String removeNameA11y(String name) {
    return 'Kuramo $name';
  }

  @override
  String fewerNameA11y(String name) {
    return '$name: kimwe gikuweho';
  }

  @override
  String moreNameA11y(String name) {
    return '$name: kimwe cyongeweho';
  }

  @override
  String get stepperFewer => 'Kimwe gikuweho';

  @override
  String get stepperMore => 'Kimwe cyongeweho';

  @override
  String get tryAnotherName => 'Gerageza irindi zina.';

  @override
  String get addProduct => 'Ongeraho igicuruzwa';

  @override
  String get searchNameOrCode => 'Shakisha izina cyangwa kode';

  @override
  String get atLeastOneItem => 'Hakenewe nibura ikintu kimwe.';

  @override
  String get formUnknownOutcome =>
      'Ntitwabashije kwemeza ko byabitswe. Reba urutonde mbere yo kongera kugerageza.';

  @override
  String get formCouldntSave =>
      'Ntibyabitswe. Reba ibyo wanditse wongere ugerageze.';

  @override
  String formNothingSaved(String message) {
    return '$message Nta cyabitswe.';
  }

  @override
  String get formOfflineNotSaved => 'Nta murandasi. Nta cyabitswe.';

  @override
  String get activityTitle => 'Ibikorwa';

  @override
  String stockComesBackOut(String items) {
    return 'Ububiko bwabyo burakurwamo: $items. Andika umubare w’ibanga.';
  }

  @override
  String itemsMore(int count) {
    return '+$count ibindi';
  }

  @override
  String itemsLine(String quantity, String name) {
    return '$quantity × $name';
  }

  @override
  String get fileTooBig => 'Ingano ya dosiye igomba kuba munsi ya MB 2.';

  @override
  String get openSettings => 'Fungura Igenamiterere';

  @override
  String get noneSelected => 'nta na kimwe cyatoranyijwe';

  @override
  String fieldA11y(String label, String value) {
    return '$label, $value. Hindura';
  }

  @override
  String pageOf(int page, int count) {
    return 'Urupapuro $page kuri $count';
  }

  @override
  String get invNewProductFirst => 'Igicuruzwa';

  @override
  String get invNewProductSecond => 'gishya';

  @override
  String get invNewProductA11y => 'Igicuruzwa gishya';

  @override
  String get invNewAdjustmentFirst => 'Ihindura';

  @override
  String get invNewAdjustmentSecond => 'rishya';

  @override
  String get invNewAdjustmentA11y => 'Ihindura rishya ry’ububiko';

  @override
  String get invRecordDamageFirst => 'Andika';

  @override
  String get invRecordDamageSecond => 'ibyangiritse';

  @override
  String get invRecordDamageA11y => 'Andika ibyangiritse';

  @override
  String get invNoAccessTitle => 'Nta burenganzira ku bubiko';

  @override
  String get invNoAccessBody =>
      'Saba nyir’ubucuruzi guha uruhare rwawe uburenganzira ku bubiko.';

  @override
  String get productsTitle => 'Ibicuruzwa';

  @override
  String get productsSetupTitle => 'Igenamiterere ry’ibicuruzwa';

  @override
  String get productsSetupCategoriesHint =>
      'Aho ibicuruzwa bigaragara kuri POS';

  @override
  String get productsSetupPortionsHint => 'Ibipimo n’ibice bigurishwa ku icupa';

  @override
  String get productsChipAll => 'Byose';

  @override
  String get productsChipLow => 'Ububiko buke';

  @override
  String get productsChipOut => 'Byashize mu bubiko';

  @override
  String get productsChipNotForSale => 'Ntibigurishwa';

  @override
  String get productsChipNoOpening => 'Nta bubiko bwo gutangira';

  @override
  String productsChipCountA11y(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ibicuruzwa $count',
      one: 'igicuruzwa 1',
    );
    return '$label, $_temp0';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ibicuruzwa $count',
      one: 'Igicuruzwa 1',
    );
    return '$_temp0';
  }

  @override
  String get productsForSale => 'Bigurishwa';

  @override
  String get productsFilterTitle => 'Shungura ibicuruzwa';

  @override
  String get productsFilterCategory => 'Icyiciro';

  @override
  String get productsFilterForSale => 'Biraboneka ngo bigurishwe';

  @override
  String productsFilterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erekana ibicuruzwa $count',
      one: 'Erekana igicuruzwa 1',
    );
    return '$_temp0';
  }

  @override
  String get productsFilterShowNoCount => 'Erekana ibicuruzwa';

  @override
  String get productsFilterNoMatch => 'Nta gicuruzwa gihuye';

  @override
  String get productsEmptyTitle => 'Nta bicuruzwa birahari';

  @override
  String get productsEmptyBody =>
      'Ongeraho ibyo ucuruza. Ibiri mu bubiko birabarurwa; ibiryo n’ikawa bitegurwa iyo byatumijwe ntibibarurwa.';

  @override
  String get productsAddProduct => 'Ongeraho igicuruzwa';

  @override
  String productsNoMatchTitle(String query) {
    return 'Nta gihuye na “$query”';
  }

  @override
  String get productsSearchHint =>
      'Gushakisha bireba amazina na kode by’ibicuruzwa.';

  @override
  String get productsViewEmptyTitle => 'Nta bicuruzwa biri hano';

  @override
  String get productsViewEmptyBody =>
      'Nta gihuye n’iri hitamo n’ibyo wayunguruje.';

  @override
  String get productsNothingInView => 'Nta kiri muri iri hitamo';

  @override
  String get productsShowAll => 'Erekana ibicuruzwa byose';

  @override
  String get productsOfflineBody =>
      'Ibicuruzwa bikeneye murandasi, bityo ububiko ntibwerekanwa buvuye ku kopi ishaje.';

  @override
  String get productsErrorTitle => 'Ntibyashobotse kuzana ibicuruzwa';

  @override
  String get productsLoadingA11y => 'Turimo kuzana ibicuruzwa';

  @override
  String productPriceFrom(String price) {
    return 'Guhera kuri $price';
  }

  @override
  String productPromotionOn(String category) {
    return 'Poromosiyo · kuri $category';
  }

  @override
  String get productNoOpeningYet => 'Nta bubiko bwo gutangira buraboneka';

  @override
  String get productKindStock => 'Ikibarurwa mu bubiko';

  @override
  String get productKindMadeToOrder => 'Gitegurwa iyo cyatumijwe';

  @override
  String get productKindPromotion => 'Poromosiyo';

  @override
  String get productPricingFixed => 'Igiciro kidahinduka';

  @override
  String get productPricingVariable => 'Ibiciro bitandukanye';

  @override
  String get productPricingPortion => 'Igiciro ku gipimo';

  @override
  String get productInStock => 'Biri mu bubiko';

  @override
  String get productInStockByVariant => 'Biri mu bubiko, ku bwoko';

  @override
  String productOpenBottleHint(String grams) {
    return 'Icupa rifunguye rikwiye gupima g $grams ku munzani.';
  }

  @override
  String get productCanStillSell => 'Biracyagurishwa nka';

  @override
  String get productSetOpeningFirst =>
      'Shyiraho ububiko bwacyo bwo gutangira mbere yo kukirangura cyangwa kukibarura.';

  @override
  String get productMadeToOrderNote =>
      'Gitegurwa iyo cyatumijwe, bityo ntikibarurwa mu bubiko.';

  @override
  String get productPrice => 'Igiciro';

  @override
  String get productPortionsAndPrices => 'Ibipimo n’ibiciro';

  @override
  String get productVariantsAndPrices => 'Ubwoko n’ibiciro';

  @override
  String get productUnitPrice => 'Igiciro cy’ikintu kimwe';

  @override
  String get productUnitCost => 'Ikiguzi cy’ikintu kimwe';

  @override
  String productUnitCostHint(String unit) {
    return 'Kuri $unit, bivuye ku marangura';
  }

  @override
  String get productBottleCostHint => 'Ku icupa, bivuye ku marangura';

  @override
  String productVariantCostHint(String cost) {
    return 'Ikiguzi $cost';
  }

  @override
  String productPortionPerBottle(String count) {
    return '$count ku icupa';
  }

  @override
  String productPortionMlPerBottle(String ml, String count) {
    return 'ml $ml · $count ku icupa';
  }

  @override
  String get productWholeBottle => 'icupa ryose';

  @override
  String get productPromotionPrice => 'Igiciro cya poromosiyo';

  @override
  String get productInThisPromotion => 'Muri iyi poromosiyo';

  @override
  String productItemInStock(String quantity) {
    return '$quantity mu bubiko';
  }

  @override
  String productItemTimes(String quantity) {
    return '× $quantity';
  }

  @override
  String get productBottle => 'Icupa';

  @override
  String get productBottleSize => 'Ingano y’icupa';

  @override
  String get productFullBottle => 'Icupa ryuzuye';

  @override
  String get productEmptyBottle => 'Icupa ririmo ubusa';

  @override
  String get productEstimated => 'byagereranyijwe';

  @override
  String get productDetails => 'Ibisobanuro';

  @override
  String get productCategory => 'Icyiciro';

  @override
  String get productShowsOnPosUnder => 'Kigaragara kuri POS muri';

  @override
  String get productCode => 'Kode';

  @override
  String get productUnit => 'Igipimo';

  @override
  String get productDescription => 'Ibisobanuro';

  @override
  String get productSetOpening => 'Shyiraho ububiko bwo gutangira';

  @override
  String get productBackToProducts => 'Subira ku bicuruzwa';

  @override
  String get productMarkNotForSale => 'Shyira mu bitagurishwa';

  @override
  String get productMakeForSale => 'Garura mu bigurishwa';

  @override
  String get productDelete => 'Siba igicuruzwa';

  @override
  String productStopSellingTitle(String name) {
    return 'Guhagarika kugurisha $name?';
  }

  @override
  String get productStopSellingBody =>
      'Kirahita kivanwa kuri POS. Ububiko bwacyo n’amateka yacyo biguma, kandi ushobora kongera kukigurisha igihe cyose.';

  @override
  String productSellAgainTitle(String name) {
    return 'Kongera kugurisha $name?';
  }

  @override
  String productSellAgainBody(String category) {
    return 'Kirahita kigaragara kuri POS muri $category.';
  }

  @override
  String get productSellAgainBodyPlain => 'Kirahita kigaragara kuri POS.';

  @override
  String productNoLongerForSaleToast(String name) {
    return '$name ntikigurishwa.';
  }

  @override
  String productOnPosAgainToast(String name) {
    return '$name cyongeye kugaragara kuri POS.';
  }

  @override
  String productForSaleFailed(String name) {
    return 'Ntibyashobotse guhindura $name. Nta cyahindutse.';
  }

  @override
  String get productDeleteBody =>
      'Kivanwa kuri POS no ku rutonde rw’ibicuruzwa byawe. Andika umubare w’ibanga kugira ngo usibe.';

  @override
  String get productDeleteBodyPortions =>
      'Kivanwa kuri POS no ku rutonde rw’ibicuruzwa byawe, hamwe n’ibipimo byacyo byose. Andika umubare w’ibanga kugira ngo usibe.';

  @override
  String get productDeleteBodySizes =>
      'Kivanwa kuri POS no ku rutonde rw’ibicuruzwa byawe, hamwe n’ingano zacyo zose. Andika umubare w’ibanga kugira ngo usibe.';

  @override
  String get productNotFound => 'Iki gicuruzwa ntikikiboneka.';

  @override
  String get productLoadingA11y => 'Turimo kuzana igicuruzwa';

  @override
  String get productRefreshStaleBody =>
      'Iki gicuruzwa gishobora kuba kitavuguruye.';

  @override
  String get productFormNewTitle => 'Igicuruzwa gishya';

  @override
  String get productFormEditTitle => 'Hindura igicuruzwa';

  @override
  String get pfCategory => 'Icyiciro';

  @override
  String get pfChooseCategoryTitle => 'Hitamo icyiciro';

  @override
  String pfChangeCategoryA11y(String name) {
    return 'Hindura icyiciro, ubu ni $name';
  }

  @override
  String get pfCategoryStepStart =>
      'Tangirira hano. Buri gicuruzwa gifata ubwoko bw’icyiciro cyacyo.';

  @override
  String pfCategoryStepKeep(String name) {
    return 'Hitamo ikindi, cyangwa ugumane $name. Buri gicuruzwa gifata ubwoko bw’icyiciro cyacyo.';
  }

  @override
  String get pfTypeStockHint =>
      'Bibarurwa mu bubiko: amacupa, amakanike, amapaki.';

  @override
  String get pfTypeServiceHint =>
      'Ntibibarurwa: ibiryo, ikawa n’ibindi nk’ibyo.';

  @override
  String get pfTypePromotionHint =>
      'Ibicuruzwa byinshi bigurishirizwa hamwe ku giciro kimwe.';

  @override
  String get pfManage => 'Genzura';

  @override
  String get pfPromotions => 'Poromosiyo';

  @override
  String get pfPromotionsHint => 'Poromosiyo nazo zifite agace kazo kuri POS.';

  @override
  String get pfSameTypeOnly => 'Ibyiciro by’ubwoko bumwe gusa.';

  @override
  String get pfChooseCategory => 'Hitamo icyiciro.';

  @override
  String get pfTypeLocked =>
      'Ubwoko ntibushobora guhinduka igicuruzwa kimaze kubikwa.';

  @override
  String pfTypePricing(String type, String pricing) {
    return '$type · $pricing';
  }

  @override
  String get pfName => 'Izina';

  @override
  String get pfNamePlaceholder => 'Andika izina';

  @override
  String get pfNameRequired => 'Ha igicuruzwa izina.';

  @override
  String get pfChooseShowsUnder => 'Hitamo aho kigaragara kuri POS.';

  @override
  String get pfPricing => 'Uburyo bw’ibiciro';

  @override
  String get pfPricingRequired => 'Hitamo uburyo bw’ibiciro.';

  @override
  String pfTileA11y(String label, String hint) {
    return '$label. $hint';
  }

  @override
  String get pfFixedHint =>
      'Igiciro kimwe ku kintu cyose, nk’inzoga cyangwa fanta bigurishwa icupa ku rindi.';

  @override
  String get pfVariableHint =>
      'Ikinyobwa kimwe, ingano cyangwa amapaki atandukanye, buri kimwe n’igiciro cyacyo: icupa rimwe, paki y’atandatu, ikesi.';

  @override
  String get pfPortionHint =>
      'Icupa rimwe rigurishwa mu bipimo bito, nk’udupimo twa wisiki. Ububiko buguma ku icupa bukagabanuka uko hagurishijwe.';

  @override
  String get pfFixedHintService => 'Igiciro kimwe kuri iki gicuruzwa.';

  @override
  String get pfVariableHintService =>
      'Amahitamo atandukanye, buri rimwe n’igiciro cyaryo, nk’agato n’akanini.';

  @override
  String get pfPrice => 'Igiciro';

  @override
  String pfInRwfA11y(String label) {
    return '$label mu RWF';
  }

  @override
  String get pfPriceAboveZero => 'Andika igiciro kiri hejuru ya 0.';

  @override
  String get pfVariants => 'Ubwoko';

  @override
  String get pfVariantsHintStock =>
      'Buri bwoko bufite igiciro cyabwo, ikiguzi n’ububiko.';

  @override
  String get pfVariantsHintService => 'Buri bwoko bufite igiciro cyabwo.';

  @override
  String get pfVariantName => 'Izina ry’ubwoko';

  @override
  String pfPriceOf(String name) {
    return 'Igiciro cya $name';
  }

  @override
  String get pfPriceOfVariant => 'Igiciro cy’ubu bwoko';

  @override
  String get pfRemoveVariant => 'Kuramo ubu bwoko';

  @override
  String get pfAddVariant => 'Ongeraho ubwoko';

  @override
  String get pfAddOneVariant => 'Ongeraho nibura ubwoko bumwe.';

  @override
  String get pfVariantsIncomplete =>
      'Ha buri bwoko izina n’igiciro kiri hejuru ya 0.';

  @override
  String get pfBottleSizeOther => 'Ikindi';

  @override
  String get pfBottleSizeOtherLabel => 'Ingano yanditse ku icupa (ml)';

  @override
  String get pfBottleSizePlaceholder => 'urugero: 375';

  @override
  String get pfPortions => 'Ibipimo';

  @override
  String get pfPortionName => 'Izina ry’igipimo';

  @override
  String get pfPriceOfPortion => 'Igiciro cy’iki gipimo';

  @override
  String get pfRemovePortion => 'Kuramo iki gipimo';

  @override
  String get pfFullBottleHint => '1 ku icupa · icupa ryose';

  @override
  String pfPortionCountHint(String count) {
    return '$count ku icupa · bivuye ku ngano z’ibipimo byawe';
  }

  @override
  String pfPortionCountMlHint(String count, String ml) {
    return '$count ku icupa · ml $ml, bivuye ku ngano z’ibipimo byawe';
  }

  @override
  String get pfPickBottleSize => 'Hitamo ingano y’icupa haruguru';

  @override
  String get pfBiggerThanBottle => 'Kiruta iri cupa';

  @override
  String get pfSetSizeFirst =>
      'Banza ushyireho ingano yacyo muri Ingano z’ibipimo.';

  @override
  String get pfFewerPerBottle => 'Kimwe gikuweho ku icupa';

  @override
  String get pfMorePerBottle => 'Kimwe cyongeweho ku icupa';

  @override
  String pfInOne(String name) {
    return 'muri $name imwe';
  }

  @override
  String get pfBottleWord => 'icupa';

  @override
  String get pfPortionsIncomplete =>
      'Ha buri gipimo izina n’igiciro kiri hejuru ya 0.';

  @override
  String get pfAddFromSizes => 'Ongeraho uvuye ku ngano z’ibipimo byawe:';

  @override
  String get pfAddPortion => 'Ongeraho igipimo';

  @override
  String get pfBottleWeight => 'Uburemere bw’icupa';

  @override
  String get pfBottleWeightHint =>
      'Bigufasha kubarura icupa rifunguye ku munzani.';

  @override
  String get pfFullWeight => 'Uburemere bw’icupa ryuzuye (g)';

  @override
  String get pfFullWeightPlaceholder =>
      'Pima icupa ritarafungurwa, urugero: 1150';

  @override
  String get pfEmptyWeight => 'Uburemere bw’icupa ririmo ubusa (g)';

  @override
  String pfEmptyWeightEstimated(String grams) {
    return 'Bigereranyijwe $grams';
  }

  @override
  String get pfEmptyWeightPlaceholder => 'urugero: 400';

  @override
  String get pfEmptyWeightHelp =>
      'Usize uburemere bw’icupa ririmo ubusa, buragereranywa hakurikijwe ingano y’icupa.';

  @override
  String pfContent(String grams) {
    return 'Ibiri mu icupa ryuzuye: g $grams';
  }

  @override
  String pfContentEstimated(String grams) {
    return 'Ibiri mu icupa ryuzuye: g $grams (icupa ririmo ubusa ryagereranyijwe)';
  }

  @override
  String pfContentPortion(String portion, String grams) {
    return '$portion ≈ g $grams';
  }

  @override
  String get pfAddFullWeight => 'Ongeraho n’uburemere bw’icupa ryuzuye.';

  @override
  String get pfEmptyHeavier =>
      'Icupa ririmo ubusa rigomba kuba ripima munsi y’icupa ryuzuye.';

  @override
  String get pfPromotionPriceMin => 'Andika igiciro kiri nibura RWF 1.';

  @override
  String get pfPromotionItems => 'Ibiri muri poromosiyo';

  @override
  String get pfPromotionItemsHint =>
      'Hitamo ibicuruzwa mu cyiciro icyo ari cyo cyose.';

  @override
  String pfItemStockSub(String category, String quantity) {
    return '$category · ububiko: $quantity';
  }

  @override
  String pfItemMadeToOrderSub(String category) {
    return '$category · gitegurwa iyo cyatumijwe';
  }

  @override
  String get pfAddOneProduct => 'Ongeraho nibura igicuruzwa kimwe.';

  @override
  String get pfAvailableForSale => 'Biraboneka ngo bigurishwe';

  @override
  String get pfDescriptionOptional => 'Ibisobanuro · si ngombwa';

  @override
  String get pfDescriptionPlaceholder => 'Andika ibisobanuro by’igicuruzwa';

  @override
  String get pfSave => 'Bika igicuruzwa';

  @override
  String pfSavedToast(String name) {
    return '$name cyabitswe.';
  }

  @override
  String get pfLoadingA11y => 'Turimo kuzana ifishi y’igicuruzwa';

  @override
  String get pickerAddProductTitle => 'Ongeraho igicuruzwa';

  @override
  String get pickerSearchProducts => 'Shakisha ibicuruzwa';

  @override
  String get pickerNoProductsToAdd => 'Nta bicuruzwa byo kongeraho';

  @override
  String get pickerAdded => 'Byongewemo';

  @override
  String get openingPromptTitle =>
      'Gushyiraho ububiko bwo gutangira bw’iki gicuruzwa?';

  @override
  String get openingPromptA11y =>
      'Gushyiraho ububiko bwacyo bwo gutangira ubu?';

  @override
  String openingPromptBody(String name) {
    return '$name cyabitswe. Kugeza gifite ububiko bwo gutangira, ntigishobora kuranguzwa cyangwa kubarurwa.';
  }

  @override
  String get openingPromptLater => 'Nzabikora nyuma';

  @override
  String openingPromptLaterToast(String name) {
    return '$name cyabitswe. Shyiraho ububiko bwacyo bwo gutangira uvuye ku Bicuruzwa.';
  }

  @override
  String get openingPromptVariantsTitle =>
      'Gushyiraho ububiko bwo gutangira bw’ubwoko bushya?';

  @override
  String get openingPromptVariantsBody =>
      'Wongeyeho ubwoko. Kugeza bufite ububiko bwo gutangira, ntibushobora kuranguzwa cyangwa kubarurwa.';

  @override
  String get openingTitle => 'Ububiko bwo gutangira';

  @override
  String get openingSubtitle =>
      'Shyiraho ingano y’ububiko bwo gutangira n’ikiguzi cy’ikintu kimwe.';

  @override
  String get openingPortions => 'Ibipimo';

  @override
  String get openingFullWeight => 'Uburemere bw’icupa ryuzuye';

  @override
  String get openingEmptyWeight => 'Uburemere bw’icupa ririmo ubusa';

  @override
  String openingEstimatedGrams(String grams) {
    return 'g $grams · Bigereranyijwe';
  }

  @override
  String get openingVariants => 'Ubwoko';

  @override
  String openingMeta(String category, String pricing) {
    return '$category · Ikibarurwa mu bubiko · $pricing';
  }

  @override
  String openingFullSealed(String unit) {
    return '$unit byuzuye (bidafunguye)';
  }

  @override
  String get openingFullSealedHint => 'Amacupa ataragira uyafungura.';

  @override
  String get openingFewerSealed => 'Kimwe kidafunguye gikuweho';

  @override
  String get openingMoreSealed => 'Kimwe kidafunguye cyongeweho';

  @override
  String openingOpenUnit(String unit) {
    return '$unit bifunguye';
  }

  @override
  String get openingOpenHint => 'Ayo bamaze kuvomamo.';

  @override
  String openingOpenN(int n) {
    return 'Rifunguye $n';
  }

  @override
  String openingRemoveOpenN(int n) {
    return 'Kuramo irifunguye $n';
  }

  @override
  String openingHowToCount(int n) {
    return 'Uko ubarura irifunguye $n';
  }

  @override
  String get weighIt => 'Gupima';

  @override
  String get countPortionsLeft => 'Kubara ibipimo bisigaye';

  @override
  String openingWeightLabel(int n) {
    return 'Rifunguye $n: uburemere ku munzani (g)';
  }

  @override
  String get openingWeightPlaceholder => 'urugero: 700';

  @override
  String openingCountedIn(int n) {
    return 'Rifunguye $n: ribaruwe mu';
  }

  @override
  String get openingPortion => 'Igipimo';

  @override
  String get openingHowManyLeft => 'Hasigaye bingahe';

  @override
  String get openingFewerLeft => 'Kimwe gisigaye gikuweho';

  @override
  String get openingMoreLeft => 'Kimwe gisigaye cyongeweho';

  @override
  String get openingWeighWithCap =>
      'Pima icupa rifunguye hamwe n’umupfundikizo waryo.';

  @override
  String bottlePercent(int percent, String grams) {
    return '$percent% by’iryuzuye · g $grams by’ibirimo';
  }

  @override
  String bottleTooHeavy(String grams) {
    return 'Riremereye kurusha iryuzuye (g $grams). Reba umubare.';
  }

  @override
  String bottleTooLight(String grams) {
    return 'Riroroshye kurusha ririmo ubusa (g $grams). Reba umubare.';
  }

  @override
  String get bottleTooManyPortions => 'Ibyo birenze iryuzuye. Reba umubare.';

  @override
  String bottlePortionsLeft(int count, String portion) {
    return '$portion $count bisigaye';
  }

  @override
  String bottlePortionLeftLabel(String portion) {
    return '$portion bisigaye';
  }

  @override
  String get fillOrRemove => 'Uzuza aha, cyangwa ukureho uyu murongo.';

  @override
  String get openingNoFullWeight =>
      'Kugira ngo ubarure amafunguye ku munzani, ongera ku gicuruzwa uburemere bw’iryuzuye.';

  @override
  String addOpenUnit(String unit) {
    return 'Ongeraho $unit ifunguye';
  }

  @override
  String addAnotherOpenUnit(String unit) {
    return 'Ongeraho indi $unit ifunguye';
  }

  @override
  String get openingCounted => 'Byabaruwe';

  @override
  String openingCountedSummary(
    String total,
    String unit,
    String sealed,
    String open,
  ) {
    return '$total $unit · $sealed bidafunguye + $open bifunguye';
  }

  @override
  String openingPortionsInAll(int count, String portion) {
    return '$portion $count byose hamwe';
  }

  @override
  String openingQuantity(String unit) {
    return 'Ingano yo gutangira ($unit)';
  }

  @override
  String get openingEnterQuantity => 'Andika ingano';

  @override
  String get openingQuantityRequired => 'Andika ingano yo gutangira.';

  @override
  String get openingEveryVariant => 'Andika ingano yo gutangira ya buri bwoko.';

  @override
  String get openingVariantsWithout => 'Ubwoko butagira ububiko bwo gutangira';

  @override
  String get openingVariantsHint =>
      'Buri bumwe bufite ingano yabwo n’ikiguzi cyabwo.';

  @override
  String get openingCostInfo => 'Amakuru ku kiguzi';

  @override
  String get openingCostHintBottle =>
      'Ibyo wishyuye ku irangura rya vuba ry’iri cupa.';

  @override
  String get openingCostHint => 'Ibyo wishyuye ku irangura rya vuba.';

  @override
  String get openingCostForQuantity => 'Ikiguzi cy’ingano yaranguwe';

  @override
  String get openingCostForQuantityA11y => 'Ikiguzi cy’ingano yaranguwe mu RWF';

  @override
  String get openingPurchaseQuantity => 'Ingano yaranguwe';

  @override
  String get openingCostHelp =>
      'Andika ibyo wishyuye n’umubare wabyo kugira ngo tubare ikiguzi cy’ikintu kimwe.';

  @override
  String openingUnitCost(String money) {
    return 'Ikiguzi cy’ikintu kimwe: $money kuri kimwe';
  }

  @override
  String get openingDoneTitle => 'Ububiko bwo gutangira bwashyizweho neza';

  @override
  String get openingAlreadyTitle =>
      'Iki gicuruzwa gisanganywe ububiko bwo gutangira';

  @override
  String get openingAlreadyBody =>
      'Ububiko bwo gutangira bushyirwaho rimwe. Impinduka zikurikiraho ziva ku marangura no ku mahindura y’ububiko.';

  @override
  String get openingBackToProducts => 'Subira ku bicuruzwa';

  @override
  String openingSetToast(String name) {
    return 'Ububiko bwo gutangira bwa $name bwashyizweho.';
  }

  @override
  String get openingOnlyStockItems =>
      'Ububiko bwo gutangira ni ubw’ibibarurwa mu bubiko gusa.';

  @override
  String get openingLoadingA11y => 'Turimo kuzana ububiko bwo gutangira';

  @override
  String get categoriesTitle => 'Ibyiciro';

  @override
  String get categoriesSubtitle =>
      'Ibicuruzwa byongerwamo hakurikijwe icyiciro. Buri gicuruzwa gifata ubwoko bw’icyiciro cyacyo.';

  @override
  String get categoriesSearch => 'Shakisha ibyiciro';

  @override
  String get categoryAdd => 'Ongeraho icyiciro';

  @override
  String get categoryUpdate => 'Vugurura icyiciro';

  @override
  String categoryRowA11y(String name, String label, String title) {
    return '$name, $label, $title';
  }

  @override
  String get categoryTypeStandard => 'Bisanzwe';

  @override
  String get categoryTypeService => 'Serivisi';

  @override
  String get categoryTypeOtherIncome => 'Andi mafaranga yinjira';

  @override
  String get categoryTitleNotASale => 'Si igurisha';

  @override
  String get categoryHintStandard =>
      'Bibarurwa mu bubiko. Amacupa, amakanike, amapaki.';

  @override
  String get categoryHintService =>
      'Bitegurwa iyo byatumijwe, nta kubarura ububiko. Ibiryo, ikawa.';

  @override
  String get categoryHintOtherIncome =>
      'Amafaranga yakiriwe atari ay’igurisha. Ntirigira igicuruzwa.';

  @override
  String categoryTypeLine(String label, String title) {
    return '$label · $title';
  }

  @override
  String get categoriesEmptyTitle => 'Nta byiciro birahari';

  @override
  String get categoriesEmptyBody =>
      'Buri gicuruzwa kijya mu cyiciro. Kora icyiciro cyawe cya mbere kugira ngo utangire kongeramo ibicuruzwa.';

  @override
  String categoriesNoMatch(String query) {
    return 'Nta cyiciro gihuye na “$query”';
  }

  @override
  String get categoriesOfflineBody =>
      'Ibyiciro bikeneye murandasi. Nta kibikwa kuri iyi telefoni.';

  @override
  String get categoriesErrorTitle => 'Ntibyashobotse kuzana ibyiciro';

  @override
  String get categoryName => 'Izina';

  @override
  String get categoryNamePlaceholder => 'urugero: Akabari, Igikoni, Kafe';

  @override
  String get categoryNameRequired => 'Ha icyiciro izina.';

  @override
  String get categoryNameTaken => 'Hari ikindi cyiciro gifite iri zina.';

  @override
  String get categoryType => 'Ubwoko';

  @override
  String get categoryTypeHint => 'Hitamo ubwoko bw’ibicuruzwa by’iki cyiciro.';

  @override
  String get categoryOtherIncomeLocked =>
      'Icyiciro cy’andi mafaranga yinjira ntigishobora guhinduka icyiciro cy’ibicuruzwa.';

  @override
  String get categoryProductLocked =>
      'Icyiciro cy’ibicuruzwa ntigishobora guhinduka icyiciro cy’andi mafaranga yinjira. Guhinduranya Bisanzwe na Serivisi bishoboka gusa iyo kidafite ibicuruzwa by’ubundi bwoko.';

  @override
  String get categoryDelete => 'Siba icyiciro';

  @override
  String categoryAddedToast(String name) {
    return '$name cyongewemo.';
  }

  @override
  String get categoryUpdatedToast => 'Icyiciro cyavuguruwe.';

  @override
  String get categoryDeleteBody =>
      'Ntihazongera kongerwamo ibicuruzwa. Andika umubare w’ibanga kugira ngo usibe.';

  @override
  String categoryCantDeleteTitle(String name) {
    return 'Ntibishoboka gusiba $name';
  }

  @override
  String get categoryCantDeleteA11y => 'Ntibishoboka gusiba iki cyiciro';

  @override
  String categoryCantDeleteBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ibicuruzwa $count',
      one: 'igicuruzwa 1',
    );
    return '‘$name’ iracyafite $_temp0. Banza ubyimurire mu kindi cyiciro cyangwa ubisibe. Nta cyasibwe.';
  }

  @override
  String get categorySeeProducts => 'Reba ibicuruzwa';

  @override
  String get portionSizesTitle => 'Ingano z’ibipimo';

  @override
  String get portionSizesSubtitle =>
      'Bishyireho rimwe ku kabari kawe. Buri cupa wongeyeho rirabikoresha.';

  @override
  String get portionYourPortions => 'Ibipimo byawe';

  @override
  String get portionYourPortionsHint =>
      'Vuga uko buri gipimo gipimwa. Ntukeneye kubara ingahe zijya mu icupa.';

  @override
  String get portionNew => 'Igipimo gishya';

  @override
  String get portionNotSaved => 'Ntibyabitswe';

  @override
  String portionUsedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ibicuruzwa $count',
      one: 'igicuruzwa 1',
    );
    return 'Gikoreshwa na $_temp0';
  }

  @override
  String get portionAdd => 'Ongeraho ingano y’igipimo';

  @override
  String get portionFullBottleHint =>
      'Icupa ryose. Buri gihe ni 1 ku icupa, kandi buri gihe kirongerwamo.';

  @override
  String get portionFixedNoSize => 'Ingano idahinduka · ongeraho ingano';

  @override
  String get portionHalf => 'Igice cya kabiri cy’icupa';

  @override
  String get portionThird => 'Igice cya gatatu cy’icupa';

  @override
  String get portionQuarter => 'Igice cya kane cy’icupa';

  @override
  String get portionShare => 'Igice cy’icupa';

  @override
  String get portionAddedToNew => 'cyongerwa ku macupa mashya';

  @override
  String get portionGivesTitle => 'Ibyo bikugezaho';

  @override
  String get portionGivesHint =>
      'Byabazwe hakurikijwe ingano ziri haruguru. Hitamo icupa ubirebe.';

  @override
  String get portionOnePerBottle => '1 ku icupa';

  @override
  String portionMlEach(String ml) {
    return 'ml $ml buri kimwe';
  }

  @override
  String get portionAddSize => 'Ongeraho ingano';

  @override
  String get portionSetMlAbove => 'Shyiraho ml zacyo haruguru';

  @override
  String portionUsedConfirm(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ibicuruzwa $count',
      one: 'igicuruzwa 1',
    );
    return 'Ibi bihindura $_temp0 bikoresha $names. Ongera ukande Bika impinduka kugira ngo wemeze.';
  }

  @override
  String get portionCheckHighlighted =>
      'Reba ibipimo byagaragajwe mbere yo kubika.';

  @override
  String get portionSavedToast =>
      'Ingano z’ibipimo zabitswe. Amacupa mashya azazikoresha.';

  @override
  String get portionName => 'Izina ry’igipimo';

  @override
  String get portionNamePlaceholder => 'urugero: Ikirahure';

  @override
  String get portionNameRequired => 'Izina ry’igipimo rirakenewe.';

  @override
  String get portionNameTaken => 'Hari ikindi gipimo gifite iri zina.';

  @override
  String get portionHowMeasured => 'Uko gipimwa';

  @override
  String get portionFixedAmount => 'Ingano idahinduka, imwe kuri buri cupa';

  @override
  String get portionSizeMl => 'Ingano (ml)';

  @override
  String get portionSizePlaceholder => 'urugero: 30';

  @override
  String get portionNotSure => 'Ntubizi neza?';

  @override
  String get portionSizeAboveZero => 'Ingano y’igipimo igomba kurenga 0.';

  @override
  String get portionSizeNeeded =>
      'Hari ibicuruzwa bikoresha iki gipimo, bityo gikeneye ingano.';

  @override
  String get portionShareOfBottle => 'Igice cy’icupa';

  @override
  String get portionShareHalf => 'Kimwe cya kabiri';

  @override
  String get portionShareThird => 'Kimwe cya gatatu';

  @override
  String get portionShareQuarter => 'Kimwe cya kane';

  @override
  String get portionShareRequired => 'Hitamo uko kigabanya icupa.';

  @override
  String get portionAddToNew => 'Ongera kuri buri cupa rishya';

  @override
  String get portionAddToNewHint => 'Amacupa mashya atangirana n’iki gipimo.';

  @override
  String portionUsedByHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ibicuruzwa $count',
      one: 'igicuruzwa 1',
    );
    return 'Gikoreshwa na $_temp0. Impinduka zibigeraho iyo ubitse.';
  }

  @override
  String get portionRemove => 'Kuramo igipimo';

  @override
  String portionWillBeRemoved(String name) {
    return '$name kizakurwamo nubika.';
  }

  @override
  String portionWillBeRemovedUsed(String name) {
    return '$name kizakurwamo nubika. Ibicuruzwa bigikoresha bigumana igipimo cyabyo.';
  }

  @override
  String get portionSizesOfflineBody =>
      'Ingano z’ibipimo zikeneye murandasi. Nta kibikwa kuri iyi telefoni.';

  @override
  String get portionSizesErrorTitle => 'Ntibyashobotse kuzana ingano z’ibipimo';

  @override
  String helperTitle(String name) {
    return 'Menya ingano ya $name yawe';
  }

  @override
  String get helperPortionWord => 'igipimo';

  @override
  String get helperHowTo => 'Uko wayimenya';

  @override
  String get helperWeigh => 'Kuyipima n’amazi';

  @override
  String get helperCount => 'Kubara uvuye ku icupa rimwe';

  @override
  String get helperStep1 =>
      'Shyira ikirahure kirimo ubusa ku munzani, maze ushyire umunzani kuri zeru.';

  @override
  String helperStep2(String portion) {
    return 'Suka $portion imwe y’amazi, nk’uko wayitanga.';
  }

  @override
  String get helperStep3 => 'Andika umubare umunzani werekana.';

  @override
  String get helperScale => 'Ibyo umunzani werekana (g)';

  @override
  String get helperScalePlaceholder => 'urugero: 25';

  @override
  String get helperBottle => 'Icupa wabariyeho';

  @override
  String get helperHowMany => 'Ingahe ubona mu icupa ryuzuye rimwe';

  @override
  String helperResult(String size) {
    return 'Ni ml $size';
  }

  @override
  String helperWaterNote(String grams) {
    return 'Amazi apima g 1 kuri buri ml, bityo g $grams ku munzani ni ml $grams.';
  }

  @override
  String helperShareNote(String bottle, int count, String size) {
    return 'ml $bottle zigabanyijwe kuri $count ni ml $size kuri buri kimwe.';
  }

  @override
  String get helperOutOfRange =>
      'Ibipimo byinshi biri hagati ya ml 15 na 100. Reba umubare.';

  @override
  String helperUse(String size) {
    return 'Koresha ml $size';
  }

  @override
  String get helperUseThis => 'Koresha iyi ngano';

  @override
  String get purchasesTitle => 'Amarangura';

  @override
  String get purchasesTabPurchases => 'Amarangura';

  @override
  String get purchasesTabPending => 'Bitegereje biva kuri apu';

  @override
  String purchasesPendingCountA11y(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bitegereje',
      one: '1 itegereje',
    );
    return '$_temp0';
  }

  @override
  String get purchasesExportTitle => 'Sohora amarangura';

  @override
  String get purchasesSearch => 'Shakisha amarangura';

  @override
  String purchasesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amarangura $count',
      one: 'Irangura 1',
    );
    return '$_temp0';
  }

  @override
  String get purchasesExportFiltered => 'byayunguruwe';

  @override
  String get purchasesExportFile => 'Amarangura';

  @override
  String get exportColSupplier => 'Utanga ibicuruzwa';

  @override
  String get exportColItemsPurchased => 'Ibyaranguwe';

  @override
  String get exportReturnedTag => 'Byasubijwe';

  @override
  String get exportPartiallyReturnedTag => 'Byasubijwe igice';

  @override
  String get purchasesEmptyTitle => 'Nta marangura ari hano';

  @override
  String get purchasesEmptyBody =>
      'Nta cyaranguwe muri iki gihe hakurikijwe ibi wayunguruje.';

  @override
  String purchasesNoMatch(String query) {
    return 'Nta rangura rihuye na “$query”';
  }

  @override
  String get purchasesOfflineBody =>
      'Amarangura akeneye murandasi. Nta kibikwa kuri iyi telefoni.';

  @override
  String get purchasesErrorTitle => 'Ntibyashobotse kuzana amarangura';

  @override
  String get purchasesLoadingA11y => 'Turimo kuzana amarangura';

  @override
  String get purchasesFilterTitle => 'Shungura amarangura';

  @override
  String get purchasesFilterSupplier => 'Utanga ibicuruzwa';

  @override
  String purchasesFilterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erekana amarangura $count',
      one: 'Erekana irangura 1',
    );
    return '$_temp0';
  }

  @override
  String get purchasesFilterShowNoCount => 'Erekana amarangura';

  @override
  String get purchasesFilterNoMatch => 'Nta rangura rihuye';

  @override
  String pendingPeriodLabel(String period) {
    return 'Byakiriwe $period';
  }

  @override
  String get pendingPeriodAll => 'Byakiriwe · Umunsi uwo ari wo wose';

  @override
  String get pendingPeriodSheetTitle => 'Byakiriwe hagati ya';

  @override
  String pendingPeriodA11y(String period) {
    return 'Byakiriwe hagati ya, $period. Hindura';
  }

  @override
  String get pendingSearch => 'Shakisha ibitegereje';

  @override
  String pendingRowMeta(String when, String name) {
    return '$when · byanditswe na $name';
  }

  @override
  String get pendingEmptyTitle => 'Nta marangura ategereje';

  @override
  String get pendingEmptyBody =>
      'Amarangura yanditswe muri apu y’akabari agaragara hano.';

  @override
  String get pendingPeriodEmptyTitle => 'Nta byakiriwe muri iki gihe';

  @override
  String get pendingShowAnyDay => 'Erekana iminsi yose';

  @override
  String pendingNoMatch(String query) {
    return 'Nta rangura ritegereje rihuye na “$query”';
  }

  @override
  String get draftSheetNote =>
      'Ububiko bwongewemo igihe byandikwaga muri apu y’akabari. Byuzuze wongeremo utanga ibicuruzwa n’uko byishyuwe.';

  @override
  String get draftComplete => 'Uzuza irangura';

  @override
  String get draftDiscard => 'Reka';

  @override
  String quantityTimesPrice(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String draftDiscardTitle(String reference) {
    return 'Kureka $reference?';
  }

  @override
  String get draftDiscardedToast =>
      'Irangura ryarekwe kandi ububiko bwasubijwe uko bwari.';

  @override
  String draftRefusedTitle(String reference) {
    return 'Ntibishoboka kureka $reference';
  }

  @override
  String get draftRefusedA11y => 'Ntibishoboka kureka uku kwakira';

  @override
  String draftRefusedBody(String message) {
    return '$message Ahubwo ryuzuze. Nta cyahindutse.';
  }

  @override
  String get draftGoneToast =>
      'Iri rangura ritegereje ryamaze kuzuzwa cyangwa gukurwaho.';

  @override
  String get purchaseBackToPurchases => 'Subira ku marangura';

  @override
  String get purchaseDetails => 'Ibisobanuro';

  @override
  String get purchaseDate => 'Itariki';

  @override
  String get purchaseSupplier => 'Utanga ibicuruzwa';

  @override
  String get purchasePaidFrom => 'Byishyuwe bivuye kuri';

  @override
  String get purchaseAmount => 'Amafaranga';

  @override
  String get purchaseDescription => 'Ibisobanuro';

  @override
  String purchaseItems(int count) {
    return 'Ibintu ($count)';
  }

  @override
  String purchaseItemsReturned(int count, int returned) {
    return 'Ibintu ($count) · $returned byasubijwe';
  }

  @override
  String get purchaseAttachments => 'Imigereka';

  @override
  String get attachmentView => 'Reba';

  @override
  String get attachmentsNone => 'Nta migereka.';

  @override
  String get purchasePreview => 'Igaragazwa';

  @override
  String get purchaseReturnToSupplier => 'Subiza utanga ibicuruzwa';

  @override
  String get purchaseDelete => 'Siba irangura';

  @override
  String get purchaseDeletedToast =>
      'Irangura ryasibwe. Ububiko bwaryo bwakuwemo.';

  @override
  String get purchaseNotFound => 'Iri rangura ntirikiboneka.';

  @override
  String get purchaseLoadingA11y => 'Turimo kuzana irangura';

  @override
  String get purchaseRefreshStaleBody =>
      'Iri rangura rishobora kuba ritavuguruye.';

  @override
  String get purchaseDocumentTitle => 'Inyandiko y’irangura';

  @override
  String purchaseDocumentA11y(String no, String supplier, String total) {
    return 'Irangura $no rivuye kuri $supplier, $total';
  }

  @override
  String get purchaseDocumentNone => 'Iri rangura ntiriragira inyandiko.';

  @override
  String get documentLoadFailed => 'Ntibyashobotse kuzana inyandiko.';

  @override
  String get documentLoadingA11y => 'Turimo kuzana inyandiko';

  @override
  String get attachmentOpenFailed => 'Ntibyashobotse gufungura iyi dosiye.';

  @override
  String get purchaseFormCompleteTitle => 'Uzuza irangura';

  @override
  String get purchaseFormEditTitle => 'Hindura irangura';

  @override
  String draftNotice(String reference, String name) {
    return 'Urimo kuzuza irangura $reference, ryanditswe muri apu y’akabari na $name. Ububiko bwamaze kongerwamo; impinduka ukora hano ni zo zonyine zizahindura ububiko.';
  }

  @override
  String draftNoticePlain(String reference) {
    return 'Urimo kuzuza irangura $reference, ryanditswe muri apu y’akabari. Ububiko bwamaze kongerwamo; impinduka ukora hano ni zo zonyine zizahindura ububiko.';
  }

  @override
  String get voucherDate => 'Itariki y’inyandiko';

  @override
  String get supplierField => 'Utanga ibicuruzwa';

  @override
  String get selectSupplier => 'Hitamo utanga ibicuruzwa';

  @override
  String get paidFrom => 'Byishyuwe bivuye kuri';

  @override
  String get selectAccount => 'Hitamo konti';

  @override
  String currentBalance(String money) {
    return 'Asigaye ubu $money';
  }

  @override
  String get purchaseItemsSection => 'Ibintu';

  @override
  String get scan => 'Sikana';

  @override
  String get overallAmountPaid => 'Amafaranga yose yishyuwe';

  @override
  String quantityUnit(String unit) {
    return 'Ingano ($unit)';
  }

  @override
  String get totalAmountPaid => 'Amafaranga yose yishyuwe';

  @override
  String totalPaidForA11y(String name) {
    return 'Amafaranga yose yishyuwe kuri $name';
  }

  @override
  String currentUnitCost(String money) {
    return 'Ikiguzi cy’ikintu kimwe ubu $money';
  }

  @override
  String get countedInFullBottles => 'Bibarurwa mu macupa yuzuye';

  @override
  String unitCostSame(String money) {
    return 'Ikiguzi cy’ikintu kimwe $money, kimwe n’icy’ubu';
  }

  @override
  String unitCostNew(String money, String was) {
    return 'Ikiguzi gishya cy’ikintu kimwe $money · cyari $was';
  }

  @override
  String get updateUnitCost => 'Vugurura ikiguzi cy’ikintu kimwe';

  @override
  String updateUnitCostA11y(String name) {
    return 'Vugurura ikiguzi cy’ikintu kimwe cya $name';
  }

  @override
  String get narrationOptional => 'Ibisobanuro · si ngombwa';

  @override
  String get narration => 'Ibisobanuro';

  @override
  String get narrationPlaceholder => 'Andika ibisobanuro';

  @override
  String get attachmentsOptional => 'Imigereka · si ngombwa';

  @override
  String get attachmentsHint =>
      'Inyemezabuguzi cyangwa inyandiko zo kwakira. Buri imwe kugeza kuri MB 2.';

  @override
  String get attachCamera => 'Kamera';

  @override
  String get attachPhotos => 'Amafoto';

  @override
  String get attachFiles => 'Amadosiye';

  @override
  String get attachUploadFailed => 'Ntibyashobotse kohereza iyi dosiye.';

  @override
  String get attachUploadFailedNotice =>
      'Hari dosiye itashoboye koherezwa. Nta cyabitswe.';

  @override
  String purchaseCtaAdd(String amount) {
    return 'Ongeraho irangura · $amount';
  }

  @override
  String get purchaseCtaAddPlain => 'Ongeraho irangura';

  @override
  String purchaseCtaComplete(String amount) {
    return 'Uzuza irangura · $amount';
  }

  @override
  String purchaseCtaUpdate(String amount) {
    return 'Vugurura irangura · $amount';
  }

  @override
  String get purchaseCtaUpdatePlain => 'Vugurura irangura';

  @override
  String get purchaseCreatedToast => 'Irangura ryakozwe neza.';

  @override
  String get purchaseCompletedToast => 'Irangura ryuzujwe neza.';

  @override
  String get purchaseUpdatedToast => 'Irangura ryavuguruwe neza.';

  @override
  String get supplierRequired => 'Utanga ibicuruzwa arakenewe.';

  @override
  String get accountRequired => 'Konti irakenewe.';

  @override
  String get amountPaidRequired => 'Andika amafaranga yishyuwe.';

  @override
  String get draftNotFoundTitle => 'Irangura ntiryabonetse';

  @override
  String draftAlreadyCompleted(String voucherNo) {
    return 'Iri rangura ryamaze kuzuzwa nka $voucherNo';
  }

  @override
  String get viewPurchase => 'Reba irangura';

  @override
  String get backToPendingPurchases => 'Subira ku marangura ategereje';

  @override
  String get purchaseFormLoadingA11y => 'Turimo kuzana irangura';

  @override
  String get searchSuppliers => 'Shakisha abatanga ibicuruzwa';

  @override
  String get newSupplier => 'Utanga ibicuruzwa mushya';

  @override
  String get searchAccounts => 'Shakisha konti';

  @override
  String get newAccount => 'Konti nshya';

  @override
  String accountRowSub(String group, String money) {
    return '$group · asigaye $money';
  }

  @override
  String productRowUnitCost(String category, String money) {
    return '$category · ikiguzi cy’ikintu kimwe $money';
  }

  @override
  String productRowVariants(String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ubwoko $count',
      one: 'ubwoko 1',
    );
    return '$category · $_temp0';
  }

  @override
  String productRowInStock(String category, String stock) {
    return '$category · Mu bubiko $stock';
  }

  @override
  String variantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ubwoko $count',
      one: 'Ubwoko 1',
    );
    return '$_temp0';
  }

  @override
  String get searchVariants => 'Shakisha ubwoko';

  @override
  String variantRowSub(String money) {
    return 'Ikiguzi cy’ikintu kimwe $money · gifite ububiko bwo gutangira';
  }

  @override
  String variantLineName(String product, String variant) {
    return '$product · $variant';
  }

  @override
  String inStockValue(String stock) {
    return 'Mu bubiko $stock';
  }

  @override
  String get pickerAllAdded =>
      'Ibicuruzwa byose bisanzwe biri kuri uru rutonde.';

  @override
  String get pickerNoStock => 'Nta gicuruzwa gifite ububiko bwo gukuraho.';

  @override
  String get pickerNoStockedProducts => 'Nta bicuruzwa bifite ububiko';

  @override
  String get scannerTitle => 'Sikana kode y’imirongo';

  @override
  String get scannerHint => 'Erekeza kamera kuri kode y’imirongo.';

  @override
  String get scannerTorchOn => 'Fungura itara';

  @override
  String get scannerTorchOff => 'Zimya itara';

  @override
  String get scannerCameraDenied =>
      'Emera kamera mu Igenamiterere kugira ngo usikane kode z’imirongo.';

  @override
  String scanAlreadyOnPurchase(String name) {
    return '$name gisanzwe kiri kuri iri rangura.';
  }

  @override
  String scanNoMatch(String code) {
    return 'Nta gicuruzwa gifite kode “$code”.';
  }

  @override
  String get suppliersTitle => 'Abatanga ibicuruzwa';

  @override
  String get suppliersSearch => 'Shakisha izina, telefoni, TIN cyangwa imeyili';

  @override
  String supplierRowTin(String phone, String tin) {
    return '$phone · TIN $tin';
  }

  @override
  String suppliersNoMatch(String query) {
    return 'Nta utanga ibicuruzwa uhuye na “$query”';
  }

  @override
  String get suppliersEmptyTitle => 'Nta batanga ibicuruzwa barahari';

  @override
  String get suppliersEmptyBody => 'Ongeraho abo uranguraho.';

  @override
  String get suppliersOfflineBody =>
      'Abatanga ibicuruzwa bakeneye murandasi. Nta kibikwa kuri iyi telefoni.';

  @override
  String get suppliersErrorTitle => 'Ntibyashobotse kuzana abatanga ibicuruzwa';

  @override
  String get suppliersLoadingA11y => 'Turimo kuzana abatanga ibicuruzwa';

  @override
  String get supplierPhone => 'Telefoni';

  @override
  String get supplierTin => 'Nimero ya TIN';

  @override
  String get supplierEmail => 'Imeyili';

  @override
  String get supplierAddress => 'Aderesi';

  @override
  String get supplierEdit => 'Hindura utanga ibicuruzwa';

  @override
  String get supplierDelete => 'Siba utanga ibicuruzwa';

  @override
  String get supplierFormAdd => 'Ongeraho utanga ibicuruzwa';

  @override
  String get supplierFormUpdate => 'Vugurura utanga ibicuruzwa';

  @override
  String get supplierName => 'Izina';

  @override
  String get supplierNamePlaceholder => 'Andika izina ry’utanga ibicuruzwa';

  @override
  String get supplierPhonePlaceholder => 'urugero: 0788 123 456';

  @override
  String get supplierTinOptional => 'Nimero ya TIN · si ngombwa';

  @override
  String get supplierTinPlaceholder => 'Andika nimero ya TIN';

  @override
  String get supplierEmailOptional => 'Imeyili · si ngombwa';

  @override
  String get supplierEmailPlaceholder => 'Andika aderesi ya imeyili';

  @override
  String get supplierAddressOptional => 'Aderesi · si ngombwa';

  @override
  String get supplierAddressPlaceholder => 'Andika aderesi';

  @override
  String get supplierNameRequired => 'Izina rirakenewe.';

  @override
  String get supplierPhoneRequired => 'Telefoni irakenewe.';

  @override
  String get supplierPhoneInvalid =>
      'Andika nimero ya telefoni igizwe n’imibare gusa, nka 0788 123 456.';

  @override
  String get supplierEmailInvalid => 'Reba imeyili, nka izina@urugero.com.';

  @override
  String get supplierCreatedToast => 'Utanga ibicuruzwa yongewemo neza.';

  @override
  String get supplierUpdatedToast => 'Utanga ibicuruzwa yavuguruwe neza.';

  @override
  String get supplierDeleteBody =>
      'Ntazongera gutoranywa ku marangura mashya. Andika umubare w’ibanga kugira ngo usibe.';

  @override
  String get activityLoadingA11y => 'Turimo kuzana ibikorwa';

  @override
  String get activityEmptyTitle => 'Nta bikorwa byabonetse';

  @override
  String get activityEmptyBody => 'Impinduka kuri iki kintu zigaragara hano.';

  @override
  String get activityErrorTitle => 'Ntibyashobotse kuzana ibikorwa';

  @override
  String get activityErrorBody => 'Habayeho ikibazo mu kuzana ibikorwa.';

  @override
  String get activityOfflineBody =>
      'Ibikorwa bikeneye murandasi. Nta kibikwa kuri iyi telefoni.';

  @override
  String get activityEnd => 'Wageze ku iherezo ry’ibikorwa';

  @override
  String get activityOperationType => 'Ubwoko bw’igikorwa';

  @override
  String get activityUser => 'Ukoresha';

  @override
  String get activityRequestTime => 'Igihe cy’isaba';

  @override
  String get activityIpAddress => 'Aderesi ya IP';

  @override
  String get activityUserAgent => 'Porogaramu yakoreshejwe';

  @override
  String get activityStatus => 'Imiterere';

  @override
  String get activityPrevious => 'Mbere';

  @override
  String get activityNew => 'Bishya';

  @override
  String get activityCreate => 'Gukora';

  @override
  String get activityUpdate => 'Kuvugurura';

  @override
  String get activityDelete => 'Gusiba';

  @override
  String get activitySystem => 'Sisitemu';

  @override
  String activityAllChanges(int count) {
    return 'Impinduka zose ($count)';
  }

  @override
  String get activityViewMore => 'Reba ibindi';

  @override
  String get movTitleCount => 'Amahindura y’ububiko';

  @override
  String get movTitleDamage => 'Ibyangiritse';

  @override
  String get movTitleLoss => 'Ibyibwe n’ibyabuze';

  @override
  String get movTitleSample => 'Ingero n’impano';

  @override
  String get movNewCount => 'Ihindura rishya ry’ububiko';

  @override
  String get movNewDamage => 'Andika ibyangiritse';

  @override
  String get movNewLoss => 'Andika ibyibwe cyangwa ibyabuze';

  @override
  String get movNewSample => 'Andika icyitegererezo cyangwa impano';

  @override
  String get movSearch => 'Shakisha igicuruzwa cyangwa impamvu';

  @override
  String get movFilterByDate => 'Shungura ukurikije itariki';

  @override
  String movEmptyCount(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'today': 'Nta mahindura y’ububiko uyu munsi',
      'yesterday': 'Nta mahindura y’ububiko ejo',
      'other': 'Nta mahindura y’ububiko muri iki gihe',
    });
    return '$_temp0';
  }

  @override
  String movEmptyDamage(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'today': 'Nta byangiritse uyu munsi',
      'yesterday': 'Nta byangiritse ejo',
      'other': 'Nta byangiritse muri iki gihe',
    });
    return '$_temp0';
  }

  @override
  String movEmptyLoss(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'today': 'Nta byibwe cyangwa ibyabuze uyu munsi',
      'yesterday': 'Nta byibwe cyangwa ibyabuze ejo',
      'other': 'Nta byibwe cyangwa ibyabuze muri iki gihe',
    });
    return '$_temp0';
  }

  @override
  String movEmptySample(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'today': 'Nta ngero cyangwa impano uyu munsi',
      'yesterday': 'Nta ngero cyangwa impano ejo',
      'other': 'Nta ngero cyangwa impano muri iki gihe',
    });
    return '$_temp0';
  }

  @override
  String get movEmptyBodyCanAdd =>
      'Gerageza ikindi gihe, cyangwa wandike kimwe ukoresheje +.';

  @override
  String get movEmptyBody => 'Gerageza ikindi gihe.';

  @override
  String get movSearchHint =>
      'Ibyanditswe bishakishwa hakoreshejwe igicuruzwa cyangwa impamvu.';

  @override
  String get movOfflineBody =>
      'Imihindagurikire y’ububiko ikeneye murandasi. Nta kibikwa kuri iyi telefoni.';

  @override
  String get movErrorTitle =>
      'Ntibyashobotse kuzana imihindagurikire y’ububiko';

  @override
  String get movLoadingA11y => 'Turimo kuzana imihindagurikire y’ububiko';

  @override
  String get movDetailDate => 'Itariki';

  @override
  String get movDetailProduct => 'Igicuruzwa';

  @override
  String get movDetailChange => 'Impinduka';

  @override
  String get movDetailCounted => 'Byabaruwe';

  @override
  String get movDetailChangeValue => 'Agaciro k’impinduka';

  @override
  String get movDetailQuantity => 'Ingano';

  @override
  String get movDetailQuantityValue => 'Agaciro k’ingano';

  @override
  String get movDetailReason => 'Impamvu';

  @override
  String movCountedFull(int count) {
    return '$count byuzuye';
  }

  @override
  String movCountedWeighed(String grams, int percent) {
    return 'g $grams ($percent%)';
  }

  @override
  String movCountedPortions(int count, String portion, int percent) {
    return '$portion $count ($percent%)';
  }

  @override
  String get movDeleteAdjustment => 'Siba iri hindura';

  @override
  String get movDeleteEntry => 'Siba ibi byanditswe';

  @override
  String get movDeleteAdjustmentTitle => 'Gusiba iri hindura?';

  @override
  String get movDeleteEntryTitle => 'Gusiba ibi byanditswe?';

  @override
  String get movDeleteBody => 'Andika umubare w’ibanga kugira ngo ubisibe.';

  @override
  String get movSavedCount => 'Ihindura ry’ububiko ryanditswe neza.';

  @override
  String get movSavedDamage => 'Ibyangiritse byanditswe neza.';

  @override
  String get movSavedLoss => 'Ibyibwe cyangwa ibyabuze byanditswe neza.';

  @override
  String get movSavedSample => 'Icyitegererezo cyangwa impano byanditswe neza.';

  @override
  String get movDeletedCount => 'Ihindura ry’ububiko ryasibwe neza.';

  @override
  String get movDeletedDamage => 'Ibyangiritse byasibwe neza.';

  @override
  String get movDeletedLoss => 'Ibyibwe cyangwa ibyabuze byasibwe neza.';

  @override
  String get movDeletedSample => 'Icyitegererezo cyangwa impano byasibwe neza.';

  @override
  String get movPendingToast =>
      'Byanditswe. Ububiko burahinduka umuyobozi amaze kubyemeza.';

  @override
  String get movFormSubCount =>
      'Andika ibiri ku gipangu. Itandukaniro ribikwa nk’ihindura.';

  @override
  String get movFormSubDamage =>
      'Ububiko bwamenetse cyangwa bwangiritse. Bukurwa mu bubiko bukandikwa nk’igihombo cy’ibyangiritse.';

  @override
  String get movFormSubLoss =>
      'Ububiko bwabuze. Bukurwa mu bubiko bukandikwa nk’igihombo.';

  @override
  String get movFormSubSample =>
      'Ububiko bwatanzwe ku buntu. Bukurwa mu bubiko bukandikwa nk’igihombo cy’impano.';

  @override
  String get movFormDate => 'Itariki';

  @override
  String get movAddEntry => 'Ongeraho icyanditswe';

  @override
  String movTotalEntries(int count) {
    return 'Ibyanditswe byose: $count';
  }

  @override
  String countSystemQuantity(String quantity) {
    return 'Ingano iri muri sisitemu $quantity';
  }

  @override
  String get countPhysicalQuantity => 'Ingano ibaruwe';

  @override
  String countWhatYouCounted(String unit) {
    return 'Ibyo wabaruye, muri $unit';
  }

  @override
  String countCounted(String quantity) {
    return 'Byabaruwe $quantity';
  }

  @override
  String countChange(String change) {
    return 'Impinduka $change';
  }

  @override
  String get countReason => 'Impamvu';

  @override
  String get countReasonPlaceholder => 'urugero: Byamenetse, ntibyanditswe';

  @override
  String get countReasonRequired => 'Impamvu irakenewe.';

  @override
  String countMissingOpen(String remainder) {
    return 'Sisitemu itegereje irifunguye risigayemo $remainder. Ryongeremo, cyangwa urireke niba ryarashize: rizahita rikurwa mu bubiko.';
  }

  @override
  String get countFinishCounting =>
      'Banza urangize kubarura ibyuzuye n’ibifunguye mbere yo kubika.';

  @override
  String get countPickerHint =>
      'Ifungura urutonde rw’ibicuruzwa. Buri gicuruzwa kibarurwa rimwe kuri buri ibarura.';

  @override
  String countFullOpen(String full) {
    return '$full byuzuye + 1 rifunguye';
  }

  @override
  String countFullOpenWith(String full, String remainder) {
    return '$full byuzuye + 1 rifunguye ($remainder)';
  }

  @override
  String countCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hindura ububiko · ibicuruzwa $count',
      one: 'Hindura ububiko · igicuruzwa 1',
      zero: 'Hindura ububiko',
    );
    return '$_temp0';
  }

  @override
  String get removalQuantity => 'Ingano';

  @override
  String removalInUnit(String unit) {
    return 'Muri $unit';
  }

  @override
  String get removalWholeBottles => 'Amacupa yuzuye gusa';

  @override
  String get removalReasonOptional => 'Impamvu · si ngombwa';

  @override
  String get removalReasonPlaceholderDamage => 'urugero: Ikesi ryaguye';

  @override
  String get removalReasonPlaceholderLoss => 'urugero: Byabuze nyuma y’ibirori';

  @override
  String get removalReasonPlaceholderSample => 'urugero: Ibya DJ';

  @override
  String removalCtaDamage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Andika ibyangiritse · ibyanditswe $count',
      one: 'Andika ibyangiritse · icyanditswe 1',
      zero: 'Andika ibyangiritse',
    );
    return '$_temp0';
  }

  @override
  String removalCtaLoss(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Andika ibyabuze · ibyanditswe $count',
      one: 'Andika ibyabuze · icyanditswe 1',
      zero: 'Andika ibyabuze',
    );
    return '$_temp0';
  }

  @override
  String removalCtaSample(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Andika impano · ibyanditswe $count',
      one: 'Andika impano · icyanditswe 1',
      zero: 'Andika impano',
    );
    return '$_temp0';
  }

  @override
  String get removalPickerHint =>
      'Ifungura urutonde rw’ibicuruzwa biri mu bubiko.';

  @override
  String get removalQuantityRequired => 'Andika ingano nibura 1.';

  @override
  String get returnsTitle => 'Ibisubijwe ku batanga ibicuruzwa';

  @override
  String get returnsSearch => 'Shakisha mu nyandiko';

  @override
  String returnsWindowButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Igihe cyo gusubiza, iminsi $count',
      one: 'Igihe cyo gusubiza, umunsi 1',
    );
    return '$_temp0';
  }

  @override
  String get returnsNew => 'Igisubizwa gishya ku utanga ibicuruzwa';

  @override
  String returnsRowTitle(String no) {
    return 'Igisubizwa cya $no';
  }

  @override
  String get returnsRowTitleFallback => 'Igisubizwa ku utanga ibicuruzwa';

  @override
  String returnsRowMeta(String date, String name) {
    return '$date · na $name';
  }

  @override
  String get returnsEmptyTitle => 'Nta bisubijwe muri iki gihe';

  @override
  String get returnsEmptyBody =>
      'Ibicuruzwa byasubijwe ku utanga ibicuruzwa bigaragara hano.';

  @override
  String get returnsSearchHint =>
      'Ibisubijwe bishakishwa hakoreshejwe inyandiko zabyo.';

  @override
  String get returnsOfflineBody =>
      'Ibisubijwe ku batanga ibicuruzwa bikeneye murandasi. Nta kibikwa kuri iyi telefoni.';

  @override
  String get returnsErrorTitle =>
      'Ntibyashobotse kuzana ibisubijwe ku batanga ibicuruzwa';

  @override
  String get returnsLoadingA11y =>
      'Turimo kuzana ibisubijwe ku batanga ibicuruzwa';

  @override
  String get returnDetailsA11y => 'Ibisobanuro by’igisubizwa';

  @override
  String get returnDetailDate => 'Itariki';

  @override
  String get returnDetailReference => 'Nimero y’irangura rishingiye';

  @override
  String get returnDetailTotal => 'Amafaranga yose y’igisubizwa';

  @override
  String get returnDetailNotes => 'Inyandiko';

  @override
  String get returnDetailCreator => 'Uwabikoze';

  @override
  String get returnDetailItems => 'Ibisubijwe';

  @override
  String get returnDelete => 'Siba igisubizwa';

  @override
  String get returnDeleteTitle => 'Gusiba iki gisubizwa?';

  @override
  String returnDeleteBody(String items) {
    return '$items birasubira mu bubiko. Andika umubare w’ibanga kugira ngo usibe.';
  }

  @override
  String get returnDeletedToast =>
      'Igisubizwa cyasibwe. Ibyari birimo byasubiye mu bubiko.';

  @override
  String get returnWindowTitle => 'Igihe cyo gusubiza';

  @override
  String get returnWindowDays => 'Iminsi yo gusubiza';

  @override
  String get returnWindowRule => 'Iminsi yuzuye, nibura 1.';

  @override
  String get returnWindowHelp =>
      'Igihe nyuma y’irangura ibicuruzwa byaryo bishobora gusubizwa ku utanga ibicuruzwa. Iri genamiterere rireba n’ibisubizwa n’abakiriya.';

  @override
  String get returnWindowFewer => 'Umunsi umwe ukuweho';

  @override
  String get returnWindowMore => 'Umunsi umwe wongeweho';

  @override
  String get returnWindowSave => 'Vugurura igihe cyo gusubiza';

  @override
  String returnWindowSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Igihe cyo gusubiza cyashyizwe ku minsi $count.',
      one: 'Igihe cyo gusubiza cyashyizwe ku munsi 1.',
    );
    return '$_temp0';
  }

  @override
  String get returnNewTitle => 'Igisubizwa gishya';

  @override
  String get returnFindReceipt => 'Shaka inyemezabuguzi y’irangura';

  @override
  String get returnPurchaseNumber => 'Nimero y’irangura';

  @override
  String get returnPurchasePlaceholder => 'urugero: PUV-43';

  @override
  String get returnSearch => 'Shakisha';

  @override
  String get returnEnterNumber => 'Andika nimero y’irangura.';

  @override
  String get returnNotFound =>
      'Irangura ntiryabonetse. Reba nimero wongere ugerageze.';

  @override
  String returnNotAPurchase(String no) {
    return 'Nta rangura rifite nimero $no.';
  }

  @override
  String get returnLookupOffline =>
      'Nta murandasi. Reba Wi-Fi cyangwa interineti ya telefoni, hanyuma wongere ushakishe.';

  @override
  String get returnEmptyHint =>
      'Andika nimero y’irangura iri ku nyemezabuguzi, nka PUV-43, urebe ibishobora gusubizwa.';

  @override
  String get returnPurchaseNo => 'Nimero y’irangura';

  @override
  String get returnPurchaseDate => 'Itariki y’irangura';

  @override
  String get returnSupplier => 'Utanga ibicuruzwa';

  @override
  String get returnTotalAmount => 'Amafaranga yose';

  @override
  String get returnIneligible => 'Ntibyemerewe gusubizwa';

  @override
  String returnWindowEnded(int days, String day) {
    return 'Igihe cy’iminsi $days cyo gusubiza iri rangura cyarangiye ku wa $day.';
  }

  @override
  String get returnWindowEndedUnknown =>
      'Igihe cyo gusubiza iri rangura cyarangiye.';

  @override
  String get returnAllReturned =>
      'Ibiri kuri iri rangura byose byamaze gusubizwa.';

  @override
  String get returnProductsPurchased => 'Ibicuruzwa byaranguwe';

  @override
  String get returnSelectToReturn => 'Hitamo ibyo gusubiza.';

  @override
  String returnCounts(String purchased, String returned, String available) {
    return 'Byaranguwe $purchased · Byasubijwe $returned · Biboneka $available';
  }

  @override
  String returnUnitPrice(String money) {
    return 'Igiciro cy’ikintu kimwe $money';
  }

  @override
  String get returnQuantity => 'Ingano yo gusubiza';

  @override
  String get returnSelectItem => 'Hitamo nibura ikintu kimwe cyo gusubiza.';

  @override
  String get returnPaymentMode => 'Uburyo bwo kwishyura';

  @override
  String get returnPaymentHelp =>
      'Aho amafaranga asubizwa n’utanga ibicuruzwa ajya.';

  @override
  String get returnSelectPayment => 'Hitamo uburyo bwo kwishyura.';

  @override
  String get returnNotesOptional => 'Inyandiko · si ngombwa';

  @override
  String get returnNotesPlaceholder => 'Impamvu bisubizwa';

  @override
  String returnCtaTo(String amount, String supplier) {
    return 'Subiza $amount kuri $supplier';
  }

  @override
  String returnCtaAmount(String amount) {
    return 'Subiza $amount';
  }

  @override
  String get returnSubmit => 'Ohereza igisubizwa';

  @override
  String returnSubmittedToast(String quantity) {
    return 'Igisubizwa cyoherejwe. Ububiko bwagabanutseho $quantity.';
  }

  @override
  String get returnLookupA11y => 'Turimo gushaka irangura';

  @override
  String get activityJustNow => 'Ubu nyine';

  @override
  String activityMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hashize iminota $count',
      one: 'Hashize umunota 1',
    );
    return '$_temp0';
  }

  @override
  String activityHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hashize amasaha $count',
      one: 'Hashize isaha 1',
    );
    return '$_temp0';
  }

  @override
  String activityDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hashize iminsi $count',
      one: 'Hashize umunsi 1',
    );
    return '$_temp0';
  }

  @override
  String activityMoreChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'n’ibindi $count byahindutse',
      one: 'n’ikindi kintu 1 cyahindutse',
    );
    return '$_temp0';
  }

  @override
  String activityRelated(int count) {
    return 'Ibikorwa bifitanye isano ($count)';
  }

  @override
  String get activityUserName => 'Izina';

  @override
  String get activityUserEmail => 'Imeyili';

  @override
  String activityChangeA11y(String field, String from, String to) {
    return '$field, kuva kuri $from kugera kuri $to';
  }

  @override
  String get scannerCameraFailed => 'Kamera ntiyashoboye gufunguka.';

  @override
  String get productDeleteOffline => 'Nta murandasi. Igicuruzwa ntikirasibwa.';

  @override
  String get productsChipGroupA11y => 'Erekana';

  @override
  String pfMl(String ml) {
    return '$ml ml';
  }

  @override
  String pfSetSizeBeforeUse(String size) {
    return 'Banza ushyireho ingano ya $size muri Ingano z’ibipimo mbere yo kuyikoresha ku gicuruzwa.';
  }

  @override
  String pfSizeBiggerThanBottle(String size, String ml, String bottle) {
    return '$size ($ml ml) kiruta iri cupa ($bottle ml).';
  }

  @override
  String get openingCtaHint => 'Banza wuzuze ibisabwa bibura.';

  @override
  String get categoryDeleteOffline =>
      'Nta interineti ihari. Icyiciro ntikirasibwa.';

  @override
  String get portionSavePartialLead => 'Si impinduka zose zabitswe.';

  @override
  String purchaseReceivedAt(String time) {
    return 'yakiriwe saa $time';
  }

  @override
  String purchaseLineReturned(String line, String returned) {
    return '$line · $returned byasubijwe';
  }

  @override
  String get draftDiscarding => 'Birimo gusibwa';

  @override
  String get supplierGone =>
      'Uyu utanga ibicuruzwa yasibiwe ku kindi gikoresho.';

  @override
  String get supplierDeleteOffline =>
      'Nta murandasi. Utanga ibicuruzwa ntiyasibwe.';

  @override
  String pfItemNoPrice(String name) {
    return '$name nta giciro cyangwa ikiguzi biragira, ntigishobora rero gushyirwa muri poromosiyo.';
  }

  @override
  String get returnLookupFailed =>
      'Ntibyashobotse gushakisha iri rangura. Ongera ushakishe.';

  @override
  String purchaseRecordedQuantity(String quantity) {
    return 'Byanditswe: $quantity';
  }

  @override
  String get repFinancialReports => 'Raporo z’imari';

  @override
  String get repInventoryReport => 'Raporo y’ububiko';

  @override
  String get repBusinessLoans => 'Amadeni y’ubucuruzi';

  @override
  String get repChargedLoans => 'Amadeni yishyujwe abakozi';

  @override
  String get repBalanceSheet => 'Ishusho y’umutungo';

  @override
  String get repIncomeStatement => 'Raporo y’inyungu n’igihombo';

  @override
  String get repCashFlow => 'Raporo y’amafaranga yinjiye n’ayasohotse';

  @override
  String get repGeneralLedger => 'Igitabo rusange cya konti';

  @override
  String get repTrialBalance => 'Iringaniza rya konti';

  @override
  String get repTransactions => 'Ibikorwa';

  @override
  String get repStockAndLoansA11y => 'Ububiko n’amadeni';

  @override
  String get repNoAccessTitle => 'Nta burenganzira kuri raporo';

  @override
  String get repNoAccessBody =>
      'Saba nyir’ubucuruzi guha uruhare rwawe uburenganzira kuri raporo.';

  @override
  String get repSearchLedgers => 'Shakisha konti';

  @override
  String get repSearchClients => 'Shakisha abakiriya';

  @override
  String get repSearchClientOrEmployee => 'Shakisha umukiriya cyangwa umukozi';

  @override
  String get repSearchNameOrCode => 'Shakisha izina cyangwa kode';

  @override
  String get repSearchTransactions => 'Shakisha ibikorwa';

  @override
  String get repSearchEmployees => 'Shakisha abakozi';

  @override
  String get repFilter => 'Yungurura';

  @override
  String get repFilterByProduct => 'Yungurura ukurikije igicuruzwa';

  @override
  String get repFilterByYear => 'Yungurura ukurikije umwaka';

  @override
  String get repFilterByServer => 'Yungurura ukurikije umuseriveri';

  @override
  String get repFilterBalanceSheet => 'Yungurura ishusho y’umutungo';

  @override
  String get repFilterIncomeStatement =>
      'Yungurura raporo y’inyungu n’igihombo';

  @override
  String get repFilterCashFlow => 'Yungurura raporo y’amafaranga';

  @override
  String get repFilterTrialBalance => 'Yungurura iringaniza rya konti';

  @override
  String get repAnyServer => 'Umuseriveri uwo ari we wese';

  @override
  String get repAllCategories => 'Ibyiciro byose';

  @override
  String get repCategory => 'Icyiciro';

  @override
  String get repApplyFilter => 'Shyiraho iyungurura';

  @override
  String get repShowEverything => 'Erekana byose';

  @override
  String get repNothingMatches => 'Nta gihuye';

  @override
  String get repNoLoansByServer => 'Nta madeni y’uyu museriveri';

  @override
  String repChipYear(String year) {
    return 'Umwaka: $year';
  }

  @override
  String repChipCategory(String name) {
    return 'Icyiciro: $name';
  }

  @override
  String repChipServer(String name) {
    return 'Umuseriveri: $name';
  }

  @override
  String repChipProduct(String name) {
    return 'Igicuruzwa: $name';
  }

  @override
  String repShowMovements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erekana ibikorwa $count',
      one: 'Erekana igikorwa 1',
    );
    return '$_temp0';
  }

  @override
  String repShowLedgers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erekana konti $count',
      one: 'Erekana konti 1',
    );
    return '$_temp0';
  }

  @override
  String repShowClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erekana abakiriya $count',
      one: 'Erekana umukiriya 1',
    );
    return '$_temp0';
  }

  @override
  String repShowCharges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erekana amadeni $count yishyujwe',
      one: 'Erekana ideni 1 ryishyujwe',
    );
    return '$_temp0';
  }

  @override
  String get repShowMovementsNoCount => 'Erekana ibikorwa';

  @override
  String get repShowLedgersNoCount => 'Erekana konti';

  @override
  String get repShowClientsNoCount => 'Erekana abakiriya';

  @override
  String get repShowChargesNoCount => 'Erekana amadeni yishyujwe';

  @override
  String repCountMovements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ibikorwa $count',
      one: 'Igikorwa 1',
    );
    return '$_temp0';
  }

  @override
  String repCountLedgers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Konti $count',
      one: 'Konti 1',
    );
    return '$_temp0';
  }

  @override
  String repCountClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Abakiriya $count',
      one: 'Umukiriya 1',
    );
    return '$_temp0';
  }

  @override
  String repCountLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amadeni $count',
      one: 'Ideni 1',
    );
    return '$_temp0';
  }

  @override
  String repCountCharges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amadeni $count yishyujwe',
      one: 'Ideni 1 ryishyujwe',
    );
    return '$_temp0';
  }

  @override
  String repCountTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ibikorwa $count',
      one: 'Igikorwa 1',
    );
    return '$_temp0';
  }

  @override
  String get repTotalLoanBalance => 'Igiteranyo cy’amadeni asigaye';

  @override
  String get repTotalCharged => 'Igiteranyo cyishyujwe';

  @override
  String get repOpeningBalance => 'Umutungo wo gutangira';

  @override
  String get repClosingBalance => 'Umutungo wo gusoza';

  @override
  String get repTotalDebits => 'Igiteranyo cya debit';

  @override
  String get repTotalCredits => 'Igiteranyo cya credit';

  @override
  String get repTotalAssets => 'Igiteranyo cy’umutungo';

  @override
  String get repLiabilitiesEquity => 'Imyenda + imari shingiro';

  @override
  String get repTotalToCharge => 'Igiteranyo cyo kwishyuza';

  @override
  String repFigureA11y(String label, String value) {
    return '$label, $value';
  }

  @override
  String get repIn => 'Byinjiye';

  @override
  String get repOut => 'Byasohotse';

  @override
  String repRemaining(String quantity) {
    return 'Hasigaye $quantity';
  }

  @override
  String get repOpSold => 'Byagurishijwe';

  @override
  String get repOpPurchased => 'Byaranguwe';

  @override
  String get repOpCorrection => 'Ikosora';

  @override
  String get repOpConsumption => 'Ibyakoreshejwe';

  @override
  String get repOpDamaged => 'Byangiritse';

  @override
  String get repOpSample => 'Icyitegererezo';

  @override
  String get repOpLost => 'Byabuze';

  @override
  String get repOpStockCountIn => 'Ibarura (byinjiye)';

  @override
  String get repOpStockCountOut => 'Ibarura (byasohotse)';

  @override
  String get repOpStockReturn => 'Ibyasubijwe';

  @override
  String get repOpOpeningStock => 'Ububiko bwo gutangira';

  @override
  String repBusinessLoanMeta(String total, String paid) {
    return 'Byose $total · Byishyuwe $paid';
  }

  @override
  String repBusinessLoanA11y(
    String name,
    String balance,
    String total,
    String paid,
  ) {
    return '$name, hasigaye $balance, byose $total, byishyuwe $paid';
  }

  @override
  String get repShowLess => 'Erekana bike';

  @override
  String repMoreLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count andi',
    );
    return '$_temp0';
  }

  @override
  String repMoreLoansA11y(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erekana andi madeni $count',
      one: 'Erekana irindi deni 1',
    );
    return '$_temp0';
  }

  @override
  String repLoansOfA11y(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amadeni $count ya $name',
      one: 'Ideni 1 rya $name',
    );
    return '$_temp0';
  }

  @override
  String repClientTotalA11y(String name, String total) {
    return '$name, byose $total';
  }

  @override
  String get repNoClientLoansMatch => 'Nta madeni y’abakiriya ahuye';

  @override
  String get repClearSearchAndFilter => 'Siba ibyo washakishije n’iyungurura';

  @override
  String get repNoClientLoansPeriod => 'Nta madeni y’abakiriya muri iki gihe';

  @override
  String get repNoClientLoans => 'Nta madeni y’abakiriya';

  @override
  String get repNothingInPeriod => 'Nta kiri muri iki gihe';

  @override
  String get repTryLongerPeriod => 'Gerageza igihe kirekire.';

  @override
  String get repShowAllTime => 'Erekana ibihe byose';

  @override
  String get repShowAsOfToday => 'Erekana kugeza uyu munsi';

  @override
  String get repTryAnotherWord =>
      'Gerageza irindi jambo, cyangwa igihe kirekire.';

  @override
  String get repTryCategoryOrYear =>
      'Gerageza ikindi cyiciro cyangwa undi mwaka.';

  @override
  String get repTryPeriodOrServer =>
      'Gerageza igihe kirekire cyangwa undi museriveri.';

  @override
  String get repNoMovementsYet => 'Nta mihindagurikire y’ububiko iraboneka';

  @override
  String get repNoBusinessLoans => 'Nta madeni y’ubucuruzi';

  @override
  String get repRemoveFilter => 'Kuraho iyungurura';

  @override
  String get repNoActiveCharges => 'Nta madeni yishyujwe ari mu bikorwa';

  @override
  String get repNoRevertedCharges => 'Nta madeni yishyujwe yasubijwe';

  @override
  String get repCategoryGone => 'Icyo cyiciro ntikikibaho.';

  @override
  String get repLedgerGone => 'Iyi konti ntikiboneka.';

  @override
  String get repLoadingInventoryA11y => 'Turimo kuzana raporo y’ububiko';

  @override
  String get repLoadingBusinessLoansA11y => 'Turimo kuzana amadeni y’ubucuruzi';

  @override
  String get repLoadingClientLoansA11y => 'Turimo kuzana amadeni y’abakiriya';

  @override
  String get repLoadingChargedLoansA11y =>
      'Turimo kuzana amadeni yishyujwe abakozi';

  @override
  String get repLoadingBalanceSheetA11y => 'Turimo kuzana ishusho y’umutungo';

  @override
  String get repLoadingIncomeStatementA11y =>
      'Turimo kuzana raporo y’inyungu n’igihombo';

  @override
  String get repLoadingCashFlowA11y => 'Turimo kuzana raporo y’amafaranga';

  @override
  String get repLoadingTrialBalanceA11y => 'Turimo kuzana iringaniza rya konti';

  @override
  String get repLoadingGeneralLedgerA11y => 'Turimo kuzana igitabo rusange';

  @override
  String get repLoadingTransactionsA11y => 'Turimo kuzana ibikorwa';

  @override
  String get repLoadingLoansA11y => 'Turimo kuzana amadeni';

  @override
  String get repLoadingEmployeesA11y => 'Turimo kuzana abakozi';

  @override
  String get repExportInventory => 'Sohora raporo y’ububiko';

  @override
  String get repExportBusinessLoans => 'Sohora amadeni y’ubucuruzi';

  @override
  String get repExportClientLoans => 'Sohora amadeni y’abakiriya';

  @override
  String get repExportChargedLoans => 'Sohora amadeni yishyujwe abakozi';

  @override
  String get repExportBalanceSheet => 'Sohora ishusho y’umutungo';

  @override
  String get repExportIncomeStatement => 'Sohora raporo y’inyungu n’igihombo';

  @override
  String get repExportCashFlow =>
      'Sohora raporo y’amafaranga yinjiye n’ayasohotse';

  @override
  String get repExportGeneralLedger => 'Sohora igitabo rusange';

  @override
  String get repExportTransactions => 'Sohora ibikorwa';

  @override
  String repExportSubtitle(String count, String period) {
    return '$count · $period';
  }

  @override
  String repExportSubtitleFiltered(String count, String period, String filter) {
    return '$count · $period · $filter';
  }

  @override
  String repStatementExportSub(String period) {
    return '$period · biteguye nk’uko biri kuri ecran';
  }

  @override
  String repStatementExportSubFiltered(String period) {
    return '$period · byayunguruwe · biteguye nk’uko biri kuri ecran';
  }

  @override
  String get repCreatingPdf => 'Turimo gukora PDF…';

  @override
  String get repPdfFailed => 'Ntibyashobotse gukora PDF. Ongera ugerageze.';

  @override
  String repTransactionsFile(String ledger) {
    return 'Ibikorwa bya $ledger';
  }

  @override
  String get repColDate => 'Itariki';

  @override
  String get repColProductName => 'Izina ry’igicuruzwa';

  @override
  String get repColProductCode => 'Kode y’igicuruzwa';

  @override
  String get repColAction => 'Igikorwa';

  @override
  String get repColOperation => 'Icyakozwe';

  @override
  String get repColQuantity => 'Ingano';

  @override
  String get repColRemainingStock => 'Ingano isigaye mu bubiko';

  @override
  String get repColLedger => 'Konti';

  @override
  String get repColTotalLoan => 'Ideni ryose';

  @override
  String get repColPaidLoan => 'Ideni ryishyuwe';

  @override
  String get repColRemainingLoan => 'Ideni risigaye';

  @override
  String get repColClient => 'Umukiriya';

  @override
  String get repColPhone => 'Telefoni';

  @override
  String get repColLoans => 'Amadeni';

  @override
  String get repColDateCharged => 'Itariki yishyurijweho';

  @override
  String get repColEmployee => 'Umukozi';

  @override
  String get repColSale => 'Igurisha';

  @override
  String get repColSaleDate => 'Itariki y’igurisha';

  @override
  String get repColAmountCharged => 'Amafaranga yishyujwe';

  @override
  String get repColBalance => 'Asigaye';

  @override
  String get repTabActive => 'Biri mu bikorwa';

  @override
  String get repTabReverted => 'Byasubijwe';

  @override
  String get repDateCharged => 'Itariki yishyurijweho';

  @override
  String repDateChargedA11y(String period) {
    return 'Itariki yishyurijweho, $period. Hindura';
  }

  @override
  String get repChargeToEmployee => 'Kwishyuza umukozi';

  @override
  String repChargedRowA11y(String client, String amount, String employee) {
    return '$client, $amount byishyujwe $employee. Ibisobanuro';
  }

  @override
  String repChargedOn(String day) {
    return 'Byishyujwe $day';
  }

  @override
  String repPaidAmount(String amount) {
    return 'Byishyuwe $amount';
  }

  @override
  String get repChargedLoanDetails => 'Ibisobanuro by’ideni ryishyujwe';

  @override
  String get repDetailClient => 'Umukiriya';

  @override
  String get repDetailPhone => 'Nimero ya telefoni';

  @override
  String get repDetailEmployee => 'Umukozi';

  @override
  String get repDetailSale => 'Igurisha';

  @override
  String get repDetailSaleDate => 'Itariki y’igurisha';

  @override
  String get repDetailSaleAmount => 'Amafaranga y’igurisha';

  @override
  String get repDetailPaidBefore => 'Byishyuwe mbere yo kwishyuza';

  @override
  String get repDetailAmountCharged => 'Amafaranga yishyujwe';

  @override
  String get repDetailNote => 'Icyitonderwa';

  @override
  String get repDetailChargedBy => 'Byishyujwe na';

  @override
  String get repDetailChargedOn => 'Byishyujwe ku wa';

  @override
  String get repDetailRevertedBy => 'Byasubijwe na';

  @override
  String get repDetailRevertedOn => 'Byasubijwe ku wa';

  @override
  String get repDetailReason => 'Impamvu';

  @override
  String get repRevertCharge => 'Subiza ideni';

  @override
  String get repRevertTitle => 'Gusubiza iri deni?';

  @override
  String get repRevertBody =>
      'Ideni risubira ku mukiriya n’amafaranga asigaye, kandi umukozi ntakishyuzwa. Inyandiko ibikwa muri Byasubijwe.';

  @override
  String get repReasonOptional => 'Impamvu · si ngombwa';

  @override
  String get repReasonPlaceholder => 'Impamvu risubijwe';

  @override
  String get repReasonA11y => 'Impamvu';

  @override
  String repRevertPasscodeBody(String amount, String employee) {
    return 'Subiza $amount byishyujwe $employee. Andika umubare w’ibanga w’imibare 4.';
  }

  @override
  String get repReverting => 'Turimo gusubiza';

  @override
  String get repRevertedToast => 'Ideni ryasubijwe neza.';

  @override
  String get repEmployee => 'Umukozi';

  @override
  String get repSelectEmployee => 'Hitamo umukozi';

  @override
  String repEmployeeA11y(String name) {
    return 'Umukozi, $name';
  }

  @override
  String get repEmployeeNoneA11y => 'Umukozi, nta wahiswemo';

  @override
  String get repStartDate => 'Itariki yo gutangira';

  @override
  String get repEndDate => 'Itariki yo gusoza';

  @override
  String get repPickDate => 'Hitamo itariki';

  @override
  String repDateFieldA11y(String field, String date) {
    return '$field, $date';
  }

  @override
  String repLoansCount(int count) {
    return 'Amadeni ($count)';
  }

  @override
  String get repSelectAll => 'Hitamo byose';

  @override
  String repLoanRowA11y(String client, String sale, String balance) {
    return '$client, $sale, $balance';
  }

  @override
  String get repChooseEmployeeAndPeriod =>
      'Hitamo umukozi n’igihe kugira ngo ubone amadeni';

  @override
  String get repNoOpenLoans => 'Nta madeni atarishyurwa yabonetse';

  @override
  String get repNotesOptional => 'Ibisobanuro · si ngombwa';

  @override
  String get repNotesPlaceholder => 'Andika ibisobanuro';

  @override
  String get repNotesA11y => 'Ibisobanuro';

  @override
  String repChargeCta(String amount) {
    return 'Kwishyuza umukozi · $amount';
  }

  @override
  String repChargePasscodeBody(String total, String employee) {
    return 'Kwishyuza $employee $total. Andika umubare w’ibanga w’imibare 4.';
  }

  @override
  String get repCharging => 'Turimo kwishyuza';

  @override
  String repLoansCharged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amadeni yishyujwe: $count',
      one: 'Amadeni yishyujwe: 1',
    );
    return '$_temp0';
  }

  @override
  String get repNoLoansCharged => 'Nta deni ryishyujwe';

  @override
  String repLoansNotCharged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amadeni atishyujwe: $count',
      one: 'Amadeni atishyujwe: 1',
    );
    return '$_temp0';
  }

  @override
  String repSkippedLine(String client, String sale, String amount) {
    return '$client · $sale · $amount';
  }

  @override
  String get repViewChargedLoans => 'Reba amadeni yishyujwe';

  @override
  String get repNothingCharged => 'Nta cyishyujwe.';

  @override
  String get repLoanBalance => 'Ideni risigaye';

  @override
  String get repExpandAll => 'Fungura byose';

  @override
  String get repCollapseAll => 'Funga byose';

  @override
  String get repGroupHint => 'Yerekana konti zayo';

  @override
  String get repGrossProfit => 'Inyungu mbumbe';

  @override
  String get repGrossLoss => 'Igihombo mbumbe';

  @override
  String get repOperatingProfit => 'Inyungu y’ibikorwa';

  @override
  String get repOperatingLoss => 'Igihombo cy’ibikorwa';

  @override
  String get repNetProfit => 'Inyungu nyayo';

  @override
  String get repNetLoss => 'Igihombo nyacyo';

  @override
  String get repNetIncrease => 'Iyongera ry’amafaranga';

  @override
  String get repNetDecrease => 'Igabanuka ry’amafaranga';

  @override
  String get repCatAssets => 'Umutungo';

  @override
  String get repCatLiabilities => 'Imyenda';

  @override
  String get repCatEquity => 'Imari shingiro';

  @override
  String get repCatIncome => 'Ibyinjiye';

  @override
  String get repCatExpense => 'Ibyasohotse';

  @override
  String get repCatInflows => 'Amafaranga yinjiye';

  @override
  String get repCatOutflows => 'Amafaranga yasohotse';

  @override
  String get repRetainedEarnings => 'Inyungu zabitswe';

  @override
  String get repAccumulatedProfit => 'Inyungu yegeranyijwe';

  @override
  String get repAccumulatedLoss => 'Igihombo cyegeranyijwe';

  @override
  String get repProfitLossAccount => 'Konti y’inyungu / igihombo';

  @override
  String get repUncategorized => 'Bitari mu cyiciro';

  @override
  String get repAsOfSheet => 'Kugeza ku wa';

  @override
  String repAsOfToday(String day) {
    return 'Kugeza uyu munsi · $day';
  }

  @override
  String repAsOfYesterday(String day) {
    return 'Kugeza ejo hashize · $day';
  }

  @override
  String repAsOfDay(String day) {
    return 'Kugeza ku wa $day';
  }

  @override
  String repAsOfCta(String day) {
    return 'Erekana kugeza ku wa $day';
  }

  @override
  String repAsOfA11y(String name) {
    return 'Kugeza $name. Hindura';
  }

  @override
  String get repDate => 'Itariki';

  @override
  String get repDebit => 'Debit';

  @override
  String get repCredit => 'Credit';

  @override
  String get repTotal => 'Igiteranyo';

  @override
  String get repDebitNone => 'Debit nta na kimwe';

  @override
  String get repCreditNone => 'Credit nta na kimwe';

  @override
  String repDebitA11y(String amount) {
    return 'Debit $amount';
  }

  @override
  String repCreditA11y(String amount) {
    return 'Credit $amount';
  }

  @override
  String repLedgerCode(String code) {
    return 'Kode $code';
  }

  @override
  String repDebitsCredits(String debits, String credits) {
    return 'Debit $debits · Credit $credits';
  }

  @override
  String repLedgerRowA11y(String name, String balance) {
    return '$name, asigaye $balance. Ibikorwa';
  }

  @override
  String repBalanceAmount(String amount) {
    return 'Asigaye $amount';
  }

  @override
  String get repVoucherPayment => 'Ubwishyu bwatanzwe';

  @override
  String get repVoucherReceipt => 'Ubwishyu bwakiriwe';

  @override
  String get repVoucherContra => 'Kohereza amafaranga';

  @override
  String get repVoucherSale => 'Igurisha';

  @override
  String get repVoucherCreditSale => 'Igurisha ku ideni';

  @override
  String get repVoucherPurchase => 'Irangura';

  @override
  String get repVoucherJournal => 'Ikinyamakuru';

  @override
  String get repChargePasscodeTitle => 'Emeza umubare w’ibanga wawe';

  @override
  String get repRevertPasscodeTitle => 'Emeza umubare w’ibanga wawe';

  @override
  String get repLedgersEmpty => 'Nta byanditswe kuri konti biraboneka';

  @override
  String get repTransactionsEmpty => 'Nta bikorwa biraboneka';

  @override
  String repGroupCurrent(String category) {
    return '$category (by\'igihe gito)';
  }

  @override
  String repGroupNonCurrent(String category) {
    return '$category (by\'igihe kirekire)';
  }

  @override
  String repGroupOperating(String category) {
    return '$category (by\'ibikorwa)';
  }

  @override
  String repGroupNonOperating(String category) {
    return '$category (bitari iby\'ibikorwa)';
  }

  @override
  String repGroupDirect(String category) {
    return '$category (bitaziguye)';
  }

  @override
  String repGroupIndirect(String category) {
    return '$category (biziguye)';
  }

  @override
  String repGroupFixed(String category) {
    return '$category (bihoraho)';
  }

  @override
  String repGroupVariable(String category) {
    return '$category (bihindagurika)';
  }

  @override
  String repGroupIntangible(String category) {
    return '$category (bitagaragara)';
  }

  @override
  String repGroupContingent(String category) {
    return '$category (bishoboka)';
  }

  @override
  String repGroupReserve(String category) {
    return '$category (by\'ingoboka)';
  }

  @override
  String get finPaymentsMade => 'Ubwishyu bwatanzwe';

  @override
  String get finPaymentsReceived => 'Ubwishyu bwakiriwe';

  @override
  String get finMoneyTransfers => 'Kwimura amafaranga';

  @override
  String get finFinancialAccounts => 'Konti z’imari';

  @override
  String get finQuickPaymentReceivedFirst => 'Ubwishyu';

  @override
  String get finQuickPaymentReceivedSecond => 'bwakiriwe';

  @override
  String get finQuickMoneyTransferFirst => 'Kwimura';

  @override
  String get finQuickMoneyTransferSecond => 'amafaranga';

  @override
  String get finQuickNewAccountFirst => 'Konti';

  @override
  String get finQuickNewAccountSecond => 'nshya';

  @override
  String get finNewPaymentMadeA11y => 'Ubwishyu bushya bwatanzwe';

  @override
  String get finNewPaymentReceivedA11y => 'Ubwishyu bushya bwakiriwe';

  @override
  String get finNewMoneyTransferA11y => 'Kwimura amafaranga gushya';

  @override
  String get finNewAccountA11y => 'Konti nshya y’imari';

  @override
  String get finNoAccessTitle => 'Nta burenganzira ku mari';

  @override
  String get finNoAccessBody =>
      'Saba nyir’ubucuruzi guha uruhare rwawe uburenganzira ku bwishyu cyangwa kuri konti.';

  @override
  String get finSearchPayments => 'Shakisha ubwishyu';

  @override
  String get finSearchTransfers => 'Shakisha ibyimuwe';

  @override
  String get finExportPaymentsMade => 'Ohereza ubwishyu bwatanzwe';

  @override
  String get finExportPaymentsReceived => 'Ohereza ubwishyu bwakiriwe';

  @override
  String get finExportMoneyTransfers => 'Ohereza ibyimuwe';

  @override
  String finPeriodA11y(String period) {
    return 'Igihe, $period. Hindura';
  }

  @override
  String finPaymentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ubwishyu $count',
      one: 'Ubwishyu 1',
    );
    return '$_temp0';
  }

  @override
  String finTransfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Iyimurwa $count',
      one: 'Iyimurwa 1',
    );
    return '$_temp0';
  }

  @override
  String finParticularsMore(String names, int count) {
    return '$names n’ibindi $count';
  }

  @override
  String finVoucherRowA11y(
    String title,
    String no,
    String date,
    String amount,
  ) {
    return '$title, $no, $date, $amount';
  }

  @override
  String get finEmptyPaymentsMade => 'Nta bwishyu bwatanzwe buraboneka';

  @override
  String get finEmptyPaymentsReceived => 'Nta bwishyu bwakiriwe buraboneka';

  @override
  String get finEmptyMoneyTransfers => 'Nta mafaranga yimuwe araboneka';

  @override
  String get finEmptyBody => 'Bigaragara hano umaze kongeramo kimwe.';

  @override
  String get finAddPayment => 'Ongeraho ubwishyu';

  @override
  String get finAddTransfer => 'Ongeraho iyimurwa';

  @override
  String get finNoResultsBody =>
      'Gerageza irindi jambo cyangwa igihe kirekire.';

  @override
  String get finNothingInPeriod => 'Nta kintu muri iki gihe';

  @override
  String get finNothingInPeriodBody =>
      'Gerageza igihe kirekire cyangwa amayungurura make.';

  @override
  String get finShowAll => 'Erekana byose';

  @override
  String get finFilterPaymentsMade => 'Yungurura ubwishyu bwatanzwe';

  @override
  String get finFilterPaymentsReceived => 'Yungurura ubwishyu bwakiriwe';

  @override
  String get finFilterMoneyTransfers => 'Yungurura ibyimuwe';

  @override
  String get finAnyLedger => 'Konti iyo ari yo yose';

  @override
  String finFilterPickA11y(String title, String value) {
    return '$title, $value';
  }

  @override
  String finFilterPickAnyA11y(String title) {
    return '$title, iyo ari yo yose';
  }

  @override
  String finShowPayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erekana ubwishyu $count',
      one: 'Erekana ubwishyu 1',
    );
    return '$_temp0';
  }

  @override
  String finShowTransfers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erekana iyimurwa $count',
      one: 'Erekana iyimurwa 1',
    );
    return '$_temp0';
  }

  @override
  String get finShowPaymentsNoCount => 'Erekana ubwishyu';

  @override
  String get finShowTransfersNoCount => 'Erekana ibyimuwe';

  @override
  String get finNothingMatches => 'Nta kintu gihuye';

  @override
  String get finBackToFilters => 'Subira ku mayungurura';

  @override
  String get finSearchLedgers => 'Shakisha konti';

  @override
  String get finExportFiltered => 'byayunguruwe';

  @override
  String finExportSearch(String query) {
    return '“$query”';
  }

  @override
  String get finExportColPaymentFor => 'Ubwishyu bwa';

  @override
  String get finExportColPaymentFrom => 'Ubwishyu buturutse';

  @override
  String get finExportColFromAccount => 'Konti iturukamo';

  @override
  String get finExportColToAccount => 'Konti ijyamo';

  @override
  String get finExportColAmount => 'Amafaranga';

  @override
  String get finExportColCode => 'Kode';

  @override
  String get finExportColName => 'Izina';

  @override
  String get finExportColGroup => 'Itsinda';

  @override
  String get finPaymentFor => 'Ubwishyu bwa';

  @override
  String get finPaymentFrom => 'Ubwishyu buturutse';

  @override
  String get finPaymentMode => 'Uburyo bwo kwishyura';

  @override
  String get finFromAccount => 'Konti iturukamo';

  @override
  String get finToAccount => 'Konti ijyamo';

  @override
  String get finAmount => 'Amafaranga';

  @override
  String get finDate => 'Itariki';

  @override
  String get finDescription => 'Ibisobanuro';

  @override
  String get finDetails => 'Ibisobanuro birambuye';

  @override
  String get finPartyName => 'Izina ry’uwo bireba';

  @override
  String get finAttachments => 'Imigereka';

  @override
  String get finCreditSalePayment => 'Ubwishyu bw’ideni';

  @override
  String finAmountValueA11y(String amount) {
    return 'Amafaranga, $amount';
  }

  @override
  String finTransferLineA11y(String from, String to) {
    return 'Kuva kuri $from ujya kuri $to';
  }

  @override
  String finParticularsCount(int count) {
    return 'Ibigize ($count)';
  }

  @override
  String get finSlip => 'Inyemezabwishyu';

  @override
  String get finDeletePayment => 'Siba ubwishyu';

  @override
  String get finDeleteTransfer => 'Siba iyimurwa';

  @override
  String get finSlipPaymentReceipt => 'Payment receipt';

  @override
  String get finSlipReceipt => 'Receipt';

  @override
  String get finSlipTransfer => 'Internal transfer slip';

  @override
  String finSlipA11y(String slip, String no, String amount) {
    return '$slip $no, $amount';
  }

  @override
  String get finSlipNotReady => 'Iyi nyemezabwishyu ntiraboneka.';

  @override
  String get finSlipLoadFailed => 'Ntibyashobotse kuzana inyemezabwishyu.';

  @override
  String finDeleteMadeLine(String amount, String account) {
    return '$amount isubira kuri $account.';
  }

  @override
  String finDeleteReceivedLine(String amount, String account) {
    return '$amount ivanwa kuri $account.';
  }

  @override
  String finDeleteTransferLine(String amount, String to, String from) {
    return '$amount isubizwa kuva kuri $to ijya kuri $from.';
  }

  @override
  String finDeleteCreditSaleLine(String party, String sale) {
    return 'Ideni rya $party kuri $sale ntirizahinduka.';
  }

  @override
  String finDeleteCreditSaleNoSaleLine(String party) {
    return 'Ideni rya $party ntirizahinduka.';
  }

  @override
  String get finEnterPasscode => 'Andika kode yawe.';

  @override
  String get finDeletedTransactionToast => 'Igikorwa cyasibwe neza.';

  @override
  String get finDeletedTransferToast => 'Iyimurwa ry’amafaranga ryasibwe neza.';

  @override
  String get finAlreadyDeleted => 'Byari byarasibwe.';

  @override
  String get finPaymentNotFound => 'Ubu bwishyu ntibukiboneka.';

  @override
  String get finTransferNotFound => 'Iri yimurwa ntirikiboneka.';

  @override
  String get finPaymentLoadingA11y => 'Ubwishyu buri kuzanwa';

  @override
  String get finTransferLoadingA11y => 'Iyimurwa riri kuzanwa';

  @override
  String get finNewPaymentMade => 'Ubwishyu bushya bwatanzwe';

  @override
  String get finEditPaymentMade => 'Hindura ubwishyu bwatanzwe';

  @override
  String get finNewPaymentReceived => 'Ubwishyu bushya bwakiriwe';

  @override
  String get finEditPaymentReceived => 'Hindura ubwishyu bwakiriwe';

  @override
  String get finNewTransfer => 'Iyimurwa rishya';

  @override
  String get finEditTransfer => 'Hindura iyimurwa';

  @override
  String finAmountInA11y(String currency) {
    return 'Amafaranga muri $currency';
  }

  @override
  String get finSelectPaymentFor => 'Hitamo ubwishyu bwa';

  @override
  String get finSelectPaymentFrom => 'Hitamo aho ubwishyu buturutse';

  @override
  String finBalance(String money) {
    return 'Asigaye $money';
  }

  @override
  String finPickerFieldA11y(String label, String value) {
    return '$label, $value';
  }

  @override
  String get finPickerNoneSelected => 'nta cyatoranyijwe';

  @override
  String finPickerBalanceA11y(String money) {
    return 'asigaye $money';
  }

  @override
  String finPickerAfterA11y(String money) {
    return 'nyuma y’ibi $money';
  }

  @override
  String finCodeLine(String code) {
    return 'Kode $code';
  }

  @override
  String get finParticulars => 'Ibigize';

  @override
  String get finParticularName => 'Izina';

  @override
  String get finParticularNamePlaceholder => 'urugero: Barafu';

  @override
  String get finParticularDescription => 'Ibisobanuro · si ngombwa';

  @override
  String get finAddDetails => 'Ongeraho ibisobanuro';

  @override
  String get finAddParticular => 'Ongeraho ikigize';

  @override
  String get finTotalAmount => 'Amafaranga yose';

  @override
  String finParticularNameA11y(int index) {
    return 'Izina ry’ikigize $index';
  }

  @override
  String finParticularAmountA11y(int index, String currency) {
    return 'Amafaranga y’ikigize $index muri $currency';
  }

  @override
  String finParticularDescriptionA11y(int index) {
    return 'Ibisobanuro by’ikigize $index';
  }

  @override
  String finRemoveNamedA11y(String name) {
    return 'Kuraho $name';
  }

  @override
  String finRemoveParticularA11y(int index) {
    return 'Kuraho ikigize $index';
  }

  @override
  String finCtaAddPayment(String amount) {
    return 'Ongeraho ubwishyu · $amount';
  }

  @override
  String finCtaUpdatePayment(String amount) {
    return 'Vugurura ubwishyu · $amount';
  }

  @override
  String finCtaAddTransfer(String amount) {
    return 'Ongeraho iyimurwa · $amount';
  }

  @override
  String finCtaUpdateTransfer(String amount) {
    return 'Vugurura iyimurwa · $amount';
  }

  @override
  String get finUpdatePayment => 'Vugurura ubwishyu';

  @override
  String get finUpdateTransfer => 'Vugurura iyimurwa';

  @override
  String finToastPaymentAddedFrom(String amount, String account) {
    return 'Ubwishyu bwongeweho · $amount kuva kuri $account';
  }

  @override
  String finToastPaymentAddedInto(String amount, String account) {
    return 'Ubwishyu bwongeweho · $amount kuri $account';
  }

  @override
  String finToastTransferAdded(String amount, String account) {
    return 'Iyimurwa ryongeweho · $amount kuri $account';
  }

  @override
  String finToastPaymentUpdatedFrom(String amount, String account) {
    return 'Ubwishyu bwavuguruwe · $amount kuva kuri $account';
  }

  @override
  String finToastPaymentUpdatedInto(String amount, String account) {
    return 'Ubwishyu bwavuguruwe · $amount kuri $account';
  }

  @override
  String finToastTransferUpdated(String amount, String account) {
    return 'Iyimurwa ryavuguruwe · $amount kuri $account';
  }

  @override
  String get finAmountRequired => 'Amafaranga arakenewe.';

  @override
  String get finAmountAboveZero => 'Andika amafaranga arenze 0.';

  @override
  String get finPaymentForRequired => 'Ubwishyu bwa burakenewe.';

  @override
  String get finPaymentFromRequired => 'Aho ubwishyu buturutse harakenewe.';

  @override
  String get finPaymentModeRequired => 'Uburyo bwo kwishyura burakenewe.';

  @override
  String get finFromAccountRequired => 'Konti iturukamo irakenewe.';

  @override
  String get finToAccountRequired => 'Konti ijyamo irakenewe.';

  @override
  String get finNameRequired => 'Izina rirakenewe.';

  @override
  String get finFromToSame => 'Konti iturukamo n’ijyamo zigomba gutandukana.';

  @override
  String finInsufficientBalance(
    String name,
    String available,
    String requested,
  ) {
    return 'Amafaranga ari kuri konti $name ntahagije. Ahari: $available, Asabwa: $requested.';
  }

  @override
  String finCreateTimeout(String list) {
    return 'Banza urebe $list mbere yo kongera kugerageza.';
  }

  @override
  String get finLookupsFailed => 'Ntibyashobotse kuzana konti.';

  @override
  String get finNoAccountsYet => 'Nta konti irabaho';

  @override
  String get finAccountName => 'Izina';

  @override
  String get finAccountNamePlaceholder => 'Andika izina rya konti';

  @override
  String get finGroup => 'Itsinda';

  @override
  String get finGroupRequired => 'Itsinda rirakenewe.';

  @override
  String get finLedgerGroupsLink => 'Amatsinda ya konti';

  @override
  String get finLedgerGroupsGuide => 'Amatsinda ya konti z’ibaruramari';

  @override
  String get finAddAccount => 'Ongeraho konti';

  @override
  String finAccountNameTaken(String name) {
    return '$name isanzwe ihari. Koresha irindi zina.';
  }

  @override
  String get finAccountCreatedToast => 'Konti y’imari yakozwe neza.';

  @override
  String get finAccountUpdatedToast => 'Konti y’imari yavuguruwe neza.';

  @override
  String get finAccountDeletedToast => 'Konti y’imari yasibwe neza.';

  @override
  String get finEditAccount => 'Hindura konti';

  @override
  String get finAccountGroupPlaceholder => 'Hitamo itsinda rya konti';

  @override
  String finGroupFieldA11y(String value) {
    return 'Itsinda, $value';
  }

  @override
  String get finUpdateAccount => 'Vugurura konti';

  @override
  String get finDeleteAccount => 'Siba konti';

  @override
  String get finBackToAccountForm => 'Subira ku ifishi ya konti';

  @override
  String get finConfirmPasscode =>
      'Andika kode yawe y’imibare 4 kugira ngo wemeze.';

  @override
  String get finExportFinancialAccounts => 'Ohereza konti z’imari';

  @override
  String get finSearchNameOrCode => 'Shakisha izina cyangwa kode';

  @override
  String finAccountRowMeta(String group, String code) {
    return '$group · Kode $code';
  }

  @override
  String finAccountRowA11y(String name, String group, String code) {
    return '$name, $group, kode $code. Hindura';
  }

  @override
  String finAccountRowPlainA11y(String name, String group, String code) {
    return '$name, $group, kode $code';
  }

  @override
  String finAccountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Konti $count',
      one: 'Konti 1',
    );
    return '$_temp0';
  }

  @override
  String get finAccountsNoMatch => 'Nta konti ihuye';

  @override
  String get finClearSearchAndFilter => 'Siba ibyashakishijwe n’iyungurura';

  @override
  String get finAccountsEmptyTitle => 'Nta konti z’imari ziraboneka';

  @override
  String get finAccountsEmptyBody => 'Konti wongeyeho zigaragara hano.';

  @override
  String get finFilterByGroup => 'Yungurura ukurikije itsinda';

  @override
  String get finSearchGroups => 'Shakisha amatsinda';

  @override
  String get finAnyGroup => 'Itsinda iryo ari ryo ryose';

  @override
  String get finGroupTypeExpenses => 'Ibisohoka';

  @override
  String get finGroupTypeIncome => 'Ibyinjira';

  @override
  String get finGroupTypeEquity => 'Imari shingiro';

  @override
  String get finGroupTypeLiabilities => 'Imyenda';

  @override
  String get finGroupTypeAssets => 'Umutungo';

  @override
  String finShowAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erekana konti $count',
      one: 'Erekana konti 1',
    );
    return '$_temp0';
  }

  @override
  String get finShowAccountsNoCount => 'Erekana konti';

  @override
  String get finNoAccountsInGroup => 'Nta konti iri muri iri tsinda';

  @override
  String finNoGroupsMatch(String query) {
    return 'Nta tsinda rihuye na “$query”';
  }

  @override
  String get finDateCreated => 'Itariki yakoreweho';

  @override
  String finDateCreatedA11y(String span) {
    return 'Itariki yakoreweho, $span';
  }

  @override
  String get finFilterAccounts => 'Yungurura konti';

  @override
  String finCreatedChip(String span) {
    return 'Yakozwe $span';
  }

  @override
  String get finAccountsOfflineBody =>
      'Konti z’imari zikeneye murandasi. Nta kibikwa kuri iyi telefoni.';

  @override
  String get finAccountDeleteOffline =>
      'Nta interineti ihari. Konti ntirasibwa.';

  @override
  String get finPaymentsOfflineBody =>
      'Ubwishyu bukenera interineti. Nta kibikwa kuri iyi telefone.';

  @override
  String get finTransfersOfflineBody =>
      'Kohereza amafaranga bikenera interineti. Nta kibikwa kuri iyi telefone.';

  @override
  String get finPaymentsErrorTitle => 'Ntibyashobotse gufungura ubwishyu';

  @override
  String get finTransfersErrorTitle => 'Ntibyashobotse gufungura ihererekanya';

  @override
  String finFilterChipFrom(String name) {
    return 'Kuva kuri $name';
  }

  @override
  String finFilterChipTo(String name) {
    return 'Kuri $name';
  }

  @override
  String get finPaymentDetailOfflineBody =>
      'Ubwishyu bukeneye murandasi. Nta kibikwa kuri iyi telefoni.';

  @override
  String get finTransferDetailOfflineBody =>
      'Kwimura amafaranga bikeneye murandasi. Nta kibikwa kuri iyi telefoni.';

  @override
  String get finPaymentStaleBody => 'Ubu bwishyu bushobora kuba butavuguruye.';

  @override
  String get finTransferStaleBody => 'Iri yimurwa rishobora kuba ritavuguruye.';

  @override
  String get finPaymentDeleteOffline => 'Nta murandasi. Ubwishyu ntiburasibwa.';

  @override
  String get finTransferDeleteOffline =>
      'Nta murandasi. Iri yimurwa ntirirasibwa.';

  @override
  String finCantUpdateTitle(String no) {
    return 'Ntibishoboka guhindura $no';
  }

  @override
  String get admNewEmployeeFirst => 'Umukozi';

  @override
  String get admNewEmployeeSecond => 'mushya';

  @override
  String get admNewEmployeeA11y => 'Umukozi mushya';

  @override
  String get admEditBusinessFirst => 'Hindura';

  @override
  String get admEditBusinessSecond => 'ubucuruzi';

  @override
  String get admEditBusinessA11y => 'Hindura umwirondoro w’ubucuruzi';

  @override
  String get admBusinessProfile => 'Umwirondoro w’ubucuruzi';

  @override
  String get admEmployees => 'Abakozi';

  @override
  String get admPermissions => 'Uburenganzira';

  @override
  String get admActivityLogs => 'Amateka y’ibikorwa';

  @override
  String get admNoAccessTitle => 'Nta burenganzira ufite ku buyobozi';

  @override
  String get admNoAccessBody =>
      'Saba nyir’ubucuruzi guha uruhare rwawe uburenganzira ku buyobozi.';

  @override
  String get admAccessLost => 'Ntukigira uburenganzira kuri iyi paji.';

  @override
  String admBizTin(String number) {
    return 'TIN $number';
  }

  @override
  String get admBizAddress => 'Aderesi';

  @override
  String get admBizContactEmail => 'Imeyili yo kuvugana';

  @override
  String get admBizContactPhone => 'Telefoni yo kuvugana';

  @override
  String get admBizCurrency => 'Ifaranga';

  @override
  String admBizCurrencyValue(String name, String code) {
    return '$name ($code)';
  }

  @override
  String get admBizMomoCode => 'Kode ya Momo';

  @override
  String get admBizMomoName => 'Izina rya Momo';

  @override
  String get admBizDayEndsAt => 'Umunsi urangira saa';

  @override
  String get admBizCreditCategory => 'Icyiciro cy’ideni';

  @override
  String get admBizNone => 'Nta na kimwe';

  @override
  String get admBizEmptyValue => '-';

  @override
  String get admBizNoBusinessTitle => 'Nta bucuruzi bukora bwabonetse';

  @override
  String get admBizNoBusinessBody => 'Nta bucuruzi bukora bwo kwerekana.';

  @override
  String get admBizLoadError => 'Ntibyashobotse kuzana umwirondoro w’ubucuruzi';

  @override
  String get admBizOfflineBody =>
      'Umwirondoro w’ubucuruzi ukeneye murandasi. Nta kibikwa kuri iyi telefoni.';

  @override
  String get admBizFormTitle => 'Vugurura umwirondoro w’ubucuruzi';

  @override
  String get admBizCancelA11y => 'Funga usubire inyuma';

  @override
  String get admBizLogoA11y => 'Ikirango cy’ubucuruzi. Hindura';

  @override
  String get admBizFormName => 'Izina';

  @override
  String get admBizFormNameHint => 'Andika izina ry’ubucuruzi';

  @override
  String get admBizFormTin => 'Nimero ya TIN';

  @override
  String get admBizFormTinHint => 'Andika nimero ya TIN';

  @override
  String get admBizFormAddress => 'Aderesi';

  @override
  String get admBizFormAddressHint => 'Andika aderesi y’ubucuruzi';

  @override
  String get admBizFormEmail => 'Imeyili yo kuvugana';

  @override
  String get admBizFormEmailHint => 'Andika imeyili yo kuvugana';

  @override
  String get admBizFormPhone => 'Nimero ya telefoni yo kuvugana';

  @override
  String get admBizFormPhoneHint => 'Andika nimero ya telefoni yo kuvugana';

  @override
  String get admBizFormMomoCode => 'Kode ya Momo';

  @override
  String get admBizFormMomoCodeHint => 'Andika kode ya Momo';

  @override
  String get admBizFormMomoName => 'Izina rya Momo';

  @override
  String get admBizFormMomoNameHint => 'Andika izina rya Momo';

  @override
  String get admBizOperationCurrency => 'Ifaranga rikoreshwa';

  @override
  String admBizDayEndA11y(String time) {
    return 'Umunsi urangira saa $time. Hindura';
  }

  @override
  String get admBizHourA11y => 'Isaha';

  @override
  String admBizUseHour(String time) {
    return 'Koresha $time';
  }

  @override
  String get admBizSave => 'Vugurura amakuru y’ubucuruzi';

  @override
  String get admBizSaved => 'Amakuru y’ubucuruzi yavuguruwe neza.';

  @override
  String get admBizSaveFailed =>
      'Ntibyashobotse kuvugurura umwirondoro w’ubucuruzi.';

  @override
  String get admLogoUploadFailed =>
      'Ntibyashobotse kohereza ikirango. Nta cyabitswe.';

  @override
  String get admBizDuplicate =>
      'Iyi TIN cyangwa iyi meyili bisanzwe bikoreshwa n’ubundi bucuruzi.';

  @override
  String get admBizErrName => 'Izina rigomba kugira nibura inyuguti 3.';

  @override
  String get admBizErrTin => 'Nimero ya TIN igomba kugira nibura inyuguti 3.';

  @override
  String get admBizErrAddress => 'Aderesi igomba kugira nibura inyuguti 3.';

  @override
  String get admBizErrEmail => 'Andika imeyili nyayo.';

  @override
  String get admBizErrPhone =>
      'Nimero ya telefoni igomba kugira nibura imibare 7.';

  @override
  String get admBizErrMomoCode => 'Kode ya Momo irakenewe.';

  @override
  String get admBizErrMomoName => 'Izina rya Momo rirakenewe.';

  @override
  String get empRolePermissions => 'Uburenganzira bw’inshingano';

  @override
  String get empSearch => 'Shakisha abakozi';

  @override
  String empCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Abakozi $count',
      one: 'Umukozi 1',
    );
    return '$_temp0';
  }

  @override
  String get empEmptyPeriod => 'Nta bakozi muri iki gihe';

  @override
  String get empEmptyTitle => 'Nta bakozi barahari';

  @override
  String get empClearSearchAndPeriod => 'Siba ishakisha n’igihe';

  @override
  String get empLoadError => 'Ntibyashobotse kuzana abakozi';

  @override
  String get empOfflineBody =>
      'Abakozi bakeneye murandasi. Nta kibikwa kuri iyi telefoni.';

  @override
  String empRowA11y(String name, String roles, String status) {
    return '$name, $roles, $status';
  }

  @override
  String empRowLockedA11y(String name, String roles, String status) {
    return '$name, $roles, $status, yafunzwe';
  }

  @override
  String get empA11yActive => 'arakora';

  @override
  String get empA11yInactive => 'ntarakora';

  @override
  String get empStatusActive => 'Arakora';

  @override
  String get empStatusInactive => 'Ntarakora';

  @override
  String get empLocked => 'Yafunzwe';

  @override
  String empStatusWithLocked(String status) {
    return '$status · Yafunzwe';
  }

  @override
  String get empRowNoRoles => 'Nta nshingano';

  @override
  String empRowMeta(String phone, String roles) {
    return '$phone · $roles';
  }

  @override
  String get empFirstName => 'Izina ry’irikirisitu';

  @override
  String get empLastName => 'Izina ry’umuryango';

  @override
  String get empPhone => 'Nimero ya telefoni';

  @override
  String get empRole => 'Inshingano';

  @override
  String get empRoles => 'Inshingano';

  @override
  String get empStatus => 'Imimerere';

  @override
  String get empEdit => 'Hindura';

  @override
  String empEditA11y(String name) {
    return 'Hindura $name';
  }

  @override
  String get empManageAccess => 'Gena uburenganzira ku bucuruzi';

  @override
  String get empLockAccount => 'Funga konti';

  @override
  String get empUnlockAccount => 'Fungura konti';

  @override
  String empLockA11y(String name) {
    return 'Funga konti ya $name';
  }

  @override
  String empUnlockA11y(String name) {
    return 'Fungura konti ya $name';
  }

  @override
  String get empDelete => 'Siba umukozi';

  @override
  String get empGone => 'Uyu mukozi yakuweho.';

  @override
  String empLockTitle(String name) {
    return 'Gufunga konti ya $name?';
  }

  @override
  String get empLockBody =>
      'Ntazashobora kwinjira kugeza uyifunguye. Andika umubare w’ibanga.';

  @override
  String empUnlockTitle(String name) {
    return 'Gufungura konti ya $name?';
  }

  @override
  String get empUnlockBody =>
      'Azongera ashobore kwinjira. Andika umubare w’ibanga.';

  @override
  String get empDeleteBody =>
      'Ntazongera kugera kuri porogaramu no kuri POS. Andika umubare w’ibanga.';

  @override
  String get empLocking => 'Turimo gufunga';

  @override
  String get empUnlocking => 'Turimo gufungura';

  @override
  String get empLockedToast => 'Konti yafunzwe neza.';

  @override
  String get empUnlockedToast => 'Konti yafunguwe neza.';

  @override
  String get empDeletedToast => 'Umukozi yasibwe neza.';

  @override
  String get empChangeOffline => 'Nta murandasi. Nta cyahindutse.';

  @override
  String get empDeleteOffline => 'Nta murandasi. Umukozi ntiyasibwe.';

  @override
  String get empFormNewTitle => 'Umukozi mushya';

  @override
  String get empFormEditTitle => 'Vugurura umukozi';

  @override
  String get empPhonePlaceholder => '0788 123 456';

  @override
  String get empRoleSection => 'Inshingano z’umukozi';

  @override
  String get empAdd => 'Ongeraho umukozi';

  @override
  String get empUpdate => 'Vugurura umukozi';

  @override
  String get empErrFirstName => 'Izina ry’irikirisitu rirakenewe.';

  @override
  String get empErrLastName => 'Izina ry’umuryango rirakenewe.';

  @override
  String get empErrPhoneEmpty => 'Nimero ya telefoni irakenewe.';

  @override
  String get empErrPhoneChars =>
      'Nimero ya telefoni ishobora kugira imibare, +, imyanya n’udukoni gusa.';

  @override
  String get empErrRoles => 'Hitamo nibura inshingano imwe.';

  @override
  String get empRolesLoadError => 'Ntibyashobotse kuzana inshingano';

  @override
  String get empNoRoles =>
      'Nta nshingano zirahari. Ongeraho imwe muri Uburenganzira bw’inshingano.';

  @override
  String get empSavedToast => 'Umukozi yabitswe neza.';

  @override
  String get empUpdatedToast => 'Umukozi yavuguruwe neza.';

  @override
  String get empCreatePartial =>
      'Konti yakozwe ariko ntiyashoboye kongerwa muri ubu bucuruzi. Vugana n’ubufasha bwa Umo.';

  @override
  String get empHasAccess => 'Afite uburenganzira';

  @override
  String get empWillGetAccess => 'Azahabwa uburenganzira';

  @override
  String get empTapToGive => 'Kanda umuhe uburenganzira';

  @override
  String get empAccessSave => 'Bika impinduka';

  @override
  String get empAccessSaved => 'Uburenganzira ku bucuruzi bwavuguruwe neza.';

  @override
  String get empAccessSaveFailed =>
      'Ntibyashobotse kubika uburenganzira. Ongera ugerageze.';

  @override
  String get empAccessLoadError => 'Ntibyashobotse kuzana ubucuruzi';

  @override
  String get empAccessNoneTitle => 'Nta bucuruzi buhari';

  @override
  String get empAccessNoneBody => 'Nta bucuruzi bwo guha uyu mukozi.';

  @override
  String get roleNew => 'Inshingano nshya';

  @override
  String roleRowA11y(String name, String description) {
    return '$name, $description. Uburenganzira';
  }

  @override
  String roleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inshingano $count',
      one: 'Inshingano 1',
    );
    return '$_temp0';
  }

  @override
  String get roleLoadError => 'Ntibyashobotse kuzana inshingano';

  @override
  String get roleEmpty => 'Nta nshingano zirahari';

  @override
  String roleCanOpenA11y(String name) {
    return '$name, ashobora gufungura';
  }

  @override
  String roleCantOpenA11y(String name) {
    return '$name, ntashobora gufungura';
  }

  @override
  String roleAlsoA11y(String scopes) {
    return 'kandi $scopes';
  }

  @override
  String get roleGone => 'Izi nshingano ntizikibaho.';

  @override
  String get roleTreeEmpty => 'Nta burenganzira burahari.';

  @override
  String get roleEdit => 'Hindura inshingano';

  @override
  String get roleChangePermissions => 'Hindura uburenganzira';

  @override
  String get roleDelete => 'Siba inshingano';

  @override
  String get roleFormNewTitle => 'Inshingano nshya';

  @override
  String get roleFormEditTitle => 'Vugurura inshingano';

  @override
  String get roleNameLabel => 'Izina ry’inshingano';

  @override
  String get roleNamePlaceholder => 'Andika izina ry’inshingano';

  @override
  String get roleNameRequired => 'Izina ry’inshingano rirakenewe.';

  @override
  String get roleNameTaken => 'Hari inshingano zisanzwe zifite iri zina.';

  @override
  String get roleDescriptionLabel => 'Ibisobanuro';

  @override
  String get roleDescriptionPlaceholder => 'Andika ibisobanuro by’inshingano';

  @override
  String get roleDescriptionRequired => 'Ibisobanuro birakenewe.';

  @override
  String get roleAdd => 'Ongeraho inshingano';

  @override
  String get roleUpdate => 'Vugurura inshingano';

  @override
  String get roleAdded => 'Inshingano zongewe neza.';

  @override
  String get roleUpdated => 'Inshingano zavuguruwe neza.';

  @override
  String roleDeleteTitle(String name) {
    return 'Gusiba inshingano za $name?';
  }

  @override
  String get roleDeleteBody => 'Andika umubare w’ibanga.';

  @override
  String get roleDeleted => 'Inshingano zasibwe neza.';

  @override
  String get roleInUse =>
      'Izi nshingano zahawe abakozi, ntizishobora gusibwa. Banza uzibakureho.';

  @override
  String get permMenuStructure => 'Imiterere ya menu';

  @override
  String permAllOf(String name) {
    return '$name yose';
  }

  @override
  String get permRoles => 'Inshingano';

  @override
  String get permUsers => 'Abakoresha';

  @override
  String permCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uburenganzira $count',
      one: 'Uburenganzira 1',
    );
    return '$_temp0';
  }

  @override
  String permSubjectRowA11y(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'uburenganzira $count',
      one: 'uburenganzira 1',
    );
    return '$name, $_temp0';
  }

  @override
  String get permNoSubjects => 'Nta nshingano zirabona iyi menu.';

  @override
  String get permNoUsers => 'Nta muntu urabona iyi menu.';

  @override
  String get permNoPolicy =>
      'Iyi menu nta tegeko ry’inshingano cyangwa ry’abakoresha irabona.';

  @override
  String get permAssignRole => 'Tanga inshingano';

  @override
  String get permAssignUser => 'Tanga umukoresha';

  @override
  String permAssignRoleTitle(String name) {
    return 'Tanga inshingano kuri $name';
  }

  @override
  String permAssignUserTitle(String name) {
    return 'Tanga umukoresha kuri $name';
  }

  @override
  String get permPickRole => 'Hitamo inshingano';

  @override
  String get permPickUser => 'Hitamo umuntu';

  @override
  String permAssignNamed(String name) {
    return 'Tanga $name';
  }

  @override
  String get permAllRolesAssigned => 'Inshingano zose zatanzwe.';

  @override
  String get permAllUsersAssigned => 'Bose bahawe.';

  @override
  String get permRoleAssigned => 'Inshingano zahawe menu neza.';

  @override
  String get permUserAssigned => 'Umukoresha yahawe menu neza.';

  @override
  String get permAssignFailed => 'Ntibyashobotse gutanga. Ongera ugerageze.';

  @override
  String get permNoScopes => 'Nta burenganzira buhari kuri iyi menu.';

  @override
  String get permNoScopesAssign => 'Nta burenganzira buhari kuri iyi menu.';

  @override
  String get permAssigned => 'Uburenganzira bwatanzwe neza.';

  @override
  String get permUnassigned => 'Uburenganzira bwakuweho neza.';

  @override
  String get permUpdateFailed => 'Ntibyashobotse guhindura uburenganzira.';

  @override
  String get permOn => 'Birakora';

  @override
  String get permOff => 'Ntibikora';

  @override
  String get permLoadError => 'Ntibyashobotse kuzana uburenganzira';

  @override
  String get permMenusEmpty => 'Nta menu yo kwerekana';

  @override
  String get permScopeRead => 'Gusoma';

  @override
  String get permScopeCreate => 'Gukora';

  @override
  String get permScopeUpdate => 'Kuvugurura';

  @override
  String get permScopeDelete => 'Gusiba';

  @override
  String get permScopeExport => 'Kohereza hanze';

  @override
  String get permScopeViewActivityLogs => 'Kureba amateka y’ibikorwa';

  @override
  String get permScopeLockAndUnlock => 'Gufunga no gufungura konti';

  @override
  String get permScopeAddPermission => 'Kongeraho uburenganzira';

  @override
  String get permScopeRemovePermission => 'Gukuraho uburenganzira';

  @override
  String get permScopeManageUiElements => 'Gucunga ibigize porogaramu';

  @override
  String get actSearch => 'Shakisha ibikorwa';

  @override
  String get actFilterTitle => 'Yungurura amateka y’ibikorwa';

  @override
  String get actEmptyBody => 'Gerageza irindi jambo, iyungurura cyangwa igihe.';

  @override
  String get actClearAll => 'Siba ishakisha n’iyungurura';

  @override
  String get actPreview => 'Reba';

  @override
  String actPreviewA11y(String field) {
    return 'Reba $field';
  }

  @override
  String get admLogoSheetTitle => 'Ikirango cy’ubucuruzi';

  @override
  String get admBizStaleBody => 'Iyi myirondoro ishobora kuba itavuguruye.';

  @override
  String get admBizLoadingA11y => 'Turimo gufungura umwirondoro w’ubucuruzi';

  @override
  String get empFormLoadingA11y => 'Turimo kuzana umukozi';

  @override
  String get empRolesLoadingA11y => 'Turimo kuzana inshingano';

  @override
  String get empAccessLoadingA11y => 'Turimo kuzana ubucuruzi';

  @override
  String get empLoadingA11y => 'Turimo kuzana abakozi';

  @override
  String get roleDeleteOffline => 'Nta murandasi. Inshingano ntizasibwe.';

  @override
  String get staffAppsTitle => 'Porogaramu';

  @override
  String get staffSomethingWrong => 'Habayeho ikibazo. Ongera ugerageze.';

  @override
  String get staffOfflineNothingDeleted => 'Nta murandasi. Nta cyasibwe.';

  @override
  String get staffOfflineNothingChanged => 'Nta murandasi. Nta cyahindutse.';

  @override
  String get staffPasscodeCantUndo =>
      'Ntibishobora gusubizwa inyuma. Andika umubare w’ibanga.';

  @override
  String get staffValueTooLong => 'Kimwe mu byo wanditse ni kirekire cyane.';

  @override
  String get staffUnknownCustomer => 'Umukiriya utazwi';

  @override
  String staffBusinessCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ubucuruzi $count',
      one: 'Ubucuruzi 1',
    );
    return '$_temp0';
  }

  @override
  String staffDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Iminsi $count',
      one: 'Umunsi 1',
    );
    return '$_temp0';
  }

  @override
  String staffRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inyandiko $count',
      one: 'Inyandiko 1',
    );
    return '$_temp0';
  }

  @override
  String staffSheetSub(String sub, int count) {
    return '$sub · $count';
  }

  @override
  String staffDueOn(String date) {
    return 'ntarengwa $date';
  }

  @override
  String staffAmountDue(String amount) {
    return '$amount bisigaye kwishyurwa';
  }

  @override
  String staffLimitLower(String amount) {
    return 'imbibi $amount';
  }

  @override
  String staffNextBilling(String date) {
    return 'Kwishyuza gutaha $date';
  }

  @override
  String staffEnded(String date) {
    return 'Byarangiye $date';
  }

  @override
  String get staffAutoRenewOn => 'Kwivugurura byikora birakora';

  @override
  String get staffAutoRenewOff => 'Kwivugurura byikora ntibikora';

  @override
  String get staffAutoRenewOnLower => 'kwivugurura byikora birakora';

  @override
  String get staffAutoRenewOffLower => 'kwivugurura byikora ntibikora';

  @override
  String staffRemoveName(String name) {
    return 'Kuramo $name';
  }

  @override
  String staffBackTo(String name) {
    return 'Subira kuri $name';
  }

  @override
  String staffDotJoin(String first, String second) {
    return '$first · $second';
  }

  @override
  String get staffHomeFiguresA11y => 'Umo kugeza ubu';

  @override
  String get staffHomeFigCustomers => 'Abakiriya';

  @override
  String get staffHomeFigBusinesses => 'Ubucuruzi';

  @override
  String get staffHomeFigBusinessesSub => 'Kuri Umo';

  @override
  String get staffHomeFigSubscriptions => 'Ifatabuguzi';

  @override
  String staffHomeFigSubscriptionsSub(int count) {
    return 'Arakora · $count mu igerageza';
  }

  @override
  String get staffHomeFigPayments => 'Ubwishyu';

  @override
  String staffHomeFigFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count byanze',
      one: '1 wanze',
    );
    return '$_temp0';
  }

  @override
  String get staffHomeFigNoneFailed => 'Nta byanze';

  @override
  String staffHomeFigA11y(String label, String value, String sub) {
    return '$label, $value, $sub';
  }

  @override
  String get staffHomeLoadErrorTitle => 'Imibare ntiyabonetse';

  @override
  String get staffHomeNeedsAttention => 'Bikeneye kwitabwaho';

  @override
  String get staffHomeOverdueInvoices => 'Inyemezabuguzi zarengeje igihe';

  @override
  String get staffHomeFailedPayments => 'Ubwishyu bwanze';

  @override
  String get staffHomeSuspendedCustomers => 'Abakiriya bahagaritswe';

  @override
  String staffHomeAttentionA11y(String label, int count) {
    return '$label, $count';
  }

  @override
  String get staffHomeCaughtUpTitle => 'Byose biri ku murongo';

  @override
  String get staffHomeCaughtUpBody =>
      'Nta nyemezabuguzi zarengeje igihe, nta bwishyu bwanze, nta mukiriya wahagaritswe.';

  @override
  String get staffHomeSubscriptions => 'Ifatabuguzi';

  @override
  String staffHomeStatusA11y(String status, int count) {
    return 'Ifatabuguzi $status, $count';
  }

  @override
  String staffHomeStatusSheetTitle(String status) {
    return 'Ifatabuguzi: $status';
  }

  @override
  String get staffHomeNewCustomers => 'Abakiriya bashya';

  @override
  String get staffHomeSeeAll => 'Reba byose';

  @override
  String staffHomeNewCustomerA11y(String name, String meta, String date) {
    return '$name, $meta, kuva $date';
  }

  @override
  String get staffHomeLatestPayments => 'Ubwishyu buheruka';

  @override
  String get staffHomeOverdueSub => 'Zitishyuwe nyuma y’itariki ntarengwa';

  @override
  String get staffHomeFailedSub => 'Ubwishyu butagezweho';

  @override
  String get staffHomeSuspendedSub => 'Konti zahagaritswe by’agateganyo';

  @override
  String get staffHomeOpenCustomers => 'Fungura Abakiriya';

  @override
  String get staffHomeWontRenew => 'Ntizivugurura yonyine';

  @override
  String get staffCustomersExport => 'Ohereza abakiriya';

  @override
  String get staffCustomersSearch => 'Shakisha abakiriya';

  @override
  String get staffCustomersNoMatch => 'Nta mukiriya uhuye';

  @override
  String get staffCustomersClearSearchFilters => 'Siba ishakisha n’iyungurura';

  @override
  String get staffCustomersEmptyTitle => 'Nta bakiriya barahari';

  @override
  String get staffCustomersErrorTitle => 'Abakiriya ntibabonetse';

  @override
  String get staffCustomersErrorBody => 'Habayeho ikibazo mu kuzana abakiriya.';

  @override
  String staffCustomersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Abakiriya $count',
      one: 'Umukiriya 1',
    );
    return '$_temp0';
  }

  @override
  String get staffCustomersNoBusinesses => 'Nta bucuruzi';

  @override
  String get staffCustomersBusinessesUnavailable => 'Ubucuruzi ntibubonetse';

  @override
  String staffCustomersBalance(String balances) {
    return 'Asigaye $balances';
  }

  @override
  String staffCustomerRowA11y(
    String name,
    String status,
    String codes,
    String businesses,
    String balances,
  ) {
    return '$name, $status, $codes, $businesses, asigaye $balances';
  }

  @override
  String get staffCustomersFilterTitle => 'Yungurura abakiriya';

  @override
  String get staffCustomersAccountStatus => 'Imiterere ya konti';

  @override
  String get staffCustomersCurrency => 'Ifaranga';

  @override
  String get staffCustomersShowResults => 'Erekana ibisubizo';

  @override
  String staffCustomerRecordsOneOwner(int count) {
    return 'Inyandiko $count z’umukiriya, nyirazo umwe';
  }

  @override
  String get staffCustomerNoContactSaved => 'Nta muntu wo kuvugisha wabitswe';

  @override
  String get staffCustomerBalances => 'Amafaranga asigaye';

  @override
  String get staffCustomerBalance => 'Asigaye';

  @override
  String staffCustomerLimit(String amount) {
    return 'Imbibi $amount';
  }

  @override
  String staffCustomerBusinessesTitle(int count) {
    return 'Ubucuruzi · $count';
  }

  @override
  String get staffCustomerNoBusinesses => 'Nta bucuruzi kuri iyi konti.';

  @override
  String staffCustomerSubscriptionsTitle(int count) {
    return 'Ifatabuguzi · $count';
  }

  @override
  String get staffCustomerSubscriptionTitle => 'Ifatabuguzi';

  @override
  String get staffCustomerNoSubscriptions => 'Nta fatabuguzi.';

  @override
  String get staffCustomerLatestInvoices => 'Inyemezabuguzi ziheruka';

  @override
  String get staffCustomerNoInvoices => 'Nta nyemezabuguzi irahari.';

  @override
  String get staffCustomerLatestPayments => 'Ubwishyu buheruka';

  @override
  String get staffCustomerNoPayments => 'Nta bwishyu burahari.';

  @override
  String get staffCustomerContacts => 'Abo kuvugisha';

  @override
  String get staffCustomerPrimary => 'Uw’ibanze';

  @override
  String get staffCustomerNoContacts => 'Nta bo kuvugisha babitswe.';

  @override
  String get staffCustomerPaymentMethods => 'Uburyo bwo kwishyura';

  @override
  String get staffCustomerNoPaymentMethods =>
      'Nta buryo bwo kwishyura bwabitswe.';

  @override
  String get staffCustomerAccount => 'Konti';

  @override
  String get staffCustomerAccountId => 'Nimero ya konti';

  @override
  String get staffCustomerCurrency => 'Ifaranga';

  @override
  String get staffCustomerBillingAddress => 'Aderesi yo kwishyuriraho';

  @override
  String get staffCustomerShippingAddress => 'Aderesi yo kohererezaho';

  @override
  String get staffCustomerSameAsBilling => 'Ni imwe n’iyo kwishyuriraho';

  @override
  String get staffCustomerSince => 'Umukiriya kuva';

  @override
  String staffCustomerNoteFor(String code) {
    return 'Icyitonderwa · $code';
  }

  @override
  String get staffCustomerBack => 'Subira ku Bakiriya';

  @override
  String get staffMethodMobileMoney => 'Mobile money';

  @override
  String get staffMethodCard => 'Ikarita';

  @override
  String get staffMethodBankTransfer => 'Kohereza kuri banki';

  @override
  String staffMethodExpires(String date) {
    return 'irangira $date';
  }

  @override
  String get staffMethodDefault => 'Isanzwe';

  @override
  String get staffMethodVerified => 'Byemejwe';

  @override
  String get staffPlansSearch => 'Shakisha amapaki';

  @override
  String get staffPlansNew => 'Ipaki nshya';

  @override
  String staffPlansCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amapaki $count',
      one: 'Ipaki 1',
    );
    return '$_temp0';
  }

  @override
  String get staffPlansErrorTitle => 'Amapaki ntiyabonetse';

  @override
  String get staffPlansErrorBody => 'Habayeho ikibazo mu kuzana amapaki.';

  @override
  String get staffPlansEmptyTitle => 'Nta mapaki arahari';

  @override
  String staffPlanTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Igerageza ry’iminsi $count',
      one: 'Igerageza ry’umunsi 1',
    );
    return '$_temp0';
  }

  @override
  String get staffPlanNoTrial => 'Nta gerageza';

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
  String get staffPlanBack => 'Subira ku Mapaki';

  @override
  String get staffPlanActions => 'Ibikorwa ku ipaki';

  @override
  String get staffPlanPublic => 'Rusange';

  @override
  String get staffPlanNotPublic => 'Si rusange';

  @override
  String staffPlanCycleSetupFee(String cycle, String amount) {
    return '$cycle · Amafaranga yo gutangiza $amount';
  }

  @override
  String staffPlanCycleNoSetupFee(String cycle) {
    return '$cycle · Nta mafaranga yo gutangiza';
  }

  @override
  String get staffPlanCode => 'Kode y’ipaki';

  @override
  String get staffPlanType => 'Ubwoko bw’ipaki';

  @override
  String get staffPlanBillingCycle => 'Igihe cyo kwishyuza';

  @override
  String get staffPlanCurrency => 'Ifaranga';

  @override
  String get staffPlanTrialPeriod => 'Igihe cy’igerageza';

  @override
  String get staffPlanMaxUsers => 'Abakoresha ntarengwa';

  @override
  String get staffPlanMaxStorage => 'Ububiko ntarengwa';

  @override
  String staffPlanStorageGb(String size) {
    return '$size GB';
  }

  @override
  String get staffPlanOrdering => 'Urutonde';

  @override
  String get staffPlanPublicPlan => 'Ipaki rusange';

  @override
  String get staffPlanDescription => 'Ibisobanuro';

  @override
  String get staffPlanTerms => 'Amabwiriza n’amategeko';

  @override
  String get staffPlanFeatures => 'Ibiranga';

  @override
  String get staffPlanTiers => 'Ibyiciro by’ibiciro';

  @override
  String get staffPlanAddOns => 'Inyongera';

  @override
  String staffPlanFeaturesTitle(int count) {
    return 'Ibiranga · $count';
  }

  @override
  String staffPlanFeatureMeta(String type, String order) {
    return '$type · Umwanya $order';
  }

  @override
  String get staffPlanHighlighted => 'Byagaragajwe';

  @override
  String staffPlanTiersTitle(int count) {
    return 'Ibyiciro by’ibiciro · $count';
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
    return 'Kuva kuri $min kugeza kuri $max';
  }

  @override
  String staffPlanTierFromA11y(String min) {
    return '$min cyangwa birenga';
  }

  @override
  String staffPlanAddOnsTitle(int count) {
    return 'Inyongera · $count';
  }

  @override
  String get staffPlanRecurring => 'Bisubiramo';

  @override
  String get staffPlanOneTime => 'Rimwe gusa';

  @override
  String get staffPlanActive => 'Birakora';

  @override
  String get staffPlanNotActive => 'Ntibikora';

  @override
  String get staffPlanGone => 'Iyi paki ntikibaho.';

  @override
  String get staffPlanEdit => 'Hindura ipaki';

  @override
  String get staffPlanDelete => 'Siba ipaki';

  @override
  String get staffPlanDeletedToast => 'Ipaki yasibwe neza.';

  @override
  String get staffPlanFormUpdate => 'Vugurura ipaki';

  @override
  String get staffPlanFormParts => 'Ibice by’ifishi';

  @override
  String get staffPlanPartDetails => 'Ibisobanuro';

  @override
  String staffPlanPartFeatures(int count) {
    return 'Ibiranga $count';
  }

  @override
  String staffPlanPartTiers(int count) {
    return 'Ibyiciro $count';
  }

  @override
  String staffPlanPartAddOns(int count) {
    return 'Inyongera $count';
  }

  @override
  String staffPlanPartHasErrors(String part) {
    return '$part, harimo amakosa';
  }

  @override
  String get staffPlanName => 'Izina ry’ipaki';

  @override
  String get staffPlanNameRequired => 'Izina ry’ipaki rirakenewe.';

  @override
  String get staffPlanTypeRequired => 'Ubwoko bw’ipaki burakenewe.';

  @override
  String get staffPlanCycleRequired => 'Igihe cyo kwishyuza kirakenewe.';

  @override
  String get staffPlanCurrencyRequired => 'Ifaranga rirakenewe.';

  @override
  String get staffPlanBasePrice => 'Igiciro fatizo';

  @override
  String staffPlanBasePriceIn(String code) {
    return 'Igiciro fatizo muri $code';
  }

  @override
  String get staffPlanBasePriceRequired => 'Igiciro fatizo kirakenewe.';

  @override
  String get staffPlanSetupFeeOptional =>
      'Amafaranga yo gutangiza · si ngombwa';

  @override
  String staffPlanSetupFeeIn(String code) {
    return 'Amafaranga yo gutangiza muri $code';
  }

  @override
  String get staffPlanAmountPlaceholder => 'amafaranga';

  @override
  String get staffPlanTrialOptional => 'Igihe cy’igerageza · si ngombwa';

  @override
  String get staffPlanDaysSuffix => 'iminsi';

  @override
  String get staffPlanMaxUsersOptional => 'Abakoresha ntarengwa · si ngombwa';

  @override
  String get staffPlanMaxStorageOptional => 'Ububiko ntarengwa · si ngombwa';

  @override
  String get staffPlanGbSuffix => 'GB';

  @override
  String get staffPlanStatusOptional => 'Imiterere · si ngombwa';

  @override
  String get staffPlanDescriptionPlaceholder => 'Icyo ipaki igenewe';

  @override
  String get staffPlanDescriptionRequired => 'Ibisobanuro birakenewe.';

  @override
  String get staffPlanTermsOptional => 'Amabwiriza n’amategeko · si ngombwa';

  @override
  String get staffPlanTermsPlaceholder => 'Andika amabwiriza n’amategeko';

  @override
  String get staffPlanFeatureName => 'Izina';

  @override
  String get staffPlanFeatureNamePlaceholder => 'urugero: Abakozi';

  @override
  String staffPlanFeatureNameA11y(int index) {
    return 'Izina ry’ikiranga $index';
  }

  @override
  String staffPlanFeatureFallback(int index) {
    return 'ikiranga $index';
  }

  @override
  String get staffPlanFeatureType => 'Ubwoko';

  @override
  String staffPlanFeatureTypeOf(String name) {
    return 'Ubwoko bwa $name';
  }

  @override
  String get staffPlanFeatureNameRequired => 'Izina ry’ikiranga rirakenewe.';

  @override
  String get staffPlanFeatureTypeRequired => 'Ubwoko bw’ikiranga burakenewe.';

  @override
  String get staffPlanFeatureValue => 'Agaciro';

  @override
  String get staffPlanFeatureValuePlaceholder => 'urugero: 10';

  @override
  String staffPlanFeatureValueOf(String name) {
    return 'Agaciro ka $name';
  }

  @override
  String get staffPlanFeatureOrder => 'Umwanya';

  @override
  String staffPlanFeatureOrderOf(String name) {
    return 'Umwanya wa $name';
  }

  @override
  String get staffPlanFeatureValueRequired => 'Agaciro k’ikiranga karakenewe.';

  @override
  String staffPlanHighlightName(String name) {
    return 'Garagaza $name';
  }

  @override
  String get staffPlanNoFeatures => 'Nta biranga birahari.';

  @override
  String get staffPlanAddFeature => 'Ongeraho ikiranga';

  @override
  String get staffPlanTierMin => 'Umubare muto';

  @override
  String get staffPlanTierMaxOptional => 'Ntarengwa · si ngombwa';

  @override
  String get staffPlanTierNoLimit => 'Nta mbibi';

  @override
  String staffPlanTierMinA11y(int index) {
    return 'Umubare muto w’icyiciro $index';
  }

  @override
  String staffPlanTierMaxA11y(int index) {
    return 'Umubare ntarengwa w’icyiciro $index';
  }

  @override
  String staffPlanTierRemove(int index) {
    return 'Kuramo icyiciro $index';
  }

  @override
  String get staffPlanTierMinError => 'Umubare muto ugomba kuba nibura 1.';

  @override
  String get staffPlanTierUnitPrice => 'Igiciro cy’imwe';

  @override
  String staffPlanTierUnitPriceA11y(int index, String code) {
    return 'Igiciro cy’imwe cy’icyiciro $index muri $code';
  }

  @override
  String get staffPlanTierUnitPriceRequired => 'Igiciro cy’imwe kirakenewe.';

  @override
  String get staffPlanDescriptionOptional => 'Ibisobanuro · si ngombwa';

  @override
  String get staffPlanTierDescriptionPlaceholder => 'Abo iki cyiciro kigenewe';

  @override
  String staffPlanTierDescriptionA11y(int index) {
    return 'Ibisobanuro by’icyiciro $index';
  }

  @override
  String get staffPlanNoTiers => 'Nta byiciro by’ibiciro birahari.';

  @override
  String get staffPlanAddTier => 'Ongeraho icyiciro';

  @override
  String get staffPlanAddOnNamePlaceholder =>
      'urugero: Igikoresho cya POS cyiyongera';

  @override
  String staffPlanAddOnNameA11y(int index) {
    return 'Izina ry’inyongera $index';
  }

  @override
  String staffPlanAddOnFallback(int index) {
    return 'inyongera $index';
  }

  @override
  String get staffPlanAddOnNameRequired => 'Izina ry’inyongera rirakenewe.';

  @override
  String get staffPlanAddOnPrice => 'Igiciro';

  @override
  String staffPlanAddOnPriceA11y(String name, String code) {
    return 'Igiciro cya $name muri $code';
  }

  @override
  String get staffPlanAddOnPriceRequired => 'Igiciro kirakenewe.';

  @override
  String get staffPlanAddOnDescriptionPlaceholder => 'Icyo yongeraho';

  @override
  String staffPlanAddOnDescriptionA11y(String name) {
    return 'Ibisobanuro bya $name';
  }

  @override
  String staffPlanAddOnRecurringA11y(String name) {
    return '$name irisubiramo';
  }

  @override
  String staffPlanAddOnActiveA11y(String name) {
    return '$name irakora';
  }

  @override
  String get staffPlanNoAddOns => 'Nta nyongera irahari.';

  @override
  String get staffPlanAddAddOn => 'Ongeraho inyongera';

  @override
  String get staffPlanCreate => 'Kora ipaki';

  @override
  String get staffPlanCreatedToast => 'Ipaki yakozwe neza.';

  @override
  String get staffPlanUpdatedToast => 'Ipaki yavuguruwe neza.';

  @override
  String get staffAppsSearch => 'Shakisha porogaramu';

  @override
  String get staffAppsNew => 'Porogaramu nshya';

  @override
  String staffAppsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Porogaramu $count',
      one: 'Porogaramu 1',
    );
    return '$_temp0';
  }

  @override
  String get staffAppsErrorTitle => 'Porogaramu ntizabonetse';

  @override
  String get staffAppsErrorBody => 'Habayeho ikibazo mu kuzana porogaramu.';

  @override
  String get staffAppsEmptyTitle => 'Nta porogaramu irahari';

  @override
  String staffAppRowA11y(String name, String code, String platforms) {
    return '$name, kode $code, $platforms';
  }

  @override
  String get staffAppCode => 'Kode';

  @override
  String get staffAppLinks => 'Imiyoboro';

  @override
  String get staffAppOpenLink => 'Fungura';

  @override
  String get staffAppVersions => 'Verisiyo';

  @override
  String get staffAppEdit => 'Hindura porogaramu';

  @override
  String get staffAppDelete => 'Siba porogaramu';

  @override
  String get staffAppName => 'Izina';

  @override
  String get staffAppNameRequired => 'Izina rirakenewe.';

  @override
  String get staffAppCodeRequired => 'Kode irakenewe.';

  @override
  String get staffAppPlatform => 'Urubuga';

  @override
  String get staffAppPlatformRequired => 'Urubuga rurakenewe.';

  @override
  String staffAppPlatformForLinkA11y(int index) {
    return 'Urubuga rw’umuyoboro $index';
  }

  @override
  String get staffAppLink => 'Umuyoboro';

  @override
  String get staffAppLinkPlaceholder => 'https://';

  @override
  String get staffAppLinkRequired => 'Umuyoboro urakenewe.';

  @override
  String get staffAppLinkInvalid => 'Andika umuyoboro utangirwa na https://';

  @override
  String get staffAppAddLink => 'Ongeraho umuyoboro';

  @override
  String staffAppRemoveLinkA11y(int index) {
    return 'Kuramo umuyoboro $index';
  }

  @override
  String get staffAppFormUpdate => 'Vugurura porogaramu';

  @override
  String get staffAppFormAdd => 'Ongeraho porogaramu';

  @override
  String get staffAppCreatedToast => 'Porogaramu yakozwe neza.';

  @override
  String get staffAppUpdatedToast => 'Porogaramu yavuguruwe neza.';

  @override
  String get staffAppDeletedToast => 'Porogaramu yasibwe neza.';

  @override
  String get staffAppDeleteBlocked =>
      'Iyi porogaramu ifite verisiyo cyangwa ibikoresho, ntishobora gusibwa.';

  @override
  String get staffAppCodeTaken => 'Hari porogaramu isanzwe ifite iyi kode.';

  @override
  String get staffAppPlatformTaken => 'Buri rubuga rugira umuyoboro umwe gusa.';

  @override
  String get staffVersionsSegmentsA11y => 'Amategeko ya verisiyo';

  @override
  String get staffVersionPolicy => 'Itegeko rya verisiyo';

  @override
  String get staffVersionAllowance => 'Uruhushya rwa verisiyo';

  @override
  String get staffVersionsSearch => 'Shakisha verisiyo';

  @override
  String get staffVersionsBack => 'Subira kuri Porogaramu';

  @override
  String get staffVersionBackToVersions => 'Subira kuri Verisiyo';

  @override
  String staffVersionPoliciesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amategeko $count ya verisiyo',
      one: 'Itegeko 1 rya verisiyo',
    );
    return '$_temp0';
  }

  @override
  String staffVersionAllowancesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impushya $count za verisiyo',
      one: 'Uruhushya 1 rwa verisiyo',
    );
    return '$_temp0';
  }

  @override
  String get staffVersionNoPolicies => 'Nta mategeko ya verisiyo arahari';

  @override
  String get staffVersionNoAllowances => 'Nta mpushya za verisiyo zirahari';

  @override
  String get staffVersionAddPolicy => 'Ongeraho itegeko rya verisiyo';

  @override
  String get staffVersionAddAllowance => 'Ongeraho uruhushya rwa verisiyo';

  @override
  String get staffVersionNewPolicy => 'Itegeko rishya rya verisiyo';

  @override
  String get staffVersionNewAllowance => 'Uruhushya rushya rwa verisiyo';

  @override
  String get staffVersionUpdatePolicy => 'Vugurura itegeko rya verisiyo';

  @override
  String get staffVersionUpdateAllowance => 'Vugurura uruhushya rwa verisiyo';

  @override
  String staffVersionMinVersion(String version) {
    return 'Verisiyo nto $version';
  }

  @override
  String staffVersionVersion(String version) {
    return 'Verisiyo $version';
  }

  @override
  String staffVersionPolicyLabel(String version) {
    return 'itegeko rya verisiyo $version';
  }

  @override
  String staffVersionAllowanceLabel(String version) {
    return 'uruhushya rwa verisiyo $version';
  }

  @override
  String staffVersionWhen(String from, String to) {
    return '$from → $to';
  }

  @override
  String get staffVersionNoEnd => 'nta herezo';

  @override
  String staffVersionRowA11y(String title, String status, String when) {
    return '$title, $status, $when';
  }

  @override
  String get staffVersionActiveLower => 'irakora';

  @override
  String get staffVersionInactiveLower => 'ntikora';

  @override
  String get staffVersionActive => 'Irakora';

  @override
  String get staffVersionInactive => 'Ntikora';

  @override
  String get staffVersionMandatory => 'Itegetswe';

  @override
  String get staffVersionNotMandatory => 'Ntitegetswe';

  @override
  String get staffVersionMinAcceptable => 'Verisiyo nto yemewe';

  @override
  String get staffVersionMinAcceptableRequired =>
      'Verisiyo nto yemewe irakenewe.';

  @override
  String get staffVersionExpression => 'Imvugo ya verisiyo';

  @override
  String get staffVersionExpressionRequired => 'Imvugo ya verisiyo irakenewe.';

  @override
  String get staffVersionExpressionInvalid =>
      'Koresha verisiyo nka 2.2.4 cyangwa 2.2.*.';

  @override
  String get staffVersionScope => 'Ikigenderwaho';

  @override
  String get staffVersionScopeRequired => 'Ikigenderwaho kirakenewe.';

  @override
  String get staffVersionDevice => 'Igikoresho';

  @override
  String get staffVersionUser => 'Ukoresha';

  @override
  String get staffVersionPickDevice => 'Hitamo igikoresho';

  @override
  String get staffVersionPickUser => 'Hitamo ukoresha';

  @override
  String get staffVersionDeviceRequired => 'Igikoresho kirakenewe.';

  @override
  String get staffVersionUserRequired => 'Ukoresha arakenewe.';

  @override
  String get staffVersionNotPicked => 'ntacyatoranyijwe';

  @override
  String get staffVersionSearchDevices => 'Shakisha ibikoresho';

  @override
  String get staffVersionSearchUsers => 'Shakisha abakoresha';

  @override
  String get staffVersionEffectiveFrom => 'Bitangira gukurikizwa';

  @override
  String get staffVersionEffectiveFromRequired =>
      'Itariki yo gutangira irakenewe.';

  @override
  String get staffVersionEffectiveTo => 'Birangira gukurikizwa';

  @override
  String get staffVersionEffectiveToOptional =>
      'Birangira gukurikizwa · si ngombwa';

  @override
  String get staffVersionPickDateTime => 'Hitamo itariki n’isaha';

  @override
  String get staffVersionNotSet => 'ntibyashyizweho';

  @override
  String get staffVersionNoEndDate => 'Nta tariki yo kurangira';

  @override
  String get staffVersionNoEndDateLower => 'nta tariki yo kurangira';

  @override
  String get staffVersionStatus => 'Imiterere';

  @override
  String get staffVersionNotes => 'Ibisobanuro';

  @override
  String get staffVersionReason => 'Impamvu';

  @override
  String get staffVersionNotesOptional => 'Ibisobanuro · si ngombwa';

  @override
  String get staffVersionReasonOptional => 'Impamvu · si ngombwa';

  @override
  String get staffVersionNotesPlaceholder => 'Andika ibisobanuro';

  @override
  String get staffVersionReasonPlaceholder => 'Andika impamvu';

  @override
  String get staffVersionActivate => 'Tangiza';

  @override
  String get staffVersionDeactivate => 'Hagarika';

  @override
  String get staffVersionDeletePolicy => 'Siba itegeko rya verisiyo';

  @override
  String get staffVersionDeleteAllowance => 'Siba uruhushya rwa verisiyo';

  @override
  String staffVersionActivateTitle(String label) {
    return 'Gutangiza $label?';
  }

  @override
  String staffVersionDeactivateTitle(String label) {
    return 'Guhagarika $label?';
  }

  @override
  String get staffVersionDeactivateBody =>
      'Ntikurikizwa kugeza uyitangije bundi bushya. Andika umubare w’ibanga.';

  @override
  String get staffVersionActivateBody =>
      'Yongera gukurikizwa guhera ku matariki yayo. Andika umubare w’ibanga.';

  @override
  String get staffVersionPolicyCreatedToast =>
      'Itegeko rya verisiyo ryakozwe neza.';

  @override
  String get staffVersionPolicyUpdatedToast =>
      'Itegeko rya verisiyo ryavuguruwe neza.';

  @override
  String get staffVersionPolicyDeletedToast =>
      'Itegeko rya verisiyo ryasibwe neza.';

  @override
  String get staffVersionPolicyActivatedToast =>
      'Itegeko rya verisiyo ryatangijwe neza.';

  @override
  String get staffVersionPolicyDeactivatedToast =>
      'Itegeko rya verisiyo ryahagaritswe neza.';

  @override
  String get staffVersionAllowanceCreatedToast =>
      'Uruhushya rwa verisiyo rwakozwe neza.';

  @override
  String get staffVersionAllowanceUpdatedToast =>
      'Uruhushya rwa verisiyo rwavuguruwe neza.';

  @override
  String get staffVersionAllowanceDeletedToast =>
      'Uruhushya rwa verisiyo rwasibwe neza.';

  @override
  String get staffVersionAllowanceActivatedToast =>
      'Uruhushya rwa verisiyo rwatangijwe neza.';

  @override
  String get staffVersionAllowanceDeactivatedToast =>
      'Uruhushya rwa verisiyo rwahagaritswe neza.';

  @override
  String get staffDateTimeQuickDates => 'Amatariki yihuse';

  @override
  String get staffDateTimeTomorrow => 'Ejo';

  @override
  String get staffDateTimeKeepsApplying => 'Bikomeza gukurikizwa';

  @override
  String get staffDateTimeDate => 'Itariki';

  @override
  String get staffDateTimeTime => 'Isaha';

  @override
  String get staffDateTimeHour => 'Isaha';

  @override
  String get staffDateTimeMinute => 'Umunota';

  @override
  String get staffDateTimeUseNoEnd => 'Koresha nta tariki yo kurangira';

  @override
  String staffDateTimeValue(String date, String time) {
    return '$date · $time';
  }

  @override
  String staffDateTimeRowA11y(String label, String value) {
    return '$label, $value';
  }

  @override
  String get staffResourcesSearch => 'Shakisha ibikoresho by’urubuga';

  @override
  String get staffResourcesNew => 'Igikoresho gishya';

  @override
  String get staffResourcesBack => 'Subira ku Bikoresho';

  @override
  String get staffResourcesDateAdded => 'Itariki cyongereweho';

  @override
  String staffResourcesDateAddedA11y(String period) {
    return 'Itariki cyongereweho, $period. Hindura';
  }

  @override
  String get staffResourcesClearSearchDate => 'Siba ishakisha n’itariki';

  @override
  String get staffResourcesNoneInPeriod =>
      'Nta bikoresho byongeweho muri iki gihe';

  @override
  String get staffResourcesEmptyTitle => 'Nta bikoresho birahari';

  @override
  String get staffResourcesErrorTitle => 'Ibikoresho ntibyabonetse';

  @override
  String get staffResourcesErrorBody =>
      'Habayeho ikibazo mu kuzana ibikoresho.';

  @override
  String staffResourcesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ibikoresho $count',
      one: 'Igikoresho 1',
    );
    return '$_temp0';
  }

  @override
  String staffResourceChildren(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ibyana $count',
      one: 'Icyana 1',
    );
    return '$_temp0';
  }

  @override
  String get staffResourceNoLink => 'Nta muyoboro';

  @override
  String get staffResourceNoLinkHash => 'Nta muyoboro (#)';

  @override
  String staffResourceRowA11y(String name, String meta, String policy) {
    return '$name, $meta, $policy';
  }

  @override
  String staffResourceChildA11y(String name, String parent, String meta) {
    return '$name, icyana cya $parent, $meta';
  }

  @override
  String staffResourceShowChildren(int count, String name) {
    return 'Erekana ibyana $count bya $name';
  }

  @override
  String staffResourceHideChildren(int count, String name) {
    return 'Hisha ibyana $count bya $name';
  }

  @override
  String get staffResourceName => 'Izina';

  @override
  String get staffResourceParent => 'Umubyeyi';

  @override
  String get staffResourceType => 'Ubwoko';

  @override
  String get staffResourceAlias => 'Izina ry’inzira';

  @override
  String get staffResourcePolicyType => 'Ubwoko bw’itegeko';

  @override
  String get staffResourceIcon => 'Akashushondanga';

  @override
  String get staffResourceOrdering => 'Urutonde';

  @override
  String get staffResourceDescription => 'Ibisobanuro';

  @override
  String get staffResourcePermissionTypes => 'Ubwoko bw’uburenganzira';

  @override
  String get staffResourceEdit => 'Hindura igikoresho';

  @override
  String get staffResourceAddChild => 'Ongeraho icyana';

  @override
  String get staffResourceSwitchPolicy => 'Hindura ubwoko bw’itegeko';

  @override
  String get staffResourceDelete => 'Siba igikoresho';

  @override
  String get staffResourceFormChild => 'Icyana gishya';

  @override
  String get staffResourceFormUpdate => 'Vugurura igikoresho';

  @override
  String get staffResourceFormAdd => 'Ongeraho igikoresho';

  @override
  String staffResourceUnder(String parent) {
    return 'Munsi ya $parent';
  }

  @override
  String get staffResourceNameRequired => 'Izina rirakenewe.';

  @override
  String get staffResourceTypeRequired => 'Ubwoko bw’igikoresho burakenewe.';

  @override
  String get staffResourcePolicyTypeRequired => 'Ubwoko bw’itegeko burakenewe.';

  @override
  String get staffResourceAliasRequired => 'Izina ry’inzira rirakenewe.';

  @override
  String get staffResourceIconOptional => 'Akashushondanga · si ngombwa';

  @override
  String get staffResourceOrderingError =>
      'Urutonde rugomba kuba 0 cyangwa birenga.';

  @override
  String get staffResourceDescriptionOptional => 'Ibisobanuro · si ngombwa';

  @override
  String get staffResourceDescriptionPlaceholder => 'Andika ibisobanuro';

  @override
  String get staffResourceAddedToast => 'Igikoresho cyongeweho neza.';

  @override
  String get staffResourceUpdatedToast => 'Igikoresho cyavuguruwe neza.';

  @override
  String get staffResourceDeletedToast => 'Igikoresho cyasibwe neza.';

  @override
  String staffResourceDeleteChildren(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ibyana byacyo $count bijya ku rwego rwa mbere.',
      one: 'Icyana cyacyo 1 kijya ku rwego rwa mbere.',
    );
    return '$_temp0';
  }

  @override
  String staffResourceSwitchTitle(String name, String type) {
    return 'Guhindura $name ukagishyira kuri $type?';
  }

  @override
  String get staffResourceSwitchBody =>
      'Uburenganzira bwose bwacyo burasimburwa. Andika umubare w’ibanga.';

  @override
  String get staffResourceSwitchWarning =>
      'Guhindura ubwoko bw’itegeko bisimbuza uburenganzira bwose bw’iki gikoresho ubu buri hasi.';

  @override
  String get staffResourcePermissions => 'Uburenganzira';

  @override
  String get staffResourceUsersPermissions =>
      'Abakoresha n’uburenganzira bwabo';

  @override
  String get staffResourceRolesPermissions =>
      'Inshingano n’uburenganzira bwazo';

  @override
  String get staffResourceAddUser => 'Ongeraho ukoresha';

  @override
  String get staffResourceAddRole => 'Ongeraho inshingano';

  @override
  String get staffResourceUser => 'Ukoresha';

  @override
  String get staffResourceRole => 'Inshingano';

  @override
  String staffResourceUserN(int index) {
    return 'Ukoresha $index';
  }

  @override
  String staffResourceRoleN(int index) {
    return 'Inshingano $index';
  }

  @override
  String staffResourcePermissionsFor(String who) {
    return 'Uburenganzira bwa $who';
  }

  @override
  String get staffResourceNothingToAssign => 'Nta cyo gutanga.';

  @override
  String get staffResourcePolicySwitchedToast =>
      'Ubwoko bw’itegeko bwahinduwe neza.';

  @override
  String get staffPermTypesTitle => 'Ubwoko bw’uburenganzira';

  @override
  String staffPermTypesOnlyOn(String resource) {
    return 'Kuri $resource gusa';
  }

  @override
  String staffPermTypesOnlyOnA11y(String resource) {
    return 'Ubwoko bw’uburenganzira kuri $resource gusa';
  }

  @override
  String get staffPermTypesUmoStaff => 'Abakozi ba Umo';

  @override
  String get staffPermTypesNone => 'Nta na kimwe kirahari.';

  @override
  String get staffPermTypesNew => 'Ubwoko bushya bw’uburenganzira';

  @override
  String staffPermTypesOn(String resource) {
    return 'Kuri $resource';
  }

  @override
  String get staffPermTypesName => 'Izina';

  @override
  String get staffPermTypesNameRequired => 'Izina rirakenewe.';

  @override
  String get staffPermTypesNameTooLong =>
      'Izina rigomba kugira inyuguti 45 gusa cyangwa munsi.';

  @override
  String get staffPermTypesDuplicate =>
      'Ubu bwoko bw’uburenganzira busanzwe buhari.';

  @override
  String staffPermTypesSavedAs(String code) {
    return 'Bibikwa nka $code';
  }

  @override
  String get staffPermTypesAdd => 'Ongeraho ubwoko bw’uburenganzira';

  @override
  String staffPermTypesRemoveTitle(String name) {
    return 'Gukuramo $name?';
  }

  @override
  String staffPermTypesRemoveBody(String resource) {
    return 'Inshingano zose n’abakoresha bose barabutakaza kuri $resource. Andika umubare w’ibanga.';
  }

  @override
  String get staffPermTypesCreatedToast =>
      'Ubwoko bw’uburenganzira bwakozwe neza.';

  @override
  String get staffPermTypesDeletedToast =>
      'Ubwoko bw’uburenganzira bwasibwe neza.';

  @override
  String get staffPermTypesErrorTitle =>
      'Ubwoko bw’uburenganzira ntibwabonetse';

  @override
  String get staffAppsLoadingA11y => 'Turimo kuzana porogaramu';

  @override
  String get staffAppGone => 'Iyi porogaramu ntikibaho.';

  @override
  String staffAppOpenForA11y(String name, String platform) {
    return 'Fungura $name kuri $platform';
  }

  @override
  String get staffAppPlatformsError => 'Imbuga ntizabonetse';

  @override
  String staffAppLinkFieldA11y(int index) {
    return 'Umurongo $index';
  }

  @override
  String get staffVersionsLoadingA11y => 'Turimo kuzana verisiyo';

  @override
  String get staffVersionsErrorTitle => 'Verisiyo ntizabonetse';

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
  String get staffVersionPolicyGone => 'Iri tegeko rya verisiyo ntirikibaho.';

  @override
  String get staffVersionAllowanceGone =>
      'Uru ruhushya rwa verisiyo ntirukibaho.';

  @override
  String get staffVersionActivating => 'Turimo gukora';

  @override
  String get staffVersionDeactivating => 'Turimo guhagarika';

  @override
  String get staffVersionDevicesLoadingA11y => 'Turimo kuzana ibikoresho';

  @override
  String get staffVersionUsersLoadingA11y => 'Turimo kuzana abakoresha';

  @override
  String get staffVersionDevicesError => 'Ibikoresho ntibyabonetse';

  @override
  String get staffVersionUsersError => 'Abakoresha ntibabonetse';

  @override
  String get staffVersionNoDevices => 'Nta bikoresho birahari';

  @override
  String get staffVersionNoUsers => 'Nta bakoresha barahari';

  @override
  String staffVersionDevicesNoMatch(String query) {
    return 'Nta gikoresho gihuye na “$query”';
  }

  @override
  String staffVersionUsersNoMatch(String query) {
    return 'Nta mukoresha uhuye na “$query”';
  }

  @override
  String get staffVersionMinAcceptablePlaceholder => 'urugero 2.4.0';

  @override
  String get staffVersionExpressionPlaceholder => 'urugero 2.2.4 cyangwa 2.2.*';

  @override
  String get staffVersionScopesError => 'Ibigenderwaho ntibyabonetse';

  @override
  String get staffVersionFormLoadingA11y => 'Turimo kuzana verisiyo';

  @override
  String get staffCustomersLoadingA11y => 'Turimo gufungura abakiriya';

  @override
  String get staffCustomerLoadingA11y => 'Turimo gufungura umukiriya';

  @override
  String get staffCustomerBusinesses => 'Ubucuruzi';

  @override
  String get staffCustomersColName => 'Izina';

  @override
  String get staffCustomersColCode => 'Kode y\'umukiriya';

  @override
  String get staffCustomersColCreditLimit => 'Igipimo cy\'ideni';

  @override
  String get staffCustomersColNote => 'Icyitonderwa';

  @override
  String get staffCustomersColStatus => 'Imiterere';

  @override
  String get staffPlanFormLoadingA11y => 'Turimo kuzana ifishi y’ipaki';

  @override
  String get staffPlanFormStatusA11y => 'Imiterere';

  @override
  String staffPlanCurrencyA11y(String code, String name) {
    return '$code, $name';
  }

  @override
  String staffPlanPartFeaturesA11y(int count) {
    return 'Ibiranga, $count';
  }

  @override
  String staffPlanPartTiersA11y(int count) {
    return 'Ibyiciro, $count';
  }

  @override
  String staffPlanPartAddOnsA11y(int count) {
    return 'Inyongera, $count';
  }

  @override
  String get staffPlansLoadingA11y => 'Turimo kuzana amapaki';

  @override
  String get staffPlanLoadingA11y => 'Turimo kuzana ipaki';

  @override
  String get staffPlanRefreshStaleBody => 'Iyi paki ishobora kuba itavuguruye.';

  @override
  String staffPlanSetupFeeLine(String amount) {
    return 'Amafaranga yo gutangiza $amount';
  }

  @override
  String get staffPlanNoSetupFee => 'Nta mafaranga yo gutangiza';

  @override
  String get staffResourceGone => 'Iki gice ntikikiriho.';

  @override
  String get staffResourcesLoadingA11y => 'Birimo gufungura ibice';

  @override
  String get staffResourceSwitching => 'Birimo guhindura';

  @override
  String get staffResourceSwitchSameHint => 'Hitamo ubundi bwoko bwa politiki';

  @override
  String get staffResourceNoScopes =>
      'Nta bwoko bw’uburenganzira buri kuri iki gice kugeza ubu.';

  @override
  String get staffPermTypesRemoving => 'Birimo gukuraho';

  @override
  String get staffPermTypesGone => 'Ubu bwoko bw’uburenganzira ntibukiriho.';

  @override
  String get staffPermTypesLoadingA11y =>
      'Birimo gufungura ubwoko bw’uburenganzira';

  @override
  String staffHomeNextBillingLower(String date) {
    return 'kwishyura gutaha $date';
  }

  @override
  String staffHomeEndsLower(String date) {
    return 'birangira $date';
  }

  @override
  String staffHomeEndedLower(String date) {
    return 'byarangiye $date';
  }

  @override
  String get staffHomeListLoading => 'Urutonde ruraza';

  @override
  String get staffHomeSheetEmpty => 'Nta kintu kirimo ubu.';

  @override
  String get staffCustomerRefreshStaleBody =>
      'Uyu mukiriya ashobora kuba atavuguruye.';
}
