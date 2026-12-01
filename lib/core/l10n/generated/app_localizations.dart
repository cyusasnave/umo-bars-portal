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

  /// No description provided for @accountLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account is locked'**
  String get accountLockedTitle;

  /// phone is masked, e.g. 0788 •••456
  ///
  /// In en, this message translates to:
  /// **'This happens after too many wrong tries, or when your business locks it. We can text a code to {phone} to unlock it.'**
  String accountLockedBody(String phone);

  /// No description provided for @accountLockedYourPhone.
  ///
  /// In en, this message translates to:
  /// **'your phone'**
  String get accountLockedYourPhone;

  /// No description provided for @accountLockedCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Locked by your business?'**
  String get accountLockedCardTitle;

  /// No description provided for @accountLockedCardBody.
  ///
  /// In en, this message translates to:
  /// **'The code won\'t work then. Ask the owner or a manager to unlock you from Administration › Employees.'**
  String get accountLockedCardBody;

  /// No description provided for @accountLockedSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send unlock code'**
  String get accountLockedSendCode;

  /// No description provided for @accountLockedNoConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'Umo needs a connection to send the code. Check Wi-Fi or mobile data.'**
  String get accountLockedNoConnectionBody;

  /// phone is masked, e.g. 0788 •••456
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to {phone} to unlock your account.'**
  String accountLockedCodeSubtitle(String phone);

  /// phone is masked, e.g. 0788 •••456
  ///
  /// In en, this message translates to:
  /// **'First time on this account? We sent a 6-digit code to {phone} to confirm it\'s you.'**
  String firstSignInCodeSubtitle(String phone);

  /// No description provided for @firstSignInCodeNotSent.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send your code.'**
  String get firstSignInCodeNotSent;

  /// No description provided for @firstSignInCodeNotSentOffline.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send your code. Check Wi-Fi or mobile data, then try again.'**
  String get firstSignInCodeNotSentOffline;

  /// No description provided for @firstSignInPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your password'**
  String get firstSignInPasswordTitle;

  /// No description provided for @firstSignInPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'It replaces the temporary one your business gave you.'**
  String get firstSignInPasswordSubtitle;

  /// No description provided for @firstSignInSavePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get firstSignInSavePassword;

  /// No description provided for @firstSignInSavingPassword.
  ///
  /// In en, this message translates to:
  /// **'Saving password'**
  String get firstSignInSavingPassword;

  /// No description provided for @firstSignInPasswordOffline.
  ///
  /// In en, this message translates to:
  /// **'Your new password isn\'t saved yet. Check Wi-Fi or mobile data, then try again.'**
  String get firstSignInPasswordOffline;

  /// No description provided for @firstSignInPasscodeOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Your passcode isn\'t saved yet.'**
  String get firstSignInPasscodeOffline;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll text a code to the phone number on your account.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get forgotPasswordSendCode;

  /// No description provided for @forgotPasswordNoConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'Umo needs a connection to reset your password. Check Wi-Fi or mobile data.'**
  String get forgotPasswordNoConnectionBody;

  /// phone is masked, e.g. 0788 •••456
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to {phone}.'**
  String forgotPasswordCodeSubtitle(String phone);

  /// No description provided for @forgotPasswordNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get forgotPasswordNewTitle;

  /// No description provided for @forgotPasswordNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ll sign in with it from now on. Your passcode doesn\'t change.'**
  String get forgotPasswordNewSubtitle;

  /// No description provided for @forgotPasswordSave.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get forgotPasswordSave;

  /// No description provided for @forgotPasswordDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get forgotPasswordDoneTitle;

  /// No description provided for @forgotPasswordDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your new password. Other phones signed in to this account will be asked to sign in again.'**
  String get forgotPasswordDoneBody;

  /// No description provided for @noBusinessTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re not in a business yet'**
  String get noBusinessTitle;

  /// phone is the signed-in number, e.g. 0788 123 456
  ///
  /// In en, this message translates to:
  /// **'Ask your business owner or manager to add {phone} as an employee in Umo. Then check again here.'**
  String noBusinessBody(String phone);

  /// name is the user's full name (or the phone when no name is known)
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String noBusinessSignedInAs(String name);

  /// No description provided for @noBusinessCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get noBusinessCheckAgain;

  /// No description provided for @noBusinessChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get noBusinessChecking;

  /// No description provided for @noBusinessStillNone.
  ///
  /// In en, this message translates to:
  /// **'You\'re still not in a business. Check again once you\'ve been added.'**
  String get noBusinessStillNone;

  /// No description provided for @noBusinessOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check Wi-Fi or mobile data, then check again.'**
  String get noBusinessOffline;

  /// No description provided for @sessionExpirySheetLabel.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in is ending'**
  String get sessionExpirySheetLabel;

  /// No description provided for @sessionExpiryTitle.
  ///
  /// In en, this message translates to:
  /// **'Still there?'**
  String get sessionExpiryTitle;

  /// time is m:ss, e.g. 0:42; shown in bold
  ///
  /// In en, this message translates to:
  /// **'Your sign-in ends in {time} for security. Stay signed in to keep working; nothing you\'ve typed is lost.'**
  String sessionExpiryBody(String time);

  /// No description provided for @sessionExpiryProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get sessionExpiryProgressLabel;

  /// No description provided for @sessionExpirySecondsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second left} other{{count} seconds left}}'**
  String sessionExpirySecondsLeft(int count);

  /// No description provided for @sessionExpiryStay.
  ///
  /// In en, this message translates to:
  /// **'Stay signed in'**
  String get sessionExpiryStay;

  /// No description provided for @sessionExpiryNoConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'Umo needs a connection to keep you signed in. Check Wi-Fi or mobile data.'**
  String get sessionExpiryNoConnectionBody;

  /// No description provided for @setupBusinessTitleFirst.
  ///
  /// In en, this message translates to:
  /// **'About your business'**
  String get setupBusinessTitleFirst;

  /// No description provided for @setupAddAnotherBusiness.
  ///
  /// In en, this message translates to:
  /// **'Add another business'**
  String get setupAddAnotherBusiness;

  /// No description provided for @setupBusinessTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit business'**
  String get setupBusinessTitleEdit;

  /// No description provided for @setupLogoTitleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add your logo'**
  String get setupLogoTitleEmpty;

  /// No description provided for @setupLogoTitleAdded.
  ///
  /// In en, this message translates to:
  /// **'Logo added'**
  String get setupLogoTitleAdded;

  /// No description provided for @setupLogoSubtitleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Optional. Shown on receipts and the POS; until then we use your initials.'**
  String get setupLogoSubtitleEmpty;

  /// No description provided for @setupLogoSubtitleAdded.
  ///
  /// In en, this message translates to:
  /// **'Shown on receipts and the POS. Tap it to change or remove it.'**
  String get setupLogoSubtitleAdded;

  /// No description provided for @setupLogoUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading your logo…'**
  String get setupLogoUploading;

  /// No description provided for @setupLogoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload the logo. Tap it to try again.'**
  String get setupLogoFailed;

  /// No description provided for @setupLogoA11yAdd.
  ///
  /// In en, this message translates to:
  /// **'Add logo, optional'**
  String get setupLogoA11yAdd;

  /// No description provided for @setupLogoA11yChange.
  ///
  /// In en, this message translates to:
  /// **'Change logo'**
  String get setupLogoA11yChange;

  /// No description provided for @setupLogoSheetHeader.
  ///
  /// In en, this message translates to:
  /// **'Square images look best. Up to 2 MB; we shrink bigger photos for you.'**
  String get setupLogoSheetHeader;

  /// No description provided for @setupLogoTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get setupLogoTakePhoto;

  /// No description provided for @setupLogoChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose from Photos'**
  String get setupLogoChoosePhoto;

  /// No description provided for @setupLogoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove logo'**
  String get setupLogoRemove;

  /// No description provided for @setupBusinessNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get setupBusinessNameLabel;

  /// No description provided for @setupTinLabel.
  ///
  /// In en, this message translates to:
  /// **'TIN or registration number'**
  String get setupTinLabel;

  /// No description provided for @setupTinHelp.
  ///
  /// In en, this message translates to:
  /// **'The 9-digit TIN from RRA, or your RDB registration number.'**
  String get setupTinHelp;

  /// No description provided for @setupTinDuplicate.
  ///
  /// In en, this message translates to:
  /// **'{name} already uses this number. Each business needs its own.'**
  String setupTinDuplicate(String name);

  /// No description provided for @setupRemoveBusiness.
  ///
  /// In en, this message translates to:
  /// **'Remove this business'**
  String get setupRemoveBusiness;

  /// No description provided for @setupNextContact.
  ///
  /// In en, this message translates to:
  /// **'Next: contact and payments'**
  String get setupNextContact;

  /// No description provided for @setupContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact and payments'**
  String get setupContactTitle;

  /// No description provided for @setupContactSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Printed on receipts so clients can reach and pay you.'**
  String get setupContactSubtitle;

  /// No description provided for @setupCopyFrom.
  ///
  /// In en, this message translates to:
  /// **'Copy from {name}'**
  String setupCopyFrom(String name);

  /// No description provided for @setupCopiedFrom.
  ///
  /// In en, this message translates to:
  /// **'Copied from {name}'**
  String setupCopiedFrom(String name);

  /// No description provided for @setupCopyFromBody.
  ///
  /// In en, this message translates to:
  /// **'Phone, currency and MoMo. Address and email stay this business’s own.'**
  String get setupCopyFromBody;

  /// No description provided for @setupCopiedBody.
  ///
  /// In en, this message translates to:
  /// **'Change anything that is different here.'**
  String get setupCopiedBody;

  /// No description provided for @setupAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get setupAddressLabel;

  /// No description provided for @setupBusinessPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Business phone'**
  String get setupBusinessPhoneLabel;

  /// No description provided for @setupEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get setupEmailLabel;

  /// No description provided for @setupEmailPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'name@business.rw'**
  String get setupEmailPlaceholder;

  /// No description provided for @setupEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'Each business needs its own email.'**
  String get setupEmailHelp;

  /// No description provided for @setupEmailDuplicate.
  ///
  /// In en, this message translates to:
  /// **'{name} already uses this email. Each business needs its own.'**
  String setupEmailDuplicate(String name);

  /// No description provided for @setupCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get setupCurrencyLabel;

  /// No description provided for @setupCurrencyMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get setupCurrencyMore;

  /// No description provided for @setupCurrencySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a currency'**
  String get setupCurrencySheetTitle;

  /// No description provided for @setupCurrencyFailed.
  ///
  /// In en, this message translates to:
  /// **'Currencies didn\'t load.'**
  String get setupCurrencyFailed;

  /// No description provided for @setupMomoTitle.
  ///
  /// In en, this message translates to:
  /// **'Mobile money (MoMo)'**
  String get setupMomoTitle;

  /// No description provided for @setupMomoCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'MoMo pay code'**
  String get setupMomoCodeLabel;

  /// No description provided for @setupMomoCodePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. 182345'**
  String get setupMomoCodePlaceholder;

  /// No description provided for @setupMomoNameLabel.
  ///
  /// In en, this message translates to:
  /// **'MoMo account name'**
  String get setupMomoNameLabel;

  /// No description provided for @setupMomoNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'As registered with MTN or Airtel'**
  String get setupMomoNamePlaceholder;

  /// No description provided for @setupMomoHelp.
  ///
  /// In en, this message translates to:
  /// **'Printed on receipts so clients can pay you by MoMo.'**
  String get setupMomoHelp;

  /// No description provided for @setupSaveBusiness.
  ///
  /// In en, this message translates to:
  /// **'Save business'**
  String get setupSaveBusiness;

  /// No description provided for @setupListTitle.
  ///
  /// In en, this message translates to:
  /// **'Your businesses'**
  String get setupListTitle;

  /// No description provided for @setupListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add every bar you run. Your plan is priced for all of them.'**
  String get setupListSubtitle;

  /// No description provided for @setupListMeta.
  ///
  /// In en, this message translates to:
  /// **'TIN {tin} · {address}'**
  String setupListMeta(String tin, String address);

  /// No description provided for @setupListEditA11y.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String setupListEditA11y(String name);

  /// No description provided for @setupListFooter.
  ///
  /// In en, this message translates to:
  /// **'Tap a business to edit it. After setup you switch between them from your profile.'**
  String get setupListFooter;

  /// No description provided for @setupRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String setupRemoved(String name);

  /// No description provided for @setupUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get setupUndo;

  /// No description provided for @setupChoosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan'**
  String get setupChoosePlan;

  /// No description provided for @setupSaveFailedLead.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet.'**
  String get setupSaveFailedLead;

  /// No description provided for @setupSaveFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing you typed was lost. Check your connection and try again.'**
  String get setupSaveFailedBody;

  /// No description provided for @setupPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change plan later from Administration.'**
  String get setupPlanSubtitle;

  /// No description provided for @setupPricedFor.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Priced for 1 business} other{Priced for {count} businesses}}'**
  String setupPricedFor(int count);

  /// No description provided for @setupEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get setupEdit;

  /// No description provided for @setupEditBusinessesA11y.
  ///
  /// In en, this message translates to:
  /// **'Edit businesses'**
  String get setupEditBusinessesA11y;

  /// No description provided for @setupPlansA11y.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get setupPlansA11y;

  /// No description provided for @setupPlanPrice.
  ///
  /// In en, this message translates to:
  /// **'{amount} / {cycle}'**
  String setupPlanPrice(String amount, String cycle);

  /// No description provided for @setupPerBusiness.
  ///
  /// In en, this message translates to:
  /// **'{amount} × {count}'**
  String setupPerBusiness(String amount, int count);

  /// No description provided for @setupTrialBadge.
  ///
  /// In en, this message translates to:
  /// **'{days}-day free trial'**
  String setupTrialBadge(int days);

  /// No description provided for @setupCycleDay.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get setupCycleDay;

  /// No description provided for @setupCycleWeek.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get setupCycleWeek;

  /// No description provided for @setupCycleMonth.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get setupCycleMonth;

  /// No description provided for @setupCycleQuarter.
  ///
  /// In en, this message translates to:
  /// **'quarter'**
  String get setupCycleQuarter;

  /// No description provided for @setupCycleYear.
  ///
  /// In en, this message translates to:
  /// **'year'**
  String get setupCycleYear;

  /// No description provided for @setupSelectPlan.
  ///
  /// In en, this message translates to:
  /// **'Select a plan'**
  String get setupSelectPlan;

  /// No description provided for @setupContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Continue with {plan}'**
  String setupContinueWith(String plan);

  /// No description provided for @setupNoPlans.
  ///
  /// In en, this message translates to:
  /// **'No plans are available right now. Try again later.'**
  String get setupNoPlans;

  /// No description provided for @setupPriceFailed.
  ///
  /// In en, this message translates to:
  /// **'The price didn\'t load.'**
  String get setupPriceFailed;

  /// No description provided for @setupReviewTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Start your free trial'**
  String get setupReviewTrialTitle;

  /// No description provided for @setupReviewPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Review and pay'**
  String get setupReviewPayTitle;

  /// No description provided for @setupReviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check everything before you start.'**
  String get setupReviewSubtitle;

  /// No description provided for @setupReviewBusinessCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Business} other{{count} businesses}}'**
  String setupReviewBusinessCount(int count);

  /// No description provided for @setupReviewPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get setupReviewPlan;

  /// No description provided for @setupDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get setupDueToday;

  /// No description provided for @setupTotalToday.
  ///
  /// In en, this message translates to:
  /// **'Total today'**
  String get setupTotalToday;

  /// No description provided for @setupWhatNext.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get setupWhatNext;

  /// No description provided for @setupTimelineToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get setupTimelineToday;

  /// No description provided for @setupTimelineTodayRest.
  ///
  /// In en, this message translates to:
  /// **' · full access, no payment'**
  String get setupTimelineTodayRest;

  /// No description provided for @setupTimelineTrialEndRest.
  ///
  /// In en, this message translates to:
  /// **' · the trial ends'**
  String get setupTimelineTrialEndRest;

  /// No description provided for @setupTimelineAfterLead.
  ///
  /// In en, this message translates to:
  /// **'After that, '**
  String get setupTimelineAfterLead;

  /// No description provided for @setupTimelineAfterPriceMany.
  ///
  /// In en, this message translates to:
  /// **'{price} for {count} businesses'**
  String setupTimelineAfterPriceMany(String price, int count);

  /// No description provided for @setupTimelineAfterRest.
  ///
  /// In en, this message translates to:
  /// **' through IremboPay to keep going'**
  String get setupTimelineAfterRest;

  /// No description provided for @setupStartTrial.
  ///
  /// In en, this message translates to:
  /// **'Start free trial'**
  String get setupStartTrial;

  /// No description provided for @setupPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String setupPay(String amount);

  /// No description provided for @setupPayFallback.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get setupPayFallback;

  /// No description provided for @setupPayNowInstead.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} now instead'**
  String setupPayNowInstead(String amount);

  /// No description provided for @setupIremboNote.
  ///
  /// In en, this message translates to:
  /// **'You\'ll pay securely with IremboPay.'**
  String get setupIremboNote;

  /// No description provided for @setupPaymentNotConfirmedLead.
  ///
  /// In en, this message translates to:
  /// **'Payment not confirmed.'**
  String get setupPaymentNotConfirmedLead;

  /// No description provided for @setupPaymentNotConfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'If you paid, wait a minute and tap Pay to check again.'**
  String get setupPaymentNotConfirmedBody;

  /// No description provided for @setupStartFailedLead.
  ///
  /// In en, this message translates to:
  /// **'Not started yet.'**
  String get setupStartFailedLead;

  /// No description provided for @setupStartFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing was charged. Check your connection and try again.'**
  String get setupStartFailedBody;

  /// No description provided for @setupIremboA11y.
  ///
  /// In en, this message translates to:
  /// **'IremboPay checkout'**
  String get setupIremboA11y;

  /// No description provided for @setupIremboTitle.
  ///
  /// In en, this message translates to:
  /// **'IremboPay'**
  String get setupIremboTitle;

  /// No description provided for @setupIremboSecure.
  ///
  /// In en, this message translates to:
  /// **'Secure page'**
  String get setupIremboSecure;

  /// No description provided for @setupIremboLoading.
  ///
  /// In en, this message translates to:
  /// **'Opening IremboPay'**
  String get setupIremboLoading;

  /// No description provided for @setupIremboLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'IremboPay didn\'t open'**
  String get setupIremboLoadFailedTitle;

  /// No description provided for @setupIremboLoadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check Wi-Fi or mobile data, then try again. You weren\'t charged.'**
  String get setupIremboLoadFailedBody;

  /// No description provided for @setupConfirmingTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirming your payment'**
  String get setupConfirmingTitle;

  /// No description provided for @setupConfirmingBody.
  ///
  /// In en, this message translates to:
  /// **'IremboPay usually answers in a few seconds. Don\'t pay again.'**
  String get setupConfirmingBody;

  /// No description provided for @setupPayFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment didn\'t go through'**
  String get setupPayFailedTitle;

  /// No description provided for @setupPayFailedBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You weren\'t charged. Your business details are saved, so you can try again or pick another plan.} other{You weren\'t charged. Your {count} businesses are saved, so you can try again or pick another plan.}}'**
  String setupPayFailedBody(int count);

  /// No description provided for @setupTryAgainAmount.
  ///
  /// In en, this message translates to:
  /// **'Try again · {amount}'**
  String setupTryAgainAmount(String amount);

  /// No description provided for @setupChooseAnotherPlan.
  ///
  /// In en, this message translates to:
  /// **'Choose another plan'**
  String get setupChooseAnotherPlan;

  /// No description provided for @setupActCompleting.
  ///
  /// In en, this message translates to:
  /// **'Completing your onboarding'**
  String get setupActCompleting;

  /// No description provided for @setupActCreating.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Creating and activating your business} other{Creating and activating your {count} businesses}}'**
  String setupActCreating(int count);

  /// No description provided for @setupActSubscription.
  ///
  /// In en, this message translates to:
  /// **'Activating your subscription'**
  String get setupActSubscription;

  /// No description provided for @setupActOptimizing.
  ///
  /// In en, this message translates to:
  /// **'Optimizing your dashboard for peak performance'**
  String get setupActOptimizing;

  /// No description provided for @setupActReady.
  ///
  /// In en, this message translates to:
  /// **'Getting everything ready for you'**
  String get setupActReady;

  /// No description provided for @setupActFailedLead.
  ///
  /// In en, this message translates to:
  /// **'Setup didn\'t finish.'**
  String get setupActFailedLead;

  /// No description provided for @setupActFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing was lost. Check your connection and try again.'**
  String get setupActFailedBody;

  /// No description provided for @setupActPaidFailedLead.
  ///
  /// In en, this message translates to:
  /// **'Payment received; setup didn\'t finish.'**
  String get setupActPaidFailedLead;

  /// No description provided for @setupActPaidFailedBody.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be asked to pay again. Check your connection and try again.'**
  String get setupActPaidFailedBody;

  /// No description provided for @setupToastTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Free trial started'**
  String get setupToastTrialTitle;

  /// No description provided for @setupToastTrialBody.
  ///
  /// In en, this message translates to:
  /// **'Full access until {date}.'**
  String setupToastTrialBody(String date);

  /// No description provided for @setupToastPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment received · {amount}'**
  String setupToastPaidTitle(String amount);

  /// No description provided for @setupToastPaidBody.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number} is in Administration.'**
  String setupToastPaidBody(String number);

  /// No description provided for @setupStepA11y.
  ///
  /// In en, this message translates to:
  /// **'Business setup · step {step} of {total}'**
  String setupStepA11y(int step, int total);

  /// No description provided for @setupBusinessStepA11y.
  ///
  /// In en, this message translates to:
  /// **'Business {number} · step {step} of {total}'**
  String setupBusinessStepA11y(int number, int step, int total);

  /// No description provided for @setupLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading your setup'**
  String get setupLoading;

  /// No description provided for @setupOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Umo needs a connection to set up your business. Check Wi-Fi or mobile data.'**
  String get setupOfflineBody;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the phone number and password your business set up for you.'**
  String get signInSubtitle;

  /// No description provided for @signInForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get signInForgotPassword;

  /// No description provided for @signInResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get signInResetPassword;

  /// No description provided for @signInSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in'**
  String get signInSigningIn;

  /// No description provided for @signInWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That password doesn\'t match this phone number. Try again, or reset it.'**
  String get signInWrongPassword;

  /// No description provided for @signInFailedLead.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign you in.'**
  String get signInFailedLead;

  /// No description provided for @signInNewToUmo.
  ///
  /// In en, this message translates to:
  /// **'New to Umo?'**
  String get signInNewToUmo;

  /// No description provided for @signInCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get signInCreateAccount;

  /// business is the active business name, e.g. Kigali Heights Lounge
  ///
  /// In en, this message translates to:
  /// **'Opening {business}'**
  String signInOpening(String business);

  /// No description provided for @signInOpeningUmo.
  ///
  /// In en, this message translates to:
  /// **'Opening Umo'**
  String get signInOpeningUmo;

  /// No description provided for @signInOpenFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open Umo'**
  String get signInOpenFailedTitle;

  /// No description provided for @signUpNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get signUpNameTitle;

  /// No description provided for @signUpFirstNameLabel.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get signUpFirstNameLabel;

  /// No description provided for @signUpLastNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get signUpLastNameLabel;

  /// No description provided for @signUpNameHelp.
  ///
  /// In en, this message translates to:
  /// **'First and last name, as your staff know you.'**
  String get signUpNameHelp;

  /// No description provided for @signUpNamePreview.
  ///
  /// In en, this message translates to:
  /// **'You’ll appear as {name}.'**
  String signUpNamePreview(String name);

  /// No description provided for @signUpNextPhone.
  ///
  /// In en, this message translates to:
  /// **'Next: phone number'**
  String get signUpNextPhone;

  /// No description provided for @signUpPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Your phone number'**
  String get signUpPhoneTitle;

  /// No description provided for @signUpPhoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ll sign in with it. We\'ll text a code to check it\'s yours.'**
  String get signUpPhoneSubtitle;

  /// No description provided for @signUpPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'A Rwandan mobile number, like 0788 123 456.'**
  String get signUpPhoneHint;

  /// No description provided for @signUpNextPassword.
  ///
  /// In en, this message translates to:
  /// **'Next: create a password'**
  String get signUpNextPassword;

  /// No description provided for @signUpPhoneTaken.
  ///
  /// In en, this message translates to:
  /// **'This number already has an Umo account.'**
  String get signUpPhoneTaken;

  /// No description provided for @signUpSignInInstead.
  ///
  /// In en, this message translates to:
  /// **'Sign in instead'**
  String get signUpSignInInstead;

  /// No description provided for @signUpForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get signUpForgotPassword;

  /// No description provided for @signUpPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a password'**
  String get signUpPasswordTitle;

  /// No description provided for @signUpPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ll use it on this app and on the web portal.'**
  String get signUpPasswordSubtitle;

  /// No description provided for @signUpTerms.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the Terms of Service and Privacy Policy.'**
  String get signUpTerms;

  /// No description provided for @signUpAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get signUpAgree;

  /// No description provided for @signUpCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating your account'**
  String get signUpCreating;

  /// No description provided for @signUpNoConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'Umo needs a connection to create your account. Check Wi-Fi or mobile data.'**
  String get signUpNoConnectionBody;

  /// No description provided for @signUpCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to {phone} to turn on your account.'**
  String signUpCodeSubtitle(String phone);

  /// No description provided for @signUpChangeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get signUpChangeNumber;

  /// No description provided for @signUpNotSavedLead.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet.'**
  String get signUpNotSavedLead;

  /// No description provided for @signUpNotSavedBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing you typed was lost. Try again in a moment.'**
  String get signUpNotSavedBody;

  /// No description provided for @signUpOpenFailedLead.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open your account.'**
  String get signUpOpenFailedLead;

  /// No description provided for @signUpOpenFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Your passcode is saved. Try again in a moment.'**
  String get signUpOpenFailedBody;

  /// No description provided for @signUpOpenOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Your passcode is saved. Check Wi-Fi or mobile data, then try again.'**
  String get signUpOpenOfflineBody;

  /// No description provided for @splashLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading your account'**
  String get splashLoading;

  /// No description provided for @splashErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open your account'**
  String get splashErrorTitle;

  /// name is the first name
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String unlockWelcomeBack(String name);

  /// No description provided for @unlockWelcomeBackNoName.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get unlockWelcomeBackNoName;

  /// place is the business name, or the masked phone when there is no business
  ///
  /// In en, this message translates to:
  /// **'{place} · your POS passcode'**
  String unlockSubtitle(String place);

  /// No description provided for @unlockSubtitleNoPlace.
  ///
  /// In en, this message translates to:
  /// **'Your POS passcode'**
  String get unlockSubtitleNoPlace;

  /// No description provided for @unlockWrongPasscode.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Wrong passcode. 1 try left.} other{Wrong passcode. {count} tries left.}}'**
  String unlockWrongPasscode(int count);

  /// No description provided for @unlockTooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong tries.'**
  String get unlockTooManyTries;

  /// No description provided for @unlockLockedOutBody.
  ///
  /// In en, this message translates to:
  /// **'For your security, the passcode is off until you sign in with your password.'**
  String get unlockLockedOutBody;

  /// No description provided for @unlockSignInWithPassword.
  ///
  /// In en, this message translates to:
  /// **'Sign in with password'**
  String get unlockSignInWithPassword;

  /// No description provided for @unlockForgotPasscode.
  ///
  /// In en, this message translates to:
  /// **'Forgot passcode?'**
  String get unlockForgotPasscode;

  /// No description provided for @unlockUsePassword.
  ///
  /// In en, this message translates to:
  /// **'Use password'**
  String get unlockUsePassword;

  /// No description provided for @unlockChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your passcode'**
  String get unlockChecking;

  /// No description provided for @unlockNoConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'Umo needs a connection to check your passcode. Check Wi-Fi or mobile data.'**
  String get unlockNoConnectionBody;

  /// No description provided for @unlockResetSheetLabel.
  ///
  /// In en, this message translates to:
  /// **'Reset your passcode'**
  String get unlockResetSheetLabel;

  /// No description provided for @unlockResetSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your passcode?'**
  String get unlockResetSheetTitle;

  /// phone is masked, e.g. 0788 •••456
  ///
  /// In en, this message translates to:
  /// **'We\'ll text a 6-digit code to {phone}. Your password doesn\'t change.'**
  String unlockResetSheetBody(String phone);

  /// No description provided for @unlockSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get unlockSendCode;

  /// No description provided for @unlockSendNoConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'Umo needs a connection to send the code. Check Wi-Fi or mobile data.'**
  String get unlockSendNoConnectionBody;

  /// phone is masked, e.g. 0788 •••456
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to {phone} to choose a new passcode.'**
  String unlockOtpSubtitle(String phone);

  /// No description provided for @unlockNewPasscodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new passcode'**
  String get unlockNewPasscodeTitle;

  /// No description provided for @unlockNewPasscodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'4 digits you haven’t used here before.'**
  String get unlockNewPasscodeSubtitle;

  /// No description provided for @unlockPasscodeMismatch.
  ///
  /// In en, this message translates to:
  /// **'Those didn’t match. Choose your new passcode again.'**
  String get unlockPasscodeMismatch;

  /// No description provided for @unlockUnlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get unlockUnlockedTitle;

  /// No description provided for @unlockPasscodeChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Passcode changed'**
  String get unlockPasscodeChangedTitle;

  /// place is the active business name
  ///
  /// In en, this message translates to:
  /// **'Opening {place}'**
  String unlockOpening(String place);

  /// No description provided for @unlockOpeningNoPlace.
  ///
  /// In en, this message translates to:
  /// **'Opening Umo'**
  String get unlockOpeningNoPlace;

  /// No description provided for @unlockLoadFailedLead.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open Umo.'**
  String get unlockLoadFailedLead;

  /// No description provided for @unlockLoadNoConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'Umo needs a connection to finish unlocking. Check Wi-Fi or mobile data.'**
  String get unlockLoadNoConnectionBody;

  /// No description provided for @unlockYourPhone.
  ///
  /// In en, this message translates to:
  /// **'your phone'**
  String get unlockYourPhone;

  /// No description provided for @welcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your bar, in your pocket.'**
  String get welcomeHeadline;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sales, stock, money and reports for your business, wherever you are.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeGetStarted;

  /// language is the current language's own name, e.g. English, Français, Kinyarwanda
  ///
  /// In en, this message translates to:
  /// **'Language: {language}'**
  String welcomeLanguageButtonA11y(String language);

  /// No description provided for @welcomeLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get welcomeLanguageTitle;

  /// Activation overlay, paid user: the server's own reason the complete call was refused, then the no-repay reassurance.
  ///
  /// In en, this message translates to:
  /// **'{message} You won\'t be asked to pay again.'**
  String setupActPaidServerBody(String message);

  /// No description provided for @authKeyboardDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get authKeyboardDone;

  /// No description provided for @authPreviousField.
  ///
  /// In en, this message translates to:
  /// **'Previous field'**
  String get authPreviousField;

  /// No description provided for @authNextField.
  ///
  /// In en, this message translates to:
  /// **'Next field'**
  String get authNextField;

  /// No description provided for @signUpPasscodeOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Your passcode isn’t saved yet. Check Wi-Fi or mobile data, then try again.'**
  String get signUpPasscodeOfflineBody;

  /// Screen-reader label for a row or tile: its label, then its value.
  ///
  /// In en, this message translates to:
  /// **'{label}, {value}'**
  String labelValueA11y(String label, String value);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @listLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more'**
  String get listLoadingMore;

  /// No description provided for @listLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load more.'**
  String get listLoadMoreFailed;

  /// No description provided for @discardPrompt.
  ///
  /// In en, this message translates to:
  /// **'You have changes that aren\'t saved.'**
  String get discardPrompt;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get discardChanges;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// Name of the tab bar navigation region.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get tabBarA11y;

  /// No description provided for @titleNewPurchase.
  ///
  /// In en, this message translates to:
  /// **'New purchase'**
  String get titleNewPurchase;

  /// No description provided for @titlePaymentMade.
  ///
  /// In en, this message translates to:
  /// **'Payment made'**
  String get titlePaymentMade;

  /// No description provided for @titleClientLoans.
  ///
  /// In en, this message translates to:
  /// **'Client loans'**
  String get titleClientLoans;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// Home greeting; the first name is drawn in weight 600.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String homeGreetingNamed(String greeting, String name);

  /// No description provided for @homeSwitchBusinessA11y.
  ///
  /// In en, this message translates to:
  /// **'{business}. Switch business'**
  String homeSwitchBusinessA11y(String business);

  /// No description provided for @homeOutOfStockButtonA11y.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Out of stock, 1 product} other{Out of stock, {count} products}}'**
  String homeOutOfStockButtonA11y(int count);

  /// No description provided for @homeQuickActionsA11y.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get homeQuickActionsA11y;

  /// No description provided for @homeQuickOpenTabsFirst.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get homeQuickOpenTabsFirst;

  /// No description provided for @homeQuickOpenTabsSecond.
  ///
  /// In en, this message translates to:
  /// **'tabs'**
  String get homeQuickOpenTabsSecond;

  /// No description provided for @homeQuickNewPurchaseFirst.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get homeQuickNewPurchaseFirst;

  /// No description provided for @homeQuickNewPurchaseSecond.
  ///
  /// In en, this message translates to:
  /// **'purchase'**
  String get homeQuickNewPurchaseSecond;

  /// No description provided for @homeQuickPaymentMadeFirst.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get homeQuickPaymentMadeFirst;

  /// No description provided for @homeQuickPaymentMadeSecond.
  ///
  /// In en, this message translates to:
  /// **'made'**
  String get homeQuickPaymentMadeSecond;

  /// No description provided for @homeQuickClientLoansFirst.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get homeQuickClientLoansFirst;

  /// No description provided for @homeQuickClientLoansSecond.
  ///
  /// In en, this message translates to:
  /// **'loans'**
  String get homeQuickClientLoansSecond;

  /// No description provided for @homeQuickOpenTabsA11y.
  ///
  /// In en, this message translates to:
  /// **'Open tabs'**
  String get homeQuickOpenTabsA11y;

  /// No description provided for @homeQuickOpenTabsCountA11y.
  ///
  /// In en, this message translates to:
  /// **'Open tabs, {count}'**
  String homeQuickOpenTabsCountA11y(int count);

  /// No description provided for @homeQuickNewPurchaseA11y.
  ///
  /// In en, this message translates to:
  /// **'New purchase'**
  String get homeQuickNewPurchaseA11y;

  /// No description provided for @homeQuickPaymentMadeA11y.
  ///
  /// In en, this message translates to:
  /// **'Record a payment made'**
  String get homeQuickPaymentMadeA11y;

  /// No description provided for @homeQuickClientLoansA11y.
  ///
  /// In en, this message translates to:
  /// **'Client loans'**
  String get homeQuickClientLoansA11y;

  /// No description provided for @homeSalesTitleToday.
  ///
  /// In en, this message translates to:
  /// **'Today’s sales'**
  String get homeSalesTitleToday;

  /// No description provided for @homeSalesTitleYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday’s sales'**
  String get homeSalesTitleYesterday;

  /// No description provided for @homeSalesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get homeSalesTitle;

  /// No description provided for @homeTotalSales.
  ///
  /// In en, this message translates to:
  /// **'Total sales'**
  String get homeTotalSales;

  /// No description provided for @homePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get homePaid;

  /// No description provided for @homeCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get homeCredits;

  /// No description provided for @homeCreditPayments.
  ///
  /// In en, this message translates to:
  /// **'Credit payments'**
  String get homeCreditPayments;

  /// No description provided for @homeFigureA11y.
  ///
  /// In en, this message translates to:
  /// **'{label}, {amount}. Show breakdown'**
  String homeFigureA11y(String label, String amount);

  /// No description provided for @homePaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment methods'**
  String get homePaymentMethods;

  /// share is a formatted percentage, e.g. 46%.
  ///
  /// In en, this message translates to:
  /// **'{share} of paid'**
  String homeShareOfPaid(String share);

  /// items: each mode and its share, e.g. "Cash 46%, MoMo 39%".
  ///
  /// In en, this message translates to:
  /// **'By payment method: {items}'**
  String homePaymentMethodsListA11y(String items);

  /// No description provided for @homePaymentMethodRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, {amount}, {share} of paid. Show categories'**
  String homePaymentMethodRowA11y(String name, String amount, String share);

  /// No description provided for @homeNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments received in this period'**
  String get homeNoPayments;

  /// No description provided for @homeServers.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get homeServers;

  /// No description provided for @homeServerCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits {amount}'**
  String homeServerCredits(String amount);

  /// No description provided for @homeServerSales.
  ///
  /// In en, this message translates to:
  /// **'Sales {amount}'**
  String homeServerSales(String amount);

  /// No description provided for @homeNoSalesRecorded.
  ///
  /// In en, this message translates to:
  /// **'No sales recorded in this period'**
  String get homeNoSalesRecorded;

  /// No description provided for @homeMinusA11y.
  ///
  /// In en, this message translates to:
  /// **'minus {amount}'**
  String homeMinusA11y(String amount);

  /// No description provided for @homePlusA11y.
  ///
  /// In en, this message translates to:
  /// **'plus {amount}'**
  String homePlusA11y(String amount);

  /// Read for an em dash amount.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get homeNoneA11y;

  /// No description provided for @homeLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading figures'**
  String get homeLoadingA11y;

  /// No description provided for @homeEmptyTitleToday.
  ///
  /// In en, this message translates to:
  /// **'No sales yet today'**
  String get homeEmptyTitleToday;

  /// No description provided for @homeEmptyTitlePeriod.
  ///
  /// In en, this message translates to:
  /// **'No sales in this period'**
  String get homeEmptyTitlePeriod;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Sales show up here as your servers ring them up on the POS: totals, payment methods and each server\'s takings.'**
  String get homeEmptyBody;

  /// No description provided for @homeAddProducts.
  ///
  /// In en, this message translates to:
  /// **'Add your products'**
  String get homeAddProducts;

  /// No description provided for @homeOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Umo needs a connection to show your figures. Earlier numbers aren\'t kept on this phone, so you never act on old ones.'**
  String get homeOfflineBody;

  /// No description provided for @homeErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your figures'**
  String get homeErrorTitle;

  /// No description provided for @homeErrorBody.
  ///
  /// In en, this message translates to:
  /// **'The server didn\'t answer. Your sales are safe on the POS; nothing was lost.'**
  String get homeErrorBody;

  /// Inline notice lead when a refresh fails with figures on screen (no board).
  ///
  /// In en, this message translates to:
  /// **'Couldn’t refresh your figures.'**
  String get homeRefreshFailedLead;

  /// No description provided for @homeRefreshOfflineLead.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get homeRefreshOfflineLead;

  /// No description provided for @homeRefreshStaleBody.
  ///
  /// In en, this message translates to:
  /// **'The figures below may be out of date.'**
  String get homeRefreshStaleBody;

  /// No description provided for @homeCreditsServerTag.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get homeCreditsServerTag;

  /// No description provided for @homeCreditsClientTag.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get homeCreditsClientTag;

  /// No description provided for @homeAllClientLoans.
  ///
  /// In en, this message translates to:
  /// **'All client loans'**
  String get homeAllClientLoans;

  /// No description provided for @homeCreditLine.
  ///
  /// In en, this message translates to:
  /// **'{server} · {note}'**
  String homeCreditLine(String server, String note);

  /// No description provided for @homeNoCredits.
  ///
  /// In en, this message translates to:
  /// **'No credits in this period'**
  String get homeNoCredits;

  /// Out-of-stock sheet title, row chip and the bell label when the count is unknown.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get homeOutOfStockTitle;

  /// No description provided for @homeOutOfStockCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product has run out.} other{{count} products have run out.}}'**
  String homeOutOfStockCount(int count);

  /// No description provided for @homePurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get homePurchase;

  /// No description provided for @homePurchaseA11y.
  ///
  /// In en, this message translates to:
  /// **'Purchase {product}'**
  String homePurchaseA11y(String product);

  /// No description provided for @homeOutOfStockEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is out of stock.'**
  String get homeOutOfStockEmpty;

  /// No description provided for @homeOutOfStockLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load out-of-stock products'**
  String get homeOutOfStockLoadFailed;

  /// No description provided for @periodSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get periodSheetTitle;

  /// No description provided for @periodQuickA11y.
  ///
  /// In en, this message translates to:
  /// **'Quick periods'**
  String get periodQuickA11y;

  /// No description provided for @periodCustomRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get periodCustomRange;

  /// No description provided for @periodPickADate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get periodPickADate;

  /// No description provided for @periodFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get periodFrom;

  /// No description provided for @periodTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get periodTo;

  /// No description provided for @periodDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get periodDate;

  /// No description provided for @periodYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get periodYear;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @periodDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get periodDay;

  /// No description provided for @periodAnyYear.
  ///
  /// In en, this message translates to:
  /// **'Any year'**
  String get periodAnyYear;

  /// No description provided for @periodAnyDay.
  ///
  /// In en, this message translates to:
  /// **'Any day'**
  String get periodAnyDay;

  /// No description provided for @periodFromDateA11y.
  ///
  /// In en, this message translates to:
  /// **'From date'**
  String get periodFromDateA11y;

  /// No description provided for @periodToDateA11y.
  ///
  /// In en, this message translates to:
  /// **'To date'**
  String get periodToDateA11y;

  /// A future date on a wheel.
  ///
  /// In en, this message translates to:
  /// **'{value}, unavailable'**
  String periodUnavailableA11y(String value);

  /// Period button and sheet header, e.g. "Today · Sat 28/11".
  ///
  /// In en, this message translates to:
  /// **'{name} · {span}'**
  String periodLabel(String name, String span);

  /// En dash with a space either side.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String periodRange(String from, String to);

  /// No description provided for @periodButtonA11y.
  ///
  /// In en, this message translates to:
  /// **'Period: {name}, {span}. Change period'**
  String periodButtonA11y(String name, String span);

  /// No description provided for @periodButtonCustomA11y.
  ///
  /// In en, this message translates to:
  /// **'Period: {span}. Change period'**
  String periodButtonCustomA11y(String span);

  /// No description provided for @periodShowRange.
  ///
  /// In en, this message translates to:
  /// **'Show {span} · {count, plural, =1{1 day} other{{count} days}}'**
  String periodShowRange(String span, int count);

  /// No description provided for @periodUseDate.
  ///
  /// In en, this message translates to:
  /// **'Use {date}'**
  String periodUseDate(String date);

  /// No description provided for @periodApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get periodApplyFilters;

  /// No description provided for @periodToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get periodToday;

  /// No description provided for @periodYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get periodYesterday;

  /// No description provided for @periodLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get periodLast7Days;

  /// No description provided for @periodLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get periodLast30Days;

  /// No description provided for @periodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get periodThisWeek;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get periodLastMonth;

  /// No description provided for @periodThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get periodThisYear;

  /// No description provided for @periodLastYear.
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get periodLastYear;

  /// No description provided for @periodAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get periodAllTime;

  /// No description provided for @periodAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get periodAll;

  /// day: mon, tue, wed, thu, fri, sat or sun.
  ///
  /// In en, this message translates to:
  /// **'{day, select, mon{Mon} tue{Tue} wed{Wed} thu{Thu} fri{Fri} sat{Sat} sun{Sun} other{}}'**
  String dateWeekdayShort(String day);

  /// day: mon, tue, wed, thu, fri, sat or sun.
  ///
  /// In en, this message translates to:
  /// **'{day, select, mon{Monday} tue{Tuesday} wed{Wednesday} thu{Thursday} fri{Friday} sat{Saturday} sun{Sunday} other{}}'**
  String dateWeekdayLong(String day);

  /// month: jan … dec. Used in date pills: "28 Nov 2026".
  ///
  /// In en, this message translates to:
  /// **'{month, select, jan{Jan} feb{Feb} mar{Mar} apr{Apr} may{May} jun{Jun} jul{Jul} aug{Aug} sep{Sep} oct{Oct} nov{Nov} dec{Dec} other{}}'**
  String dateMonthShort(String month);

  /// month: jan … dec. Wheel column and month spans: "November".
  ///
  /// In en, this message translates to:
  /// **'{month, select, jan{January} feb{February} mar{March} apr{April} may{May} jun{June} jul{July} aug{August} sep{September} oct{October} nov{November} dec{December} other{}}'**
  String dateMonthLong(String month);

  /// e.g. "Sat 28/11".
  ///
  /// In en, this message translates to:
  /// **'{weekday} {date}'**
  String dateDayLabel(String weekday, String date);

  /// Date pill, e.g. "28 Nov 2026".
  ///
  /// In en, this message translates to:
  /// **'{day} {month} {year}'**
  String dateDayMonthYear(String day, String month, String year);

  /// No description provided for @settingsBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get settingsBackToHome;

  /// No description provided for @settingsBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get settingsBusiness;

  /// No description provided for @settingsActiveBusinesses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Active · 1 business} other{Active · {count} businesses}}'**
  String settingsActiveBusinesses(int count);

  /// No description provided for @settingsSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get settingsSwitch;

  /// No description provided for @settingsYourBusiness.
  ///
  /// In en, this message translates to:
  /// **'Your business'**
  String get settingsYourBusiness;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get settingsAppVersion;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// No description provided for @settingsChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get settingsChangePassword;

  /// No description provided for @settingsChangePasscode.
  ///
  /// In en, this message translates to:
  /// **'Change passcode'**
  String get settingsChangePasscode;

  /// No description provided for @settingsLockNow.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get settingsLockNow;

  /// No description provided for @settingsRoleLine.
  ///
  /// In en, this message translates to:
  /// **'{role} · {phone}'**
  String settingsRoleLine(String role, String phone);

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need your phone number and password to sign in again on this phone.'**
  String get signOutBody;

  /// No description provided for @roleBusinessOwner.
  ///
  /// In en, this message translates to:
  /// **'Business owner'**
  String get roleBusinessOwner;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleCashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get roleCashier;

  /// No description provided for @roleSuperAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Super administrator'**
  String get roleSuperAdministrator;

  /// No description provided for @roleSupportStaff.
  ///
  /// In en, this message translates to:
  /// **'Support staff'**
  String get roleSupportStaff;

  /// No description provided for @switchBusinessTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch business'**
  String get switchBusinessTitle;

  /// No description provided for @switchBusinessListA11y.
  ///
  /// In en, this message translates to:
  /// **'Businesses'**
  String get switchBusinessListA11y;

  /// No description provided for @switchBusinessToast.
  ///
  /// In en, this message translates to:
  /// **'Now showing {name}'**
  String switchBusinessToast(String name);

  /// No description provided for @switchBusinessFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t switch to {name}. Try again.'**
  String switchBusinessFailed(String name);

  /// name is the business still shown.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Still showing {name}.'**
  String switchBusinessOffline(String name);

  /// Activate answered 404: the business was deleted or unassigned.
  ///
  /// In en, this message translates to:
  /// **'{name} isn’t available to you any more.'**
  String switchBusinessUnavailable(String name);

  /// No description provided for @switchBusinessLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your businesses'**
  String get switchBusinessLoadFailed;

  /// language is the language's own name; shown in the new language.
  ///
  /// In en, this message translates to:
  /// **'Umo now shows in {language}'**
  String languageToast(String language);

  /// No description provided for @changePasswordBackA11y.
  ///
  /// In en, this message translates to:
  /// **'Back to Settings'**
  String get changePasswordBackA11y;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password, then choose a new one.'**
  String get changePasswordSubtitle;

  /// No description provided for @changePasswordCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get changePasswordCurrentLabel;

  /// No description provided for @changePasswordWrongCurrent.
  ///
  /// In en, this message translates to:
  /// **'That isn’t your current password. Check it and try again.'**
  String get changePasswordWrongCurrent;

  /// No description provided for @changePasswordSave.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get changePasswordSave;

  /// No description provided for @changePasswordSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get changePasswordSaving;

  /// No description provided for @changePasswordDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get changePasswordDone;

  /// No description provided for @changePasswordToast.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Use it next time you sign in.'**
  String get changePasswordToast;

  /// No description provided for @changePasswordOffline.
  ///
  /// In en, this message translates to:
  /// **'Your new password isn\'t saved yet. Check Wi-Fi or mobile data, then try again.'**
  String get changePasswordOffline;

  /// No description provided for @changePasscodeCurrentTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your passcode'**
  String get changePasscodeCurrentTitle;

  /// No description provided for @changePasscodeCurrentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The 4 digits you use now, on this app and the POS.'**
  String get changePasscodeCurrentSubtitle;

  /// No description provided for @changePasscodeNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new passcode'**
  String get changePasscodeNewTitle;

  /// No description provided for @changePasscodeNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'It changes on the POS too, for you only.'**
  String get changePasscodeNewSubtitle;

  /// No description provided for @changePasscodeToast.
  ///
  /// In en, this message translates to:
  /// **'Passcode changed. Use it on the POS too.'**
  String get changePasscodeToast;

  /// 400 "Wrong current passcode": back to the first step. Owner to word.
  ///
  /// In en, this message translates to:
  /// **'That isn’t your current passcode. Enter it again.'**
  String get changePasscodeWrongCurrent;

  /// Portal rule: new passcode must differ from the current one. Owner to word.
  ///
  /// In en, this message translates to:
  /// **'Choose a passcode different from the one you use now.'**
  String get changePasscodeSameAsOld;

  /// No description provided for @changePasscodeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t change your passcode. Try again.'**
  String get changePasscodeFailed;

  /// No description provided for @changePasscodeOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Your passcode isn\'t saved yet.'**
  String get changePasscodeOffline;

  /// No description provided for @passcodeConfirmA11y.
  ///
  /// In en, this message translates to:
  /// **'Confirm with your passcode'**
  String get passcodeConfirmA11y;

  /// No description provided for @passcodeWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong passcode. Please try again.'**
  String get passcodeWrong;

  /// Home, an open server row in credit-category mode: the first line, the server's sales (Canvas 2 HomeCredit). Not the sales card title.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get homeServerSalesLine;

  /// Screen-reader label for the skeleton rows while the Out of stock sheet loads. Not on the canvas.
  ///
  /// In en, this message translates to:
  /// **'Loading out-of-stock products'**
  String get homeOutOfStockLoadingA11y;

  /// Switch business sheet, the list couldn't load because there is no connection. Not on the canvas.
  ///
  /// In en, this message translates to:
  /// **'Umo needs a connection to load your businesses. Check Wi-Fi or mobile data.'**
  String get switchBusinessNoConnectionBody;

  /// Screen-reader label for the skeleton rows while the Switch business list loads.
  ///
  /// In en, this message translates to:
  /// **'Loading your businesses'**
  String get switchBusinessLoadingA11y;

  /// Screen-reader label of a password rule row that isn't met yet, e.g. 'Both passwords match, not yet'. rule is the row's visible text.
  ///
  /// In en, this message translates to:
  /// **'{rule}, not yet'**
  String authPasswordRuleNotMet(String rule);

  /// Bold lead of the notice above Save when PATCH /auth/user/update-password fails without blaming a field (5xx, 401/403, or a 400 with no text).
  ///
  /// In en, this message translates to:
  /// **'Couldn’t change your password.'**
  String get changePasswordFailedLead;

  /// Body after changePasswordFailedLead. Doesn't say the server didn't answer, because it may have.
  ///
  /// In en, this message translates to:
  /// **'Nothing was changed. Try again.'**
  String get changePasswordFailedBody;

  /// Bold lead of the notice above the out-of-stock sheet's list when a refresh fails; what loaded earlier stays on screen. Offline uses homeRefreshOfflineLead.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t refresh out-of-stock products.'**
  String get homeOutOfStockRefreshFailedLead;

  /// Body after the lead of the out-of-stock sheet's failed-refresh notice.
  ///
  /// In en, this message translates to:
  /// **'This list may be out of date.'**
  String get homeOutOfStockStaleBody;

  /// Orders screen title, the Inventory row and the tab list label
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersTitle;

  /// Orders back button label
  ///
  /// In en, this message translates to:
  /// **'Back to Inventory'**
  String get ordersBackToInventory;

  /// Inventory hub Orders row note, e.g. 5 open; hidden at 0
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String ordersOpenCount(int count);

  /// No description provided for @ordersTabOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get ordersTabOpen;

  /// No description provided for @ordersTabPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get ordersTabPaid;

  /// No description provided for @ordersTabClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get ordersTabClosed;

  /// Screen-reader label of one text tab, e.g. Open, tab, 1 of 3
  ///
  /// In en, this message translates to:
  /// **'{label}, tab, {index} of {count}'**
  String textTabA11y(String label, int index, int count);

  /// Export button label and export sheet title on Open
  ///
  /// In en, this message translates to:
  /// **'Export open tabs'**
  String get ordersExportOpenTitle;

  /// Export button label and export sheet title on Paid
  ///
  /// In en, this message translates to:
  /// **'Export bills'**
  String get ordersExportPaidTitle;

  /// Export button label and export sheet title on Closed
  ///
  /// In en, this message translates to:
  /// **'Export sales'**
  String get ordersExportClosedTitle;

  /// Open and Paid search placeholder and label
  ///
  /// In en, this message translates to:
  /// **'Search tab, number or server'**
  String get ordersSearchTabs;

  /// Closed search placeholder and label
  ///
  /// In en, this message translates to:
  /// **'Search sale number or client'**
  String get ordersSearchSales;

  /// Search clear button label and the no-results action
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @filterButtonA11y.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterButtonA11y;

  /// No description provided for @filterButtonCountA11y.
  ///
  /// In en, this message translates to:
  /// **'Filter, {count} applied'**
  String filterButtonCountA11y(int count);

  /// Applied chip label, e.g. Remove filter Server: Jean
  ///
  /// In en, this message translates to:
  /// **'Remove filter {filter}'**
  String removeFilterA11y(String filter);

  /// Applied chips and the filter sheet header
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// Applied filter chip; the first name
  ///
  /// In en, this message translates to:
  /// **'Server: {name}'**
  String ordersChipServer(String name);

  /// No description provided for @ordersChipPaymentMode.
  ///
  /// In en, this message translates to:
  /// **'Payment mode: {mode}'**
  String ordersChipPaymentMode(String mode);

  /// No description provided for @ordersChipSoldOnCreditYes.
  ///
  /// In en, this message translates to:
  /// **'Sold on credit: Yes'**
  String get ordersChipSoldOnCreditYes;

  /// No description provided for @ordersChipSoldOnCreditNo.
  ///
  /// In en, this message translates to:
  /// **'Sold on credit: No'**
  String get ordersChipSoldOnCreditNo;

  /// No description provided for @ordersChipProduct.
  ///
  /// In en, this message translates to:
  /// **'Product: {name}'**
  String ordersChipProduct(String name);

  /// Chip in the details sheet; export date suffix
  ///
  /// In en, this message translates to:
  /// **'Earlier day'**
  String get ordersEarlierDay;

  /// Row mark; date like Fri 27/11
  ///
  /// In en, this message translates to:
  /// **'Earlier day · {date}'**
  String ordersEarlierDayOn(String date);

  /// Row label part; date like Fri 27/11
  ///
  /// In en, this message translates to:
  /// **'earlier day {date}'**
  String ordersEarlierDayA11y(String date);

  /// Draft number as the API sends it, e.g. No. SD-1058
  ///
  /// In en, this message translates to:
  /// **'No. {no}'**
  String ordersTabNo(String no);

  /// Open row meta
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String ordersItemCount(int count);

  /// No description provided for @ordersCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get ordersCredit;

  /// Paid row meta
  ///
  /// In en, this message translates to:
  /// **'+ Loan payment'**
  String get ordersPlusLoanPayment;

  /// No description provided for @ordersPlusLoanPaymentA11y.
  ///
  /// In en, this message translates to:
  /// **'plus loan payment'**
  String get ordersPlusLoanPaymentA11y;

  /// No description provided for @ordersDeclared.
  ///
  /// In en, this message translates to:
  /// **'Declared'**
  String get ordersDeclared;

  /// No description provided for @ordersNotDeclared.
  ///
  /// In en, this message translates to:
  /// **'Not declared'**
  String get ordersNotDeclared;

  /// No description provided for @ordersNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”'**
  String ordersNoResults(String query);

  /// No description provided for @ordersSearchHintTabs.
  ///
  /// In en, this message translates to:
  /// **'Tabs are found by name, number or server.'**
  String get ordersSearchHintTabs;

  /// No description provided for @ordersSearchHintSales.
  ///
  /// In en, this message translates to:
  /// **'Closed sales are found by sale number, client or payment mode.'**
  String get ordersSearchHintSales;

  /// No description provided for @ordersEmptyOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'No open tabs'**
  String get ordersEmptyOpenTitle;

  /// No description provided for @ordersEmptyOpenBody.
  ///
  /// In en, this message translates to:
  /// **'Every tab is paid or closed.'**
  String get ordersEmptyOpenBody;

  /// No description provided for @ordersEmptyPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'No bills waiting'**
  String get ordersEmptyPaidTitle;

  /// No description provided for @ordersEmptyPaidBody.
  ///
  /// In en, this message translates to:
  /// **'Paid bills show here until they are closed.'**
  String get ordersEmptyPaidBody;

  /// Body is the period label
  ///
  /// In en, this message translates to:
  /// **'No sales yet'**
  String get ordersEmptyClosedTitle;

  /// No description provided for @ordersTryLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Try last 7 days'**
  String get ordersTryLast7Days;

  /// Body is the period label
  ///
  /// In en, this message translates to:
  /// **'No sales match these filters'**
  String get ordersEmptyFilteredTitle;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @ordersLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading orders'**
  String get ordersLoadingA11y;

  /// No description provided for @ordersOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Orders need a connection. Nothing is kept on this phone, so you never act on old figures.'**
  String get ordersOfflineBody;

  /// Body is errorBody
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load orders'**
  String get ordersErrorTitle;

  /// Inline notice over rows after a failed refresh
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get listRefreshOfflineLead;

  /// Inline notice over rows after a failed refresh
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this.'**
  String get listRefreshFailedLead;

  /// No description provided for @listRefreshStaleBody.
  ///
  /// In en, this message translates to:
  /// **'This list may be out of date.'**
  String get listRefreshStaleBody;

  /// No description provided for @ordersFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter sales'**
  String get ordersFilterTitle;

  /// No description provided for @ordersFilterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get ordersFilterCategory;

  /// No description provided for @ordersFilterServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get ordersFilterServer;

  /// No description provided for @ordersFilterPaymentMode.
  ///
  /// In en, this message translates to:
  /// **'Payment mode'**
  String get ordersFilterPaymentMode;

  /// No description provided for @ordersFilterSoldOnCredit.
  ///
  /// In en, this message translates to:
  /// **'Sold on credit'**
  String get ordersFilterSoldOnCredit;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// Options salePaid, salePartiallyPaid, saleUnpaid
  ///
  /// In en, this message translates to:
  /// **'Credit payment status'**
  String get ordersFilterCreditStatus;

  /// Filter group and the product picker title
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get ordersFilterProduct;

  /// No description provided for @ordersFilterAnyProduct.
  ///
  /// In en, this message translates to:
  /// **'Any product'**
  String get ordersFilterAnyProduct;

  /// No description provided for @ordersFilterShowSales.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 sale} other{Show {count} sales}}'**
  String ordersFilterShowSales(int count);

  /// When the count failed
  ///
  /// In en, this message translates to:
  /// **'Show sales'**
  String get ordersFilterShowSalesNoCount;

  /// Disabled button at 0
  ///
  /// In en, this message translates to:
  /// **'No sales match'**
  String get ordersFilterNoMatch;

  /// Inferred: a filter group whose lookup failed (with Retry)
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load these options.'**
  String get filterOptionsLoadFailed;

  /// Product picker search placeholder and label
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get ordersProductSearch;

  /// No description provided for @ordersProductNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No products match “{query}”'**
  String ordersProductNoMatch(String query);

  /// No description provided for @ordersProductsLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading products'**
  String get ordersProductsLoadingA11y;

  /// No description provided for @ordersOpenTabCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open tab} other{{count} open tabs}}'**
  String ordersOpenTabCount(int count);

  /// No description provided for @ordersBillCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill} other{{count} bills}}'**
  String ordersBillCount(int count);

  /// No description provided for @ordersSaleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sale} other{{count} sales}}'**
  String ordersSaleCount(int count);

  /// Period label, then ordersOpenTabCount / ordersBillCount / ordersSaleCount
  ///
  /// In en, this message translates to:
  /// **'{period} · {count}'**
  String ordersExportSubtitle(String period, String count);

  /// No description provided for @exportFormatA11y.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get exportFormatA11y;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get exportPdf;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Excel'**
  String get exportExcel;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get exportCsv;

  /// No description provided for @exportAsPdf.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF'**
  String get exportAsPdf;

  /// No description provided for @exportAsExcel.
  ///
  /// In en, this message translates to:
  /// **'Export as Excel'**
  String get exportAsExcel;

  /// No description provided for @exportAsCsv.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get exportAsCsv;

  /// Next to the button spinner
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get exportPreparing;

  /// No description provided for @exportFailedLead.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t prepare the export.'**
  String get exportFailedLead;

  /// No description provided for @exportFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing was shared.'**
  String get exportFailedBody;

  /// Export file name and PDF title (the portal's)
  ///
  /// In en, this message translates to:
  /// **'Open Orders'**
  String get ordersExportFileOpen;

  /// No description provided for @ordersExportFilePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid Orders'**
  String get ordersExportFilePaid;

  /// No description provided for @ordersExportFileClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed Orders'**
  String get ordersExportFileClosed;

  /// Export column header
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get exportColNo;

  /// No description provided for @exportColDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get exportColDate;

  /// No description provided for @exportColTab.
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get exportColTab;

  /// No description provided for @exportColItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get exportColItems;

  /// No description provided for @exportColTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get exportColTotalAmount;

  /// No description provided for @exportColServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get exportColServer;

  /// No description provided for @exportColPaymentMode.
  ///
  /// In en, this message translates to:
  /// **'Payment Mode'**
  String get exportColPaymentMode;

  /// No description provided for @exportColItemsSold.
  ///
  /// In en, this message translates to:
  /// **'Items sold'**
  String get exportColItemsSold;

  /// No description provided for @exportColAmountHandedOver.
  ///
  /// In en, this message translates to:
  /// **'Amount handed over'**
  String get exportColAmountHandedOver;

  /// Values: ordersDeclared / ordersNotDeclared
  ///
  /// In en, this message translates to:
  /// **'Declared'**
  String get exportColDeclared;

  /// No description provided for @ordersPaymentMode.
  ///
  /// In en, this message translates to:
  /// **'Payment mode'**
  String get ordersPaymentMode;

  /// No description provided for @ordersPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get ordersPaidBy;

  /// No description provided for @ordersLoanRegisteredTo.
  ///
  /// In en, this message translates to:
  /// **'Loan registered to'**
  String get ordersLoanRegisteredTo;

  /// Caps section header; count = item lines
  ///
  /// In en, this message translates to:
  /// **'Items ({count})'**
  String ordersItemsCount(int count);

  /// No description provided for @ordersDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get ordersDiscount;

  /// No description provided for @ordersBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get ordersBill;

  /// No description provided for @ordersPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get ordersPayment;

  /// No description provided for @ordersTip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get ordersTip;

  /// No description provided for @ordersLoanPaymentLine.
  ///
  /// In en, this message translates to:
  /// **'Loan payment · {client}'**
  String ordersLoanPaymentLine(String client);

  /// Loan hint part; sale like Sale SV-1032 · Mugisha’s table
  ///
  /// In en, this message translates to:
  /// **'for {sale}'**
  String ordersLoanPaymentFor(String sale);

  /// No description provided for @ordersOnCredit.
  ///
  /// In en, this message translates to:
  /// **'On credit'**
  String get ordersOnCredit;

  /// Drawn in caps
  ///
  /// In en, this message translates to:
  /// **'Paid with'**
  String get ordersPaidWith;

  /// No description provided for @ordersPaidByName.
  ///
  /// In en, this message translates to:
  /// **'Paid by {name}'**
  String ordersPaidByName(String name);

  /// No description provided for @ordersTipAmount.
  ///
  /// In en, this message translates to:
  /// **'Tip {amount}'**
  String ordersTipAmount(String amount);

  /// No description provided for @ordersHandedOver.
  ///
  /// In en, this message translates to:
  /// **'Handed over'**
  String get ordersHandedOver;

  /// No description provided for @ordersComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get ordersComment;

  /// Details meta, e.g. Today 20:31
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get ordersToday;

  /// Spoken +RWF amounts
  ///
  /// In en, this message translates to:
  /// **'plus {amount}'**
  String amountPlusA11y(String amount);

  /// Spoken −RWF amounts
  ///
  /// In en, this message translates to:
  /// **'minus {amount}'**
  String amountMinusA11y(String amount);

  /// Voucher number as the API sends it, e.g. Sale SV-1047
  ///
  /// In en, this message translates to:
  /// **'Sale {no}'**
  String saleTitle(String no);

  /// No description provided for @saleBackToOrders.
  ///
  /// In en, this message translates to:
  /// **'Back to Orders'**
  String get saleBackToOrders;

  /// No description provided for @saleTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get saleTotal;

  /// No description provided for @saleStillToPay.
  ///
  /// In en, this message translates to:
  /// **'{amount} still to pay'**
  String saleStillToPay(String amount);

  /// No description provided for @saleDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get saleDetails;

  /// No description provided for @saleTab.
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get saleTab;

  /// No description provided for @saleServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get saleServer;

  /// Tip hint
  ///
  /// In en, this message translates to:
  /// **'Received by {name}'**
  String saleReceivedBy(String name);

  /// Only when every line is in pc; otherwise ordersItemsCount
  ///
  /// In en, this message translates to:
  /// **'Items ({lines}) · {units, plural, =1{1 unit} other{{units} units}}'**
  String saleItemsUnits(int lines, int units);

  /// No description provided for @saleReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get saleReturned;

  /// Item line chip
  ///
  /// In en, this message translates to:
  /// **'{quantity} returned'**
  String saleNReturned(String quantity);

  /// No description provided for @salePartiallyReturned.
  ///
  /// In en, this message translates to:
  /// **'Partially returned'**
  String get salePartiallyReturned;

  /// Credit status chip and filter option
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get salePaid;

  /// No description provided for @salePartiallyPaid.
  ///
  /// In en, this message translates to:
  /// **'Partially paid'**
  String get salePartiallyPaid;

  /// No description provided for @saleUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get saleUnpaid;

  /// Sale screen button
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get saleReceipt;

  /// 404 card, with Back
  ///
  /// In en, this message translates to:
  /// **'This sale is no longer available'**
  String get saleNotFound;

  /// No description provided for @saleLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading sale'**
  String get saleLoadingA11y;

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptTitle;

  /// No description provided for @receiptShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get receiptShare;

  /// No description provided for @receiptPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get receiptPrint;

  /// No description provided for @receiptNone.
  ///
  /// In en, this message translates to:
  /// **'This sale has no receipt yet.'**
  String get receiptNone;

  /// No description provided for @receiptA11y.
  ///
  /// In en, this message translates to:
  /// **'Receipt for Sale {no}, {amount}'**
  String receiptA11y(String no, String amount);

  /// No description provided for @receiptLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading the receipt'**
  String get receiptLoadingA11y;

  /// Inline notice with Try again
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the receipt.'**
  String get receiptLoadFailed;

  /// Title and the Orders people-button label
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get clientsTitle;

  /// No description provided for @clientsBackToOrders.
  ///
  /// In en, this message translates to:
  /// **'Back to Orders'**
  String get clientsBackToOrders;

  /// + button label
  ///
  /// In en, this message translates to:
  /// **'New client'**
  String get clientsNew;

  /// No description provided for @clientsSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search name, phone, email or TIN'**
  String get clientsSearchPlaceholder;

  /// List footer
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 client} other{{count} clients}}'**
  String clientsCount(int count);

  /// No description provided for @clientsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No clients match “{query}”'**
  String clientsNoMatch(String query);

  /// No description provided for @clientsClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clientsClearSearch;

  /// Row label instead of reading the bullets
  ///
  /// In en, this message translates to:
  /// **'{name}, phone ending {last4}'**
  String clientsRowLabel(String name, String last4);

  /// No description provided for @clientsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading clients'**
  String get clientsLoading;

  /// New copy for the owner to word
  ///
  /// In en, this message translates to:
  /// **'Clients need a connection. Nothing is kept on this phone.'**
  String get clientsOfflineBody;

  /// New copy for the owner to word
  ///
  /// In en, this message translates to:
  /// **'No clients yet'**
  String get clientsEmptyTitle;

  /// No description provided for @clientPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get clientPhone;

  /// No description provided for @clientTin.
  ///
  /// In en, this message translates to:
  /// **'TIN'**
  String get clientTin;

  /// No description provided for @clientEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get clientEmail;

  /// No description provided for @clientAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get clientAddress;

  /// No description provided for @clientNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get clientNotAdded;

  /// No description provided for @clientEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit client'**
  String get clientEdit;

  /// No description provided for @clientDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete client'**
  String get clientDelete;

  /// No description provided for @clientFormNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New client'**
  String get clientFormNewTitle;

  /// No description provided for @clientFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit client'**
  String get clientFormEditTitle;

  /// No description provided for @clientFormAdd.
  ///
  /// In en, this message translates to:
  /// **'Add client'**
  String get clientFormAdd;

  /// No description provided for @clientFormSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get clientFormSave;

  /// No description provided for @clientFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get clientFieldName;

  /// No description provided for @clientFieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get clientFieldPhone;

  /// No description provided for @clientFieldTin.
  ///
  /// In en, this message translates to:
  /// **'TIN (optional)'**
  String get clientFieldTin;

  /// No description provided for @clientFieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get clientFieldEmail;

  /// No description provided for @clientFieldAddress.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get clientFieldAddress;

  /// No description provided for @clientPhNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Aline Uwase'**
  String get clientPhNamePlaceholder;

  /// No description provided for @clientPhPhonePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'0788 123 456'**
  String get clientPhPhonePlaceholder;

  /// No description provided for @clientPhTinPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'108 442 917'**
  String get clientPhTinPlaceholder;

  /// No description provided for @clientPhEmailPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get clientPhEmailPlaceholder;

  /// No description provided for @clientPhAddressPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Kimihurura, Kigali'**
  String get clientPhAddressPlaceholder;

  /// No description provided for @clientErrName.
  ///
  /// In en, this message translates to:
  /// **'Enter the client’s name.'**
  String get clientErrName;

  /// No description provided for @clientErrPhoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number, like 0788 123 456.'**
  String get clientErrPhoneEmpty;

  /// No description provided for @clientErrPhoneDigits.
  ///
  /// In en, this message translates to:
  /// **'Use digits only, like 0788 123 456.'**
  String get clientErrPhoneDigits;

  /// No description provided for @clientErrPhoneShort.
  ///
  /// In en, this message translates to:
  /// **'Enter all 10 digits, like 0788 123 456.'**
  String get clientErrPhoneShort;

  /// No description provided for @clientErrPhoneTaken.
  ///
  /// In en, this message translates to:
  /// **'A client with {phone} already exists.'**
  String clientErrPhoneTaken(String phone);

  /// No description provided for @clientErrEmail.
  ///
  /// In en, this message translates to:
  /// **'Check the email, like name@example.com.'**
  String get clientErrEmail;

  /// No description provided for @clientAddedToast.
  ///
  /// In en, this message translates to:
  /// **'Added {name} to your clients.'**
  String clientAddedToast(String name);

  /// No description provided for @clientSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved changes to {name}.'**
  String clientSavedToast(String name);

  /// No description provided for @clientDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Deleted {name}.'**
  String clientDeletedToast(String name);

  /// No description provided for @clientDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String clientDeleteTitle(String name);

  /// No description provided for @clientDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Their past sales keep their name. Enter your passcode to delete.'**
  String get clientDeleteBody;

  /// Passcode sheet busy line
  ///
  /// In en, this message translates to:
  /// **'Deleting'**
  String get clientDeleting;

  /// New copy for the owner to word
  ///
  /// In en, this message translates to:
  /// **'No internet connection. The client isn’t deleted.'**
  String get clientDeleteOffline;

  /// New copy for the owner to word (404)
  ///
  /// In en, this message translates to:
  /// **'This client was deleted on another device.'**
  String get clientGone;

  /// Picker sheet with a search that matched nothing. The query as typed, trimmed.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”'**
  String listNoResults(String query);

  /// Picker sheet with no search and no rows.
  ///
  /// In en, this message translates to:
  /// **'Nothing to choose from yet.'**
  String get listPickerEmpty;

  /// Screen-reader status while a picker sheet's first page loads, and for a filter group (Category, Server, Payment mode) whose options are still loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get listLoadingA11y;

  /// Details sheet Payment card: a loan payment line whose claim names no client (otherwise ordersLoanPaymentLine, 'Loan payment · {client}').
  ///
  /// In en, this message translates to:
  /// **'Loan payment'**
  String get ordersLoanPayment;

  /// Error toast on the Receipt sheet when the system share sheet fails to open with the receipt PDF.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open sharing. Try again.'**
  String get receiptShareFailed;

  /// Error toast on the Receipt sheet when the system print dialog fails to open with the receipt PDF.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open printing. Try again.'**
  String get receiptPrintFailed;

  /// Sale screen: inline notice body after a failed reload, after listRefreshOfflineLead or listRefreshFailedLead
  ///
  /// In en, this message translates to:
  /// **'This sale may be out of date.'**
  String get saleRefreshStaleBody;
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
