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

  @override
  String authStepOf(int current, int total) {
    return '$current of $total';
  }

  @override
  String authStepOfA11y(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get authBackToSignIn => 'Back to sign in';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authPhoneLabel => 'Phone number';

  @override
  String get authPhonePlaceholder => '0788 123 456';

  @override
  String get authPhoneErrorPrefix => 'Rwandan mobile numbers start with 07.';

  @override
  String get authPhoneErrorIncomplete =>
      'Enter all 10 digits, like 0788 123 456.';

  @override
  String authPhoneDigitsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enter $count more digits.',
      one: 'Enter 1 more digit.',
    );
    return '$_temp0';
  }

  @override
  String get authPhoneWrongOperator =>
      'Rwandan mobile numbers start with 072, 073, 078 or 079.';

  @override
  String get authPhoneLooksRight => 'Looks right';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authNewPasswordLabel => 'New password';

  @override
  String get authTypeItAgainLabel => 'Type it again';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String authPasswordRuleLength(int count) {
    return 'At least $count characters';
  }

  @override
  String get authPasswordRuleMatch => 'Both passwords match';

  @override
  String get authCheckMessagesTitle => 'Check your messages';

  @override
  String get authCodeFieldLabel => '6-digit code';

  @override
  String get authCodeWrong =>
      'That code isn’t right. Check the message and try again.';

  @override
  String get authCodeChecking => 'Checking the code';

  @override
  String authCodeExpiresIn(String time) {
    return 'Code expires in $time';
  }

  @override
  String authResendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get authResendCode => 'Resend code';

  @override
  String get authCodeExpiredLead => 'This code has expired.';

  @override
  String authCodeExpiredBody(String phone) {
    return 'Codes last 5 minutes. We\'ll send a fresh one to $phone.';
  }

  @override
  String get authSendNewCode => 'Send a new code';

  @override
  String get authCreatePasscodeTitle => 'Create a passcode';

  @override
  String get authCreatePasscodeSubtitle =>
      '4 digits to open Umo on this phone and to confirm deletes and payments.';

  @override
  String get authEnterAgainTitle => 'Enter it again';

  @override
  String get authEnterAgainSubtitle => 'So we know it’s the one you meant.';

  @override
  String get authPasscodeMismatch =>
      'Those didn’t match. Choose your passcode again.';

  @override
  String get authSavingPasscode => 'Saving your passcode';

  @override
  String authPasscodeDigitsEntered(int count, int total) {
    return '$count of $total digits entered';
  }

  @override
  String get authDeleteLastDigit => 'Delete last digit';

  @override
  String get authNoConnectionLead => 'No internet connection.';

  @override
  String get authNoConnectionSignInBody =>
      'Umo needs a connection to sign you in. Check Wi-Fi or mobile data.';

  @override
  String get authSessionEnded => 'Your session ended. Sign in again.';

  @override
  String get authAccountUnlocked => 'Account unlocked';
}
