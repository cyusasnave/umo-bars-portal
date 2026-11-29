import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_rw.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('rw'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Umo Portal'**
  String get appName;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get tabInventory;

  /// No description provided for @tabFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get tabFinance;

  /// No description provided for @tabAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get tabAdmin;

  /// No description provided for @tabReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get tabReports;

  /// No description provided for @tabCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get tabCustomers;

  /// No description provided for @tabPlans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get tabPlans;

  /// No description provided for @tabApps.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get tabApps;

  /// No description provided for @tabResources.
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get tabResources;

  /// No description provided for @titleAdministration.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get titleAdministration;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @noConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noConnectionTitle;

  /// No description provided for @noConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'Umo needs a connection to show your figures. Earlier numbers aren’t kept on this phone.'**
  String get noConnectionBody;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this'**
  String get errorTitle;

  /// No description provided for @errorBody.
  ///
  /// In en, this message translates to:
  /// **'The server didn’t answer. Nothing was changed.'**
  String get errorBody;

  /// No description provided for @screenComingSoon.
  ///
  /// In en, this message translates to:
  /// **'This screen is built in a later milestone.'**
  String get screenComingSoon;

  /// No description provided for @authStepOf.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String authStepOf(int current, int total);

  /// No description provided for @authStepOfA11y.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String authStepOfA11y(int current, int total);

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToSignIn;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get authSignOut;

  /// No description provided for @authPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get authPhoneLabel;

  /// No description provided for @authPhonePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'0788 123 456'**
  String get authPhonePlaceholder;

  /// No description provided for @authPhoneErrorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Rwandan mobile numbers start with 07.'**
  String get authPhoneErrorPrefix;

  /// No description provided for @authPhoneErrorIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Enter all 10 digits, like 0788 123 456.'**
  String get authPhoneErrorIncomplete;

  /// No description provided for @authPhoneDigitsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Enter 1 more digit.} other{Enter {count} more digits.}}'**
  String authPhoneDigitsLeft(int count);

  /// No description provided for @authPhoneWrongOperator.
  ///
  /// In en, this message translates to:
  /// **'Rwandan mobile numbers start with 072, 073, 078 or 079.'**
  String get authPhoneWrongOperator;

  /// No description provided for @authPhoneLooksRight.
  ///
  /// In en, this message translates to:
  /// **'Looks right'**
  String get authPhoneLooksRight;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPasswordLabel;

  /// No description provided for @authTypeItAgainLabel.
  ///
  /// In en, this message translates to:
  /// **'Type it again'**
  String get authTypeItAgainLabel;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authPasswordRuleLength.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters'**
  String authPasswordRuleLength(int count);

  /// No description provided for @authPasswordRuleMatch.
  ///
  /// In en, this message translates to:
  /// **'Both passwords match'**
  String get authPasswordRuleMatch;

  /// No description provided for @authCheckMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your messages'**
  String get authCheckMessagesTitle;

  /// No description provided for @authCodeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get authCodeFieldLabel;

  /// No description provided for @authCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'That code isn’t right. Check the message and try again.'**
  String get authCodeWrong;

  /// No description provided for @authCodeChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the code'**
  String get authCodeChecking;

  /// time is m:ss, e.g. 4:59
  ///
  /// In en, this message translates to:
  /// **'Code expires in {time}'**
  String authCodeExpiresIn(String time);

  /// time is m:ss, e.g. 0:29
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String authResendIn(String time);

  /// No description provided for @authResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResendCode;

  /// No description provided for @authCodeExpiredLead.
  ///
  /// In en, this message translates to:
  /// **'This code has expired.'**
  String get authCodeExpiredLead;

  /// phone is masked, e.g. 0788 •••456
  ///
  /// In en, this message translates to:
  /// **'Codes last 5 minutes. We\'ll send a fresh one to {phone}.'**
  String authCodeExpiredBody(String phone);

  /// No description provided for @authSendNewCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get authSendNewCode;

  /// No description provided for @authCreatePasscodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a passcode'**
  String get authCreatePasscodeTitle;

  /// No description provided for @authCreatePasscodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'4 digits to open Umo on this phone and to confirm deletes and payments.'**
  String get authCreatePasscodeSubtitle;

  /// No description provided for @authEnterAgainTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter it again'**
  String get authEnterAgainTitle;

  /// No description provided for @authEnterAgainSubtitle.
  ///
  /// In en, this message translates to:
  /// **'So we know it’s the one you meant.'**
  String get authEnterAgainSubtitle;

  /// No description provided for @authPasscodeMismatch.
  ///
  /// In en, this message translates to:
  /// **'Those didn’t match. Choose your passcode again.'**
  String get authPasscodeMismatch;

  /// No description provided for @authSavingPasscode.
  ///
  /// In en, this message translates to:
  /// **'Saving your passcode'**
  String get authSavingPasscode;

  /// No description provided for @authPasscodeDigitsEntered.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} digits entered'**
  String authPasscodeDigitsEntered(int count, int total);

  /// No description provided for @authDeleteLastDigit.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get authDeleteLastDigit;

  /// No description provided for @authNoConnectionLead.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get authNoConnectionLead;

  /// No description provided for @authNoConnectionSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Umo needs a connection to sign you in. Check Wi-Fi or mobile data.'**
  String get authNoConnectionSignInBody;

  /// No description provided for @authSessionEnded.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Sign in again.'**
  String get authSessionEnded;

  /// No description provided for @authAccountUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Account unlocked'**
  String get authAccountUnlocked;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr', 'rw'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'rw':
      return AppLocalizationsRw();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
