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
}
