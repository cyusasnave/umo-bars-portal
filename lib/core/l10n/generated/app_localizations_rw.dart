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
}
