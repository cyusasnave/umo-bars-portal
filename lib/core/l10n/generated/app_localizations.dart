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
