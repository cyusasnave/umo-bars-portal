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
}
