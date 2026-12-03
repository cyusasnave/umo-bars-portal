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

  /// No description provided for @backTo.
  ///
  /// In en, this message translates to:
  /// **'Back to {name}'**
  String backTo(String name);

  /// No description provided for @moreActionsA11y.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActionsA11y;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @deleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting'**
  String get deleting;

  /// No description provided for @deletingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get deletingEllipsis;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @valueNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get valueNone;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @filterAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get filterAny;

  /// No description provided for @optionalTag.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get optionalTag;

  /// No description provided for @deleteNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteNameTitle(String name);

  /// No description provided for @deletedNameToast.
  ///
  /// In en, this message translates to:
  /// **'Deleted {name}.'**
  String deletedNameToast(String name);

  /// No description provided for @removeNameA11y.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeNameA11y(String name);

  /// No description provided for @fewerNameA11y.
  ///
  /// In en, this message translates to:
  /// **'One fewer {name}'**
  String fewerNameA11y(String name);

  /// No description provided for @moreNameA11y.
  ///
  /// In en, this message translates to:
  /// **'One more {name}'**
  String moreNameA11y(String name);

  /// No description provided for @stepperFewer.
  ///
  /// In en, this message translates to:
  /// **'One fewer'**
  String get stepperFewer;

  /// No description provided for @stepperMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get stepperMore;

  /// No description provided for @tryAnotherName.
  ///
  /// In en, this message translates to:
  /// **'Try another name.'**
  String get tryAnotherName;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @searchNameOrCode.
  ///
  /// In en, this message translates to:
  /// **'Search name or code'**
  String get searchNameOrCode;

  /// No description provided for @atLeastOneItem.
  ///
  /// In en, this message translates to:
  /// **'At least one item is required.'**
  String get atLeastOneItem;

  /// No description provided for @formUnknownOutcome.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t confirm it was saved. Check the list before trying again.'**
  String get formUnknownOutcome;

  /// No description provided for @formCouldntSave.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save. Check the entries and try again.'**
  String get formCouldntSave;

  /// No description provided for @formNothingSaved.
  ///
  /// In en, this message translates to:
  /// **'{message} Nothing was saved.'**
  String formNothingSaved(String message);

  /// No description provided for @formOfflineNotSaved.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Nothing was saved.'**
  String get formOfflineNotSaved;

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityTitle;

  /// No description provided for @stockComesBackOut.
  ///
  /// In en, this message translates to:
  /// **'Its stock comes back out: {items}. Enter your passcode.'**
  String stockComesBackOut(String items);

  /// No description provided for @itemsMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String itemsMore(int count);

  /// No description provided for @itemsLine.
  ///
  /// In en, this message translates to:
  /// **'{quantity} × {name}'**
  String itemsLine(String quantity, String name);

  /// No description provided for @fileTooBig.
  ///
  /// In en, this message translates to:
  /// **'File size must be less than 2 MB.'**
  String get fileTooBig;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @noneSelected.
  ///
  /// In en, this message translates to:
  /// **'none selected'**
  String get noneSelected;

  /// No description provided for @fieldA11y.
  ///
  /// In en, this message translates to:
  /// **'{label}, {value}. Change'**
  String fieldA11y(String label, String value);

  /// No description provided for @pageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {count}'**
  String pageOf(int page, int count);

  /// No description provided for @invNewProductFirst.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get invNewProductFirst;

  /// No description provided for @invNewProductSecond.
  ///
  /// In en, this message translates to:
  /// **'product'**
  String get invNewProductSecond;

  /// No description provided for @invNewProductA11y.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get invNewProductA11y;

  /// No description provided for @invNewAdjustmentFirst.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get invNewAdjustmentFirst;

  /// No description provided for @invNewAdjustmentSecond.
  ///
  /// In en, this message translates to:
  /// **'adjustment'**
  String get invNewAdjustmentSecond;

  /// No description provided for @invNewAdjustmentA11y.
  ///
  /// In en, this message translates to:
  /// **'New stock adjustment'**
  String get invNewAdjustmentA11y;

  /// No description provided for @invRecordDamageFirst.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get invRecordDamageFirst;

  /// No description provided for @invRecordDamageSecond.
  ///
  /// In en, this message translates to:
  /// **'damage'**
  String get invRecordDamageSecond;

  /// No description provided for @invRecordDamageA11y.
  ///
  /// In en, this message translates to:
  /// **'Record a damage'**
  String get invRecordDamageA11y;

  /// No description provided for @invNoAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'No inventory access'**
  String get invNoAccessTitle;

  /// No description provided for @invNoAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Ask the business owner to give your role access to inventory.'**
  String get invNoAccessBody;

  /// No description provided for @productsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productsTitle;

  /// No description provided for @productsSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Product setup'**
  String get productsSetupTitle;

  /// No description provided for @productsSetupCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Where products show on the POS'**
  String get productsSetupCategoriesHint;

  /// No description provided for @productsSetupPortionsHint.
  ///
  /// In en, this message translates to:
  /// **'Shots and shares sold from a bottle'**
  String get productsSetupPortionsHint;

  /// No description provided for @productsChipAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get productsChipAll;

  /// No description provided for @productsChipLow.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get productsChipLow;

  /// No description provided for @productsChipOut.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get productsChipOut;

  /// No description provided for @productsChipNotForSale.
  ///
  /// In en, this message translates to:
  /// **'Not for sale'**
  String get productsChipNotForSale;

  /// No description provided for @productsChipNoOpening.
  ///
  /// In en, this message translates to:
  /// **'No opening stock'**
  String get productsChipNoOpening;

  /// No description provided for @productsChipCountA11y.
  ///
  /// In en, this message translates to:
  /// **'{label}, {count, plural, =1{1 product} other{{count} products}}'**
  String productsChipCountA11y(String label, int count);

  /// No description provided for @productsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String productsCount(int count);

  /// No description provided for @productsForSale.
  ///
  /// In en, this message translates to:
  /// **'For sale'**
  String get productsForSale;

  /// No description provided for @productsFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter products'**
  String get productsFilterTitle;

  /// No description provided for @productsFilterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get productsFilterCategory;

  /// No description provided for @productsFilterForSale.
  ///
  /// In en, this message translates to:
  /// **'Available for sale'**
  String get productsFilterForSale;

  /// No description provided for @productsFilterShow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 product} other{Show {count} products}}'**
  String productsFilterShow(int count);

  /// No description provided for @productsFilterShowNoCount.
  ///
  /// In en, this message translates to:
  /// **'Show products'**
  String get productsFilterShowNoCount;

  /// No description provided for @productsFilterNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No products match'**
  String get productsFilterNoMatch;

  /// No description provided for @productsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get productsEmptyTitle;

  /// No description provided for @productsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add what you sell. Stock items are counted; made-to-order food and coffee are not.'**
  String get productsEmptyBody;

  /// No description provided for @productsAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add a product'**
  String get productsAddProduct;

  /// No description provided for @productsNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”'**
  String productsNoMatchTitle(String query);

  /// No description provided for @productsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search looks at product names and codes.'**
  String get productsSearchHint;

  /// No description provided for @productsViewEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No products here'**
  String get productsViewEmptyTitle;

  /// No description provided for @productsViewEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing fits this view and your filters.'**
  String get productsViewEmptyBody;

  /// No description provided for @productsNothingInView.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this view'**
  String get productsNothingInView;

  /// No description provided for @productsShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all products'**
  String get productsShowAll;

  /// No description provided for @productsOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Products need a connection, so stock is never shown from an old copy.'**
  String get productsOfflineBody;

  /// No description provided for @productsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load products'**
  String get productsErrorTitle;

  /// No description provided for @productsLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading products'**
  String get productsLoadingA11y;

  /// No description provided for @productPriceFrom.
  ///
  /// In en, this message translates to:
  /// **'From {price}'**
  String productPriceFrom(String price);

  /// No description provided for @productPromotionOn.
  ///
  /// In en, this message translates to:
  /// **'Promotion · on {category}'**
  String productPromotionOn(String category);

  /// No description provided for @productNoOpeningYet.
  ///
  /// In en, this message translates to:
  /// **'No opening stock yet'**
  String get productNoOpeningYet;

  /// No description provided for @productKindStock.
  ///
  /// In en, this message translates to:
  /// **'Stock item'**
  String get productKindStock;

  /// No description provided for @productKindMadeToOrder.
  ///
  /// In en, this message translates to:
  /// **'Made to order'**
  String get productKindMadeToOrder;

  /// No description provided for @productKindPromotion.
  ///
  /// In en, this message translates to:
  /// **'Promotion'**
  String get productKindPromotion;

  /// No description provided for @productPricingFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed price'**
  String get productPricingFixed;

  /// No description provided for @productPricingVariable.
  ///
  /// In en, this message translates to:
  /// **'Variable pricing'**
  String get productPricingVariable;

  /// No description provided for @productPricingPortion.
  ///
  /// In en, this message translates to:
  /// **'Portion pricing'**
  String get productPricingPortion;

  /// No description provided for @productInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get productInStock;

  /// No description provided for @productInStockByVariant.
  ///
  /// In en, this message translates to:
  /// **'In stock, by variant'**
  String get productInStockByVariant;

  /// No description provided for @productOpenBottleHint.
  ///
  /// In en, this message translates to:
  /// **'The open bottle should weigh {grams} g on the scale.'**
  String productOpenBottleHint(String grams);

  /// No description provided for @productCanStillSell.
  ///
  /// In en, this message translates to:
  /// **'Can still be sold as'**
  String get productCanStillSell;

  /// No description provided for @productSetOpeningFirst.
  ///
  /// In en, this message translates to:
  /// **'Set its opening stock before you can buy or count it.'**
  String get productSetOpeningFirst;

  /// No description provided for @productMadeToOrderNote.
  ///
  /// In en, this message translates to:
  /// **'Made to order, so it isn’t counted in stock.'**
  String get productMadeToOrderNote;

  /// No description provided for @productPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get productPrice;

  /// No description provided for @productPortionsAndPrices.
  ///
  /// In en, this message translates to:
  /// **'Portions and prices'**
  String get productPortionsAndPrices;

  /// No description provided for @productVariantsAndPrices.
  ///
  /// In en, this message translates to:
  /// **'Variants and prices'**
  String get productVariantsAndPrices;

  /// No description provided for @productUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get productUnitPrice;

  /// No description provided for @productUnitCost.
  ///
  /// In en, this message translates to:
  /// **'Unit cost'**
  String get productUnitCost;

  /// No description provided for @productUnitCostHint.
  ///
  /// In en, this message translates to:
  /// **'Per {unit}, from purchases'**
  String productUnitCostHint(String unit);

  /// No description provided for @productBottleCostHint.
  ///
  /// In en, this message translates to:
  /// **'Per bottle, from purchases'**
  String get productBottleCostHint;

  /// No description provided for @productVariantCostHint.
  ///
  /// In en, this message translates to:
  /// **'Cost {cost}'**
  String productVariantCostHint(String cost);

  /// No description provided for @productPortionPerBottle.
  ///
  /// In en, this message translates to:
  /// **'{count} per bottle'**
  String productPortionPerBottle(String count);

  /// No description provided for @productPortionMlPerBottle.
  ///
  /// In en, this message translates to:
  /// **'{ml} ml · {count} per bottle'**
  String productPortionMlPerBottle(String ml, String count);

  /// No description provided for @productWholeBottle.
  ///
  /// In en, this message translates to:
  /// **'the whole bottle'**
  String get productWholeBottle;

  /// No description provided for @productPromotionPrice.
  ///
  /// In en, this message translates to:
  /// **'Promotion price'**
  String get productPromotionPrice;

  /// No description provided for @productInThisPromotion.
  ///
  /// In en, this message translates to:
  /// **'In this promotion'**
  String get productInThisPromotion;

  /// No description provided for @productItemInStock.
  ///
  /// In en, this message translates to:
  /// **'{quantity} in stock'**
  String productItemInStock(String quantity);

  /// No description provided for @productItemTimes.
  ///
  /// In en, this message translates to:
  /// **'× {quantity}'**
  String productItemTimes(String quantity);

  /// No description provided for @productBottle.
  ///
  /// In en, this message translates to:
  /// **'Bottle'**
  String get productBottle;

  /// No description provided for @productBottleSize.
  ///
  /// In en, this message translates to:
  /// **'Bottle size'**
  String get productBottleSize;

  /// No description provided for @productFullBottle.
  ///
  /// In en, this message translates to:
  /// **'Full bottle'**
  String get productFullBottle;

  /// No description provided for @productEmptyBottle.
  ///
  /// In en, this message translates to:
  /// **'Empty bottle'**
  String get productEmptyBottle;

  /// No description provided for @productEstimated.
  ///
  /// In en, this message translates to:
  /// **'estimated'**
  String get productEstimated;

  /// No description provided for @productDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get productDetails;

  /// No description provided for @productCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get productCategory;

  /// No description provided for @productShowsOnPosUnder.
  ///
  /// In en, this message translates to:
  /// **'Shows on POS under'**
  String get productShowsOnPosUnder;

  /// No description provided for @productCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get productCode;

  /// No description provided for @productUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get productUnit;

  /// No description provided for @productDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get productDescription;

  /// No description provided for @productSetOpening.
  ///
  /// In en, this message translates to:
  /// **'Set opening stock'**
  String get productSetOpening;

  /// No description provided for @productBackToProducts.
  ///
  /// In en, this message translates to:
  /// **'Back to Products'**
  String get productBackToProducts;

  /// No description provided for @productMarkNotForSale.
  ///
  /// In en, this message translates to:
  /// **'Mark as not for sale'**
  String get productMarkNotForSale;

  /// No description provided for @productMakeForSale.
  ///
  /// In en, this message translates to:
  /// **'Make available for sale'**
  String get productMakeForSale;

  /// No description provided for @productDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get productDelete;

  /// No description provided for @productStopSellingTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop selling {name}?'**
  String productStopSellingTitle(String name);

  /// No description provided for @productStopSellingBody.
  ///
  /// In en, this message translates to:
  /// **'It disappears from the POS straight away. Its stock and history stay, and you can sell it again any time.'**
  String get productStopSellingBody;

  /// No description provided for @productSellAgainTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell {name} again?'**
  String productSellAgainTitle(String name);

  /// No description provided for @productSellAgainBody.
  ///
  /// In en, this message translates to:
  /// **'It shows on the POS under {category} straight away.'**
  String productSellAgainBody(String category);

  /// No description provided for @productSellAgainBodyPlain.
  ///
  /// In en, this message translates to:
  /// **'It shows on the POS straight away.'**
  String get productSellAgainBodyPlain;

  /// No description provided for @productNoLongerForSaleToast.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer for sale.'**
  String productNoLongerForSaleToast(String name);

  /// No description provided for @productOnPosAgainToast.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the POS again.'**
  String productOnPosAgainToast(String name);

  /// No description provided for @productForSaleFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t change {name}. Nothing was changed.'**
  String productForSaleFailed(String name);

  /// No description provided for @productDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It leaves the POS and your product list. Enter your passcode to delete.'**
  String get productDeleteBody;

  /// No description provided for @productDeleteBodyPortions.
  ///
  /// In en, this message translates to:
  /// **'It leaves the POS and your product list, with all its portions. Enter your passcode to delete.'**
  String get productDeleteBodyPortions;

  /// No description provided for @productDeleteBodySizes.
  ///
  /// In en, this message translates to:
  /// **'It leaves the POS and your product list, with all its sizes. Enter your passcode to delete.'**
  String get productDeleteBodySizes;

  /// No description provided for @productNotFound.
  ///
  /// In en, this message translates to:
  /// **'This product is no longer available.'**
  String get productNotFound;

  /// No description provided for @productLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading product'**
  String get productLoadingA11y;

  /// No description provided for @productRefreshStaleBody.
  ///
  /// In en, this message translates to:
  /// **'This product may be out of date.'**
  String get productRefreshStaleBody;

  /// No description provided for @productFormNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get productFormNewTitle;

  /// No description provided for @productFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get productFormEditTitle;

  /// No description provided for @pfCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get pfCategory;

  /// No description provided for @pfChooseCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get pfChooseCategoryTitle;

  /// No description provided for @pfChangeCategoryA11y.
  ///
  /// In en, this message translates to:
  /// **'Change category, now {name}'**
  String pfChangeCategoryA11y(String name);

  /// No description provided for @pfCategoryStepStart.
  ///
  /// In en, this message translates to:
  /// **'Start here. Each product takes the type of its category.'**
  String get pfCategoryStepStart;

  /// No description provided for @pfCategoryStepKeep.
  ///
  /// In en, this message translates to:
  /// **'Pick another one, or keep {name}. Each product takes the type of its category.'**
  String pfCategoryStepKeep(String name);

  /// No description provided for @pfTypeStockHint.
  ///
  /// In en, this message translates to:
  /// **'Counted in stock: bottles, cans, packs.'**
  String get pfTypeStockHint;

  /// No description provided for @pfTypeServiceHint.
  ///
  /// In en, this message translates to:
  /// **'Not counted: food, coffee and the like.'**
  String get pfTypeServiceHint;

  /// No description provided for @pfTypePromotionHint.
  ///
  /// In en, this message translates to:
  /// **'Several products sold together at one price.'**
  String get pfTypePromotionHint;

  /// No description provided for @pfManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get pfManage;

  /// No description provided for @pfPromotions.
  ///
  /// In en, this message translates to:
  /// **'Promotions'**
  String get pfPromotions;

  /// No description provided for @pfPromotionsHint.
  ///
  /// In en, this message translates to:
  /// **'Promotions also have their own tab on the POS.'**
  String get pfPromotionsHint;

  /// No description provided for @pfSameTypeOnly.
  ///
  /// In en, this message translates to:
  /// **'Only categories of the same type.'**
  String get pfSameTypeOnly;

  /// No description provided for @pfChooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category.'**
  String get pfChooseCategory;

  /// No description provided for @pfTypeLocked.
  ///
  /// In en, this message translates to:
  /// **'The type can’t change once a product is saved.'**
  String get pfTypeLocked;

  /// No description provided for @pfTypePricing.
  ///
  /// In en, this message translates to:
  /// **'{type} · {pricing}'**
  String pfTypePricing(String type, String pricing);

  /// No description provided for @pfName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get pfName;

  /// No description provided for @pfNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter name'**
  String get pfNamePlaceholder;

  /// No description provided for @pfNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the product a name.'**
  String get pfNameRequired;

  /// No description provided for @pfChooseShowsUnder.
  ///
  /// In en, this message translates to:
  /// **'Choose where it shows on the POS.'**
  String get pfChooseShowsUnder;

  /// No description provided for @pfPricing.
  ///
  /// In en, this message translates to:
  /// **'Pricing structure'**
  String get pfPricing;

  /// No description provided for @pfPricingRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a pricing structure.'**
  String get pfPricingRequired;

  /// No description provided for @pfTileA11y.
  ///
  /// In en, this message translates to:
  /// **'{label}. {hint}'**
  String pfTileA11y(String label, String hint);

  /// No description provided for @pfFixedHint.
  ///
  /// In en, this message translates to:
  /// **'One price for the whole item, like a beer or a soda sold bottle by bottle.'**
  String get pfFixedHint;

  /// No description provided for @pfVariableHint.
  ///
  /// In en, this message translates to:
  /// **'Same drink, different sizes or packs, each with its own price: a single bottle, a six-pack, a crate.'**
  String get pfVariableHint;

  /// No description provided for @pfPortionHint.
  ///
  /// In en, this message translates to:
  /// **'One bottle sold as smaller servings, like tots of whisky. Stock stays on the bottle and drops with every serving.'**
  String get pfPortionHint;

  /// No description provided for @pfFixedHintService.
  ///
  /// In en, this message translates to:
  /// **'One price for this product.'**
  String get pfFixedHintService;

  /// No description provided for @pfVariableHintService.
  ///
  /// In en, this message translates to:
  /// **'Different options, each with its own price, like small and large.'**
  String get pfVariableHintService;

  /// No description provided for @pfPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get pfPrice;

  /// No description provided for @pfInRwfA11y.
  ///
  /// In en, this message translates to:
  /// **'{label} in RWF'**
  String pfInRwfA11y(String label);

  /// No description provided for @pfPriceAboveZero.
  ///
  /// In en, this message translates to:
  /// **'Enter a price above 0.'**
  String get pfPriceAboveZero;

  /// No description provided for @pfVariants.
  ///
  /// In en, this message translates to:
  /// **'Variants'**
  String get pfVariants;

  /// No description provided for @pfVariantsHintStock.
  ///
  /// In en, this message translates to:
  /// **'Each variant has its own price, cost and stock.'**
  String get pfVariantsHintStock;

  /// No description provided for @pfVariantsHintService.
  ///
  /// In en, this message translates to:
  /// **'Each variant has its own price.'**
  String get pfVariantsHintService;

  /// No description provided for @pfVariantName.
  ///
  /// In en, this message translates to:
  /// **'Variant name'**
  String get pfVariantName;

  /// No description provided for @pfPriceOf.
  ///
  /// In en, this message translates to:
  /// **'Price of {name}'**
  String pfPriceOf(String name);

  /// No description provided for @pfPriceOfVariant.
  ///
  /// In en, this message translates to:
  /// **'Price of this variant'**
  String get pfPriceOfVariant;

  /// No description provided for @pfRemoveVariant.
  ///
  /// In en, this message translates to:
  /// **'Remove this variant'**
  String get pfRemoveVariant;

  /// No description provided for @pfAddVariant.
  ///
  /// In en, this message translates to:
  /// **'Add variant'**
  String get pfAddVariant;

  /// No description provided for @pfAddOneVariant.
  ///
  /// In en, this message translates to:
  /// **'Add at least one variant.'**
  String get pfAddOneVariant;

  /// No description provided for @pfVariantsIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Give every variant a name and a price above 0.'**
  String get pfVariantsIncomplete;

  /// No description provided for @pfBottleSizeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get pfBottleSizeOther;

  /// No description provided for @pfBottleSizeOtherLabel.
  ///
  /// In en, this message translates to:
  /// **'Size printed on the bottle (ml)'**
  String get pfBottleSizeOtherLabel;

  /// No description provided for @pfBottleSizePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. 375'**
  String get pfBottleSizePlaceholder;

  /// No description provided for @pfPortions.
  ///
  /// In en, this message translates to:
  /// **'Portions'**
  String get pfPortions;

  /// No description provided for @pfPortionName.
  ///
  /// In en, this message translates to:
  /// **'Portion name'**
  String get pfPortionName;

  /// No description provided for @pfPriceOfPortion.
  ///
  /// In en, this message translates to:
  /// **'Price of this portion'**
  String get pfPriceOfPortion;

  /// No description provided for @pfRemovePortion.
  ///
  /// In en, this message translates to:
  /// **'Remove this portion'**
  String get pfRemovePortion;

  /// No description provided for @pfFullBottleHint.
  ///
  /// In en, this message translates to:
  /// **'1 per bottle · the whole bottle'**
  String get pfFullBottleHint;

  /// No description provided for @pfPortionCountHint.
  ///
  /// In en, this message translates to:
  /// **'{count} per bottle · from your portion sizes'**
  String pfPortionCountHint(String count);

  /// No description provided for @pfPortionCountMlHint.
  ///
  /// In en, this message translates to:
  /// **'{count} per bottle · {ml} ml, from your portion sizes'**
  String pfPortionCountMlHint(String count, String ml);

  /// No description provided for @pfPickBottleSize.
  ///
  /// In en, this message translates to:
  /// **'Pick the bottle size above'**
  String get pfPickBottleSize;

  /// No description provided for @pfBiggerThanBottle.
  ///
  /// In en, this message translates to:
  /// **'Bigger than this bottle'**
  String get pfBiggerThanBottle;

  /// No description provided for @pfSetSizeFirst.
  ///
  /// In en, this message translates to:
  /// **'Set its size in Portion sizes first.'**
  String get pfSetSizeFirst;

  /// No description provided for @pfFewerPerBottle.
  ///
  /// In en, this message translates to:
  /// **'One fewer per bottle'**
  String get pfFewerPerBottle;

  /// No description provided for @pfMorePerBottle.
  ///
  /// In en, this message translates to:
  /// **'One more per bottle'**
  String get pfMorePerBottle;

  /// No description provided for @pfInOne.
  ///
  /// In en, this message translates to:
  /// **'in one {name}'**
  String pfInOne(String name);

  /// No description provided for @pfBottleWord.
  ///
  /// In en, this message translates to:
  /// **'bottle'**
  String get pfBottleWord;

  /// No description provided for @pfPortionsIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Give every portion a name and a price above 0.'**
  String get pfPortionsIncomplete;

  /// No description provided for @pfAddFromSizes.
  ///
  /// In en, this message translates to:
  /// **'Add from your portion sizes:'**
  String get pfAddFromSizes;

  /// No description provided for @pfAddPortion.
  ///
  /// In en, this message translates to:
  /// **'Add portion'**
  String get pfAddPortion;

  /// No description provided for @pfBottleWeight.
  ///
  /// In en, this message translates to:
  /// **'Bottle weight'**
  String get pfBottleWeight;

  /// No description provided for @pfBottleWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Lets you count an open bottle on a scale.'**
  String get pfBottleWeightHint;

  /// No description provided for @pfFullWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight of a full bottle (g)'**
  String get pfFullWeight;

  /// No description provided for @pfFullWeightPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Weigh a sealed bottle, e.g. 1150'**
  String get pfFullWeightPlaceholder;

  /// No description provided for @pfEmptyWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight of an empty bottle (g)'**
  String get pfEmptyWeight;

  /// No description provided for @pfEmptyWeightEstimated.
  ///
  /// In en, this message translates to:
  /// **'Estimated {grams}'**
  String pfEmptyWeightEstimated(String grams);

  /// No description provided for @pfEmptyWeightPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. 400'**
  String get pfEmptyWeightPlaceholder;

  /// No description provided for @pfEmptyWeightHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave the empty weight blank and it is estimated from the bottle size.'**
  String get pfEmptyWeightHelp;

  /// No description provided for @pfContent.
  ///
  /// In en, this message translates to:
  /// **'Content of one full bottle: {grams} g'**
  String pfContent(String grams);

  /// No description provided for @pfContentEstimated.
  ///
  /// In en, this message translates to:
  /// **'Content of one full bottle: {grams} g (empty bottle estimated)'**
  String pfContentEstimated(String grams);

  /// No description provided for @pfContentPortion.
  ///
  /// In en, this message translates to:
  /// **'{portion} ≈ {grams} g'**
  String pfContentPortion(String portion, String grams);

  /// No description provided for @pfAddFullWeight.
  ///
  /// In en, this message translates to:
  /// **'Add the weight of a full bottle too.'**
  String get pfAddFullWeight;

  /// No description provided for @pfEmptyHeavier.
  ///
  /// In en, this message translates to:
  /// **'The empty bottle must weigh less than the full bottle.'**
  String get pfEmptyHeavier;

  /// No description provided for @pfPromotionPriceMin.
  ///
  /// In en, this message translates to:
  /// **'Enter a price of at least RWF 1.'**
  String get pfPromotionPriceMin;

  /// No description provided for @pfPromotionItems.
  ///
  /// In en, this message translates to:
  /// **'Promotion items'**
  String get pfPromotionItems;

  /// No description provided for @pfPromotionItemsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick products from any category.'**
  String get pfPromotionItemsHint;

  /// No description provided for @pfItemStockSub.
  ///
  /// In en, this message translates to:
  /// **'{category} · stock: {quantity}'**
  String pfItemStockSub(String category, String quantity);

  /// No description provided for @pfItemMadeToOrderSub.
  ///
  /// In en, this message translates to:
  /// **'{category} · made to order'**
  String pfItemMadeToOrderSub(String category);

  /// No description provided for @pfAddOneProduct.
  ///
  /// In en, this message translates to:
  /// **'Add at least one product.'**
  String get pfAddOneProduct;

  /// No description provided for @pfAvailableForSale.
  ///
  /// In en, this message translates to:
  /// **'Available for sale'**
  String get pfAvailableForSale;

  /// No description provided for @pfDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description · optional'**
  String get pfDescriptionOptional;

  /// No description provided for @pfDescriptionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter product description'**
  String get pfDescriptionPlaceholder;

  /// No description provided for @pfSave.
  ///
  /// In en, this message translates to:
  /// **'Save product'**
  String get pfSave;

  /// No description provided for @pfSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}.'**
  String pfSavedToast(String name);

  /// No description provided for @pfLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading the product form'**
  String get pfLoadingA11y;

  /// No description provided for @pickerAddProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a product'**
  String get pickerAddProductTitle;

  /// No description provided for @pickerSearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get pickerSearchProducts;

  /// No description provided for @pickerNoProductsToAdd.
  ///
  /// In en, this message translates to:
  /// **'No products to add'**
  String get pickerNoProductsToAdd;

  /// No description provided for @pickerAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get pickerAdded;

  /// No description provided for @openingPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Set opening stock for this product?'**
  String get openingPromptTitle;

  /// No description provided for @openingPromptA11y.
  ///
  /// In en, this message translates to:
  /// **'Set its opening stock now?'**
  String get openingPromptA11y;

  /// No description provided for @openingPromptBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is saved. Until it has opening stock, it can’t be bought or counted.'**
  String openingPromptBody(String name);

  /// No description provided for @openingPromptLater.
  ///
  /// In en, this message translates to:
  /// **'Do it later'**
  String get openingPromptLater;

  /// No description provided for @openingPromptLaterToast.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}. Set its opening stock from Products.'**
  String openingPromptLaterToast(String name);

  /// No description provided for @openingPromptVariantsTitle.
  ///
  /// In en, this message translates to:
  /// **'Set opening stock for the new variants?'**
  String get openingPromptVariantsTitle;

  /// No description provided for @openingPromptVariantsBody.
  ///
  /// In en, this message translates to:
  /// **'You added variants. Until they have opening stock, they can’t be bought or counted.'**
  String get openingPromptVariantsBody;

  /// No description provided for @openingTitle.
  ///
  /// In en, this message translates to:
  /// **'Opening stock'**
  String get openingTitle;

  /// No description provided for @openingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set the initial stock quantity and unit cost.'**
  String get openingSubtitle;

  /// No description provided for @openingPortions.
  ///
  /// In en, this message translates to:
  /// **'Portions'**
  String get openingPortions;

  /// No description provided for @openingFullWeight.
  ///
  /// In en, this message translates to:
  /// **'Full bottle weight'**
  String get openingFullWeight;

  /// No description provided for @openingEmptyWeight.
  ///
  /// In en, this message translates to:
  /// **'Empty bottle weight'**
  String get openingEmptyWeight;

  /// No description provided for @openingEstimatedGrams.
  ///
  /// In en, this message translates to:
  /// **'{grams} g · Estimated'**
  String openingEstimatedGrams(String grams);

  /// No description provided for @openingVariants.
  ///
  /// In en, this message translates to:
  /// **'Variants'**
  String get openingVariants;

  /// No description provided for @openingMeta.
  ///
  /// In en, this message translates to:
  /// **'{category} · Stock item · {pricing}'**
  String openingMeta(String category, String pricing);

  /// No description provided for @openingFullSealed.
  ///
  /// In en, this message translates to:
  /// **'Full {unit} (sealed)'**
  String openingFullSealed(String unit);

  /// No description provided for @openingFullSealedHint.
  ///
  /// In en, this message translates to:
  /// **'Bottles nobody has opened.'**
  String get openingFullSealedHint;

  /// No description provided for @openingFewerSealed.
  ///
  /// In en, this message translates to:
  /// **'One fewer sealed'**
  String get openingFewerSealed;

  /// No description provided for @openingMoreSealed.
  ///
  /// In en, this message translates to:
  /// **'One more sealed'**
  String get openingMoreSealed;

  /// No description provided for @openingOpenUnit.
  ///
  /// In en, this message translates to:
  /// **'Open {unit}'**
  String openingOpenUnit(String unit);

  /// No description provided for @openingOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Ones that have already been poured from.'**
  String get openingOpenHint;

  /// No description provided for @openingOpenN.
  ///
  /// In en, this message translates to:
  /// **'Open {n}'**
  String openingOpenN(int n);

  /// No description provided for @openingRemoveOpenN.
  ///
  /// In en, this message translates to:
  /// **'Remove open {n}'**
  String openingRemoveOpenN(int n);

  /// No description provided for @openingHowToCount.
  ///
  /// In en, this message translates to:
  /// **'How to count open {n}'**
  String openingHowToCount(int n);

  /// No description provided for @weighIt.
  ///
  /// In en, this message translates to:
  /// **'Weigh it'**
  String get weighIt;

  /// No description provided for @countPortionsLeft.
  ///
  /// In en, this message translates to:
  /// **'Count portions left'**
  String get countPortionsLeft;

  /// No description provided for @openingWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Open {n}: weight on the scale (g)'**
  String openingWeightLabel(int n);

  /// No description provided for @openingWeightPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. 700'**
  String get openingWeightPlaceholder;

  /// No description provided for @openingCountedIn.
  ///
  /// In en, this message translates to:
  /// **'Open {n}: counted in'**
  String openingCountedIn(int n);

  /// No description provided for @openingPortion.
  ///
  /// In en, this message translates to:
  /// **'Portion'**
  String get openingPortion;

  /// No description provided for @openingHowManyLeft.
  ///
  /// In en, this message translates to:
  /// **'How many are left'**
  String get openingHowManyLeft;

  /// No description provided for @openingFewerLeft.
  ///
  /// In en, this message translates to:
  /// **'One fewer left'**
  String get openingFewerLeft;

  /// No description provided for @openingMoreLeft.
  ///
  /// In en, this message translates to:
  /// **'One more left'**
  String get openingMoreLeft;

  /// No description provided for @openingWeighWithCap.
  ///
  /// In en, this message translates to:
  /// **'Weigh the open bottle with its cap.'**
  String get openingWeighWithCap;

  /// No description provided for @bottlePercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of a full one · {grams} g of content'**
  String bottlePercent(int percent, String grams);

  /// No description provided for @bottleTooHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavier than a full one ({grams} g). Check the number.'**
  String bottleTooHeavy(String grams);

  /// No description provided for @bottleTooLight.
  ///
  /// In en, this message translates to:
  /// **'Lighter than an empty one ({grams} g). Check the number.'**
  String bottleTooLight(String grams);

  /// No description provided for @bottleTooManyPortions.
  ///
  /// In en, this message translates to:
  /// **'That is more than a full one. Check the number.'**
  String get bottleTooManyPortions;

  /// No description provided for @bottlePortionsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} {portion} left'**
  String bottlePortionsLeft(int count, String portion);

  /// No description provided for @bottlePortionLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'{portion} left'**
  String bottlePortionLeftLabel(String portion);

  /// No description provided for @fillOrRemove.
  ///
  /// In en, this message translates to:
  /// **'Fill this in, or remove the row.'**
  String get fillOrRemove;

  /// No description provided for @openingNoFullWeight.
  ///
  /// In en, this message translates to:
  /// **'To count open ones on a scale, add what a full one weighs on the product.'**
  String get openingNoFullWeight;

  /// No description provided for @addOpenUnit.
  ///
  /// In en, this message translates to:
  /// **'Add an open {unit}'**
  String addOpenUnit(String unit);

  /// No description provided for @addAnotherOpenUnit.
  ///
  /// In en, this message translates to:
  /// **'Add another open {unit}'**
  String addAnotherOpenUnit(String unit);

  /// No description provided for @openingCounted.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get openingCounted;

  /// No description provided for @openingCountedSummary.
  ///
  /// In en, this message translates to:
  /// **'{total} {unit} · {sealed} sealed + {open} open'**
  String openingCountedSummary(
    String total,
    String unit,
    String sealed,
    String open,
  );

  /// No description provided for @openingPortionsInAll.
  ///
  /// In en, this message translates to:
  /// **'{count} {portion} in all'**
  String openingPortionsInAll(int count, String portion);

  /// No description provided for @openingQuantity.
  ///
  /// In en, this message translates to:
  /// **'Opening quantity ({unit})'**
  String openingQuantity(String unit);

  /// No description provided for @openingEnterQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter quantity'**
  String get openingEnterQuantity;

  /// No description provided for @openingQuantityRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the opening quantity.'**
  String get openingQuantityRequired;

  /// No description provided for @openingEveryVariant.
  ///
  /// In en, this message translates to:
  /// **'Enter the opening quantity of every variant.'**
  String get openingEveryVariant;

  /// No description provided for @openingVariantsWithout.
  ///
  /// In en, this message translates to:
  /// **'Variants without opening stock'**
  String get openingVariantsWithout;

  /// No description provided for @openingVariantsHint.
  ///
  /// In en, this message translates to:
  /// **'Each one has its own quantity and cost.'**
  String get openingVariantsHint;

  /// No description provided for @openingCostInfo.
  ///
  /// In en, this message translates to:
  /// **'Cost information'**
  String get openingCostInfo;

  /// No description provided for @openingCostHintBottle.
  ///
  /// In en, this message translates to:
  /// **'What you paid for a recent purchase of this bottle.'**
  String get openingCostHintBottle;

  /// No description provided for @openingCostHint.
  ///
  /// In en, this message translates to:
  /// **'What you paid for a recent purchase.'**
  String get openingCostHint;

  /// No description provided for @openingCostForQuantity.
  ///
  /// In en, this message translates to:
  /// **'Cost for purchase quantity'**
  String get openingCostForQuantity;

  /// No description provided for @openingCostForQuantityA11y.
  ///
  /// In en, this message translates to:
  /// **'Cost for purchase quantity in RWF'**
  String get openingCostForQuantityA11y;

  /// No description provided for @openingPurchaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Purchase quantity'**
  String get openingPurchaseQuantity;

  /// No description provided for @openingCostHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter what you paid and for how many to work out the unit cost.'**
  String get openingCostHelp;

  /// No description provided for @openingUnitCost.
  ///
  /// In en, this message translates to:
  /// **'Unit cost: {money} per unit'**
  String openingUnitCost(String money);

  /// No description provided for @openingDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Opening stock set successfully'**
  String get openingDoneTitle;

  /// No description provided for @openingAlreadyTitle.
  ///
  /// In en, this message translates to:
  /// **'This product already has opening stock'**
  String get openingAlreadyTitle;

  /// No description provided for @openingAlreadyBody.
  ///
  /// In en, this message translates to:
  /// **'Opening stock is set once. Later changes come from purchases and stock adjustments.'**
  String get openingAlreadyBody;

  /// No description provided for @openingBackToProducts.
  ///
  /// In en, this message translates to:
  /// **'Back to products'**
  String get openingBackToProducts;

  /// No description provided for @openingSetToast.
  ///
  /// In en, this message translates to:
  /// **'Opening stock set for {name}.'**
  String openingSetToast(String name);

  /// No description provided for @openingOnlyStockItems.
  ///
  /// In en, this message translates to:
  /// **'Opening stock is only for stock items.'**
  String get openingOnlyStockItems;

  /// No description provided for @openingLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading opening stock'**
  String get openingLoadingA11y;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Products are added by category. Each product takes the type of its category.'**
  String get categoriesSubtitle;

  /// No description provided for @categoriesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search categories'**
  String get categoriesSearch;

  /// No description provided for @categoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categoryAdd;

  /// No description provided for @categoryUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update category'**
  String get categoryUpdate;

  /// No description provided for @categoryRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, {label}, {title}'**
  String categoryRowA11y(String name, String label, String title);

  /// No description provided for @categoryTypeStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get categoryTypeStandard;

  /// No description provided for @categoryTypeService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get categoryTypeService;

  /// No description provided for @categoryTypeOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Other Income'**
  String get categoryTypeOtherIncome;

  /// No description provided for @categoryTitleNotASale.
  ///
  /// In en, this message translates to:
  /// **'Not a sale'**
  String get categoryTitleNotASale;

  /// No description provided for @categoryHintStandard.
  ///
  /// In en, this message translates to:
  /// **'Counted in stock. Bottles, cans, packs.'**
  String get categoryHintStandard;

  /// No description provided for @categoryHintService.
  ///
  /// In en, this message translates to:
  /// **'Prepared when ordered, no stock count. Food, coffee.'**
  String get categoryHintService;

  /// No description provided for @categoryHintOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Money received that is not a sale. Holds no product.'**
  String get categoryHintOtherIncome;

  /// No description provided for @categoryTypeLine.
  ///
  /// In en, this message translates to:
  /// **'{label} · {title}'**
  String categoryTypeLine(String label, String title);

  /// No description provided for @categoriesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get categoriesEmptyTitle;

  /// No description provided for @categoriesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Every product goes in a category. Create your first category to start adding products.'**
  String get categoriesEmptyBody;

  /// No description provided for @categoriesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No categories match “{query}”'**
  String categoriesNoMatch(String query);

  /// No description provided for @categoriesOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Categories need a connection. Nothing is kept on this phone.'**
  String get categoriesOfflineBody;

  /// No description provided for @categoriesErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load categories'**
  String get categoriesErrorTitle;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get categoryName;

  /// No description provided for @categoryNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bar, Kitchen, Cafe'**
  String get categoryNamePlaceholder;

  /// No description provided for @categoryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the category a name.'**
  String get categoryNameRequired;

  /// No description provided for @categoryNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Another category already has this name.'**
  String get categoryNameTaken;

  /// No description provided for @categoryType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get categoryType;

  /// No description provided for @categoryTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the type of this category’s products.'**
  String get categoryTypeHint;

  /// No description provided for @categoryOtherIncomeLocked.
  ///
  /// In en, this message translates to:
  /// **'An other income category can’t become a product category.'**
  String get categoryOtherIncomeLocked;

  /// No description provided for @categoryProductLocked.
  ///
  /// In en, this message translates to:
  /// **'A product category can’t become an other income category. Switching between Standard and Service works only while it holds no products of the other type.'**
  String get categoryProductLocked;

  /// No description provided for @categoryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get categoryDelete;

  /// No description provided for @categoryAddedToast.
  ///
  /// In en, this message translates to:
  /// **'Added {name}.'**
  String categoryAddedToast(String name);

  /// No description provided for @categoryUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Category updated.'**
  String get categoryUpdatedToast;

  /// No description provided for @categoryDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Products can’t be added to it any more. Enter your passcode to delete.'**
  String get categoryDeleteBody;

  /// No description provided for @categoryCantDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Can’t delete {name}'**
  String categoryCantDeleteTitle(String name);

  /// No description provided for @categoryCantDeleteA11y.
  ///
  /// In en, this message translates to:
  /// **'Can’t delete this category'**
  String get categoryCantDeleteA11y;

  /// No description provided for @categoryCantDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'‘{name}’ still holds {count, plural, =1{1 product} other{{count} products}}. Move them to another category or delete them first. Nothing was deleted.'**
  String categoryCantDeleteBody(String name, int count);

  /// No description provided for @categorySeeProducts.
  ///
  /// In en, this message translates to:
  /// **'See products'**
  String get categorySeeProducts;

  /// No description provided for @portionSizesTitle.
  ///
  /// In en, this message translates to:
  /// **'Portion sizes'**
  String get portionSizesTitle;

  /// No description provided for @portionSizesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set these once for your bar. Every bottle you add uses them.'**
  String get portionSizesSubtitle;

  /// No description provided for @portionYourPortions.
  ///
  /// In en, this message translates to:
  /// **'Your portions'**
  String get portionYourPortions;

  /// No description provided for @portionYourPortionsHint.
  ///
  /// In en, this message translates to:
  /// **'Say how each portion is measured. You never need to count how many fit in a bottle.'**
  String get portionYourPortionsHint;

  /// No description provided for @portionNew.
  ///
  /// In en, this message translates to:
  /// **'New portion'**
  String get portionNew;

  /// No description provided for @portionNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get portionNotSaved;

  /// No description provided for @portionUsedBy.
  ///
  /// In en, this message translates to:
  /// **'Used by {count, plural, =1{1 product} other{{count} products}}'**
  String portionUsedBy(int count);

  /// No description provided for @portionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add portion size'**
  String get portionAdd;

  /// No description provided for @portionFullBottleHint.
  ///
  /// In en, this message translates to:
  /// **'The whole bottle. Always 1 per bottle, and always added.'**
  String get portionFullBottleHint;

  /// No description provided for @portionFixedNoSize.
  ///
  /// In en, this message translates to:
  /// **'Fixed amount · add a size'**
  String get portionFixedNoSize;

  /// No description provided for @portionHalf.
  ///
  /// In en, this message translates to:
  /// **'Half of the bottle'**
  String get portionHalf;

  /// No description provided for @portionThird.
  ///
  /// In en, this message translates to:
  /// **'A third of the bottle'**
  String get portionThird;

  /// No description provided for @portionQuarter.
  ///
  /// In en, this message translates to:
  /// **'A quarter of the bottle'**
  String get portionQuarter;

  /// No description provided for @portionShare.
  ///
  /// In en, this message translates to:
  /// **'A share of the bottle'**
  String get portionShare;

  /// No description provided for @portionAddedToNew.
  ///
  /// In en, this message translates to:
  /// **'added to new bottles'**
  String get portionAddedToNew;

  /// No description provided for @portionGivesTitle.
  ///
  /// In en, this message translates to:
  /// **'What this gives you'**
  String get portionGivesTitle;

  /// No description provided for @portionGivesHint.
  ///
  /// In en, this message translates to:
  /// **'Worked out from the sizes above. Pick a bottle to see it.'**
  String get portionGivesHint;

  /// No description provided for @portionOnePerBottle.
  ///
  /// In en, this message translates to:
  /// **'1 per bottle'**
  String get portionOnePerBottle;

  /// No description provided for @portionMlEach.
  ///
  /// In en, this message translates to:
  /// **'{ml} ml each'**
  String portionMlEach(String ml);

  /// No description provided for @portionAddSize.
  ///
  /// In en, this message translates to:
  /// **'Add a size'**
  String get portionAddSize;

  /// No description provided for @portionSetMlAbove.
  ///
  /// In en, this message translates to:
  /// **'Set its ml above'**
  String get portionSetMlAbove;

  /// No description provided for @portionUsedConfirm.
  ///
  /// In en, this message translates to:
  /// **'This changes {count, plural, =1{1 product} other{{count} products}} that use {names}. Press Save changes again to confirm.'**
  String portionUsedConfirm(int count, String names);

  /// No description provided for @portionCheckHighlighted.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted portions before saving.'**
  String get portionCheckHighlighted;

  /// No description provided for @portionSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Portion sizes saved. New bottles will use them.'**
  String get portionSavedToast;

  /// No description provided for @portionName.
  ///
  /// In en, this message translates to:
  /// **'Portion name'**
  String get portionName;

  /// No description provided for @portionNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Glass'**
  String get portionNamePlaceholder;

  /// No description provided for @portionNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Portion name is required.'**
  String get portionNameRequired;

  /// No description provided for @portionNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Another portion already has this name.'**
  String get portionNameTaken;

  /// No description provided for @portionHowMeasured.
  ///
  /// In en, this message translates to:
  /// **'How it is measured'**
  String get portionHowMeasured;

  /// No description provided for @portionFixedAmount.
  ///
  /// In en, this message translates to:
  /// **'A fixed amount, the same for every bottle'**
  String get portionFixedAmount;

  /// No description provided for @portionSizeMl.
  ///
  /// In en, this message translates to:
  /// **'Size (ml)'**
  String get portionSizeMl;

  /// No description provided for @portionSizePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. 30'**
  String get portionSizePlaceholder;

  /// No description provided for @portionNotSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure?'**
  String get portionNotSure;

  /// No description provided for @portionSizeAboveZero.
  ///
  /// In en, this message translates to:
  /// **'Portion size must be greater than 0.'**
  String get portionSizeAboveZero;

  /// No description provided for @portionSizeNeeded.
  ///
  /// In en, this message translates to:
  /// **'Products use this portion, so it needs a size.'**
  String get portionSizeNeeded;

  /// No description provided for @portionShareOfBottle.
  ///
  /// In en, this message translates to:
  /// **'Share of the bottle'**
  String get portionShareOfBottle;

  /// No description provided for @portionShareHalf.
  ///
  /// In en, this message translates to:
  /// **'Half'**
  String get portionShareHalf;

  /// No description provided for @portionShareThird.
  ///
  /// In en, this message translates to:
  /// **'Third'**
  String get portionShareThird;

  /// No description provided for @portionShareQuarter.
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get portionShareQuarter;

  /// No description provided for @portionShareRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose how it divides the bottle.'**
  String get portionShareRequired;

  /// No description provided for @portionAddToNew.
  ///
  /// In en, this message translates to:
  /// **'Add to every new bottle'**
  String get portionAddToNew;

  /// No description provided for @portionAddToNewHint.
  ///
  /// In en, this message translates to:
  /// **'New bottles start with this portion.'**
  String get portionAddToNewHint;

  /// No description provided for @portionUsedByHint.
  ///
  /// In en, this message translates to:
  /// **'Used by {count, plural, =1{1 product} other{{count} products}}. Changes apply to them when you save.'**
  String portionUsedByHint(int count);

  /// No description provided for @portionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove portion'**
  String get portionRemove;

  /// No description provided for @portionWillBeRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed when you save.'**
  String portionWillBeRemoved(String name);

  /// No description provided for @portionWillBeRemovedUsed.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed when you save. Products that use it keep their portion.'**
  String portionWillBeRemovedUsed(String name);

  /// No description provided for @portionSizesOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Portion sizes need a connection. Nothing is kept on this phone.'**
  String get portionSizesOfflineBody;

  /// No description provided for @portionSizesErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load portion sizes'**
  String get portionSizesErrorTitle;

  /// No description provided for @helperTitle.
  ///
  /// In en, this message translates to:
  /// **'Find the size of your {name}'**
  String helperTitle(String name);

  /// No description provided for @helperPortionWord.
  ///
  /// In en, this message translates to:
  /// **'portion'**
  String get helperPortionWord;

  /// No description provided for @helperHowTo.
  ///
  /// In en, this message translates to:
  /// **'How to find it'**
  String get helperHowTo;

  /// No description provided for @helperWeigh.
  ///
  /// In en, this message translates to:
  /// **'Weigh it with water'**
  String get helperWeigh;

  /// No description provided for @helperCount.
  ///
  /// In en, this message translates to:
  /// **'Count from one bottle'**
  String get helperCount;

  /// No description provided for @helperStep1.
  ///
  /// In en, this message translates to:
  /// **'Put an empty glass on the scale and set the scale to zero.'**
  String get helperStep1;

  /// No description provided for @helperStep2.
  ///
  /// In en, this message translates to:
  /// **'Pour one {portion} of water, as you would serve it.'**
  String helperStep2(String portion);

  /// No description provided for @helperStep3.
  ///
  /// In en, this message translates to:
  /// **'Type the number the scale shows.'**
  String get helperStep3;

  /// No description provided for @helperScale.
  ///
  /// In en, this message translates to:
  /// **'What the scale shows (g)'**
  String get helperScale;

  /// No description provided for @helperScalePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. 25'**
  String get helperScalePlaceholder;

  /// No description provided for @helperBottle.
  ///
  /// In en, this message translates to:
  /// **'Bottle you counted from'**
  String get helperBottle;

  /// No description provided for @helperHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many you get from one full bottle'**
  String get helperHowMany;

  /// No description provided for @helperResult.
  ///
  /// In en, this message translates to:
  /// **'It is {size} ml'**
  String helperResult(String size);

  /// No description provided for @helperWaterNote.
  ///
  /// In en, this message translates to:
  /// **'Water weighs 1 g for every ml, so {grams} g on the scale is {grams} ml.'**
  String helperWaterNote(String grams);

  /// No description provided for @helperShareNote.
  ///
  /// In en, this message translates to:
  /// **'{bottle} ml shared between {count} is {size} ml each.'**
  String helperShareNote(String bottle, int count, String size);

  /// No description provided for @helperOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Most portions are between 15 and 100 ml. Check the number.'**
  String get helperOutOfRange;

  /// No description provided for @helperUse.
  ///
  /// In en, this message translates to:
  /// **'Use {size} ml'**
  String helperUse(String size);

  /// No description provided for @helperUseThis.
  ///
  /// In en, this message translates to:
  /// **'Use this size'**
  String get helperUseThis;

  /// No description provided for @purchasesTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchasesTitle;

  /// No description provided for @purchasesTabPurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchasesTabPurchases;

  /// No description provided for @purchasesTabPending.
  ///
  /// In en, this message translates to:
  /// **'Pending from app'**
  String get purchasesTabPending;

  /// No description provided for @purchasesPendingCountA11y.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pending} other{{count} pending}}'**
  String purchasesPendingCountA11y(int count);

  /// No description provided for @purchasesExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export purchases'**
  String get purchasesExportTitle;

  /// No description provided for @purchasesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search purchases'**
  String get purchasesSearch;

  /// No description provided for @purchasesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 purchase} other{{count} purchases}}'**
  String purchasesCount(int count);

  /// No description provided for @purchasesExportFiltered.
  ///
  /// In en, this message translates to:
  /// **'filtered'**
  String get purchasesExportFiltered;

  /// No description provided for @purchasesExportFile.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchasesExportFile;

  /// No description provided for @exportColSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get exportColSupplier;

  /// No description provided for @exportColItemsPurchased.
  ///
  /// In en, this message translates to:
  /// **'Items purchased'**
  String get exportColItemsPurchased;

  /// No description provided for @exportReturnedTag.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get exportReturnedTag;

  /// No description provided for @exportPartiallyReturnedTag.
  ///
  /// In en, this message translates to:
  /// **'Partially Returned'**
  String get exportPartiallyReturnedTag;

  /// No description provided for @purchasesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No purchases here'**
  String get purchasesEmptyTitle;

  /// No description provided for @purchasesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing was bought in this period with these filters.'**
  String get purchasesEmptyBody;

  /// No description provided for @purchasesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No purchases match “{query}”'**
  String purchasesNoMatch(String query);

  /// No description provided for @purchasesOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Purchases need a connection. Nothing is kept on this phone.'**
  String get purchasesOfflineBody;

  /// No description provided for @purchasesErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load purchases'**
  String get purchasesErrorTitle;

  /// No description provided for @purchasesLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading purchases'**
  String get purchasesLoadingA11y;

  /// No description provided for @purchasesFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter purchases'**
  String get purchasesFilterTitle;

  /// No description provided for @purchasesFilterSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get purchasesFilterSupplier;

  /// No description provided for @purchasesFilterShow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 purchase} other{Show {count} purchases}}'**
  String purchasesFilterShow(int count);

  /// No description provided for @purchasesFilterShowNoCount.
  ///
  /// In en, this message translates to:
  /// **'Show purchases'**
  String get purchasesFilterShowNoCount;

  /// No description provided for @purchasesFilterNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No purchases match'**
  String get purchasesFilterNoMatch;

  /// No description provided for @pendingPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Received {period}'**
  String pendingPeriodLabel(String period);

  /// No description provided for @pendingPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'Received · Any day'**
  String get pendingPeriodAll;

  /// No description provided for @pendingPeriodSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Received between'**
  String get pendingPeriodSheetTitle;

  /// No description provided for @pendingPeriodA11y.
  ///
  /// In en, this message translates to:
  /// **'Received between, {period}. Change'**
  String pendingPeriodA11y(String period);

  /// No description provided for @pendingSearch.
  ///
  /// In en, this message translates to:
  /// **'Search pending'**
  String get pendingSearch;

  /// No description provided for @pendingRowMeta.
  ///
  /// In en, this message translates to:
  /// **'{when} · recorded by {name}'**
  String pendingRowMeta(String when, String name);

  /// No description provided for @pendingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No pending purchases'**
  String get pendingEmptyTitle;

  /// No description provided for @pendingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Purchases recorded in the bar app appear here.'**
  String get pendingEmptyBody;

  /// No description provided for @pendingPeriodEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing received in this period'**
  String get pendingPeriodEmptyTitle;

  /// No description provided for @pendingShowAnyDay.
  ///
  /// In en, this message translates to:
  /// **'Show any day'**
  String get pendingShowAnyDay;

  /// No description provided for @pendingNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No pending purchases match “{query}”'**
  String pendingNoMatch(String query);

  /// No description provided for @draftSheetNote.
  ///
  /// In en, this message translates to:
  /// **'Stock was added when it was recorded in the bar app. Complete it to add the supplier and how it was paid.'**
  String get draftSheetNote;

  /// No description provided for @draftComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete purchase'**
  String get draftComplete;

  /// No description provided for @draftDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get draftDiscard;

  /// No description provided for @quantityTimesPrice.
  ///
  /// In en, this message translates to:
  /// **'{quantity} × {price}'**
  String quantityTimesPrice(String quantity, String price);

  /// No description provided for @draftDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard {reference}?'**
  String draftDiscardTitle(String reference);

  /// No description provided for @draftDiscardedToast.
  ///
  /// In en, this message translates to:
  /// **'Purchase discarded and stock reversed.'**
  String get draftDiscardedToast;

  /// No description provided for @draftRefusedTitle.
  ///
  /// In en, this message translates to:
  /// **'Can’t discard {reference}'**
  String draftRefusedTitle(String reference);

  /// No description provided for @draftRefusedA11y.
  ///
  /// In en, this message translates to:
  /// **'Can’t discard this delivery'**
  String get draftRefusedA11y;

  /// No description provided for @draftRefusedBody.
  ///
  /// In en, this message translates to:
  /// **'{message} Complete it instead. Nothing was changed.'**
  String draftRefusedBody(String message);

  /// No description provided for @draftGoneToast.
  ///
  /// In en, this message translates to:
  /// **'This pending purchase was already completed or removed.'**
  String get draftGoneToast;

  /// No description provided for @purchaseBackToPurchases.
  ///
  /// In en, this message translates to:
  /// **'Back to Purchases'**
  String get purchaseBackToPurchases;

  /// No description provided for @purchaseDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get purchaseDetails;

  /// No description provided for @purchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get purchaseDate;

  /// No description provided for @purchaseSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get purchaseSupplier;

  /// No description provided for @purchasePaidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get purchasePaidFrom;

  /// No description provided for @purchaseAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get purchaseAmount;

  /// No description provided for @purchaseDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get purchaseDescription;

  /// No description provided for @purchaseItems.
  ///
  /// In en, this message translates to:
  /// **'Items ({count})'**
  String purchaseItems(int count);

  /// No description provided for @purchaseItemsReturned.
  ///
  /// In en, this message translates to:
  /// **'Items ({count}) · {returned} returned'**
  String purchaseItemsReturned(int count, int returned);

  /// No description provided for @purchaseAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get purchaseAttachments;

  /// No description provided for @attachmentView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get attachmentView;

  /// No description provided for @attachmentsNone.
  ///
  /// In en, this message translates to:
  /// **'No attachments.'**
  String get attachmentsNone;

  /// No description provided for @purchasePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get purchasePreview;

  /// No description provided for @purchaseReturnToSupplier.
  ///
  /// In en, this message translates to:
  /// **'Return to supplier'**
  String get purchaseReturnToSupplier;

  /// No description provided for @purchaseDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete purchase'**
  String get purchaseDelete;

  /// No description provided for @purchaseDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Purchase deleted. Its stock came back out.'**
  String get purchaseDeletedToast;

  /// No description provided for @purchaseNotFound.
  ///
  /// In en, this message translates to:
  /// **'This purchase is no longer available.'**
  String get purchaseNotFound;

  /// No description provided for @purchaseLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading purchase'**
  String get purchaseLoadingA11y;

  /// No description provided for @purchaseRefreshStaleBody.
  ///
  /// In en, this message translates to:
  /// **'This purchase may be out of date.'**
  String get purchaseRefreshStaleBody;

  /// No description provided for @purchaseDocumentTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase document'**
  String get purchaseDocumentTitle;

  /// No description provided for @purchaseDocumentA11y.
  ///
  /// In en, this message translates to:
  /// **'Purchase {no} from {supplier}, {total}'**
  String purchaseDocumentA11y(String no, String supplier, String total);

  /// No description provided for @purchaseDocumentNone.
  ///
  /// In en, this message translates to:
  /// **'This purchase has no document yet.'**
  String get purchaseDocumentNone;

  /// No description provided for @documentLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the document.'**
  String get documentLoadFailed;

  /// No description provided for @documentLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading the document'**
  String get documentLoadingA11y;

  /// No description provided for @attachmentOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open this file.'**
  String get attachmentOpenFailed;

  /// No description provided for @purchaseFormCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete purchase'**
  String get purchaseFormCompleteTitle;

  /// No description provided for @purchaseFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit purchase'**
  String get purchaseFormEditTitle;

  /// No description provided for @draftNotice.
  ///
  /// In en, this message translates to:
  /// **'Completing purchase {reference}, recorded in the bar app by {name}. Stock was already added; only changes you make here will adjust stock.'**
  String draftNotice(String reference, String name);

  /// No description provided for @draftNoticePlain.
  ///
  /// In en, this message translates to:
  /// **'Completing purchase {reference}, recorded in the bar app. Stock was already added; only changes you make here will adjust stock.'**
  String draftNoticePlain(String reference);

  /// No description provided for @voucherDate.
  ///
  /// In en, this message translates to:
  /// **'Voucher date'**
  String get voucherDate;

  /// No description provided for @supplierField.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierField;

  /// No description provided for @selectSupplier.
  ///
  /// In en, this message translates to:
  /// **'Select supplier'**
  String get selectSupplier;

  /// No description provided for @paidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get paidFrom;

  /// No description provided for @selectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select account'**
  String get selectAccount;

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance {money}'**
  String currentBalance(String money);

  /// No description provided for @purchaseItemsSection.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get purchaseItemsSection;

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// No description provided for @overallAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Overall amount paid'**
  String get overallAmountPaid;

  /// No description provided for @quantityUnit.
  ///
  /// In en, this message translates to:
  /// **'Quantity ({unit})'**
  String quantityUnit(String unit);

  /// No description provided for @totalAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Total amount paid'**
  String get totalAmountPaid;

  /// No description provided for @totalPaidForA11y.
  ///
  /// In en, this message translates to:
  /// **'Total amount paid for {name}'**
  String totalPaidForA11y(String name);

  /// No description provided for @currentUnitCost.
  ///
  /// In en, this message translates to:
  /// **'Current unit cost {money}'**
  String currentUnitCost(String money);

  /// No description provided for @countedInFullBottles.
  ///
  /// In en, this message translates to:
  /// **'Counted in full bottles'**
  String get countedInFullBottles;

  /// No description provided for @unitCostSame.
  ///
  /// In en, this message translates to:
  /// **'Unit cost {money}, same as now'**
  String unitCostSame(String money);

  /// No description provided for @unitCostNew.
  ///
  /// In en, this message translates to:
  /// **'New unit cost {money} · was {was}'**
  String unitCostNew(String money, String was);

  /// No description provided for @updateUnitCost.
  ///
  /// In en, this message translates to:
  /// **'Update unit cost'**
  String get updateUnitCost;

  /// No description provided for @updateUnitCostA11y.
  ///
  /// In en, this message translates to:
  /// **'Update unit cost of {name}'**
  String updateUnitCostA11y(String name);

  /// No description provided for @narrationOptional.
  ///
  /// In en, this message translates to:
  /// **'Narration · optional'**
  String get narrationOptional;

  /// No description provided for @narration.
  ///
  /// In en, this message translates to:
  /// **'Narration'**
  String get narration;

  /// No description provided for @narrationPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter narration'**
  String get narrationPlaceholder;

  /// No description provided for @attachmentsOptional.
  ///
  /// In en, this message translates to:
  /// **'Attachments · optional'**
  String get attachmentsOptional;

  /// No description provided for @attachmentsHint.
  ///
  /// In en, this message translates to:
  /// **'Invoices or delivery notes. Up to 2 MB each.'**
  String get attachmentsHint;

  /// No description provided for @attachCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get attachCamera;

  /// No description provided for @attachPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get attachPhotos;

  /// No description provided for @attachFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get attachFiles;

  /// No description provided for @attachUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t upload this file.'**
  String get attachUploadFailed;

  /// No description provided for @attachUploadFailedNotice.
  ///
  /// In en, this message translates to:
  /// **'A file couldn’t be uploaded. Nothing was saved.'**
  String get attachUploadFailedNotice;

  /// No description provided for @purchaseCtaAdd.
  ///
  /// In en, this message translates to:
  /// **'Add purchase · {amount}'**
  String purchaseCtaAdd(String amount);

  /// No description provided for @purchaseCtaAddPlain.
  ///
  /// In en, this message translates to:
  /// **'Add purchase'**
  String get purchaseCtaAddPlain;

  /// No description provided for @purchaseCtaComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete purchase · {amount}'**
  String purchaseCtaComplete(String amount);

  /// No description provided for @purchaseCtaUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update purchase · {amount}'**
  String purchaseCtaUpdate(String amount);

  /// No description provided for @purchaseCtaUpdatePlain.
  ///
  /// In en, this message translates to:
  /// **'Update purchase'**
  String get purchaseCtaUpdatePlain;

  /// No description provided for @purchaseCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Purchase created successfully.'**
  String get purchaseCreatedToast;

  /// No description provided for @purchaseCompletedToast.
  ///
  /// In en, this message translates to:
  /// **'Purchase completed successfully.'**
  String get purchaseCompletedToast;

  /// No description provided for @purchaseUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Purchase updated successfully.'**
  String get purchaseUpdatedToast;

  /// No description provided for @supplierRequired.
  ///
  /// In en, this message translates to:
  /// **'Supplier is required.'**
  String get supplierRequired;

  /// No description provided for @accountRequired.
  ///
  /// In en, this message translates to:
  /// **'Account is required.'**
  String get accountRequired;

  /// No description provided for @amountPaidRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount paid.'**
  String get amountPaidRequired;

  /// No description provided for @draftNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase not found'**
  String get draftNotFoundTitle;

  /// No description provided for @draftAlreadyCompleted.
  ///
  /// In en, this message translates to:
  /// **'This purchase was already completed as {voucherNo}'**
  String draftAlreadyCompleted(String voucherNo);

  /// No description provided for @viewPurchase.
  ///
  /// In en, this message translates to:
  /// **'View purchase'**
  String get viewPurchase;

  /// No description provided for @backToPendingPurchases.
  ///
  /// In en, this message translates to:
  /// **'Back to pending purchases'**
  String get backToPendingPurchases;

  /// No description provided for @purchaseFormLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading the purchase'**
  String get purchaseFormLoadingA11y;

  /// No description provided for @searchSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Search suppliers'**
  String get searchSuppliers;

  /// No description provided for @newSupplier.
  ///
  /// In en, this message translates to:
  /// **'New supplier'**
  String get newSupplier;

  /// No description provided for @searchAccounts.
  ///
  /// In en, this message translates to:
  /// **'Search accounts'**
  String get searchAccounts;

  /// No description provided for @newAccount.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get newAccount;

  /// No description provided for @accountRowSub.
  ///
  /// In en, this message translates to:
  /// **'{group} · balance {money}'**
  String accountRowSub(String group, String money);

  /// No description provided for @productRowUnitCost.
  ///
  /// In en, this message translates to:
  /// **'{category} · unit cost {money}'**
  String productRowUnitCost(String category, String money);

  /// No description provided for @productRowVariants.
  ///
  /// In en, this message translates to:
  /// **'{category} · {count, plural, =1{1 variant} other{{count} variants}}'**
  String productRowVariants(String category, int count);

  /// No description provided for @productRowInStock.
  ///
  /// In en, this message translates to:
  /// **'{category} · In stock {stock}'**
  String productRowInStock(String category, String stock);

  /// No description provided for @variantsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 variant} other{{count} variants}}'**
  String variantsCount(int count);

  /// No description provided for @searchVariants.
  ///
  /// In en, this message translates to:
  /// **'Search variants'**
  String get searchVariants;

  /// No description provided for @variantRowSub.
  ///
  /// In en, this message translates to:
  /// **'Unit cost {money} · has opening stock'**
  String variantRowSub(String money);

  /// No description provided for @variantLineName.
  ///
  /// In en, this message translates to:
  /// **'{product} · {variant}'**
  String variantLineName(String product, String variant);

  /// No description provided for @inStockValue.
  ///
  /// In en, this message translates to:
  /// **'In stock {stock}'**
  String inStockValue(String stock);

  /// No description provided for @pickerAllAdded.
  ///
  /// In en, this message translates to:
  /// **'Every product is already in this list.'**
  String get pickerAllAdded;

  /// No description provided for @pickerNoStock.
  ///
  /// In en, this message translates to:
  /// **'No product has stock to take off.'**
  String get pickerNoStock;

  /// No description provided for @pickerNoStockedProducts.
  ///
  /// In en, this message translates to:
  /// **'No products with stock'**
  String get pickerNoStockedProducts;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode'**
  String get scannerTitle;

  /// No description provided for @scannerHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the barcode.'**
  String get scannerHint;

  /// No description provided for @scannerTorchOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on the torch'**
  String get scannerTorchOn;

  /// No description provided for @scannerTorchOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off the torch'**
  String get scannerTorchOff;

  /// No description provided for @scannerCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access in Settings to scan barcodes.'**
  String get scannerCameraDenied;

  /// No description provided for @scanAlreadyOnPurchase.
  ///
  /// In en, this message translates to:
  /// **'{name} is already on this purchase.'**
  String scanAlreadyOnPurchase(String name);

  /// No description provided for @scanNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No product with code “{code}”.'**
  String scanNoMatch(String code);

  /// No description provided for @suppliersTitle.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get suppliersTitle;

  /// No description provided for @suppliersSearch.
  ///
  /// In en, this message translates to:
  /// **'Search name, phone, TIN or email'**
  String get suppliersSearch;

  /// No description provided for @supplierRowTin.
  ///
  /// In en, this message translates to:
  /// **'{phone} · TIN {tin}'**
  String supplierRowTin(String phone, String tin);

  /// No description provided for @suppliersNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No suppliers match “{query}”'**
  String suppliersNoMatch(String query);

  /// No description provided for @suppliersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No suppliers yet'**
  String get suppliersEmptyTitle;

  /// No description provided for @suppliersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add the suppliers you buy from.'**
  String get suppliersEmptyBody;

  /// No description provided for @suppliersOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Suppliers need a connection. Nothing is kept on this phone.'**
  String get suppliersOfflineBody;

  /// No description provided for @suppliersErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load suppliers'**
  String get suppliersErrorTitle;

  /// No description provided for @suppliersLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading suppliers'**
  String get suppliersLoadingA11y;

  /// No description provided for @supplierPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get supplierPhone;

  /// No description provided for @supplierTin.
  ///
  /// In en, this message translates to:
  /// **'TIN number'**
  String get supplierTin;

  /// No description provided for @supplierEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get supplierEmail;

  /// No description provided for @supplierAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get supplierAddress;

  /// No description provided for @supplierEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit supplier'**
  String get supplierEdit;

  /// No description provided for @supplierDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete supplier'**
  String get supplierDelete;

  /// No description provided for @supplierFormAdd.
  ///
  /// In en, this message translates to:
  /// **'Add supplier'**
  String get supplierFormAdd;

  /// No description provided for @supplierFormUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update supplier'**
  String get supplierFormUpdate;

  /// No description provided for @supplierName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get supplierName;

  /// No description provided for @supplierNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter supplier name'**
  String get supplierNamePlaceholder;

  /// No description provided for @supplierPhonePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. 0788 123 456'**
  String get supplierPhonePlaceholder;

  /// No description provided for @supplierTinOptional.
  ///
  /// In en, this message translates to:
  /// **'TIN number · optional'**
  String get supplierTinOptional;

  /// No description provided for @supplierTinPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter TIN number'**
  String get supplierTinPlaceholder;

  /// No description provided for @supplierEmailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email · optional'**
  String get supplierEmailOptional;

  /// No description provided for @supplierEmailPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter email address'**
  String get supplierEmailPlaceholder;

  /// No description provided for @supplierAddressOptional.
  ///
  /// In en, this message translates to:
  /// **'Address · optional'**
  String get supplierAddressOptional;

  /// No description provided for @supplierAddressPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter address'**
  String get supplierAddressPlaceholder;

  /// No description provided for @supplierNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get supplierNameRequired;

  /// No description provided for @supplierPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone is required.'**
  String get supplierPhoneRequired;

  /// No description provided for @supplierPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number with digits only, like 0788 123 456.'**
  String get supplierPhoneInvalid;

  /// No description provided for @supplierEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the email, like name@example.com.'**
  String get supplierEmailInvalid;

  /// No description provided for @supplierCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Supplier created successfully.'**
  String get supplierCreatedToast;

  /// No description provided for @supplierUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Supplier updated successfully.'**
  String get supplierUpdatedToast;

  /// No description provided for @supplierDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It can’t be picked on new purchases any more. Enter your passcode to delete.'**
  String get supplierDeleteBody;

  /// No description provided for @activityLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading activity'**
  String get activityLoadingA11y;

  /// No description provided for @activityEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No activity logs found'**
  String get activityEmptyTitle;

  /// No description provided for @activityEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Changes to this record show here.'**
  String get activityEmptyBody;

  /// No description provided for @activityErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load activity logs'**
  String get activityErrorTitle;

  /// No description provided for @activityErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the activity logs.'**
  String get activityErrorBody;

  /// No description provided for @activityOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Activity needs a connection. Nothing is kept on this phone.'**
  String get activityOfflineBody;

  /// No description provided for @activityEnd.
  ///
  /// In en, this message translates to:
  /// **'You’ve reached the end of the activity logs'**
  String get activityEnd;

  /// No description provided for @activityOperationType.
  ///
  /// In en, this message translates to:
  /// **'Operation type'**
  String get activityOperationType;

  /// No description provided for @activityUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get activityUser;

  /// No description provided for @activityRequestTime.
  ///
  /// In en, this message translates to:
  /// **'Request time'**
  String get activityRequestTime;

  /// No description provided for @activityIpAddress.
  ///
  /// In en, this message translates to:
  /// **'IP address'**
  String get activityIpAddress;

  /// No description provided for @activityUserAgent.
  ///
  /// In en, this message translates to:
  /// **'User agent'**
  String get activityUserAgent;

  /// No description provided for @activityStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get activityStatus;

  /// No description provided for @activityPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get activityPrevious;

  /// No description provided for @activityNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get activityNew;

  /// No description provided for @activityCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get activityCreate;

  /// No description provided for @activityUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get activityUpdate;

  /// No description provided for @activityDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get activityDelete;

  /// No description provided for @activitySystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get activitySystem;

  /// No description provided for @activityAllChanges.
  ///
  /// In en, this message translates to:
  /// **'All changes ({count})'**
  String activityAllChanges(int count);

  /// No description provided for @activityViewMore.
  ///
  /// In en, this message translates to:
  /// **'View more'**
  String get activityViewMore;

  /// No description provided for @movTitleCount.
  ///
  /// In en, this message translates to:
  /// **'Stock adjustments'**
  String get movTitleCount;

  /// No description provided for @movTitleDamage.
  ///
  /// In en, this message translates to:
  /// **'Damages'**
  String get movTitleDamage;

  /// No description provided for @movTitleLoss.
  ///
  /// In en, this message translates to:
  /// **'Thefts and losses'**
  String get movTitleLoss;

  /// No description provided for @movTitleSample.
  ///
  /// In en, this message translates to:
  /// **'Samples and gifts'**
  String get movTitleSample;

  /// No description provided for @movNewCount.
  ///
  /// In en, this message translates to:
  /// **'New stock adjustment'**
  String get movNewCount;

  /// No description provided for @movNewDamage.
  ///
  /// In en, this message translates to:
  /// **'Record a damage'**
  String get movNewDamage;

  /// No description provided for @movNewLoss.
  ///
  /// In en, this message translates to:
  /// **'Record a theft or loss'**
  String get movNewLoss;

  /// No description provided for @movNewSample.
  ///
  /// In en, this message translates to:
  /// **'Record a sample or gift'**
  String get movNewSample;

  /// No description provided for @movSearch.
  ///
  /// In en, this message translates to:
  /// **'Search product or reason'**
  String get movSearch;

  /// No description provided for @movFilterByDate.
  ///
  /// In en, this message translates to:
  /// **'Filter by date'**
  String get movFilterByDate;

  /// No description provided for @movEmptyCount.
  ///
  /// In en, this message translates to:
  /// **'{period, select, today{No stock adjustments today} yesterday{No stock adjustments yesterday} other{No stock adjustments in this period}}'**
  String movEmptyCount(String period);

  /// No description provided for @movEmptyDamage.
  ///
  /// In en, this message translates to:
  /// **'{period, select, today{No damages today} yesterday{No damages yesterday} other{No damages in this period}}'**
  String movEmptyDamage(String period);

  /// No description provided for @movEmptyLoss.
  ///
  /// In en, this message translates to:
  /// **'{period, select, today{No thefts and losses today} yesterday{No thefts and losses yesterday} other{No thefts and losses in this period}}'**
  String movEmptyLoss(String period);

  /// No description provided for @movEmptySample.
  ///
  /// In en, this message translates to:
  /// **'{period, select, today{No samples and gifts today} yesterday{No samples and gifts yesterday} other{No samples and gifts in this period}}'**
  String movEmptySample(String period);

  /// No description provided for @movEmptyBodyCanAdd.
  ///
  /// In en, this message translates to:
  /// **'Try another period, or record one with +.'**
  String get movEmptyBodyCanAdd;

  /// No description provided for @movEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try another period.'**
  String get movEmptyBody;

  /// No description provided for @movSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Entries are found by product or reason.'**
  String get movSearchHint;

  /// No description provided for @movOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Stock movements need a connection. Nothing is kept on this phone.'**
  String get movOfflineBody;

  /// No description provided for @movErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load stock movements'**
  String get movErrorTitle;

  /// No description provided for @movLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading stock movements'**
  String get movLoadingA11y;

  /// No description provided for @movDetailDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get movDetailDate;

  /// No description provided for @movDetailProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get movDetailProduct;

  /// No description provided for @movDetailChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get movDetailChange;

  /// No description provided for @movDetailCounted.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get movDetailCounted;

  /// No description provided for @movDetailChangeValue.
  ///
  /// In en, this message translates to:
  /// **'Change value'**
  String get movDetailChangeValue;

  /// No description provided for @movDetailQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get movDetailQuantity;

  /// No description provided for @movDetailQuantityValue.
  ///
  /// In en, this message translates to:
  /// **'Quantity value'**
  String get movDetailQuantityValue;

  /// No description provided for @movDetailReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get movDetailReason;

  /// No description provided for @movCountedFull.
  ///
  /// In en, this message translates to:
  /// **'{count} full'**
  String movCountedFull(int count);

  /// No description provided for @movCountedWeighed.
  ///
  /// In en, this message translates to:
  /// **'{grams} g ({percent}%)'**
  String movCountedWeighed(String grams, int percent);

  /// No description provided for @movCountedPortions.
  ///
  /// In en, this message translates to:
  /// **'{count} {portion} ({percent}%)'**
  String movCountedPortions(int count, String portion, int percent);

  /// No description provided for @movDeleteAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Delete this adjustment'**
  String get movDeleteAdjustment;

  /// No description provided for @movDeleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry'**
  String get movDeleteEntry;

  /// No description provided for @movDeleteAdjustmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this adjustment?'**
  String get movDeleteAdjustmentTitle;

  /// No description provided for @movDeleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get movDeleteEntryTitle;

  /// No description provided for @movDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your passcode to delete it.'**
  String get movDeleteBody;

  /// No description provided for @movSavedCount.
  ///
  /// In en, this message translates to:
  /// **'Stock adjustment recorded successfully.'**
  String get movSavedCount;

  /// No description provided for @movSavedDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage recorded successfully.'**
  String get movSavedDamage;

  /// No description provided for @movSavedLoss.
  ///
  /// In en, this message translates to:
  /// **'Theft or loss recorded successfully.'**
  String get movSavedLoss;

  /// No description provided for @movSavedSample.
  ///
  /// In en, this message translates to:
  /// **'Sample or gift recorded successfully.'**
  String get movSavedSample;

  /// No description provided for @movDeletedCount.
  ///
  /// In en, this message translates to:
  /// **'Stock adjustment deleted successfully.'**
  String get movDeletedCount;

  /// No description provided for @movDeletedDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage deleted successfully.'**
  String get movDeletedDamage;

  /// No description provided for @movDeletedLoss.
  ///
  /// In en, this message translates to:
  /// **'Theft or loss deleted successfully.'**
  String get movDeletedLoss;

  /// No description provided for @movDeletedSample.
  ///
  /// In en, this message translates to:
  /// **'Sample or gift deleted successfully.'**
  String get movDeletedSample;

  /// No description provided for @movPendingToast.
  ///
  /// In en, this message translates to:
  /// **'Recorded. Stock changes once a manager approves it.'**
  String get movPendingToast;

  /// No description provided for @movFormSubCount.
  ///
  /// In en, this message translates to:
  /// **'Enter what is on the shelf. The difference is saved as the adjustment.'**
  String get movFormSubCount;

  /// No description provided for @movFormSubDamage.
  ///
  /// In en, this message translates to:
  /// **'Broken or spoiled stock. It comes off the stock and is booked as a damage expense.'**
  String get movFormSubDamage;

  /// No description provided for @movFormSubLoss.
  ///
  /// In en, this message translates to:
  /// **'Stock that went missing. It comes off the stock and is booked as a loss.'**
  String get movFormSubLoss;

  /// No description provided for @movFormSubSample.
  ///
  /// In en, this message translates to:
  /// **'Stock given away for free. It comes off the stock and is booked as a gift expense.'**
  String get movFormSubSample;

  /// No description provided for @movFormDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get movFormDate;

  /// No description provided for @movAddEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get movAddEntry;

  /// No description provided for @movTotalEntries.
  ///
  /// In en, this message translates to:
  /// **'Total entries: {count}'**
  String movTotalEntries(int count);

  /// No description provided for @countSystemQuantity.
  ///
  /// In en, this message translates to:
  /// **'System quantity {quantity}'**
  String countSystemQuantity(String quantity);

  /// No description provided for @countPhysicalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Physical quantity'**
  String get countPhysicalQuantity;

  /// No description provided for @countWhatYouCounted.
  ///
  /// In en, this message translates to:
  /// **'What you counted, in {unit}'**
  String countWhatYouCounted(String unit);

  /// No description provided for @countCounted.
  ///
  /// In en, this message translates to:
  /// **'Counted {quantity}'**
  String countCounted(String quantity);

  /// No description provided for @countChange.
  ///
  /// In en, this message translates to:
  /// **'Change {change}'**
  String countChange(String change);

  /// No description provided for @countReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get countReason;

  /// No description provided for @countReasonPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Broken, not recorded'**
  String get countReasonPlaceholder;

  /// No description provided for @countReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Reason is required.'**
  String get countReasonRequired;

  /// No description provided for @countMissingOpen.
  ///
  /// In en, this message translates to:
  /// **'The system expects an open one with {remainder} left. Add it, or leave it out if it is finished: it will then be taken off the stock.'**
  String countMissingOpen(String remainder);

  /// No description provided for @countFinishCounting.
  ///
  /// In en, this message translates to:
  /// **'Finish counting the full and open units before saving.'**
  String get countFinishCounting;

  /// No description provided for @countPickerHint.
  ///
  /// In en, this message translates to:
  /// **'Opens the product picker. Each product can be counted once per count.'**
  String get countPickerHint;

  /// No description provided for @countFullOpen.
  ///
  /// In en, this message translates to:
  /// **'{full} full + 1 open'**
  String countFullOpen(String full);

  /// No description provided for @countFullOpenWith.
  ///
  /// In en, this message translates to:
  /// **'{full} full + 1 open ({remainder})'**
  String countFullOpenWith(String full, String remainder);

  /// No description provided for @countCta.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Adjust stock} =1{Adjust stock · 1 product} other{Adjust stock · {count} products}}'**
  String countCta(int count);

  /// No description provided for @removalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get removalQuantity;

  /// No description provided for @removalInUnit.
  ///
  /// In en, this message translates to:
  /// **'In {unit}'**
  String removalInUnit(String unit);

  /// No description provided for @removalWholeBottles.
  ///
  /// In en, this message translates to:
  /// **'Whole bottles only'**
  String get removalWholeBottles;

  /// No description provided for @removalReasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason · optional'**
  String get removalReasonOptional;

  /// No description provided for @removalReasonPlaceholderDamage.
  ///
  /// In en, this message translates to:
  /// **'e.g. Dropped crate'**
  String get removalReasonPlaceholderDamage;

  /// No description provided for @removalReasonPlaceholderLoss.
  ///
  /// In en, this message translates to:
  /// **'e.g. Missing after the event'**
  String get removalReasonPlaceholderLoss;

  /// No description provided for @removalReasonPlaceholderSample.
  ///
  /// In en, this message translates to:
  /// **'e.g. For the DJ'**
  String get removalReasonPlaceholderSample;

  /// No description provided for @removalCtaDamage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Record damage} =1{Record damage · 1 entry} other{Record damage · {count} entries}}'**
  String removalCtaDamage(int count);

  /// No description provided for @removalCtaLoss.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Record loss} =1{Record loss · 1 entry} other{Record loss · {count} entries}}'**
  String removalCtaLoss(int count);

  /// No description provided for @removalCtaSample.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Record gift} =1{Record gift · 1 entry} other{Record gift · {count} entries}}'**
  String removalCtaSample(int count);

  /// No description provided for @removalPickerHint.
  ///
  /// In en, this message translates to:
  /// **'Opens the product picker with in-stock products.'**
  String get removalPickerHint;

  /// No description provided for @removalQuantityRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity of at least 1.'**
  String get removalQuantityRequired;

  /// No description provided for @returnsTitle.
  ///
  /// In en, this message translates to:
  /// **'Supplier returns'**
  String get returnsTitle;

  /// No description provided for @returnsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get returnsSearch;

  /// No description provided for @returnsWindowButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Return window, 1 day} other{Return window, {count} days}}'**
  String returnsWindowButton(int count);

  /// No description provided for @returnsNew.
  ///
  /// In en, this message translates to:
  /// **'New supplier return'**
  String get returnsNew;

  /// No description provided for @returnsRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Return for {no}'**
  String returnsRowTitle(String no);

  /// No description provided for @returnsRowTitleFallback.
  ///
  /// In en, this message translates to:
  /// **'Supplier return'**
  String get returnsRowTitleFallback;

  /// No description provided for @returnsRowMeta.
  ///
  /// In en, this message translates to:
  /// **'{date} · by {name}'**
  String returnsRowMeta(String date, String name);

  /// No description provided for @returnsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No returns in this period'**
  String get returnsEmptyTitle;

  /// No description provided for @returnsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Goods sent back to a supplier show here.'**
  String get returnsEmptyBody;

  /// No description provided for @returnsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Returns are found by their notes.'**
  String get returnsSearchHint;

  /// No description provided for @returnsOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Supplier returns need a connection. Nothing is kept on this phone.'**
  String get returnsOfflineBody;

  /// No description provided for @returnsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load supplier returns'**
  String get returnsErrorTitle;

  /// No description provided for @returnsLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading supplier returns'**
  String get returnsLoadingA11y;

  /// No description provided for @returnDetailsA11y.
  ///
  /// In en, this message translates to:
  /// **'Supplier return details'**
  String get returnDetailsA11y;

  /// No description provided for @returnDetailDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get returnDetailDate;

  /// No description provided for @returnDetailReference.
  ///
  /// In en, this message translates to:
  /// **'Reference purchase no.'**
  String get returnDetailReference;

  /// No description provided for @returnDetailTotal.
  ///
  /// In en, this message translates to:
  /// **'Total return amount'**
  String get returnDetailTotal;

  /// No description provided for @returnDetailNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get returnDetailNotes;

  /// No description provided for @returnDetailCreator.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get returnDetailCreator;

  /// No description provided for @returnDetailItems.
  ///
  /// In en, this message translates to:
  /// **'Return items'**
  String get returnDetailItems;

  /// No description provided for @returnDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete return'**
  String get returnDelete;

  /// No description provided for @returnDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this return?'**
  String get returnDeleteTitle;

  /// No description provided for @returnDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The {items} go back into stock. Enter your passcode to delete.'**
  String returnDeleteBody(String items);

  /// No description provided for @returnDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Supplier return deleted. Its items are back in stock.'**
  String get returnDeletedToast;

  /// No description provided for @returnWindowTitle.
  ///
  /// In en, this message translates to:
  /// **'Return window'**
  String get returnWindowTitle;

  /// No description provided for @returnWindowDays.
  ///
  /// In en, this message translates to:
  /// **'Return window days'**
  String get returnWindowDays;

  /// No description provided for @returnWindowRule.
  ///
  /// In en, this message translates to:
  /// **'Whole days, at least 1.'**
  String get returnWindowRule;

  /// No description provided for @returnWindowHelp.
  ///
  /// In en, this message translates to:
  /// **'How long after a purchase its goods can go back to the supplier. The same setting covers client returns.'**
  String get returnWindowHelp;

  /// No description provided for @returnWindowFewer.
  ///
  /// In en, this message translates to:
  /// **'One day fewer'**
  String get returnWindowFewer;

  /// No description provided for @returnWindowMore.
  ///
  /// In en, this message translates to:
  /// **'One day more'**
  String get returnWindowMore;

  /// No description provided for @returnWindowSave.
  ///
  /// In en, this message translates to:
  /// **'Update return window'**
  String get returnWindowSave;

  /// No description provided for @returnWindowSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Return window set to 1 day.} other{Return window set to {count} days.}}'**
  String returnWindowSaved(int count);

  /// No description provided for @returnNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New return'**
  String get returnNewTitle;

  /// No description provided for @returnFindReceipt.
  ///
  /// In en, this message translates to:
  /// **'Find the purchase receipt'**
  String get returnFindReceipt;

  /// No description provided for @returnPurchaseNumber.
  ///
  /// In en, this message translates to:
  /// **'Purchase number'**
  String get returnPurchaseNumber;

  /// No description provided for @returnPurchasePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. PUV-43'**
  String get returnPurchasePlaceholder;

  /// No description provided for @returnSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get returnSearch;

  /// No description provided for @returnEnterNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a purchase number.'**
  String get returnEnterNumber;

  /// No description provided for @returnNotFound.
  ///
  /// In en, this message translates to:
  /// **'Purchase not found. Check the number and try again.'**
  String get returnNotFound;

  /// No description provided for @returnNotAPurchase.
  ///
  /// In en, this message translates to:
  /// **'No purchase with number {no}.'**
  String returnNotAPurchase(String no);

  /// No description provided for @returnLookupOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check Wi-Fi or mobile data, then search again.'**
  String get returnLookupOffline;

  /// No description provided for @returnEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the purchase number from the receipt, like PUV-43, to see what can go back.'**
  String get returnEmptyHint;

  /// No description provided for @returnPurchaseNo.
  ///
  /// In en, this message translates to:
  /// **'Purchase no.'**
  String get returnPurchaseNo;

  /// No description provided for @returnPurchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Purchase date'**
  String get returnPurchaseDate;

  /// No description provided for @returnSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get returnSupplier;

  /// No description provided for @returnTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get returnTotalAmount;

  /// No description provided for @returnIneligible.
  ///
  /// In en, this message translates to:
  /// **'Ineligible for return'**
  String get returnIneligible;

  /// No description provided for @returnWindowEnded.
  ///
  /// In en, this message translates to:
  /// **'The {days}-day return window for this purchase ended on {day}.'**
  String returnWindowEnded(int days, String day);

  /// No description provided for @returnWindowEndedUnknown.
  ///
  /// In en, this message translates to:
  /// **'The return window for this purchase has ended.'**
  String get returnWindowEndedUnknown;

  /// No description provided for @returnAllReturned.
  ///
  /// In en, this message translates to:
  /// **'Everything on this purchase was already returned.'**
  String get returnAllReturned;

  /// No description provided for @returnProductsPurchased.
  ///
  /// In en, this message translates to:
  /// **'Products purchased'**
  String get returnProductsPurchased;

  /// No description provided for @returnSelectToReturn.
  ///
  /// In en, this message translates to:
  /// **'Select the ones to return.'**
  String get returnSelectToReturn;

  /// No description provided for @returnCounts.
  ///
  /// In en, this message translates to:
  /// **'Purchased {purchased} · Returned {returned} · Available {available}'**
  String returnCounts(String purchased, String returned, String available);

  /// No description provided for @returnUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price {money}'**
  String returnUnitPrice(String money);

  /// No description provided for @returnQuantity.
  ///
  /// In en, this message translates to:
  /// **'Return quantity'**
  String get returnQuantity;

  /// No description provided for @returnSelectItem.
  ///
  /// In en, this message translates to:
  /// **'Select at least one item to return.'**
  String get returnSelectItem;

  /// No description provided for @returnPaymentMode.
  ///
  /// In en, this message translates to:
  /// **'Payment mode'**
  String get returnPaymentMode;

  /// No description provided for @returnPaymentHelp.
  ///
  /// In en, this message translates to:
  /// **'Where the supplier’s refund goes.'**
  String get returnPaymentHelp;

  /// No description provided for @returnSelectPayment.
  ///
  /// In en, this message translates to:
  /// **'Select a payment method.'**
  String get returnSelectPayment;

  /// No description provided for @returnNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes · optional'**
  String get returnNotesOptional;

  /// No description provided for @returnNotesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Why it is going back'**
  String get returnNotesPlaceholder;

  /// No description provided for @returnCtaTo.
  ///
  /// In en, this message translates to:
  /// **'Return {amount} to {supplier}'**
  String returnCtaTo(String amount, String supplier);

  /// No description provided for @returnCtaAmount.
  ///
  /// In en, this message translates to:
  /// **'Return {amount}'**
  String returnCtaAmount(String amount);

  /// No description provided for @returnSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit supplier return'**
  String get returnSubmit;

  /// No description provided for @returnSubmittedToast.
  ///
  /// In en, this message translates to:
  /// **'Supplier return submitted. Stock went down by {quantity}.'**
  String returnSubmittedToast(String quantity);

  /// No description provided for @returnLookupA11y.
  ///
  /// In en, this message translates to:
  /// **'Looking up the purchase'**
  String get returnLookupA11y;

  /// No description provided for @activityJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get activityJustNow;

  /// Activity row time, same day.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String activityMinutesAgo(int count);

  /// Activity row time, same day.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String activityHoursAgo(int count);

  /// Activity row time, two or more days back.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String activityDaysAgo(int count);

  /// Under an activity row's first three changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{and 1 more change} other{and {count} more changes}}'**
  String activityMoreChanges(int count);

  /// Activity details sheet section header.
  ///
  /// In en, this message translates to:
  /// **'Related activities ({count})'**
  String activityRelated(int count);

  /// No description provided for @activityUserName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get activityUserName;

  /// No description provided for @activityUserEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get activityUserEmail;

  /// Screen reader text for one changed field.
  ///
  /// In en, this message translates to:
  /// **'{field}, from {from} to {to}'**
  String activityChangeA11y(String field, String from, String to);

  /// Barcode scanner: the camera failed to start for a reason other than a refused permission.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t start the camera.'**
  String get scannerCameraFailed;

  /// Under the passcode dots when Delete product finds no connection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. The product isn’t deleted.'**
  String get productDeleteOffline;

  /// Screen-reader name of Products' quick chip row (board aria-label 'Show').
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get productsChipGroupA11y;

  /// Bottle size chip on the product form, e.g. '1,000 ml'.
  ///
  /// In en, this message translates to:
  /// **'{ml} ml'**
  String pfMl(String ml);

  /// Product form: error under Portions on Save when a row follows a fixed portion size with no ml yet (the server's sentence).
  ///
  /// In en, this message translates to:
  /// **'Set the size of {size} in Portion sizes before using it on a product.'**
  String pfSetSizeBeforeUse(String size);

  /// Product form: error under Portions on Save when a fixed portion size is bigger than the bottle.
  ///
  /// In en, this message translates to:
  /// **'{size} ({ml} ml) is bigger than this bottle ({bottle} ml).'**
  String pfSizeBiggerThanBottle(String size, String ml, String bottle);

  /// Screen-reader hint on the disabled Set opening stock button; tapping it points to what is missing.
  ///
  /// In en, this message translates to:
  /// **'Fill in the missing fields first.'**
  String get openingCtaHint;

  /// Passcode sheet line when Delete category gets no answer.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. The category isn’t deleted.'**
  String get categoryDeleteOffline;

  /// Portion sizes: notice lead when Save changes stopped part-way; the server message follows and the unsaved changes stay on screen.
  ///
  /// In en, this message translates to:
  /// **'Not every change was saved.'**
  String get portionSavePartialLead;

  /// Purchase form, Voucher date value after the day when completing a pending purchase: 'Today · Sat 28/11 · received 17:40'.
  ///
  /// In en, this message translates to:
  /// **'received {time}'**
  String purchaseReceivedAt(String time);

  /// Purchase details item line: '2 pc × RWF 26,000' then the returned quantity.
  ///
  /// In en, this message translates to:
  /// **'{line} · {returned} returned'**
  String purchaseLineReturned(String line, String returned);

  /// Passcode sheet busy line while a pending purchase is discarded.
  ///
  /// In en, this message translates to:
  /// **'Discarding'**
  String get draftDiscarding;

  /// Supplier form notice and delete sheet line after a 404.
  ///
  /// In en, this message translates to:
  /// **'This supplier was deleted on another device.'**
  String get supplierGone;

  /// Delete supplier passcode sheet, no connection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. The supplier isn’t deleted.'**
  String get supplierDeleteOffline;

  /// No description provided for @pfItemNoPrice.
  ///
  /// In en, this message translates to:
  /// **'{name} has no price or cost yet, so it can’t go in a promotion.'**
  String pfItemNoPrice(String name);

  /// No description provided for @returnLookupFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t look up this purchase. Search again.'**
  String get returnLookupFailed;

  /// Under a purchase line's stepper on Edit when the saved quantity has decimals, e.g. "Saved as 1.5 kg".
  ///
  /// In en, this message translates to:
  /// **'Saved as {quantity}'**
  String purchaseRecordedQuantity(String quantity);

  /// Reports hub section title.
  ///
  /// In en, this message translates to:
  /// **'Financial reports'**
  String get repFinancialReports;

  /// Hub row and screen title.
  ///
  /// In en, this message translates to:
  /// **'Inventory report'**
  String get repInventoryReport;

  /// Hub row and screen title (accounts payable).
  ///
  /// In en, this message translates to:
  /// **'Business loans'**
  String get repBusinessLoans;

  /// Client loans summary row and screen title.
  ///
  /// In en, this message translates to:
  /// **'Charged loans'**
  String get repChargedLoans;

  /// No description provided for @repBalanceSheet.
  ///
  /// In en, this message translates to:
  /// **'Balance sheet'**
  String get repBalanceSheet;

  /// No description provided for @repIncomeStatement.
  ///
  /// In en, this message translates to:
  /// **'Income statement'**
  String get repIncomeStatement;

  /// No description provided for @repCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Cash flow statement'**
  String get repCashFlow;

  /// No description provided for @repGeneralLedger.
  ///
  /// In en, this message translates to:
  /// **'General ledger'**
  String get repGeneralLedger;

  /// No description provided for @repTrialBalance.
  ///
  /// In en, this message translates to:
  /// **'Trial balance'**
  String get repTrialBalance;

  /// Ledger transactions title and subtitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get repTransactions;

  /// Screen-reader name of the hub’s first group.
  ///
  /// In en, this message translates to:
  /// **'Stock and loans'**
  String get repStockAndLoansA11y;

  /// No description provided for @repNoAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'No reports access'**
  String get repNoAccessTitle;

  /// No description provided for @repNoAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Ask the business owner to give your role access to reports.'**
  String get repNoAccessBody;

  /// Business loans search placeholder.
  ///
  /// In en, this message translates to:
  /// **'Search ledgers'**
  String get repSearchLedgers;

  /// No description provided for @repSearchClients.
  ///
  /// In en, this message translates to:
  /// **'Search clients'**
  String get repSearchClients;

  /// Charged loans search placeholder.
  ///
  /// In en, this message translates to:
  /// **'Search client or employee'**
  String get repSearchClientOrEmployee;

  /// General ledger search placeholder.
  ///
  /// In en, this message translates to:
  /// **'Search name or code'**
  String get repSearchNameOrCode;

  /// No description provided for @repSearchTransactions.
  ///
  /// In en, this message translates to:
  /// **'Search transactions'**
  String get repSearchTransactions;

  /// Charge form employee picker search.
  ///
  /// In en, this message translates to:
  /// **'Search employees'**
  String get repSearchEmployees;

  /// General ledger and transactions filter sheet title.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get repFilter;

  /// No description provided for @repFilterByProduct.
  ///
  /// In en, this message translates to:
  /// **'Filter by product'**
  String get repFilterByProduct;

  /// No description provided for @repFilterByYear.
  ///
  /// In en, this message translates to:
  /// **'Filter by year'**
  String get repFilterByYear;

  /// No description provided for @repFilterByServer.
  ///
  /// In en, this message translates to:
  /// **'Filter by server'**
  String get repFilterByServer;

  /// No description provided for @repFilterBalanceSheet.
  ///
  /// In en, this message translates to:
  /// **'Filter balance sheet'**
  String get repFilterBalanceSheet;

  /// No description provided for @repFilterIncomeStatement.
  ///
  /// In en, this message translates to:
  /// **'Filter income statement'**
  String get repFilterIncomeStatement;

  /// No description provided for @repFilterCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Filter cash flow statement'**
  String get repFilterCashFlow;

  /// No description provided for @repFilterTrialBalance.
  ///
  /// In en, this message translates to:
  /// **'Filter trial balance'**
  String get repFilterTrialBalance;

  /// No description provided for @repAnyServer.
  ///
  /// In en, this message translates to:
  /// **'Any server'**
  String get repAnyServer;

  /// No description provided for @repAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get repAllCategories;

  /// Filter sheet section.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get repCategory;

  /// Single-filter sheet button without a count.
  ///
  /// In en, this message translates to:
  /// **'Apply filter'**
  String get repApplyFilter;

  /// Statement filter button when the draft has no filter.
  ///
  /// In en, this message translates to:
  /// **'Show everything'**
  String get repShowEverything;

  /// Filter sheet button when the live count is 0.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get repNothingMatches;

  /// Server filter button when the live count is 0.
  ///
  /// In en, this message translates to:
  /// **'No loans by this server'**
  String get repNoLoansByServer;

  /// Applied filter chip.
  ///
  /// In en, this message translates to:
  /// **'Year: {year}'**
  String repChipYear(String year);

  /// Applied filter chip.
  ///
  /// In en, this message translates to:
  /// **'Category: {name}'**
  String repChipCategory(String name);

  /// Applied filter chip.
  ///
  /// In en, this message translates to:
  /// **'Server: {name}'**
  String repChipServer(String name);

  /// Applied filter chip.
  ///
  /// In en, this message translates to:
  /// **'Product: {name}'**
  String repChipProduct(String name);

  /// No description provided for @repShowMovements.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 movement} other{Show {count} movements}}'**
  String repShowMovements(int count);

  /// No description provided for @repShowLedgers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 ledger} other{Show {count} ledgers}}'**
  String repShowLedgers(int count);

  /// No description provided for @repShowClients.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 client} other{Show {count} clients}}'**
  String repShowClients(int count);

  /// No description provided for @repShowCharges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 charge} other{Show {count} charges}}'**
  String repShowCharges(int count);

  /// Filter button while the count is unknown.
  ///
  /// In en, this message translates to:
  /// **'Show movements'**
  String get repShowMovementsNoCount;

  /// Filter button while the count is unknown.
  ///
  /// In en, this message translates to:
  /// **'Show ledgers'**
  String get repShowLedgersNoCount;

  /// Filter button while the count is unknown.
  ///
  /// In en, this message translates to:
  /// **'Show clients'**
  String get repShowClientsNoCount;

  /// Filter button while the count is unknown.
  ///
  /// In en, this message translates to:
  /// **'Show charges'**
  String get repShowChargesNoCount;

  /// List footer (totalElements).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 movement} other{{count} movements}}'**
  String repCountMovements(int count);

  /// List footer (totalElements).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ledger} other{{count} ledgers}}'**
  String repCountLedgers(int count);

  /// List footer (totalElements).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 client} other{{count} clients}}'**
  String repCountClients(int count);

  /// No description provided for @repCountLoans.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 loan} other{{count} loans}}'**
  String repCountLoans(int count);

  /// List footer (totalElements).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 charge} other{{count} charges}}'**
  String repCountCharges(int count);

  /// List footer (totalElements).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String repCountTransactions(int count);

  /// metadata.totalLoanBalance.
  ///
  /// In en, this message translates to:
  /// **'Total loan balance'**
  String get repTotalLoanBalance;

  /// metadata.totalCharged and the charge result.
  ///
  /// In en, this message translates to:
  /// **'Total charged'**
  String get repTotalCharged;

  /// metadata.openingBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get repOpeningBalance;

  /// metadata.closingBalance.
  ///
  /// In en, this message translates to:
  /// **'Closing balance'**
  String get repClosingBalance;

  /// metadata.totalDebits and the ledger export column.
  ///
  /// In en, this message translates to:
  /// **'Total debits'**
  String get repTotalDebits;

  /// metadata.totalCredits and the ledger export column.
  ///
  /// In en, this message translates to:
  /// **'Total credits'**
  String get repTotalCredits;

  /// Balance sheet check figure.
  ///
  /// In en, this message translates to:
  /// **'Total assets'**
  String get repTotalAssets;

  /// Balance sheet check figure.
  ///
  /// In en, this message translates to:
  /// **'Liabilities + equity'**
  String get repLiabilitiesEquity;

  /// Charge form total of the ticked loans.
  ///
  /// In en, this message translates to:
  /// **'Total to charge'**
  String get repTotalToCharge;

  /// One screen-reader node for a figure, a statement line or a detail row.
  ///
  /// In en, this message translates to:
  /// **'{label}, {value}'**
  String repFigureA11y(String label, String value);

  /// Inventory movement chip (type IN).
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get repIn;

  /// Inventory movement chip (type OUT).
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get repOut;

  /// Inventory row detail, e.g. "Remaining 74 pc".
  ///
  /// In en, this message translates to:
  /// **'Remaining {quantity}'**
  String repRemaining(String quantity);

  /// Inventory operation "Sold".
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get repOpSold;

  /// Inventory operation "Purchased".
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get repOpPurchased;

  /// Inventory operation "Correction".
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get repOpCorrection;

  /// Inventory operation "Consumption".
  ///
  /// In en, this message translates to:
  /// **'Consumption'**
  String get repOpConsumption;

  /// Inventory operation "Damaged".
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get repOpDamaged;

  /// Inventory operation "Sample".
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get repOpSample;

  /// Inventory operation "Lost".
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get repOpLost;

  /// Inventory operation "Stock Count (In)".
  ///
  /// In en, this message translates to:
  /// **'Stock count (in)'**
  String get repOpStockCountIn;

  /// Inventory operation "Stock Count (Out)".
  ///
  /// In en, this message translates to:
  /// **'Stock count (out)'**
  String get repOpStockCountOut;

  /// Inventory operation "Stock Return".
  ///
  /// In en, this message translates to:
  /// **'Stock return'**
  String get repOpStockReturn;

  /// Inventory operation "Opening Stock".
  ///
  /// In en, this message translates to:
  /// **'Opening stock'**
  String get repOpOpeningStock;

  /// Business loans row meta.
  ///
  /// In en, this message translates to:
  /// **'Total {total} · Paid {paid}'**
  String repBusinessLoanMeta(String total, String paid);

  /// No description provided for @repBusinessLoanA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, remaining {balance}, Total {total}, Paid {paid}'**
  String repBusinessLoanA11y(
    String name,
    String balance,
    String total,
    String paid,
  );

  /// No description provided for @repShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get repShowLess;

  /// Client loans row link under the first two loans.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{+{count} more}}'**
  String repMoreLoans(int count);

  /// No description provided for @repMoreLoansA11y.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 more loan} other{Show {count} more loans}}'**
  String repMoreLoansA11y(int count);

  /// Screen-reader name of a client’s loans list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 loan of {name}} other{{count} loans of {name}}}'**
  String repLoansOfA11y(int count, String name);

  /// Client loans row head.
  ///
  /// In en, this message translates to:
  /// **'{name}, total {total}'**
  String repClientTotalA11y(String name, String total);

  /// No description provided for @repNoClientLoansMatch.
  ///
  /// In en, this message translates to:
  /// **'No client loans match'**
  String get repNoClientLoansMatch;

  /// No description provided for @repClearSearchAndFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear search and filter'**
  String get repClearSearchAndFilter;

  /// No description provided for @repNoClientLoansPeriod.
  ///
  /// In en, this message translates to:
  /// **'No client loans in this period'**
  String get repNoClientLoansPeriod;

  /// Client loans empty at All time.
  ///
  /// In en, this message translates to:
  /// **'No client loans'**
  String get repNoClientLoans;

  /// No description provided for @repNothingInPeriod.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this period'**
  String get repNothingInPeriod;

  /// No description provided for @repTryLongerPeriod.
  ///
  /// In en, this message translates to:
  /// **'Try a longer period.'**
  String get repTryLongerPeriod;

  /// No description provided for @repShowAllTime.
  ///
  /// In en, this message translates to:
  /// **'Show all time'**
  String get repShowAllTime;

  /// Balance sheet empty card link.
  ///
  /// In en, this message translates to:
  /// **'Show as of today'**
  String get repShowAsOfToday;

  /// No description provided for @repTryAnotherWord.
  ///
  /// In en, this message translates to:
  /// **'Try another word, or a longer period.'**
  String get repTryAnotherWord;

  /// No description provided for @repTryCategoryOrYear.
  ///
  /// In en, this message translates to:
  /// **'Try another category or year.'**
  String get repTryCategoryOrYear;

  /// No description provided for @repTryPeriodOrServer.
  ///
  /// In en, this message translates to:
  /// **'Try a longer period or another server.'**
  String get repTryPeriodOrServer;

  /// No description provided for @repNoMovementsYet.
  ///
  /// In en, this message translates to:
  /// **'No stock movements yet'**
  String get repNoMovementsYet;

  /// No description provided for @repNoBusinessLoans.
  ///
  /// In en, this message translates to:
  /// **'No business loans'**
  String get repNoBusinessLoans;

  /// No description provided for @repRemoveFilter.
  ///
  /// In en, this message translates to:
  /// **'Remove filter'**
  String get repRemoveFilter;

  /// No description provided for @repNoActiveCharges.
  ///
  /// In en, this message translates to:
  /// **'No active charges'**
  String get repNoActiveCharges;

  /// No description provided for @repNoRevertedCharges.
  ///
  /// In en, this message translates to:
  /// **'No reverted charges'**
  String get repNoRevertedCharges;

  /// Toast after a stale category filter (404).
  ///
  /// In en, this message translates to:
  /// **'That category no longer exists.'**
  String get repCategoryGone;

  /// Transactions opened for an unknown ledger.
  ///
  /// In en, this message translates to:
  /// **'This ledger is no longer available.'**
  String get repLedgerGone;

  /// No description provided for @repLoadingInventoryA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading the inventory report'**
  String get repLoadingInventoryA11y;

  /// No description provided for @repLoadingBusinessLoansA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading business loans'**
  String get repLoadingBusinessLoansA11y;

  /// No description provided for @repLoadingClientLoansA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading client loans'**
  String get repLoadingClientLoansA11y;

  /// No description provided for @repLoadingChargedLoansA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading charged loans'**
  String get repLoadingChargedLoansA11y;

  /// No description provided for @repLoadingBalanceSheetA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading the balance sheet'**
  String get repLoadingBalanceSheetA11y;

  /// No description provided for @repLoadingIncomeStatementA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading the income statement'**
  String get repLoadingIncomeStatementA11y;

  /// No description provided for @repLoadingCashFlowA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading the cash flow statement'**
  String get repLoadingCashFlowA11y;

  /// No description provided for @repLoadingTrialBalanceA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading the trial balance'**
  String get repLoadingTrialBalanceA11y;

  /// No description provided for @repLoadingGeneralLedgerA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading the general ledger'**
  String get repLoadingGeneralLedgerA11y;

  /// No description provided for @repLoadingTransactionsA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading transactions'**
  String get repLoadingTransactionsA11y;

  /// Charge form loans card.
  ///
  /// In en, this message translates to:
  /// **'Loading loans'**
  String get repLoadingLoansA11y;

  /// No description provided for @repLoadingEmployeesA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading employees'**
  String get repLoadingEmployeesA11y;

  /// Export button label and sheet title.
  ///
  /// In en, this message translates to:
  /// **'Export inventory report'**
  String get repExportInventory;

  /// No description provided for @repExportBusinessLoans.
  ///
  /// In en, this message translates to:
  /// **'Export business loans'**
  String get repExportBusinessLoans;

  /// No description provided for @repExportClientLoans.
  ///
  /// In en, this message translates to:
  /// **'Export client loans'**
  String get repExportClientLoans;

  /// No description provided for @repExportChargedLoans.
  ///
  /// In en, this message translates to:
  /// **'Export charged loans'**
  String get repExportChargedLoans;

  /// No description provided for @repExportBalanceSheet.
  ///
  /// In en, this message translates to:
  /// **'Export balance sheet'**
  String get repExportBalanceSheet;

  /// No description provided for @repExportIncomeStatement.
  ///
  /// In en, this message translates to:
  /// **'Export income statement'**
  String get repExportIncomeStatement;

  /// No description provided for @repExportCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Export cash flow statement'**
  String get repExportCashFlow;

  /// No description provided for @repExportGeneralLedger.
  ///
  /// In en, this message translates to:
  /// **'Export general ledger'**
  String get repExportGeneralLedger;

  /// No description provided for @repExportTransactions.
  ///
  /// In en, this message translates to:
  /// **'Export transactions'**
  String get repExportTransactions;

  /// Export sheet subtitle, e.g. "5 movements · All time".
  ///
  /// In en, this message translates to:
  /// **'{count} · {period}'**
  String repExportSubtitle(String count, String period);

  /// Export sheet subtitle with the applied filter.
  ///
  /// In en, this message translates to:
  /// **'{count} · {period} · {filter}'**
  String repExportSubtitleFiltered(String count, String period, String filter);

  /// No description provided for @repStatementExportSub.
  ///
  /// In en, this message translates to:
  /// **'{period} · laid out as on the screen'**
  String repStatementExportSub(String period);

  /// No description provided for @repStatementExportSubFiltered.
  ///
  /// In en, this message translates to:
  /// **'{period} · filtered · laid out as on the screen'**
  String repStatementExportSubFiltered(String period);

  /// Transactions export sheet while the server builds the PDF.
  ///
  /// In en, this message translates to:
  /// **'Creating PDF…'**
  String get repCreatingPdf;

  /// Transactions PDF server failure toast.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t create the PDF. Try again.'**
  String get repPdfFailed;

  /// Transactions PDF file name (without .pdf).
  ///
  /// In en, this message translates to:
  /// **'Transactions for {ledger}'**
  String repTransactionsFile(String ledger);

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get repColDate;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get repColProductName;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Product code'**
  String get repColProductCode;

  /// Export column (In / Out).
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get repColAction;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Operation'**
  String get repColOperation;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get repColQuantity;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Remaining stock quantity'**
  String get repColRemainingStock;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get repColLedger;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Total loan'**
  String get repColTotalLoan;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Paid loan'**
  String get repColPaidLoan;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Remaining loan'**
  String get repColRemainingLoan;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get repColClient;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get repColPhone;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get repColLoans;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Date charged'**
  String get repColDateCharged;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get repColEmployee;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get repColSale;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Sale date'**
  String get repColSaleDate;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Amount charged'**
  String get repColAmountCharged;

  /// Export column.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get repColBalance;

  /// Charged loans tab.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get repTabActive;

  /// Charged loans tab.
  ///
  /// In en, this message translates to:
  /// **'Reverted'**
  String get repTabReverted;

  /// Charged loans period sheet title.
  ///
  /// In en, this message translates to:
  /// **'Date charged'**
  String get repDateCharged;

  /// Charged loans period button.
  ///
  /// In en, this message translates to:
  /// **'Date charged, {period}. Change'**
  String repDateChargedA11y(String period);

  /// Charged loans + label, form title and button.
  ///
  /// In en, this message translates to:
  /// **'Charge to employee'**
  String get repChargeToEmployee;

  /// No description provided for @repChargedRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{client}, {amount} charged to {employee}. Details'**
  String repChargedRowA11y(String client, String amount, String employee);

  /// Charged loans row line 3, e.g. "Charged Sun 29/11".
  ///
  /// In en, this message translates to:
  /// **'Charged {day}'**
  String repChargedOn(String day);

  /// Charged and charge-form rows.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}'**
  String repPaidAmount(String amount);

  /// No description provided for @repChargedLoanDetails.
  ///
  /// In en, this message translates to:
  /// **'Charged loan details'**
  String get repChargedLoanDetails;

  /// No description provided for @repDetailClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get repDetailClient;

  /// No description provided for @repDetailPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get repDetailPhone;

  /// No description provided for @repDetailEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get repDetailEmployee;

  /// No description provided for @repDetailSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get repDetailSale;

  /// No description provided for @repDetailSaleDate.
  ///
  /// In en, this message translates to:
  /// **'Sale date'**
  String get repDetailSaleDate;

  /// No description provided for @repDetailSaleAmount.
  ///
  /// In en, this message translates to:
  /// **'Sale amount'**
  String get repDetailSaleAmount;

  /// No description provided for @repDetailPaidBefore.
  ///
  /// In en, this message translates to:
  /// **'Paid before charge'**
  String get repDetailPaidBefore;

  /// No description provided for @repDetailAmountCharged.
  ///
  /// In en, this message translates to:
  /// **'Amount charged'**
  String get repDetailAmountCharged;

  /// No description provided for @repDetailNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get repDetailNote;

  /// No description provided for @repDetailChargedBy.
  ///
  /// In en, this message translates to:
  /// **'Charged by'**
  String get repDetailChargedBy;

  /// No description provided for @repDetailChargedOn.
  ///
  /// In en, this message translates to:
  /// **'Charged on'**
  String get repDetailChargedOn;

  /// No description provided for @repDetailRevertedBy.
  ///
  /// In en, this message translates to:
  /// **'Reverted by'**
  String get repDetailRevertedBy;

  /// No description provided for @repDetailRevertedOn.
  ///
  /// In en, this message translates to:
  /// **'Reverted on'**
  String get repDetailRevertedOn;

  /// No description provided for @repDetailReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get repDetailReason;

  /// No description provided for @repRevertCharge.
  ///
  /// In en, this message translates to:
  /// **'Revert charge'**
  String get repRevertCharge;

  /// No description provided for @repRevertTitle.
  ///
  /// In en, this message translates to:
  /// **'Revert this charge?'**
  String get repRevertTitle;

  /// No description provided for @repRevertBody.
  ///
  /// In en, this message translates to:
  /// **'The loan goes back to the client with its balance, and the employee is no longer charged for it. The record is kept under Reverted.'**
  String get repRevertBody;

  /// No description provided for @repReasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason · optional'**
  String get repReasonOptional;

  /// No description provided for @repReasonPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Why it’s reverted'**
  String get repReasonPlaceholder;

  /// Revert reason field label.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get repReasonA11y;

  /// No description provided for @repRevertPasscodeBody.
  ///
  /// In en, this message translates to:
  /// **'Revert {amount} charged to {employee}. Enter your 4-digit passcode.'**
  String repRevertPasscodeBody(String amount, String employee);

  /// Passcode sheet busy line.
  ///
  /// In en, this message translates to:
  /// **'Reverting'**
  String get repReverting;

  /// No description provided for @repRevertedToast.
  ///
  /// In en, this message translates to:
  /// **'Charge reverted successfully.'**
  String get repRevertedToast;

  /// Charge form field and picker title.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get repEmployee;

  /// No description provided for @repSelectEmployee.
  ///
  /// In en, this message translates to:
  /// **'Select employee'**
  String get repSelectEmployee;

  /// No description provided for @repEmployeeA11y.
  ///
  /// In en, this message translates to:
  /// **'Employee, {name}'**
  String repEmployeeA11y(String name);

  /// No description provided for @repEmployeeNoneA11y.
  ///
  /// In en, this message translates to:
  /// **'Employee, none selected'**
  String get repEmployeeNoneA11y;

  /// No description provided for @repStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get repStartDate;

  /// No description provided for @repEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get repEndDate;

  /// No description provided for @repPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get repPickDate;

  /// Date row, e.g. "Start date, 1 Nov 2026".
  ///
  /// In en, this message translates to:
  /// **'{field}, {date}'**
  String repDateFieldA11y(String field, String date);

  /// Charge form card title (ticked loans).
  ///
  /// In en, this message translates to:
  /// **'Loans ({count})'**
  String repLoansCount(int count);

  /// No description provided for @repSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get repSelectAll;

  /// No description provided for @repLoanRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{client}, {sale}, {balance}'**
  String repLoanRowA11y(String client, String sale, String balance);

  /// No description provided for @repChooseEmployeeAndPeriod.
  ///
  /// In en, this message translates to:
  /// **'Choose the employee and the period to see the loans'**
  String get repChooseEmployeeAndPeriod;

  /// No description provided for @repNoOpenLoans.
  ///
  /// In en, this message translates to:
  /// **'No open loans found'**
  String get repNoOpenLoans;

  /// No description provided for @repNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes · optional'**
  String get repNotesOptional;

  /// No description provided for @repNotesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter notes'**
  String get repNotesPlaceholder;

  /// No description provided for @repNotesA11y.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get repNotesA11y;

  /// No description provided for @repChargeCta.
  ///
  /// In en, this message translates to:
  /// **'Charge to employee · {amount}'**
  String repChargeCta(String amount);

  /// No description provided for @repChargePasscodeBody.
  ///
  /// In en, this message translates to:
  /// **'Charge {total} to {employee}. Enter your 4-digit passcode.'**
  String repChargePasscodeBody(String total, String employee);

  /// Passcode sheet busy line.
  ///
  /// In en, this message translates to:
  /// **'Charging'**
  String get repCharging;

  /// Toast and result sheet title.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Loans charged: 1} other{Loans charged: {count}}}'**
  String repLoansCharged(int count);

  /// No description provided for @repNoLoansCharged.
  ///
  /// In en, this message translates to:
  /// **'No loans charged'**
  String get repNoLoansCharged;

  /// No description provided for @repLoansNotCharged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Loans not charged: 1} other{Loans not charged: {count}}}'**
  String repLoansNotCharged(int count);

  /// Result sheet line of a loan not charged.
  ///
  /// In en, this message translates to:
  /// **'{client} · {sale} · {amount}'**
  String repSkippedLine(String client, String sale, String amount);

  /// No description provided for @repViewChargedLoans.
  ///
  /// In en, this message translates to:
  /// **'View charged loans'**
  String get repViewChargedLoans;

  /// Added after the server’s refusal on the charge form.
  ///
  /// In en, this message translates to:
  /// **'Nothing was charged.'**
  String get repNothingCharged;

  /// No description provided for @repLoanBalance.
  ///
  /// In en, this message translates to:
  /// **'Loan balance'**
  String get repLoanBalance;

  /// No description provided for @repExpandAll.
  ///
  /// In en, this message translates to:
  /// **'Expand all'**
  String get repExpandAll;

  /// No description provided for @repCollapseAll.
  ///
  /// In en, this message translates to:
  /// **'Collapse all'**
  String get repCollapseAll;

  /// Statement accordion row hint.
  ///
  /// In en, this message translates to:
  /// **'Shows its accounts'**
  String get repGroupHint;

  /// API "Gross Profit".
  ///
  /// In en, this message translates to:
  /// **'Gross profit'**
  String get repGrossProfit;

  /// API "Gross Loss".
  ///
  /// In en, this message translates to:
  /// **'Gross loss'**
  String get repGrossLoss;

  /// API "Operating Profit".
  ///
  /// In en, this message translates to:
  /// **'Operating profit'**
  String get repOperatingProfit;

  /// API "Operating Loss".
  ///
  /// In en, this message translates to:
  /// **'Operating loss'**
  String get repOperatingLoss;

  /// API "Net Profit".
  ///
  /// In en, this message translates to:
  /// **'Net profit'**
  String get repNetProfit;

  /// API "Net Loss".
  ///
  /// In en, this message translates to:
  /// **'Net loss'**
  String get repNetLoss;

  /// API "Net Increase in Cash".
  ///
  /// In en, this message translates to:
  /// **'Net increase in cash'**
  String get repNetIncrease;

  /// API "Net Decrease in Cash".
  ///
  /// In en, this message translates to:
  /// **'Net decrease in cash'**
  String get repNetDecrease;

  /// API category "Assets".
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get repCatAssets;

  /// API category "Liabilities".
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get repCatLiabilities;

  /// API category "Equity".
  ///
  /// In en, this message translates to:
  /// **'Equity'**
  String get repCatEquity;

  /// API category "Income".
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get repCatIncome;

  /// API category "Expense".
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get repCatExpense;

  /// API category "Cash Inflows".
  ///
  /// In en, this message translates to:
  /// **'Cash Inflows'**
  String get repCatInflows;

  /// API category "Cash Outflows".
  ///
  /// In en, this message translates to:
  /// **'Cash Outflows'**
  String get repCatOutflows;

  /// API group "Retained Earnings".
  ///
  /// In en, this message translates to:
  /// **'Retained Earnings'**
  String get repRetainedEarnings;

  /// API line "Accumulated Profit".
  ///
  /// In en, this message translates to:
  /// **'Accumulated Profit'**
  String get repAccumulatedProfit;

  /// API line "Accumulated Loss".
  ///
  /// In en, this message translates to:
  /// **'Accumulated Loss'**
  String get repAccumulatedLoss;

  /// API line "Profit / Loss A/C".
  ///
  /// In en, this message translates to:
  /// **'Profit / Loss A/C'**
  String get repProfitLossAccount;

  /// API group "Uncategorized".
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get repUncategorized;

  /// Balance sheet period sheet title.
  ///
  /// In en, this message translates to:
  /// **'As of'**
  String get repAsOfSheet;

  /// Balance sheet period button.
  ///
  /// In en, this message translates to:
  /// **'As of today · {day}'**
  String repAsOfToday(String day);

  /// Balance sheet period button.
  ///
  /// In en, this message translates to:
  /// **'As of yesterday · {day}'**
  String repAsOfYesterday(String day);

  /// Balance sheet period button for a picked day or a year.
  ///
  /// In en, this message translates to:
  /// **'As of {day}'**
  String repAsOfDay(String day);

  /// Balance sheet period sheet button.
  ///
  /// In en, this message translates to:
  /// **'Show as of {day}'**
  String repAsOfCta(String day);

  /// Balance sheet period button.
  ///
  /// In en, this message translates to:
  /// **'As of {name}. Change'**
  String repAsOfA11y(String name);

  /// Balance sheet period sheet row.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get repDate;

  /// No description provided for @repDebit.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get repDebit;

  /// No description provided for @repCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get repCredit;

  /// Trial balance total row (API "Total").
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get repTotal;

  /// Trial balance empty side, screen readers.
  ///
  /// In en, this message translates to:
  /// **'Debit none'**
  String get repDebitNone;

  /// Trial balance empty side, screen readers.
  ///
  /// In en, this message translates to:
  /// **'Credit none'**
  String get repCreditNone;

  /// No description provided for @repDebitA11y.
  ///
  /// In en, this message translates to:
  /// **'Debit {amount}'**
  String repDebitA11y(String amount);

  /// No description provided for @repCreditA11y.
  ///
  /// In en, this message translates to:
  /// **'Credit {amount}'**
  String repCreditA11y(String amount);

  /// General ledger row meta.
  ///
  /// In en, this message translates to:
  /// **'Code {code}'**
  String repLedgerCode(String code);

  /// General ledger row meta.
  ///
  /// In en, this message translates to:
  /// **'Debits {debits} · Credits {credits}'**
  String repDebitsCredits(String debits, String credits);

  /// No description provided for @repLedgerRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, balance {balance}. Transactions'**
  String repLedgerRowA11y(String name, String balance);

  /// Transactions row running balance.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String repBalanceAmount(String amount);

  /// Voucher type PAYMENT.
  ///
  /// In en, this message translates to:
  /// **'Payment made'**
  String get repVoucherPayment;

  /// Voucher type RECEIPT.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get repVoucherReceipt;

  /// Voucher type CONTRA.
  ///
  /// In en, this message translates to:
  /// **'Money transfer'**
  String get repVoucherContra;

  /// Voucher type SALES.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get repVoucherSale;

  /// Voucher type CREDIT_SALES.
  ///
  /// In en, this message translates to:
  /// **'Credit sale'**
  String get repVoucherCreditSale;

  /// Voucher type PURCHASE.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get repVoucherPurchase;

  /// Voucher type JOURNAL.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get repVoucherJournal;

  /// Charge to employee: the passcode sheet's title (Canvas 6 ChargePasscode).
  ///
  /// In en, this message translates to:
  /// **'Confirm your passcode'**
  String get repChargePasscodeTitle;

  /// Charged loans: the revert passcode sheet's title (Canvas 6 ChargedPasscode).
  ///
  /// In en, this message translates to:
  /// **'Confirm your passcode'**
  String get repRevertPasscodeTitle;

  /// General ledger empty card at All time with no search or filter: no ledger has an entry yet.
  ///
  /// In en, this message translates to:
  /// **'No ledger entries yet'**
  String get repLedgersEmpty;

  /// Ledger transactions empty card at All time with no search or filter.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get repTransactionsEmpty;

  /// A statement group the server names 'Current <category>' ("Current Assets"); category is the translated category word.
  ///
  /// In en, this message translates to:
  /// **'Current {category}'**
  String repGroupCurrent(String category);

  /// A statement group the server names 'Non Current <category>' ("Non Current Assets"); category is the translated category word.
  ///
  /// In en, this message translates to:
  /// **'Non Current {category}'**
  String repGroupNonCurrent(String category);

  /// A statement group the server names 'Operating <category>' ("Operating Assets"); category is the translated category word.
  ///
  /// In en, this message translates to:
  /// **'Operating {category}'**
  String repGroupOperating(String category);

  /// A statement group the server names 'Non Operating <category>' ("Non Operating Assets"); category is the translated category word.
  ///
  /// In en, this message translates to:
  /// **'Non Operating {category}'**
  String repGroupNonOperating(String category);

  /// A statement group the server names 'Direct <category>' ("Direct Assets"); category is the translated category word.
  ///
  /// In en, this message translates to:
  /// **'Direct {category}'**
  String repGroupDirect(String category);

  /// A statement group the server names 'Indirect <category>' ("Indirect Assets"); category is the translated category word.
  ///
  /// In en, this message translates to:
  /// **'Indirect {category}'**
  String repGroupIndirect(String category);

  /// A statement group the server names 'Fixed <category>' ("Fixed Assets"); category is the translated category word.
  ///
  /// In en, this message translates to:
  /// **'Fixed {category}'**
  String repGroupFixed(String category);

  /// A statement group the server names 'Variable <category>' ("Variable Assets"); category is the translated category word.
  ///
  /// In en, this message translates to:
  /// **'Variable {category}'**
  String repGroupVariable(String category);

  /// A statement group the server names 'Intangible <category>' ("Intangible Assets"); category is the translated category word.
  ///
  /// In en, this message translates to:
  /// **'Intangible {category}'**
  String repGroupIntangible(String category);

  /// A statement group the server names 'Contingent <category>' ("Contingent Assets"); category is the translated category word.
  ///
  /// In en, this message translates to:
  /// **'Contingent {category}'**
  String repGroupContingent(String category);

  /// A statement group the server names 'Reserve <category>' ("Reserve Assets"); category is the translated category word.
  ///
  /// In en, this message translates to:
  /// **'Reserve {category}'**
  String repGroupReserve(String category);

  /// Hub row, list title, export file title.
  ///
  /// In en, this message translates to:
  /// **'Payments made'**
  String get finPaymentsMade;

  /// No description provided for @finPaymentsReceived.
  ///
  /// In en, this message translates to:
  /// **'Payments received'**
  String get finPaymentsReceived;

  /// No description provided for @finMoneyTransfers.
  ///
  /// In en, this message translates to:
  /// **'Money transfers'**
  String get finMoneyTransfers;

  /// No description provided for @finFinancialAccounts.
  ///
  /// In en, this message translates to:
  /// **'Financial accounts'**
  String get finFinancialAccounts;

  /// Hub quick action, first line.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get finQuickPaymentReceivedFirst;

  /// Hub quick action, second line (blue).
  ///
  /// In en, this message translates to:
  /// **'received'**
  String get finQuickPaymentReceivedSecond;

  /// No description provided for @finQuickMoneyTransferFirst.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get finQuickMoneyTransferFirst;

  /// No description provided for @finQuickMoneyTransferSecond.
  ///
  /// In en, this message translates to:
  /// **'transfer'**
  String get finQuickMoneyTransferSecond;

  /// No description provided for @finQuickNewAccountFirst.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get finQuickNewAccountFirst;

  /// No description provided for @finQuickNewAccountSecond.
  ///
  /// In en, this message translates to:
  /// **'account'**
  String get finQuickNewAccountSecond;

  /// Hub quick action and list + label.
  ///
  /// In en, this message translates to:
  /// **'New payment made'**
  String get finNewPaymentMadeA11y;

  /// No description provided for @finNewPaymentReceivedA11y.
  ///
  /// In en, this message translates to:
  /// **'New payment received'**
  String get finNewPaymentReceivedA11y;

  /// No description provided for @finNewMoneyTransferA11y.
  ///
  /// In en, this message translates to:
  /// **'New money transfer'**
  String get finNewMoneyTransferA11y;

  /// No description provided for @finNewAccountA11y.
  ///
  /// In en, this message translates to:
  /// **'New financial account'**
  String get finNewAccountA11y;

  /// No description provided for @finNoAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'No finance access'**
  String get finNoAccessTitle;

  /// No description provided for @finNoAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Ask the business owner to give your role access to payments or accounts.'**
  String get finNoAccessBody;

  /// No description provided for @finSearchPayments.
  ///
  /// In en, this message translates to:
  /// **'Search payments'**
  String get finSearchPayments;

  /// No description provided for @finSearchTransfers.
  ///
  /// In en, this message translates to:
  /// **'Search transfers'**
  String get finSearchTransfers;

  /// Export button label and export sheet title.
  ///
  /// In en, this message translates to:
  /// **'Export payments made'**
  String get finExportPaymentsMade;

  /// No description provided for @finExportPaymentsReceived.
  ///
  /// In en, this message translates to:
  /// **'Export payments received'**
  String get finExportPaymentsReceived;

  /// No description provided for @finExportMoneyTransfers.
  ///
  /// In en, this message translates to:
  /// **'Export money transfers'**
  String get finExportMoneyTransfers;

  /// No description provided for @finPeriodA11y.
  ///
  /// In en, this message translates to:
  /// **'Period, {period}. Change'**
  String finPeriodA11y(String period);

  /// Count line under the list; export subtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment} other{{count} payments}}'**
  String finPaymentsCount(int count);

  /// No description provided for @finTransfersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transfer} other{{count} transfers}}'**
  String finTransfersCount(int count);

  /// Row line 3 for payments made with more than two particulars.
  ///
  /// In en, this message translates to:
  /// **'{names} +{count} more'**
  String finParticularsMore(String names, int count);

  /// No description provided for @finVoucherRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{title}, {no}, {date}, {amount}'**
  String finVoucherRowA11y(String title, String no, String date, String amount);

  /// No description provided for @finEmptyPaymentsMade.
  ///
  /// In en, this message translates to:
  /// **'No payments made yet'**
  String get finEmptyPaymentsMade;

  /// No description provided for @finEmptyPaymentsReceived.
  ///
  /// In en, this message translates to:
  /// **'No payments received yet'**
  String get finEmptyPaymentsReceived;

  /// No description provided for @finEmptyMoneyTransfers.
  ///
  /// In en, this message translates to:
  /// **'No money transfers yet'**
  String get finEmptyMoneyTransfers;

  /// No description provided for @finEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'They show here once you add one.'**
  String get finEmptyBody;

  /// First-use button; Save without a figure.
  ///
  /// In en, this message translates to:
  /// **'Add payment'**
  String get finAddPayment;

  /// No description provided for @finAddTransfer.
  ///
  /// In en, this message translates to:
  /// **'Add transfer'**
  String get finAddTransfer;

  /// No description provided for @finNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try another word, or a longer period.'**
  String get finNoResultsBody;

  /// No description provided for @finNothingInPeriod.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this period'**
  String get finNothingInPeriod;

  /// No description provided for @finNothingInPeriodBody.
  ///
  /// In en, this message translates to:
  /// **'Try a longer period or fewer filters.'**
  String get finNothingInPeriodBody;

  /// No description provided for @finShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get finShowAll;

  /// No description provided for @finFilterPaymentsMade.
  ///
  /// In en, this message translates to:
  /// **'Filter payments made'**
  String get finFilterPaymentsMade;

  /// No description provided for @finFilterPaymentsReceived.
  ///
  /// In en, this message translates to:
  /// **'Filter payments received'**
  String get finFilterPaymentsReceived;

  /// No description provided for @finFilterMoneyTransfers.
  ///
  /// In en, this message translates to:
  /// **'Filter money transfers'**
  String get finFilterMoneyTransfers;

  /// No description provided for @finAnyLedger.
  ///
  /// In en, this message translates to:
  /// **'Any ledger'**
  String get finAnyLedger;

  /// No description provided for @finFilterPickA11y.
  ///
  /// In en, this message translates to:
  /// **'{title}, {value}'**
  String finFilterPickA11y(String title, String value);

  /// No description provided for @finFilterPickAnyA11y.
  ///
  /// In en, this message translates to:
  /// **'{title}, any'**
  String finFilterPickAnyA11y(String title);

  /// No description provided for @finShowPayments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 payment} other{Show {count} payments}}'**
  String finShowPayments(int count);

  /// No description provided for @finShowTransfers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 transfer} other{Show {count} transfers}}'**
  String finShowTransfers(int count);

  /// Filter button when the count is unknown.
  ///
  /// In en, this message translates to:
  /// **'Show payments'**
  String get finShowPaymentsNoCount;

  /// No description provided for @finShowTransfersNoCount.
  ///
  /// In en, this message translates to:
  /// **'Show transfers'**
  String get finShowTransfersNoCount;

  /// No description provided for @finNothingMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get finNothingMatches;

  /// No description provided for @finBackToFilters.
  ///
  /// In en, this message translates to:
  /// **'Back to filters'**
  String get finBackToFilters;

  /// No description provided for @finSearchLedgers.
  ///
  /// In en, this message translates to:
  /// **'Search ledgers'**
  String get finSearchLedgers;

  /// Export subtitle part.
  ///
  /// In en, this message translates to:
  /// **'filtered'**
  String get finExportFiltered;

  /// Export subtitle part.
  ///
  /// In en, this message translates to:
  /// **'“{query}”'**
  String finExportSearch(String query);

  /// No description provided for @finExportColPaymentFor.
  ///
  /// In en, this message translates to:
  /// **'Payment For'**
  String get finExportColPaymentFor;

  /// No description provided for @finExportColPaymentFrom.
  ///
  /// In en, this message translates to:
  /// **'Payment From'**
  String get finExportColPaymentFrom;

  /// No description provided for @finExportColFromAccount.
  ///
  /// In en, this message translates to:
  /// **'From Account'**
  String get finExportColFromAccount;

  /// No description provided for @finExportColToAccount.
  ///
  /// In en, this message translates to:
  /// **'To Account'**
  String get finExportColToAccount;

  /// No description provided for @finExportColAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get finExportColAmount;

  /// No description provided for @finExportColCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get finExportColCode;

  /// No description provided for @finExportColName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get finExportColName;

  /// No description provided for @finExportColGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get finExportColGroup;

  /// Payment made ledger label (form, details, filter).
  ///
  /// In en, this message translates to:
  /// **'Payment for'**
  String get finPaymentFor;

  /// No description provided for @finPaymentFrom.
  ///
  /// In en, this message translates to:
  /// **'Payment from'**
  String get finPaymentFrom;

  /// No description provided for @finPaymentMode.
  ///
  /// In en, this message translates to:
  /// **'Payment mode'**
  String get finPaymentMode;

  /// No description provided for @finFromAccount.
  ///
  /// In en, this message translates to:
  /// **'From account'**
  String get finFromAccount;

  /// No description provided for @finToAccount.
  ///
  /// In en, this message translates to:
  /// **'To account'**
  String get finToAccount;

  /// No description provided for @finAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get finAmount;

  /// No description provided for @finDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get finDate;

  /// No description provided for @finDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get finDescription;

  /// No description provided for @finDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get finDetails;

  /// No description provided for @finPartyName.
  ///
  /// In en, this message translates to:
  /// **'Party name'**
  String get finPartyName;

  /// No description provided for @finAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get finAttachments;

  /// No description provided for @finCreditSalePayment.
  ///
  /// In en, this message translates to:
  /// **'Credit sale payment'**
  String get finCreditSalePayment;

  /// No description provided for @finAmountValueA11y.
  ///
  /// In en, this message translates to:
  /// **'Amount, {amount}'**
  String finAmountValueA11y(String amount);

  /// No description provided for @finTransferLineA11y.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {to}'**
  String finTransferLineA11y(String from, String to);

  /// No description provided for @finParticularsCount.
  ///
  /// In en, this message translates to:
  /// **'Particulars ({count})'**
  String finParticularsCount(int count);

  /// No description provided for @finSlip.
  ///
  /// In en, this message translates to:
  /// **'Slip'**
  String get finSlip;

  /// No description provided for @finDeletePayment.
  ///
  /// In en, this message translates to:
  /// **'Delete payment'**
  String get finDeletePayment;

  /// No description provided for @finDeleteTransfer.
  ///
  /// In en, this message translates to:
  /// **'Delete transfer'**
  String get finDeleteTransfer;

  /// Server slip name, stays English.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get finSlipPaymentReceipt;

  /// Server slip name, stays English.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get finSlipReceipt;

  /// Server slip name, stays English.
  ///
  /// In en, this message translates to:
  /// **'Internal transfer slip'**
  String get finSlipTransfer;

  /// No description provided for @finSlipA11y.
  ///
  /// In en, this message translates to:
  /// **'{slip} {no}, {amount}'**
  String finSlipA11y(String slip, String no, String amount);

  /// No description provided for @finSlipNotReady.
  ///
  /// In en, this message translates to:
  /// **'This slip isn’t ready yet.'**
  String get finSlipNotReady;

  /// No description provided for @finSlipLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the slip.'**
  String get finSlipLoadFailed;

  /// Delete passcode consequence line, payment made.
  ///
  /// In en, this message translates to:
  /// **'{amount} goes back into {account}.'**
  String finDeleteMadeLine(String amount, String account);

  /// No description provided for @finDeleteReceivedLine.
  ///
  /// In en, this message translates to:
  /// **'{amount} comes back out of {account}.'**
  String finDeleteReceivedLine(String amount, String account);

  /// No description provided for @finDeleteTransferLine.
  ///
  /// In en, this message translates to:
  /// **'{amount} moves back from {to} to {from}.'**
  String finDeleteTransferLine(String amount, String to, String from);

  /// Owner 2/12: the one warning line on a credit-sale payment delete.
  ///
  /// In en, this message translates to:
  /// **'{party}’s unpaid amount on {sale} won’t change.'**
  String finDeleteCreditSaleLine(String party, String sale);

  /// No description provided for @finDeleteCreditSaleNoSaleLine.
  ///
  /// In en, this message translates to:
  /// **'{party}’s unpaid amount won’t change.'**
  String finDeleteCreditSaleNoSaleLine(String party);

  /// Ends the delete passcode subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your passcode.'**
  String get finEnterPasscode;

  /// No description provided for @finDeletedTransactionToast.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted successfully.'**
  String get finDeletedTransactionToast;

  /// No description provided for @finDeletedTransferToast.
  ///
  /// In en, this message translates to:
  /// **'Money transfer deleted successfully.'**
  String get finDeletedTransferToast;

  /// No description provided for @finAlreadyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Already deleted.'**
  String get finAlreadyDeleted;

  /// No description provided for @finPaymentNotFound.
  ///
  /// In en, this message translates to:
  /// **'This payment is no longer available.'**
  String get finPaymentNotFound;

  /// No description provided for @finTransferNotFound.
  ///
  /// In en, this message translates to:
  /// **'This transfer is no longer available.'**
  String get finTransferNotFound;

  /// No description provided for @finPaymentLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading the payment'**
  String get finPaymentLoadingA11y;

  /// No description provided for @finTransferLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading the transfer'**
  String get finTransferLoadingA11y;

  /// No description provided for @finNewPaymentMade.
  ///
  /// In en, this message translates to:
  /// **'New payment made'**
  String get finNewPaymentMade;

  /// No description provided for @finEditPaymentMade.
  ///
  /// In en, this message translates to:
  /// **'Edit payment made'**
  String get finEditPaymentMade;

  /// No description provided for @finNewPaymentReceived.
  ///
  /// In en, this message translates to:
  /// **'New payment received'**
  String get finNewPaymentReceived;

  /// No description provided for @finEditPaymentReceived.
  ///
  /// In en, this message translates to:
  /// **'Edit payment received'**
  String get finEditPaymentReceived;

  /// No description provided for @finNewTransfer.
  ///
  /// In en, this message translates to:
  /// **'New transfer'**
  String get finNewTransfer;

  /// No description provided for @finEditTransfer.
  ///
  /// In en, this message translates to:
  /// **'Edit transfer'**
  String get finEditTransfer;

  /// No description provided for @finAmountInA11y.
  ///
  /// In en, this message translates to:
  /// **'Amount in {currency}'**
  String finAmountInA11y(String currency);

  /// No description provided for @finSelectPaymentFor.
  ///
  /// In en, this message translates to:
  /// **'Select payment for'**
  String get finSelectPaymentFor;

  /// No description provided for @finSelectPaymentFrom.
  ///
  /// In en, this message translates to:
  /// **'Select payment from'**
  String get finSelectPaymentFrom;

  /// Balance line under a money account picker.
  ///
  /// In en, this message translates to:
  /// **'Balance {money}'**
  String finBalance(String money);

  /// No description provided for @finPickerFieldA11y.
  ///
  /// In en, this message translates to:
  /// **'{label}, {value}'**
  String finPickerFieldA11y(String label, String value);

  /// No description provided for @finPickerNoneSelected.
  ///
  /// In en, this message translates to:
  /// **'none selected'**
  String get finPickerNoneSelected;

  /// No description provided for @finPickerBalanceA11y.
  ///
  /// In en, this message translates to:
  /// **'balance {money}'**
  String finPickerBalanceA11y(String money);

  /// No description provided for @finPickerAfterA11y.
  ///
  /// In en, this message translates to:
  /// **'after this {money}'**
  String finPickerAfterA11y(String money);

  /// Ledger picker row subtitle.
  ///
  /// In en, this message translates to:
  /// **'Code {code}'**
  String finCodeLine(String code);

  /// No description provided for @finParticulars.
  ///
  /// In en, this message translates to:
  /// **'Particulars'**
  String get finParticulars;

  /// No description provided for @finParticularName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get finParticularName;

  /// No description provided for @finParticularNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ice'**
  String get finParticularNamePlaceholder;

  /// No description provided for @finParticularDescription.
  ///
  /// In en, this message translates to:
  /// **'Description · optional'**
  String get finParticularDescription;

  /// No description provided for @finAddDetails.
  ///
  /// In en, this message translates to:
  /// **'Add details'**
  String get finAddDetails;

  /// No description provided for @finAddParticular.
  ///
  /// In en, this message translates to:
  /// **'Add particular'**
  String get finAddParticular;

  /// No description provided for @finTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get finTotalAmount;

  /// No description provided for @finParticularNameA11y.
  ///
  /// In en, this message translates to:
  /// **'Particular {index} name'**
  String finParticularNameA11y(int index);

  /// No description provided for @finParticularAmountA11y.
  ///
  /// In en, this message translates to:
  /// **'Particular {index} amount in {currency}'**
  String finParticularAmountA11y(int index, String currency);

  /// No description provided for @finParticularDescriptionA11y.
  ///
  /// In en, this message translates to:
  /// **'Particular {index} description'**
  String finParticularDescriptionA11y(int index);

  /// No description provided for @finRemoveNamedA11y.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String finRemoveNamedA11y(String name);

  /// No description provided for @finRemoveParticularA11y.
  ///
  /// In en, this message translates to:
  /// **'Remove particular {index}'**
  String finRemoveParticularA11y(int index);

  /// No description provided for @finCtaAddPayment.
  ///
  /// In en, this message translates to:
  /// **'Add payment · {amount}'**
  String finCtaAddPayment(String amount);

  /// No description provided for @finCtaUpdatePayment.
  ///
  /// In en, this message translates to:
  /// **'Update payment · {amount}'**
  String finCtaUpdatePayment(String amount);

  /// No description provided for @finCtaAddTransfer.
  ///
  /// In en, this message translates to:
  /// **'Add transfer · {amount}'**
  String finCtaAddTransfer(String amount);

  /// No description provided for @finCtaUpdateTransfer.
  ///
  /// In en, this message translates to:
  /// **'Update transfer · {amount}'**
  String finCtaUpdateTransfer(String amount);

  /// No description provided for @finUpdatePayment.
  ///
  /// In en, this message translates to:
  /// **'Update payment'**
  String get finUpdatePayment;

  /// No description provided for @finUpdateTransfer.
  ///
  /// In en, this message translates to:
  /// **'Update transfer'**
  String get finUpdateTransfer;

  /// No description provided for @finToastPaymentAddedFrom.
  ///
  /// In en, this message translates to:
  /// **'Payment added · {amount} from {account}'**
  String finToastPaymentAddedFrom(String amount, String account);

  /// No description provided for @finToastPaymentAddedInto.
  ///
  /// In en, this message translates to:
  /// **'Payment added · {amount} into {account}'**
  String finToastPaymentAddedInto(String amount, String account);

  /// No description provided for @finToastTransferAdded.
  ///
  /// In en, this message translates to:
  /// **'Transfer added · {amount} to {account}'**
  String finToastTransferAdded(String amount, String account);

  /// No description provided for @finToastPaymentUpdatedFrom.
  ///
  /// In en, this message translates to:
  /// **'Payment updated · {amount} from {account}'**
  String finToastPaymentUpdatedFrom(String amount, String account);

  /// No description provided for @finToastPaymentUpdatedInto.
  ///
  /// In en, this message translates to:
  /// **'Payment updated · {amount} into {account}'**
  String finToastPaymentUpdatedInto(String amount, String account);

  /// No description provided for @finToastTransferUpdated.
  ///
  /// In en, this message translates to:
  /// **'Transfer updated · {amount} to {account}'**
  String finToastTransferUpdated(String amount, String account);

  /// No description provided for @finAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Amount is required.'**
  String get finAmountRequired;

  /// No description provided for @finAmountAboveZero.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above 0.'**
  String get finAmountAboveZero;

  /// No description provided for @finPaymentForRequired.
  ///
  /// In en, this message translates to:
  /// **'Payment for is required.'**
  String get finPaymentForRequired;

  /// No description provided for @finPaymentFromRequired.
  ///
  /// In en, this message translates to:
  /// **'Payment from is required.'**
  String get finPaymentFromRequired;

  /// No description provided for @finPaymentModeRequired.
  ///
  /// In en, this message translates to:
  /// **'Payment mode is required.'**
  String get finPaymentModeRequired;

  /// No description provided for @finFromAccountRequired.
  ///
  /// In en, this message translates to:
  /// **'From account is required.'**
  String get finFromAccountRequired;

  /// No description provided for @finToAccountRequired.
  ///
  /// In en, this message translates to:
  /// **'To account is required.'**
  String get finToAccountRequired;

  /// No description provided for @finNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get finNameRequired;

  /// No description provided for @finFromToSame.
  ///
  /// In en, this message translates to:
  /// **'From and To must be different accounts.'**
  String get finFromToSame;

  /// No description provided for @finInsufficientBalance.
  ///
  /// In en, this message translates to:
  /// **'Insufficient balance for {name} account. Available: {available}, Requested: {requested}.'**
  String finInsufficientBalance(
    String name,
    String available,
    String requested,
  );

  /// After a create timed out; list = the list title.
  ///
  /// In en, this message translates to:
  /// **'Check {list} before trying again.'**
  String finCreateTimeout(String list);

  /// No description provided for @finLookupsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the accounts.'**
  String get finLookupsFailed;

  /// No description provided for @finNoAccountsYet.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get finNoAccountsYet;

  /// No description provided for @finAccountName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get finAccountName;

  /// No description provided for @finAccountNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter account name'**
  String get finAccountNamePlaceholder;

  /// No description provided for @finGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get finGroup;

  /// No description provided for @finGroupRequired.
  ///
  /// In en, this message translates to:
  /// **'Group is required.'**
  String get finGroupRequired;

  /// No description provided for @finLedgerGroupsLink.
  ///
  /// In en, this message translates to:
  /// **'Ledger groups'**
  String get finLedgerGroupsLink;

  /// Guide link and its PDF sheet title.
  ///
  /// In en, this message translates to:
  /// **'Accounting ledger groups'**
  String get finLedgerGroupsGuide;

  /// No description provided for @finAddAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get finAddAccount;

  /// No description provided for @finAccountNameTaken.
  ///
  /// In en, this message translates to:
  /// **'{name} already exists. Use another name.'**
  String finAccountNameTaken(String name);

  /// No description provided for @finAccountCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Financial account created successfully.'**
  String get finAccountCreatedToast;

  /// No description provided for @finAccountUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Financial account updated successfully.'**
  String get finAccountUpdatedToast;

  /// No description provided for @finAccountDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Financial account deleted successfully.'**
  String get finAccountDeletedToast;

  /// No description provided for @finEditAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get finEditAccount;

  /// No description provided for @finAccountGroupPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select account group'**
  String get finAccountGroupPlaceholder;

  /// No description provided for @finGroupFieldA11y.
  ///
  /// In en, this message translates to:
  /// **'Group, {value}'**
  String finGroupFieldA11y(String value);

  /// No description provided for @finUpdateAccount.
  ///
  /// In en, this message translates to:
  /// **'Update account'**
  String get finUpdateAccount;

  /// No description provided for @finDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get finDeleteAccount;

  /// No description provided for @finBackToAccountForm.
  ///
  /// In en, this message translates to:
  /// **'Back to the account form'**
  String get finBackToAccountForm;

  /// No description provided for @finConfirmPasscode.
  ///
  /// In en, this message translates to:
  /// **'Enter your 4-digit passcode to confirm.'**
  String get finConfirmPasscode;

  /// No description provided for @finExportFinancialAccounts.
  ///
  /// In en, this message translates to:
  /// **'Export financial accounts'**
  String get finExportFinancialAccounts;

  /// No description provided for @finSearchNameOrCode.
  ///
  /// In en, this message translates to:
  /// **'Search name or code'**
  String get finSearchNameOrCode;

  /// No description provided for @finAccountRowMeta.
  ///
  /// In en, this message translates to:
  /// **'{group} · Code {code}'**
  String finAccountRowMeta(String group, String code);

  /// No description provided for @finAccountRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, {group}, code {code}. Edit'**
  String finAccountRowA11y(String name, String group, String code);

  /// No description provided for @finAccountRowPlainA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, {group}, code {code}'**
  String finAccountRowPlainA11y(String name, String group, String code);

  /// No description provided for @finAccountsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account} other{{count} accounts}}'**
  String finAccountsCount(int count);

  /// No description provided for @finAccountsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No accounts match'**
  String get finAccountsNoMatch;

  /// No description provided for @finClearSearchAndFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear search and filter'**
  String get finClearSearchAndFilter;

  /// No description provided for @finAccountsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No financial accounts yet'**
  String get finAccountsEmptyTitle;

  /// No description provided for @finAccountsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Accounts you add show here.'**
  String get finAccountsEmptyBody;

  /// No description provided for @finFilterByGroup.
  ///
  /// In en, this message translates to:
  /// **'Filter by group'**
  String get finFilterByGroup;

  /// No description provided for @finSearchGroups.
  ///
  /// In en, this message translates to:
  /// **'Search groups'**
  String get finSearchGroups;

  /// No description provided for @finAnyGroup.
  ///
  /// In en, this message translates to:
  /// **'Any group'**
  String get finAnyGroup;

  /// Group section header (drawn in capitals).
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get finGroupTypeExpenses;

  /// No description provided for @finGroupTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get finGroupTypeIncome;

  /// No description provided for @finGroupTypeEquity.
  ///
  /// In en, this message translates to:
  /// **'Equity'**
  String get finGroupTypeEquity;

  /// No description provided for @finGroupTypeLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get finGroupTypeLiabilities;

  /// No description provided for @finGroupTypeAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get finGroupTypeAssets;

  /// No description provided for @finShowAccounts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 account} other{Show {count} accounts}}'**
  String finShowAccounts(int count);

  /// No description provided for @finShowAccountsNoCount.
  ///
  /// In en, this message translates to:
  /// **'Show accounts'**
  String get finShowAccountsNoCount;

  /// No description provided for @finNoAccountsInGroup.
  ///
  /// In en, this message translates to:
  /// **'No accounts in this group'**
  String get finNoAccountsInGroup;

  /// No description provided for @finNoGroupsMatch.
  ///
  /// In en, this message translates to:
  /// **'No groups match “{query}”'**
  String finNoGroupsMatch(String query);

  /// Owner 2/12: the accounts filter date range section.
  ///
  /// In en, this message translates to:
  /// **'Date created'**
  String get finDateCreated;

  /// No description provided for @finDateCreatedA11y.
  ///
  /// In en, this message translates to:
  /// **'Date created, {span}'**
  String finDateCreatedA11y(String span);

  /// Financial accounts filter sheet title (group and created date).
  ///
  /// In en, this message translates to:
  /// **'Filter accounts'**
  String get finFilterAccounts;

  /// Applied filter chip for the created-date range on Financial accounts.
  ///
  /// In en, this message translates to:
  /// **'Created {span}'**
  String finCreatedChip(String span);

  /// Financial accounts offline card body.
  ///
  /// In en, this message translates to:
  /// **'Financial accounts need a connection. Nothing is kept on this phone.'**
  String get finAccountsOfflineBody;

  /// Passcode sheet line when the account delete had no connection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. The account isn’t deleted.'**
  String get finAccountDeleteOffline;

  /// Voucher list offline card body, payments made and received.
  ///
  /// In en, this message translates to:
  /// **'Payments need a connection. Nothing is kept on this phone.'**
  String get finPaymentsOfflineBody;

  /// Voucher list offline card body, money transfers.
  ///
  /// In en, this message translates to:
  /// **'Money transfers need a connection. Nothing is kept on this phone.'**
  String get finTransfersOfflineBody;

  /// Voucher list error card title, payments made and received.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load payments'**
  String get finPaymentsErrorTitle;

  /// Voucher list error card title, money transfers.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load transfers'**
  String get finTransfersErrorTitle;

  /// Applied filter chip on Money transfers: the From account.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String finFilterChipFrom(String name);

  /// Applied filter chip on Money transfers: the To account.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String finFilterChipTo(String name);

  /// Voucher details offline card body, payments made and received.
  ///
  /// In en, this message translates to:
  /// **'Payments need a connection. Nothing is kept on this phone.'**
  String get finPaymentDetailOfflineBody;

  /// Voucher details offline card body, money transfers.
  ///
  /// In en, this message translates to:
  /// **'Money transfers need a connection. Nothing is kept on this phone.'**
  String get finTransferDetailOfflineBody;

  /// Inline notice body when re-reading a payment failed.
  ///
  /// In en, this message translates to:
  /// **'This payment may be out of date.'**
  String get finPaymentStaleBody;

  /// Inline notice body when re-reading a transfer failed.
  ///
  /// In en, this message translates to:
  /// **'This transfer may be out of date.'**
  String get finTransferStaleBody;

  /// Passcode sheet line when the payment delete had no connection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. The payment isn’t deleted.'**
  String get finPaymentDeleteOffline;

  /// Passcode sheet line when the transfer delete had no connection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. The transfer isn’t deleted.'**
  String get finTransferDeleteOffline;

  /// Voucher form: error sheet title when the server refuses an edit (409, e.g. a voucher behind an active loan charge). The body is the server's message.
  ///
  /// In en, this message translates to:
  /// **'Can’t update {no}'**
  String finCantUpdateTitle(String no);

  /// Hub quick action, first line of "New employee".
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get admNewEmployeeFirst;

  /// Hub quick action, second line.
  ///
  /// In en, this message translates to:
  /// **'employee'**
  String get admNewEmployeeSecond;

  /// Hub quick action and the Employees + button, screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'New employee'**
  String get admNewEmployeeA11y;

  /// Hub quick action, first line of "Edit business".
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get admEditBusinessFirst;

  /// Hub quick action, second line.
  ///
  /// In en, this message translates to:
  /// **'business'**
  String get admEditBusinessSecond;

  /// Hub quick action and the profile pencil, screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'Edit business profile'**
  String get admEditBusinessA11y;

  /// Hub row and the Business profile title.
  ///
  /// In en, this message translates to:
  /// **'Business profile'**
  String get admBusinessProfile;

  /// Hub row and the Employees title.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get admEmployees;

  /// Hub row and the Permissions title.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get admPermissions;

  /// Hub row and the Activity logs title.
  ///
  /// In en, this message translates to:
  /// **'Activity logs'**
  String get admActivityLogs;

  /// Hub card when no row is readable (critic 45).
  ///
  /// In en, this message translates to:
  /// **'You don’t have access to Administration'**
  String get admNoAccessTitle;

  /// No description provided for @admNoAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Ask the business owner to give your role access to administration.'**
  String get admNoAccessBody;

  /// Toast when a permission change sends the viewer back to Administration (critic 55).
  ///
  /// In en, this message translates to:
  /// **'You no longer have access to this screen.'**
  String get admAccessLost;

  /// Business profile header chip.
  ///
  /// In en, this message translates to:
  /// **'TIN {number}'**
  String admBizTin(String number);

  /// Business profile info row label.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get admBizAddress;

  /// No description provided for @admBizContactEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact email'**
  String get admBizContactEmail;

  /// No description provided for @admBizContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Contact phone'**
  String get admBizContactPhone;

  /// No description provided for @admBizCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get admBizCurrency;

  /// Currency row value, e.g. "Rwandan Franc (RWF)".
  ///
  /// In en, this message translates to:
  /// **'{name} ({code})'**
  String admBizCurrencyValue(String name, String code);

  /// No description provided for @admBizMomoCode.
  ///
  /// In en, this message translates to:
  /// **'Momo code'**
  String get admBizMomoCode;

  /// No description provided for @admBizMomoName.
  ///
  /// In en, this message translates to:
  /// **'Momo name'**
  String get admBizMomoName;

  /// Profile row, form field and hour sheet title.
  ///
  /// In en, this message translates to:
  /// **'Day ends at'**
  String get admBizDayEndsAt;

  /// Profile row and form chip section.
  ///
  /// In en, this message translates to:
  /// **'Credit category'**
  String get admBizCreditCategory;

  /// Credit category when none is set, and the first chip.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get admBizNone;

  /// Profile row value when empty.
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get admBizEmptyValue;

  /// No description provided for @admBizNoBusinessTitle.
  ///
  /// In en, this message translates to:
  /// **'No active business found'**
  String get admBizNoBusinessTitle;

  /// No description provided for @admBizNoBusinessBody.
  ///
  /// In en, this message translates to:
  /// **'There is no active business to display.'**
  String get admBizNoBusinessBody;

  /// No description provided for @admBizLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the business profile'**
  String get admBizLoadError;

  /// No description provided for @admBizOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'The business profile needs a connection. Nothing is kept on this phone.'**
  String get admBizOfflineBody;

  /// No description provided for @admBizFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Update business profile'**
  String get admBizFormTitle;

  /// Business form chevron, screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'Cancel and go back'**
  String get admBizCancelA11y;

  /// No description provided for @admBizLogoA11y.
  ///
  /// In en, this message translates to:
  /// **'Business logo. Change'**
  String get admBizLogoA11y;

  /// Business form field label.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get admBizFormName;

  /// No description provided for @admBizFormNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter business name'**
  String get admBizFormNameHint;

  /// No description provided for @admBizFormTin.
  ///
  /// In en, this message translates to:
  /// **'TIN number'**
  String get admBizFormTin;

  /// No description provided for @admBizFormTinHint.
  ///
  /// In en, this message translates to:
  /// **'Enter TIN number'**
  String get admBizFormTinHint;

  /// No description provided for @admBizFormAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get admBizFormAddress;

  /// No description provided for @admBizFormAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter business address'**
  String get admBizFormAddressHint;

  /// No description provided for @admBizFormEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact email address'**
  String get admBizFormEmail;

  /// No description provided for @admBizFormEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter contact email address'**
  String get admBizFormEmailHint;

  /// No description provided for @admBizFormPhone.
  ///
  /// In en, this message translates to:
  /// **'Contact phone number'**
  String get admBizFormPhone;

  /// No description provided for @admBizFormPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter contact phone number'**
  String get admBizFormPhoneHint;

  /// No description provided for @admBizFormMomoCode.
  ///
  /// In en, this message translates to:
  /// **'Momo code'**
  String get admBizFormMomoCode;

  /// No description provided for @admBizFormMomoCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Momo code'**
  String get admBizFormMomoCodeHint;

  /// No description provided for @admBizFormMomoName.
  ///
  /// In en, this message translates to:
  /// **'Momo name'**
  String get admBizFormMomoName;

  /// No description provided for @admBizFormMomoNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Momo name'**
  String get admBizFormMomoNameHint;

  /// No description provided for @admBizOperationCurrency.
  ///
  /// In en, this message translates to:
  /// **'Operation currency'**
  String get admBizOperationCurrency;

  /// No description provided for @admBizDayEndA11y.
  ///
  /// In en, this message translates to:
  /// **'Day ends at {time}. Change'**
  String admBizDayEndA11y(String time);

  /// Hour wheel, screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get admBizHourA11y;

  /// Hour sheet button, e.g. "Use 05:00".
  ///
  /// In en, this message translates to:
  /// **'Use {time}'**
  String admBizUseHour(String time);

  /// Business form sticky button.
  ///
  /// In en, this message translates to:
  /// **'Update business info'**
  String get admBizSave;

  /// No description provided for @admBizSaved.
  ///
  /// In en, this message translates to:
  /// **'Business info updated successfully.'**
  String get admBizSaved;

  /// No description provided for @admBizSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update the business profile.'**
  String get admBizSaveFailed;

  /// Business form toast when the logo upload fails (critic 17).
  ///
  /// In en, this message translates to:
  /// **'Couldn’t upload the logo. Nothing was saved.'**
  String get admLogoUploadFailed;

  /// Business form, 5xx with "duplicate key" (critic 14).
  ///
  /// In en, this message translates to:
  /// **'This TIN or email is already used by another business.'**
  String get admBizDuplicate;

  /// No description provided for @admBizErrName.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 3 characters long.'**
  String get admBizErrName;

  /// No description provided for @admBizErrTin.
  ///
  /// In en, this message translates to:
  /// **'TIN number must be at least 3 characters long.'**
  String get admBizErrTin;

  /// No description provided for @admBizErrAddress.
  ///
  /// In en, this message translates to:
  /// **'Address must be at least 3 characters long.'**
  String get admBizErrAddress;

  /// No description provided for @admBizErrEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get admBizErrEmail;

  /// No description provided for @admBizErrPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be at least 7 digits long.'**
  String get admBizErrPhone;

  /// No description provided for @admBizErrMomoCode.
  ///
  /// In en, this message translates to:
  /// **'Momo code is required.'**
  String get admBizErrMomoCode;

  /// No description provided for @admBizErrMomoName.
  ///
  /// In en, this message translates to:
  /// **'Momo name is required.'**
  String get admBizErrMomoName;

  /// Employees row and the Role permissions title.
  ///
  /// In en, this message translates to:
  /// **'Role permissions'**
  String get empRolePermissions;

  /// No description provided for @empSearch.
  ///
  /// In en, this message translates to:
  /// **'Search employees'**
  String get empSearch;

  /// Employees footer, from totalElements.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 employee} other{{count} employees}}'**
  String empCount(int count);

  /// No description provided for @empEmptyPeriod.
  ///
  /// In en, this message translates to:
  /// **'No employees in this period'**
  String get empEmptyPeriod;

  /// Employees with no search and All time (critic 39).
  ///
  /// In en, this message translates to:
  /// **'No employees yet'**
  String get empEmptyTitle;

  /// No description provided for @empClearSearchAndPeriod.
  ///
  /// In en, this message translates to:
  /// **'Clear search and period'**
  String get empClearSearchAndPeriod;

  /// No description provided for @empLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load employees'**
  String get empLoadError;

  /// No description provided for @empOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Employees need a connection. Nothing is kept on this phone.'**
  String get empOfflineBody;

  /// Employee row, screen reader; status is empA11yActive / empA11yInactive.
  ///
  /// In en, this message translates to:
  /// **'{name}, {roles}, {status}'**
  String empRowA11y(String name, String roles, String status);

  /// No description provided for @empRowLockedA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, {roles}, {status}, locked'**
  String empRowLockedA11y(String name, String roles, String status);

  /// No description provided for @empA11yActive.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get empA11yActive;

  /// No description provided for @empA11yInactive.
  ///
  /// In en, this message translates to:
  /// **'inactive'**
  String get empA11yInactive;

  /// No description provided for @empStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get empStatusActive;

  /// No description provided for @empStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get empStatusInactive;

  /// Red chip on employee rows (owner, 2/12, answer 4).
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get empLocked;

  /// Employee sheet Status value when locked.
  ///
  /// In en, this message translates to:
  /// **'{status} · Locked'**
  String empStatusWithLocked(String status);

  /// Employee row meta and sheet value with no roles.
  ///
  /// In en, this message translates to:
  /// **'No roles'**
  String get empRowNoRoles;

  /// No description provided for @empRowMeta.
  ///
  /// In en, this message translates to:
  /// **'{phone} · {roles}'**
  String empRowMeta(String phone, String roles);

  /// No description provided for @empFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get empFirstName;

  /// No description provided for @empLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get empLastName;

  /// No description provided for @empPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get empPhone;

  /// No description provided for @empRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get empRole;

  /// No description provided for @empRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get empRoles;

  /// No description provided for @empStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get empStatus;

  /// No description provided for @empEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get empEdit;

  /// No description provided for @empEditA11y.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String empEditA11y(String name);

  /// Employee sheet row and the access sheet title.
  ///
  /// In en, this message translates to:
  /// **'Manage business access'**
  String get empManageAccess;

  /// No description provided for @empLockAccount.
  ///
  /// In en, this message translates to:
  /// **'Lock account'**
  String get empLockAccount;

  /// No description provided for @empUnlockAccount.
  ///
  /// In en, this message translates to:
  /// **'Unlock account'**
  String get empUnlockAccount;

  /// No description provided for @empLockA11y.
  ///
  /// In en, this message translates to:
  /// **'Lock {name}’s account'**
  String empLockA11y(String name);

  /// No description provided for @empUnlockA11y.
  ///
  /// In en, this message translates to:
  /// **'Unlock {name}’s account'**
  String empUnlockA11y(String name);

  /// No description provided for @empDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete employee'**
  String get empDelete;

  /// 404 on edit, lock, unlock or delete (critic 47).
  ///
  /// In en, this message translates to:
  /// **'This employee was removed.'**
  String get empGone;

  /// No description provided for @empLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock {name}’s account?'**
  String empLockTitle(String name);

  /// No description provided for @empLockBody.
  ///
  /// In en, this message translates to:
  /// **'They can’t sign in until you unlock it. Enter your passcode.'**
  String get empLockBody;

  /// No description provided for @empUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock {name}’s account?'**
  String empUnlockTitle(String name);

  /// No description provided for @empUnlockBody.
  ///
  /// In en, this message translates to:
  /// **'They can sign in again. Enter your passcode.'**
  String get empUnlockBody;

  /// Under deleteNameTitle on the delete employee passcode sheet.
  ///
  /// In en, this message translates to:
  /// **'They lose access to the app and the POS. Enter your passcode.'**
  String get empDeleteBody;

  /// No description provided for @empLocking.
  ///
  /// In en, this message translates to:
  /// **'Locking'**
  String get empLocking;

  /// No description provided for @empUnlocking.
  ///
  /// In en, this message translates to:
  /// **'Unlocking'**
  String get empUnlocking;

  /// No description provided for @empLockedToast.
  ///
  /// In en, this message translates to:
  /// **'Account locked successfully.'**
  String get empLockedToast;

  /// No description provided for @empUnlockedToast.
  ///
  /// In en, this message translates to:
  /// **'Account unlocked successfully.'**
  String get empUnlockedToast;

  /// No description provided for @empDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Employee deleted successfully.'**
  String get empDeletedToast;

  /// No description provided for @empChangeOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Nothing was changed.'**
  String get empChangeOffline;

  /// No description provided for @empDeleteOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. The employee isn’t deleted.'**
  String get empDeleteOffline;

  /// No description provided for @empFormNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New employee'**
  String get empFormNewTitle;

  /// No description provided for @empFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Update employee'**
  String get empFormEditTitle;

  /// No description provided for @empPhonePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'0788 123 456'**
  String get empPhonePlaceholder;

  /// Employee form caps section header.
  ///
  /// In en, this message translates to:
  /// **'Employee role'**
  String get empRoleSection;

  /// No description provided for @empAdd.
  ///
  /// In en, this message translates to:
  /// **'Add employee'**
  String get empAdd;

  /// No description provided for @empUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update employee'**
  String get empUpdate;

  /// No description provided for @empErrFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name is required.'**
  String get empErrFirstName;

  /// No description provided for @empErrLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name is required.'**
  String get empErrLastName;

  /// No description provided for @empErrPhoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required.'**
  String get empErrPhoneEmpty;

  /// No description provided for @empErrPhoneChars.
  ///
  /// In en, this message translates to:
  /// **'Phone number can only contain digits, +, spaces and hyphens.'**
  String get empErrPhoneChars;

  /// No description provided for @empErrRoles.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one role.'**
  String get empErrRoles;

  /// No description provided for @empRolesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load roles'**
  String get empRolesLoadError;

  /// Employee form when the role list is empty (critic 47).
  ///
  /// In en, this message translates to:
  /// **'No roles yet. Add one in Role permissions.'**
  String get empNoRoles;

  /// No description provided for @empSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Employee saved successfully.'**
  String get empSavedToast;

  /// No description provided for @empUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Employee updated successfully.'**
  String get empUpdatedToast;

  /// 500 "User created but business assignment failed" (critic 21).
  ///
  /// In en, this message translates to:
  /// **'The account was created but couldn’t be added to this business. Contact Umo support.'**
  String get empCreatePartial;

  /// No description provided for @empHasAccess.
  ///
  /// In en, this message translates to:
  /// **'Has access'**
  String get empHasAccess;

  /// No description provided for @empWillGetAccess.
  ///
  /// In en, this message translates to:
  /// **'Will get access'**
  String get empWillGetAccess;

  /// No description provided for @empTapToGive.
  ///
  /// In en, this message translates to:
  /// **'Tap to give access'**
  String get empTapToGive;

  /// No description provided for @empAccessSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get empAccessSave;

  /// No description provided for @empAccessSaved.
  ///
  /// In en, this message translates to:
  /// **'Business assignments updated successfully.'**
  String get empAccessSaved;

  /// No description provided for @empAccessSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save business access. Try again.'**
  String get empAccessSaveFailed;

  /// No description provided for @empAccessLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load businesses'**
  String get empAccessLoadError;

  /// No description provided for @empAccessNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No businesses available'**
  String get empAccessNoneTitle;

  /// No description provided for @empAccessNoneBody.
  ///
  /// In en, this message translates to:
  /// **'There are no businesses to assign to this employee.'**
  String get empAccessNoneBody;

  /// Role permissions + button, screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'New role'**
  String get roleNew;

  /// No description provided for @roleRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, {description}. Permissions'**
  String roleRowA11y(String name, String description);

  /// Role permissions footer, from the list length.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 role} other{{count} roles}}'**
  String roleCount(int count);

  /// No description provided for @roleLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load roles'**
  String get roleLoadError;

  /// No description provided for @roleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No roles yet'**
  String get roleEmpty;

  /// No description provided for @roleCanOpenA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, can open'**
  String roleCanOpenA11y(String name);

  /// No description provided for @roleCantOpenA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, can’t open'**
  String roleCantOpenA11y(String name);

  /// No description provided for @roleAlsoA11y.
  ///
  /// In en, this message translates to:
  /// **'also {scopes}'**
  String roleAlsoA11y(String scopes);

  /// 404 on role details (critic 48).
  ///
  /// In en, this message translates to:
  /// **'This role no longer exists.'**
  String get roleGone;

  /// No description provided for @roleTreeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No permissions yet.'**
  String get roleTreeEmpty;

  /// No description provided for @roleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit role'**
  String get roleEdit;

  /// No description provided for @roleChangePermissions.
  ///
  /// In en, this message translates to:
  /// **'Change permissions'**
  String get roleChangePermissions;

  /// No description provided for @roleDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete role'**
  String get roleDelete;

  /// No description provided for @roleFormNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New role'**
  String get roleFormNewTitle;

  /// No description provided for @roleFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Update role'**
  String get roleFormEditTitle;

  /// No description provided for @roleNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Role name'**
  String get roleNameLabel;

  /// No description provided for @roleNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter role name'**
  String get roleNamePlaceholder;

  /// No description provided for @roleNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Role name is required.'**
  String get roleNameRequired;

  /// 500 with uk_role_name (critic 22).
  ///
  /// In en, this message translates to:
  /// **'A role with this name already exists.'**
  String get roleNameTaken;

  /// No description provided for @roleDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get roleDescriptionLabel;

  /// No description provided for @roleDescriptionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter role description'**
  String get roleDescriptionPlaceholder;

  /// No description provided for @roleDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Description is required.'**
  String get roleDescriptionRequired;

  /// No description provided for @roleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add role'**
  String get roleAdd;

  /// No description provided for @roleUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update role'**
  String get roleUpdate;

  /// No description provided for @roleAdded.
  ///
  /// In en, this message translates to:
  /// **'Role added successfully.'**
  String get roleAdded;

  /// No description provided for @roleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Role updated successfully.'**
  String get roleUpdated;

  /// No description provided for @roleDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the {name} role?'**
  String roleDeleteTitle(String name);

  /// No description provided for @roleDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your passcode.'**
  String get roleDeleteBody;

  /// No description provided for @roleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Role deleted successfully.'**
  String get roleDeleted;

  /// 500 with fk_role_user_role (critic 22).
  ///
  /// In en, this message translates to:
  /// **'This role is given to employees, so it can’t be deleted. Remove it from them first.'**
  String get roleInUse;

  /// Permissions caps section header.
  ///
  /// In en, this message translates to:
  /// **'Menu structure'**
  String get permMenuStructure;

  /// First child row of an expanded parent menu.
  ///
  /// In en, this message translates to:
  /// **'All of {name}'**
  String permAllOf(String name);

  /// Resource screen caps header for a role-policy menu.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get permRoles;

  /// Resource screen caps header for a user-policy menu.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get permUsers;

  /// No description provided for @permCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 permission} other{{count} permissions}}'**
  String permCount(int count);

  /// No description provided for @permSubjectRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, {count, plural, =1{1 permission} other{{count} permissions}}'**
  String permSubjectRowA11y(String name, int count);

  /// No description provided for @permNoSubjects.
  ///
  /// In en, this message translates to:
  /// **'No roles have this menu yet.'**
  String get permNoSubjects;

  /// No description provided for @permNoUsers.
  ///
  /// In en, this message translates to:
  /// **'No one has this menu yet.'**
  String get permNoUsers;

  /// Resource screen when the policy is neither role nor user (critic 49).
  ///
  /// In en, this message translates to:
  /// **'This menu has no role or user policy yet.'**
  String get permNoPolicy;

  /// No description provided for @permAssignRole.
  ///
  /// In en, this message translates to:
  /// **'Assign role'**
  String get permAssignRole;

  /// No description provided for @permAssignUser.
  ///
  /// In en, this message translates to:
  /// **'Assign user'**
  String get permAssignUser;

  /// No description provided for @permAssignRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign role to {name}'**
  String permAssignRoleTitle(String name);

  /// No description provided for @permAssignUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign user to {name}'**
  String permAssignUserTitle(String name);

  /// No description provided for @permPickRole.
  ///
  /// In en, this message translates to:
  /// **'Pick a role'**
  String get permPickRole;

  /// No description provided for @permPickUser.
  ///
  /// In en, this message translates to:
  /// **'Pick a person'**
  String get permPickUser;

  /// No description provided for @permAssignNamed.
  ///
  /// In en, this message translates to:
  /// **'Assign {name}'**
  String permAssignNamed(String name);

  /// No description provided for @permAllRolesAssigned.
  ///
  /// In en, this message translates to:
  /// **'All roles have been assigned.'**
  String get permAllRolesAssigned;

  /// No description provided for @permAllUsersAssigned.
  ///
  /// In en, this message translates to:
  /// **'Everyone has been assigned.'**
  String get permAllUsersAssigned;

  /// No description provided for @permRoleAssigned.
  ///
  /// In en, this message translates to:
  /// **'Role assigned to menu successfully.'**
  String get permRoleAssigned;

  /// No description provided for @permUserAssigned.
  ///
  /// In en, this message translates to:
  /// **'User assigned to menu successfully.'**
  String get permUserAssigned;

  /// No description provided for @permAssignFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t assign. Try again.'**
  String get permAssignFailed;

  /// Subject screen when the menu has no scopes.
  ///
  /// In en, this message translates to:
  /// **'No permissions available for this menu.'**
  String get permNoScopes;

  /// Assign on a menu with no scopes; nothing is sent (critic 49).
  ///
  /// In en, this message translates to:
  /// **'No scopes available for this menu.'**
  String get permNoScopesAssign;

  /// No description provided for @permAssigned.
  ///
  /// In en, this message translates to:
  /// **'Permission assigned successfully.'**
  String get permAssigned;

  /// No description provided for @permUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Permission unassigned successfully.'**
  String get permUnassigned;

  /// No description provided for @permUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update the permission.'**
  String get permUpdateFailed;

  /// Read-only scope glyph, screen reader.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get permOn;

  /// No description provided for @permOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get permOff;

  /// No description provided for @permLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load permissions'**
  String get permLoadError;

  /// No description provided for @permMenusEmpty.
  ///
  /// In en, this message translates to:
  /// **'No menus to show'**
  String get permMenusEmpty;

  /// Scope names in words (critic 10, 24).
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get permScopeRead;

  /// No description provided for @permScopeCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get permScopeCreate;

  /// No description provided for @permScopeUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get permScopeUpdate;

  /// No description provided for @permScopeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get permScopeDelete;

  /// No description provided for @permScopeExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get permScopeExport;

  /// No description provided for @permScopeViewActivityLogs.
  ///
  /// In en, this message translates to:
  /// **'View activity logs'**
  String get permScopeViewActivityLogs;

  /// No description provided for @permScopeLockAndUnlock.
  ///
  /// In en, this message translates to:
  /// **'Lock and unlock accounts'**
  String get permScopeLockAndUnlock;

  /// No description provided for @permScopeAddPermission.
  ///
  /// In en, this message translates to:
  /// **'Add permission'**
  String get permScopeAddPermission;

  /// No description provided for @permScopeRemovePermission.
  ///
  /// In en, this message translates to:
  /// **'Remove permission'**
  String get permScopeRemovePermission;

  /// No description provided for @permScopeManageUiElements.
  ///
  /// In en, this message translates to:
  /// **'Manage UI elements'**
  String get permScopeManageUiElements;

  /// No description provided for @actSearch.
  ///
  /// In en, this message translates to:
  /// **'Search activities'**
  String get actSearch;

  /// No description provided for @actFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter activity logs'**
  String get actFilterTitle;

  /// Under activityEmptyTitle when a search, filter or period is applied.
  ///
  /// In en, this message translates to:
  /// **'Try another word, filter or period.'**
  String get actEmptyBody;

  /// No description provided for @actClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear search and filters'**
  String get actClearAll;

  /// Text button on an http(s) change value (critic 27).
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get actPreview;

  /// No description provided for @actPreviewA11y.
  ///
  /// In en, this message translates to:
  /// **'Preview {field}'**
  String actPreviewA11y(String field);

  /// Title of the sheet that picks where the new business logo comes from (Camera, Photos, Files).
  ///
  /// In en, this message translates to:
  /// **'Business logo'**
  String get admLogoSheetTitle;

  /// Business profile: body of the notice shown when a refresh failed and the last loaded values stay on screen.
  ///
  /// In en, this message translates to:
  /// **'This profile may be out of date.'**
  String get admBizStaleBody;

  /// Screen-reader label of the business profile and form skeletons.
  ///
  /// In en, this message translates to:
  /// **'Loading the business profile'**
  String get admBizLoadingA11y;

  /// Screen-reader label of the Update employee form's skeleton while the employee is read (opened without the list row).
  ///
  /// In en, this message translates to:
  /// **'Loading the employee'**
  String get empFormLoadingA11y;

  /// Screen-reader label of the grey pills in the employee form's role row while the roles load.
  ///
  /// In en, this message translates to:
  /// **'Loading roles'**
  String get empRolesLoadingA11y;

  /// Screen-reader label of the placeholder cards in the Manage business access sheet while the businesses load.
  ///
  /// In en, this message translates to:
  /// **'Loading businesses'**
  String get empAccessLoadingA11y;

  /// Screen-reader label of the Employees list skeleton while page 1 loads.
  ///
  /// In en, this message translates to:
  /// **'Loading employees'**
  String get empLoadingA11y;

  /// Passcode sheet error when DELETE /auth/role fails for lack of a connection after the passcode was accepted.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. The role isn’t deleted.'**
  String get roleDeleteOffline;

  /// No description provided for @staffAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get staffAppsTitle;

  /// No description provided for @staffSomethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get staffSomethingWrong;

  /// No description provided for @staffOfflineNothingDeleted.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Nothing was deleted.'**
  String get staffOfflineNothingDeleted;

  /// No description provided for @staffOfflineNothingChanged.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Nothing was changed.'**
  String get staffOfflineNothingChanged;

  /// No description provided for @staffPasscodeCantUndo.
  ///
  /// In en, this message translates to:
  /// **'This can’t be undone. Enter your passcode.'**
  String get staffPasscodeCantUndo;

  /// No description provided for @staffValueTooLong.
  ///
  /// In en, this message translates to:
  /// **'One of the entries is too long.'**
  String get staffValueTooLong;

  /// No description provided for @staffUnknownCustomer.
  ///
  /// In en, this message translates to:
  /// **'Unknown customer'**
  String get staffUnknownCustomer;

  /// No description provided for @staffBusinessCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 business} other{{count} businesses}}'**
  String staffBusinessCount(int count);

  /// No description provided for @staffDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String staffDaysCount(int count);

  /// No description provided for @staffRecordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record} other{{count} records}}'**
  String staffRecordsCount(int count);

  /// No description provided for @staffSheetSub.
  ///
  /// In en, this message translates to:
  /// **'{sub} · {count}'**
  String staffSheetSub(String sub, int count);

  /// No description provided for @staffDueOn.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String staffDueOn(String date);

  /// No description provided for @staffAmountDue.
  ///
  /// In en, this message translates to:
  /// **'{amount} due'**
  String staffAmountDue(String amount);

  /// No description provided for @staffLimitLower.
  ///
  /// In en, this message translates to:
  /// **'limit {amount}'**
  String staffLimitLower(String amount);

  /// No description provided for @staffNextBilling.
  ///
  /// In en, this message translates to:
  /// **'Next billing {date}'**
  String staffNextBilling(String date);

  /// No description provided for @staffEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended {date}'**
  String staffEnded(String date);

  /// No description provided for @staffAutoRenewOn.
  ///
  /// In en, this message translates to:
  /// **'Auto-renew on'**
  String get staffAutoRenewOn;

  /// No description provided for @staffAutoRenewOff.
  ///
  /// In en, this message translates to:
  /// **'Auto-renew off'**
  String get staffAutoRenewOff;

  /// No description provided for @staffAutoRenewOnLower.
  ///
  /// In en, this message translates to:
  /// **'auto-renew on'**
  String get staffAutoRenewOnLower;

  /// No description provided for @staffAutoRenewOffLower.
  ///
  /// In en, this message translates to:
  /// **'auto-renew off'**
  String get staffAutoRenewOffLower;

  /// No description provided for @staffRemoveName.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String staffRemoveName(String name);

  /// No description provided for @staffBackTo.
  ///
  /// In en, this message translates to:
  /// **'Back to {name}'**
  String staffBackTo(String name);

  /// No description provided for @staffDotJoin.
  ///
  /// In en, this message translates to:
  /// **'{first} · {second}'**
  String staffDotJoin(String first, String second);

  /// No description provided for @staffHomeFiguresA11y.
  ///
  /// In en, this message translates to:
  /// **'Umo so far'**
  String get staffHomeFiguresA11y;

  /// No description provided for @staffHomeFigCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get staffHomeFigCustomers;

  /// No description provided for @staffHomeFigBusinesses.
  ///
  /// In en, this message translates to:
  /// **'Businesses'**
  String get staffHomeFigBusinesses;

  /// No description provided for @staffHomeFigBusinessesSub.
  ///
  /// In en, this message translates to:
  /// **'On Umo'**
  String get staffHomeFigBusinessesSub;

  /// No description provided for @staffHomeFigSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get staffHomeFigSubscriptions;

  /// No description provided for @staffHomeFigSubscriptionsSub.
  ///
  /// In en, this message translates to:
  /// **'Active · {count} on trial'**
  String staffHomeFigSubscriptionsSub(int count);

  /// No description provided for @staffHomeFigPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get staffHomeFigPayments;

  /// No description provided for @staffHomeFigFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 failed} other{{count} failed}}'**
  String staffHomeFigFailed(int count);

  /// No description provided for @staffHomeFigNoneFailed.
  ///
  /// In en, this message translates to:
  /// **'None failed'**
  String get staffHomeFigNoneFailed;

  /// No description provided for @staffHomeFigA11y.
  ///
  /// In en, this message translates to:
  /// **'{label}, {value}, {sub}'**
  String staffHomeFigA11y(String label, String value, String sub);

  /// No description provided for @staffHomeLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the figures'**
  String get staffHomeLoadErrorTitle;

  /// No description provided for @staffHomeNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get staffHomeNeedsAttention;

  /// No description provided for @staffHomeOverdueInvoices.
  ///
  /// In en, this message translates to:
  /// **'Overdue invoices'**
  String get staffHomeOverdueInvoices;

  /// No description provided for @staffHomeFailedPayments.
  ///
  /// In en, this message translates to:
  /// **'Failed payments'**
  String get staffHomeFailedPayments;

  /// No description provided for @staffHomeSuspendedCustomers.
  ///
  /// In en, this message translates to:
  /// **'Suspended customers'**
  String get staffHomeSuspendedCustomers;

  /// No description provided for @staffHomeAttentionA11y.
  ///
  /// In en, this message translates to:
  /// **'{label}, {count}'**
  String staffHomeAttentionA11y(String label, int count);

  /// No description provided for @staffHomeCaughtUpTitle.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get staffHomeCaughtUpTitle;

  /// No description provided for @staffHomeCaughtUpBody.
  ///
  /// In en, this message translates to:
  /// **'No overdue invoices, failed payments or suspended customers.'**
  String get staffHomeCaughtUpBody;

  /// No description provided for @staffHomeSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get staffHomeSubscriptions;

  /// No description provided for @staffHomeStatusA11y.
  ///
  /// In en, this message translates to:
  /// **'{status} subscriptions, {count}'**
  String staffHomeStatusA11y(String status, int count);

  /// No description provided for @staffHomeStatusSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'{status} subscriptions'**
  String staffHomeStatusSheetTitle(String status);

  /// No description provided for @staffHomeNewCustomers.
  ///
  /// In en, this message translates to:
  /// **'New customers'**
  String get staffHomeNewCustomers;

  /// No description provided for @staffHomeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get staffHomeSeeAll;

  /// No description provided for @staffHomeNewCustomerA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, {meta}, since {date}'**
  String staffHomeNewCustomerA11y(String name, String meta, String date);

  /// No description provided for @staffHomeLatestPayments.
  ///
  /// In en, this message translates to:
  /// **'Latest payments'**
  String get staffHomeLatestPayments;

  /// No description provided for @staffHomeOverdueSub.
  ///
  /// In en, this message translates to:
  /// **'Unpaid after their due date'**
  String get staffHomeOverdueSub;

  /// No description provided for @staffHomeFailedSub.
  ///
  /// In en, this message translates to:
  /// **'Payments that didn’t go through'**
  String get staffHomeFailedSub;

  /// No description provided for @staffHomeSuspendedSub.
  ///
  /// In en, this message translates to:
  /// **'Accounts on hold'**
  String get staffHomeSuspendedSub;

  /// No description provided for @staffHomeOpenCustomers.
  ///
  /// In en, this message translates to:
  /// **'Open Customers'**
  String get staffHomeOpenCustomers;

  /// No description provided for @staffHomeWontRenew.
  ///
  /// In en, this message translates to:
  /// **'Will not renew on its own'**
  String get staffHomeWontRenew;

  /// No description provided for @staffCustomersExport.
  ///
  /// In en, this message translates to:
  /// **'Export customers'**
  String get staffCustomersExport;

  /// No description provided for @staffCustomersSearch.
  ///
  /// In en, this message translates to:
  /// **'Search customers'**
  String get staffCustomersSearch;

  /// No description provided for @staffCustomersNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No customers match'**
  String get staffCustomersNoMatch;

  /// No description provided for @staffCustomersClearSearchFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear search and filters'**
  String get staffCustomersClearSearchFilters;

  /// No description provided for @staffCustomersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get staffCustomersEmptyTitle;

  /// No description provided for @staffCustomersErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load customers'**
  String get staffCustomersErrorTitle;

  /// No description provided for @staffCustomersErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the customers.'**
  String get staffCustomersErrorBody;

  /// No description provided for @staffCustomersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 customer} other{{count} customers}}'**
  String staffCustomersCount(int count);

  /// No description provided for @staffCustomersNoBusinesses.
  ///
  /// In en, this message translates to:
  /// **'No businesses'**
  String get staffCustomersNoBusinesses;

  /// No description provided for @staffCustomersBusinessesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Businesses unavailable'**
  String get staffCustomersBusinessesUnavailable;

  /// No description provided for @staffCustomersBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance {balances}'**
  String staffCustomersBalance(String balances);

  /// No description provided for @staffCustomerRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, {status}, {codes}, {businesses}, balance {balances}'**
  String staffCustomerRowA11y(
    String name,
    String status,
    String codes,
    String businesses,
    String balances,
  );

  /// No description provided for @staffCustomersFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter customers'**
  String get staffCustomersFilterTitle;

  /// No description provided for @staffCustomersAccountStatus.
  ///
  /// In en, this message translates to:
  /// **'Account status'**
  String get staffCustomersAccountStatus;

  /// No description provided for @staffCustomersCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get staffCustomersCurrency;

  /// No description provided for @staffCustomersShowResults.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get staffCustomersShowResults;

  /// No description provided for @staffCustomerRecordsOneOwner.
  ///
  /// In en, this message translates to:
  /// **'{count} customer records, one owner'**
  String staffCustomerRecordsOneOwner(int count);

  /// No description provided for @staffCustomerNoContactSaved.
  ///
  /// In en, this message translates to:
  /// **'No contact saved'**
  String get staffCustomerNoContactSaved;

  /// No description provided for @staffCustomerBalances.
  ///
  /// In en, this message translates to:
  /// **'Balances'**
  String get staffCustomerBalances;

  /// No description provided for @staffCustomerBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get staffCustomerBalance;

  /// No description provided for @staffCustomerLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit {amount}'**
  String staffCustomerLimit(String amount);

  /// No description provided for @staffCustomerBusinessesTitle.
  ///
  /// In en, this message translates to:
  /// **'Businesses · {count}'**
  String staffCustomerBusinessesTitle(int count);

  /// No description provided for @staffCustomerNoBusinesses.
  ///
  /// In en, this message translates to:
  /// **'No businesses on this account.'**
  String get staffCustomerNoBusinesses;

  /// No description provided for @staffCustomerSubscriptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions · {count}'**
  String staffCustomerSubscriptionsTitle(int count);

  /// No description provided for @staffCustomerSubscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get staffCustomerSubscriptionTitle;

  /// No description provided for @staffCustomerNoSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions.'**
  String get staffCustomerNoSubscriptions;

  /// No description provided for @staffCustomerLatestInvoices.
  ///
  /// In en, this message translates to:
  /// **'Latest invoices'**
  String get staffCustomerLatestInvoices;

  /// No description provided for @staffCustomerNoInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet.'**
  String get staffCustomerNoInvoices;

  /// No description provided for @staffCustomerLatestPayments.
  ///
  /// In en, this message translates to:
  /// **'Latest payments'**
  String get staffCustomerLatestPayments;

  /// No description provided for @staffCustomerNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments yet.'**
  String get staffCustomerNoPayments;

  /// No description provided for @staffCustomerContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get staffCustomerContacts;

  /// No description provided for @staffCustomerPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get staffCustomerPrimary;

  /// No description provided for @staffCustomerNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts saved.'**
  String get staffCustomerNoContacts;

  /// No description provided for @staffCustomerPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment methods'**
  String get staffCustomerPaymentMethods;

  /// No description provided for @staffCustomerNoPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'No payment methods saved.'**
  String get staffCustomerNoPaymentMethods;

  /// No description provided for @staffCustomerAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get staffCustomerAccount;

  /// No description provided for @staffCustomerAccountId.
  ///
  /// In en, this message translates to:
  /// **'Account ID'**
  String get staffCustomerAccountId;

  /// No description provided for @staffCustomerCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get staffCustomerCurrency;

  /// No description provided for @staffCustomerBillingAddress.
  ///
  /// In en, this message translates to:
  /// **'Billing address'**
  String get staffCustomerBillingAddress;

  /// No description provided for @staffCustomerShippingAddress.
  ///
  /// In en, this message translates to:
  /// **'Shipping address'**
  String get staffCustomerShippingAddress;

  /// No description provided for @staffCustomerSameAsBilling.
  ///
  /// In en, this message translates to:
  /// **'Same as billing'**
  String get staffCustomerSameAsBilling;

  /// No description provided for @staffCustomerSince.
  ///
  /// In en, this message translates to:
  /// **'Customer since'**
  String get staffCustomerSince;

  /// No description provided for @staffCustomerNoteFor.
  ///
  /// In en, this message translates to:
  /// **'Note · {code}'**
  String staffCustomerNoteFor(String code);

  /// No description provided for @staffCustomerBack.
  ///
  /// In en, this message translates to:
  /// **'Back to Customers'**
  String get staffCustomerBack;

  /// No description provided for @staffMethodMobileMoney.
  ///
  /// In en, this message translates to:
  /// **'Mobile money'**
  String get staffMethodMobileMoney;

  /// No description provided for @staffMethodCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get staffMethodCard;

  /// No description provided for @staffMethodBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get staffMethodBankTransfer;

  /// No description provided for @staffMethodExpires.
  ///
  /// In en, this message translates to:
  /// **'expires {date}'**
  String staffMethodExpires(String date);

  /// No description provided for @staffMethodDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get staffMethodDefault;

  /// No description provided for @staffMethodVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get staffMethodVerified;

  /// No description provided for @staffPlansSearch.
  ///
  /// In en, this message translates to:
  /// **'Search plans'**
  String get staffPlansSearch;

  /// No description provided for @staffPlansNew.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get staffPlansNew;

  /// No description provided for @staffPlansCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 plan} other{{count} plans}}'**
  String staffPlansCount(int count);

  /// No description provided for @staffPlansErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load plans'**
  String get staffPlansErrorTitle;

  /// No description provided for @staffPlansErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the plans.'**
  String get staffPlansErrorBody;

  /// No description provided for @staffPlansEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No plans yet'**
  String get staffPlansEmptyTitle;

  /// No description provided for @staffPlanTrialDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1-day trial} other{{count}-day trial}}'**
  String staffPlanTrialDays(int count);

  /// No description provided for @staffPlanNoTrial.
  ///
  /// In en, this message translates to:
  /// **'No trial'**
  String get staffPlanNoTrial;

  /// No description provided for @staffPlanRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, {type}, {cycle}, {price}, {status}, {trial}'**
  String staffPlanRowA11y(
    String name,
    String type,
    String cycle,
    String price,
    String status,
    String trial,
  );

  /// No description provided for @staffPlanBack.
  ///
  /// In en, this message translates to:
  /// **'Back to Plans'**
  String get staffPlanBack;

  /// No description provided for @staffPlanActions.
  ///
  /// In en, this message translates to:
  /// **'Plan actions'**
  String get staffPlanActions;

  /// No description provided for @staffPlanPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get staffPlanPublic;

  /// No description provided for @staffPlanNotPublic.
  ///
  /// In en, this message translates to:
  /// **'Not public'**
  String get staffPlanNotPublic;

  /// No description provided for @staffPlanCycleSetupFee.
  ///
  /// In en, this message translates to:
  /// **'{cycle} · Setup fee {amount}'**
  String staffPlanCycleSetupFee(String cycle, String amount);

  /// No description provided for @staffPlanCycleNoSetupFee.
  ///
  /// In en, this message translates to:
  /// **'{cycle} · No setup fee'**
  String staffPlanCycleNoSetupFee(String cycle);

  /// No description provided for @staffPlanCode.
  ///
  /// In en, this message translates to:
  /// **'Plan code'**
  String get staffPlanCode;

  /// No description provided for @staffPlanType.
  ///
  /// In en, this message translates to:
  /// **'Plan type'**
  String get staffPlanType;

  /// No description provided for @staffPlanBillingCycle.
  ///
  /// In en, this message translates to:
  /// **'Billing cycle'**
  String get staffPlanBillingCycle;

  /// No description provided for @staffPlanCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get staffPlanCurrency;

  /// No description provided for @staffPlanTrialPeriod.
  ///
  /// In en, this message translates to:
  /// **'Trial period'**
  String get staffPlanTrialPeriod;

  /// No description provided for @staffPlanMaxUsers.
  ///
  /// In en, this message translates to:
  /// **'Max users'**
  String get staffPlanMaxUsers;

  /// No description provided for @staffPlanMaxStorage.
  ///
  /// In en, this message translates to:
  /// **'Max storage'**
  String get staffPlanMaxStorage;

  /// No description provided for @staffPlanStorageGb.
  ///
  /// In en, this message translates to:
  /// **'{size} GB'**
  String staffPlanStorageGb(String size);

  /// No description provided for @staffPlanOrdering.
  ///
  /// In en, this message translates to:
  /// **'Ordering'**
  String get staffPlanOrdering;

  /// No description provided for @staffPlanPublicPlan.
  ///
  /// In en, this message translates to:
  /// **'Public plan'**
  String get staffPlanPublicPlan;

  /// No description provided for @staffPlanDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get staffPlanDescription;

  /// No description provided for @staffPlanTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms and conditions'**
  String get staffPlanTerms;

  /// No description provided for @staffPlanFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get staffPlanFeatures;

  /// No description provided for @staffPlanTiers.
  ///
  /// In en, this message translates to:
  /// **'Pricing tiers'**
  String get staffPlanTiers;

  /// No description provided for @staffPlanAddOns.
  ///
  /// In en, this message translates to:
  /// **'Add-ons'**
  String get staffPlanAddOns;

  /// No description provided for @staffPlanFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Features · {count}'**
  String staffPlanFeaturesTitle(int count);

  /// No description provided for @staffPlanFeatureMeta.
  ///
  /// In en, this message translates to:
  /// **'{type} · Order {order}'**
  String staffPlanFeatureMeta(String type, String order);

  /// No description provided for @staffPlanHighlighted.
  ///
  /// In en, this message translates to:
  /// **'Highlighted'**
  String get staffPlanHighlighted;

  /// No description provided for @staffPlanTiersTitle.
  ///
  /// In en, this message translates to:
  /// **'Pricing tiers · {count}'**
  String staffPlanTiersTitle(int count);

  /// No description provided for @staffPlanTierRange.
  ///
  /// In en, this message translates to:
  /// **'{min} – {max}'**
  String staffPlanTierRange(String min, String max);

  /// No description provided for @staffPlanTierFrom.
  ///
  /// In en, this message translates to:
  /// **'{min}+'**
  String staffPlanTierFrom(String min);

  /// No description provided for @staffPlanTierRangeA11y.
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max}'**
  String staffPlanTierRangeA11y(String min, String max);

  /// No description provided for @staffPlanTierFromA11y.
  ///
  /// In en, this message translates to:
  /// **'{min} or more'**
  String staffPlanTierFromA11y(String min);

  /// No description provided for @staffPlanAddOnsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add-ons · {count}'**
  String staffPlanAddOnsTitle(int count);

  /// No description provided for @staffPlanRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get staffPlanRecurring;

  /// No description provided for @staffPlanOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time'**
  String get staffPlanOneTime;

  /// No description provided for @staffPlanActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get staffPlanActive;

  /// No description provided for @staffPlanNotActive.
  ///
  /// In en, this message translates to:
  /// **'Not active'**
  String get staffPlanNotActive;

  /// No description provided for @staffPlanGone.
  ///
  /// In en, this message translates to:
  /// **'This plan no longer exists.'**
  String get staffPlanGone;

  /// No description provided for @staffPlanEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get staffPlanEdit;

  /// No description provided for @staffPlanDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete plan'**
  String get staffPlanDelete;

  /// No description provided for @staffPlanDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Plan deleted successfully.'**
  String get staffPlanDeletedToast;

  /// No description provided for @staffPlanFormUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update plan'**
  String get staffPlanFormUpdate;

  /// No description provided for @staffPlanFormParts.
  ///
  /// In en, this message translates to:
  /// **'Plan form parts'**
  String get staffPlanFormParts;

  /// No description provided for @staffPlanPartDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get staffPlanPartDetails;

  /// No description provided for @staffPlanPartFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features {count}'**
  String staffPlanPartFeatures(int count);

  /// No description provided for @staffPlanPartTiers.
  ///
  /// In en, this message translates to:
  /// **'Tiers {count}'**
  String staffPlanPartTiers(int count);

  /// No description provided for @staffPlanPartAddOns.
  ///
  /// In en, this message translates to:
  /// **'Add-ons {count}'**
  String staffPlanPartAddOns(int count);

  /// No description provided for @staffPlanPartHasErrors.
  ///
  /// In en, this message translates to:
  /// **'{part}, has errors'**
  String staffPlanPartHasErrors(String part);

  /// No description provided for @staffPlanName.
  ///
  /// In en, this message translates to:
  /// **'Plan name'**
  String get staffPlanName;

  /// No description provided for @staffPlanNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Plan name is required.'**
  String get staffPlanNameRequired;

  /// No description provided for @staffPlanTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Plan type is required.'**
  String get staffPlanTypeRequired;

  /// No description provided for @staffPlanCycleRequired.
  ///
  /// In en, this message translates to:
  /// **'Billing cycle is required.'**
  String get staffPlanCycleRequired;

  /// No description provided for @staffPlanCurrencyRequired.
  ///
  /// In en, this message translates to:
  /// **'Currency is required.'**
  String get staffPlanCurrencyRequired;

  /// No description provided for @staffPlanBasePrice.
  ///
  /// In en, this message translates to:
  /// **'Base price'**
  String get staffPlanBasePrice;

  /// No description provided for @staffPlanBasePriceIn.
  ///
  /// In en, this message translates to:
  /// **'Base price in {code}'**
  String staffPlanBasePriceIn(String code);

  /// No description provided for @staffPlanBasePriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Base price is required.'**
  String get staffPlanBasePriceRequired;

  /// No description provided for @staffPlanSetupFeeOptional.
  ///
  /// In en, this message translates to:
  /// **'Setup fee · optional'**
  String get staffPlanSetupFeeOptional;

  /// No description provided for @staffPlanSetupFeeIn.
  ///
  /// In en, this message translates to:
  /// **'Setup fee in {code}'**
  String staffPlanSetupFeeIn(String code);

  /// No description provided for @staffPlanAmountPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'amount'**
  String get staffPlanAmountPlaceholder;

  /// No description provided for @staffPlanTrialOptional.
  ///
  /// In en, this message translates to:
  /// **'Trial period · optional'**
  String get staffPlanTrialOptional;

  /// No description provided for @staffPlanDaysSuffix.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get staffPlanDaysSuffix;

  /// No description provided for @staffPlanMaxUsersOptional.
  ///
  /// In en, this message translates to:
  /// **'Max users · optional'**
  String get staffPlanMaxUsersOptional;

  /// No description provided for @staffPlanMaxStorageOptional.
  ///
  /// In en, this message translates to:
  /// **'Max storage · optional'**
  String get staffPlanMaxStorageOptional;

  /// No description provided for @staffPlanGbSuffix.
  ///
  /// In en, this message translates to:
  /// **'GB'**
  String get staffPlanGbSuffix;

  /// No description provided for @staffPlanStatusOptional.
  ///
  /// In en, this message translates to:
  /// **'Status · optional'**
  String get staffPlanStatusOptional;

  /// No description provided for @staffPlanDescriptionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'What the plan is for'**
  String get staffPlanDescriptionPlaceholder;

  /// No description provided for @staffPlanDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Description is required.'**
  String get staffPlanDescriptionRequired;

  /// No description provided for @staffPlanTermsOptional.
  ///
  /// In en, this message translates to:
  /// **'Terms and conditions · optional'**
  String get staffPlanTermsOptional;

  /// No description provided for @staffPlanTermsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter terms and conditions'**
  String get staffPlanTermsPlaceholder;

  /// No description provided for @staffPlanFeatureName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get staffPlanFeatureName;

  /// No description provided for @staffPlanFeatureNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Employees'**
  String get staffPlanFeatureNamePlaceholder;

  /// No description provided for @staffPlanFeatureNameA11y.
  ///
  /// In en, this message translates to:
  /// **'Feature {index} name'**
  String staffPlanFeatureNameA11y(int index);

  /// No description provided for @staffPlanFeatureFallback.
  ///
  /// In en, this message translates to:
  /// **'feature {index}'**
  String staffPlanFeatureFallback(int index);

  /// No description provided for @staffPlanFeatureType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get staffPlanFeatureType;

  /// No description provided for @staffPlanFeatureTypeOf.
  ///
  /// In en, this message translates to:
  /// **'Type of {name}'**
  String staffPlanFeatureTypeOf(String name);

  /// No description provided for @staffPlanFeatureNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Feature name is required.'**
  String get staffPlanFeatureNameRequired;

  /// No description provided for @staffPlanFeatureTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Feature type is required.'**
  String get staffPlanFeatureTypeRequired;

  /// No description provided for @staffPlanFeatureValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get staffPlanFeatureValue;

  /// No description provided for @staffPlanFeatureValuePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. 10'**
  String get staffPlanFeatureValuePlaceholder;

  /// No description provided for @staffPlanFeatureValueOf.
  ///
  /// In en, this message translates to:
  /// **'Value of {name}'**
  String staffPlanFeatureValueOf(String name);

  /// No description provided for @staffPlanFeatureOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get staffPlanFeatureOrder;

  /// No description provided for @staffPlanFeatureOrderOf.
  ///
  /// In en, this message translates to:
  /// **'Order of {name}'**
  String staffPlanFeatureOrderOf(String name);

  /// No description provided for @staffPlanFeatureValueRequired.
  ///
  /// In en, this message translates to:
  /// **'Feature value is required.'**
  String get staffPlanFeatureValueRequired;

  /// No description provided for @staffPlanHighlightName.
  ///
  /// In en, this message translates to:
  /// **'Highlight {name}'**
  String staffPlanHighlightName(String name);

  /// No description provided for @staffPlanNoFeatures.
  ///
  /// In en, this message translates to:
  /// **'No features yet.'**
  String get staffPlanNoFeatures;

  /// No description provided for @staffPlanAddFeature.
  ///
  /// In en, this message translates to:
  /// **'Add feature'**
  String get staffPlanAddFeature;

  /// No description provided for @staffPlanTierMin.
  ///
  /// In en, this message translates to:
  /// **'Min quantity'**
  String get staffPlanTierMin;

  /// No description provided for @staffPlanTierMaxOptional.
  ///
  /// In en, this message translates to:
  /// **'Max · optional'**
  String get staffPlanTierMaxOptional;

  /// No description provided for @staffPlanTierNoLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get staffPlanTierNoLimit;

  /// No description provided for @staffPlanTierMinA11y.
  ///
  /// In en, this message translates to:
  /// **'Tier {index} min quantity'**
  String staffPlanTierMinA11y(int index);

  /// No description provided for @staffPlanTierMaxA11y.
  ///
  /// In en, this message translates to:
  /// **'Tier {index} max quantity'**
  String staffPlanTierMaxA11y(int index);

  /// No description provided for @staffPlanTierRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove tier {index}'**
  String staffPlanTierRemove(int index);

  /// No description provided for @staffPlanTierMinError.
  ///
  /// In en, this message translates to:
  /// **'Min quantity must be at least 1.'**
  String get staffPlanTierMinError;

  /// No description provided for @staffPlanTierUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get staffPlanTierUnitPrice;

  /// No description provided for @staffPlanTierUnitPriceA11y.
  ///
  /// In en, this message translates to:
  /// **'Tier {index} unit price in {code}'**
  String staffPlanTierUnitPriceA11y(int index, String code);

  /// No description provided for @staffPlanTierUnitPriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Unit price is required.'**
  String get staffPlanTierUnitPriceRequired;

  /// No description provided for @staffPlanDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description · optional'**
  String get staffPlanDescriptionOptional;

  /// No description provided for @staffPlanTierDescriptionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Who this tier is for'**
  String get staffPlanTierDescriptionPlaceholder;

  /// No description provided for @staffPlanTierDescriptionA11y.
  ///
  /// In en, this message translates to:
  /// **'Tier {index} description'**
  String staffPlanTierDescriptionA11y(int index);

  /// No description provided for @staffPlanNoTiers.
  ///
  /// In en, this message translates to:
  /// **'No pricing tiers yet.'**
  String get staffPlanNoTiers;

  /// No description provided for @staffPlanAddTier.
  ///
  /// In en, this message translates to:
  /// **'Add tier'**
  String get staffPlanAddTier;

  /// No description provided for @staffPlanAddOnNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Extra POS device'**
  String get staffPlanAddOnNamePlaceholder;

  /// No description provided for @staffPlanAddOnNameA11y.
  ///
  /// In en, this message translates to:
  /// **'Add-on {index} name'**
  String staffPlanAddOnNameA11y(int index);

  /// No description provided for @staffPlanAddOnFallback.
  ///
  /// In en, this message translates to:
  /// **'add-on {index}'**
  String staffPlanAddOnFallback(int index);

  /// No description provided for @staffPlanAddOnNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Add-on name is required.'**
  String get staffPlanAddOnNameRequired;

  /// No description provided for @staffPlanAddOnPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get staffPlanAddOnPrice;

  /// No description provided for @staffPlanAddOnPriceA11y.
  ///
  /// In en, this message translates to:
  /// **'Price of {name} in {code}'**
  String staffPlanAddOnPriceA11y(String name, String code);

  /// No description provided for @staffPlanAddOnPriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Price is required.'**
  String get staffPlanAddOnPriceRequired;

  /// No description provided for @staffPlanAddOnDescriptionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'What it adds'**
  String get staffPlanAddOnDescriptionPlaceholder;

  /// No description provided for @staffPlanAddOnDescriptionA11y.
  ///
  /// In en, this message translates to:
  /// **'Description of {name}'**
  String staffPlanAddOnDescriptionA11y(String name);

  /// No description provided for @staffPlanAddOnRecurringA11y.
  ///
  /// In en, this message translates to:
  /// **'{name} is recurring'**
  String staffPlanAddOnRecurringA11y(String name);

  /// No description provided for @staffPlanAddOnActiveA11y.
  ///
  /// In en, this message translates to:
  /// **'{name} is active'**
  String staffPlanAddOnActiveA11y(String name);

  /// No description provided for @staffPlanNoAddOns.
  ///
  /// In en, this message translates to:
  /// **'No add-ons yet.'**
  String get staffPlanNoAddOns;

  /// No description provided for @staffPlanAddAddOn.
  ///
  /// In en, this message translates to:
  /// **'Add add-on'**
  String get staffPlanAddAddOn;

  /// No description provided for @staffPlanCreate.
  ///
  /// In en, this message translates to:
  /// **'Create plan'**
  String get staffPlanCreate;

  /// No description provided for @staffPlanCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Plan created successfully.'**
  String get staffPlanCreatedToast;

  /// No description provided for @staffPlanUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Plan updated successfully.'**
  String get staffPlanUpdatedToast;

  /// No description provided for @staffAppsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search applications'**
  String get staffAppsSearch;

  /// No description provided for @staffAppsNew.
  ///
  /// In en, this message translates to:
  /// **'New application'**
  String get staffAppsNew;

  /// No description provided for @staffAppsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 application} other{{count} applications}}'**
  String staffAppsCount(int count);

  /// No description provided for @staffAppsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load applications'**
  String get staffAppsErrorTitle;

  /// No description provided for @staffAppsErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the applications.'**
  String get staffAppsErrorBody;

  /// No description provided for @staffAppsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No applications yet'**
  String get staffAppsEmptyTitle;

  /// No description provided for @staffAppRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, code {code}, {platforms}'**
  String staffAppRowA11y(String name, String code, String platforms);

  /// No description provided for @staffAppCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get staffAppCode;

  /// No description provided for @staffAppLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get staffAppLinks;

  /// No description provided for @staffAppOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get staffAppOpenLink;

  /// No description provided for @staffAppVersions.
  ///
  /// In en, this message translates to:
  /// **'Versions'**
  String get staffAppVersions;

  /// No description provided for @staffAppEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit application'**
  String get staffAppEdit;

  /// No description provided for @staffAppDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete application'**
  String get staffAppDelete;

  /// No description provided for @staffAppName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get staffAppName;

  /// No description provided for @staffAppNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get staffAppNameRequired;

  /// No description provided for @staffAppCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Code is required.'**
  String get staffAppCodeRequired;

  /// No description provided for @staffAppPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get staffAppPlatform;

  /// No description provided for @staffAppPlatformRequired.
  ///
  /// In en, this message translates to:
  /// **'Platform is required.'**
  String get staffAppPlatformRequired;

  /// No description provided for @staffAppPlatformForLinkA11y.
  ///
  /// In en, this message translates to:
  /// **'Platform for link {index}'**
  String staffAppPlatformForLinkA11y(int index);

  /// No description provided for @staffAppLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get staffAppLink;

  /// No description provided for @staffAppLinkPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'https://'**
  String get staffAppLinkPlaceholder;

  /// No description provided for @staffAppLinkRequired.
  ///
  /// In en, this message translates to:
  /// **'Link is required.'**
  String get staffAppLinkRequired;

  /// No description provided for @staffAppLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a link that starts with https://'**
  String get staffAppLinkInvalid;

  /// No description provided for @staffAppAddLink.
  ///
  /// In en, this message translates to:
  /// **'Add link'**
  String get staffAppAddLink;

  /// No description provided for @staffAppRemoveLinkA11y.
  ///
  /// In en, this message translates to:
  /// **'Remove link {index}'**
  String staffAppRemoveLinkA11y(int index);

  /// No description provided for @staffAppFormUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update application'**
  String get staffAppFormUpdate;

  /// No description provided for @staffAppFormAdd.
  ///
  /// In en, this message translates to:
  /// **'Add application'**
  String get staffAppFormAdd;

  /// No description provided for @staffAppCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Application created successfully.'**
  String get staffAppCreatedToast;

  /// No description provided for @staffAppUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Application updated successfully.'**
  String get staffAppUpdatedToast;

  /// No description provided for @staffAppDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Application deleted successfully.'**
  String get staffAppDeletedToast;

  /// No description provided for @staffAppDeleteBlocked.
  ///
  /// In en, this message translates to:
  /// **'This application has versions or devices and can’t be deleted.'**
  String get staffAppDeleteBlocked;

  /// No description provided for @staffAppCodeTaken.
  ///
  /// In en, this message translates to:
  /// **'An application with this code already exists.'**
  String get staffAppCodeTaken;

  /// No description provided for @staffAppPlatformTaken.
  ///
  /// In en, this message translates to:
  /// **'Each platform can have only one link.'**
  String get staffAppPlatformTaken;

  /// No description provided for @staffVersionsSegmentsA11y.
  ///
  /// In en, this message translates to:
  /// **'Version rules'**
  String get staffVersionsSegmentsA11y;

  /// No description provided for @staffVersionPolicy.
  ///
  /// In en, this message translates to:
  /// **'Version policy'**
  String get staffVersionPolicy;

  /// No description provided for @staffVersionAllowance.
  ///
  /// In en, this message translates to:
  /// **'Version allowance'**
  String get staffVersionAllowance;

  /// No description provided for @staffVersionsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search versions'**
  String get staffVersionsSearch;

  /// No description provided for @staffVersionsBack.
  ///
  /// In en, this message translates to:
  /// **'Back to Applications'**
  String get staffVersionsBack;

  /// No description provided for @staffVersionBackToVersions.
  ///
  /// In en, this message translates to:
  /// **'Back to Versions'**
  String get staffVersionBackToVersions;

  /// No description provided for @staffVersionPoliciesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 version policy} other{{count} version policies}}'**
  String staffVersionPoliciesCount(int count);

  /// No description provided for @staffVersionAllowancesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 version allowance} other{{count} version allowances}}'**
  String staffVersionAllowancesCount(int count);

  /// No description provided for @staffVersionNoPolicies.
  ///
  /// In en, this message translates to:
  /// **'No version policies yet'**
  String get staffVersionNoPolicies;

  /// No description provided for @staffVersionNoAllowances.
  ///
  /// In en, this message translates to:
  /// **'No version allowances yet'**
  String get staffVersionNoAllowances;

  /// No description provided for @staffVersionAddPolicy.
  ///
  /// In en, this message translates to:
  /// **'Add version policy'**
  String get staffVersionAddPolicy;

  /// No description provided for @staffVersionAddAllowance.
  ///
  /// In en, this message translates to:
  /// **'Add version allowance'**
  String get staffVersionAddAllowance;

  /// No description provided for @staffVersionNewPolicy.
  ///
  /// In en, this message translates to:
  /// **'New version policy'**
  String get staffVersionNewPolicy;

  /// No description provided for @staffVersionNewAllowance.
  ///
  /// In en, this message translates to:
  /// **'New version allowance'**
  String get staffVersionNewAllowance;

  /// No description provided for @staffVersionUpdatePolicy.
  ///
  /// In en, this message translates to:
  /// **'Update version policy'**
  String get staffVersionUpdatePolicy;

  /// No description provided for @staffVersionUpdateAllowance.
  ///
  /// In en, this message translates to:
  /// **'Update version allowance'**
  String get staffVersionUpdateAllowance;

  /// No description provided for @staffVersionMinVersion.
  ///
  /// In en, this message translates to:
  /// **'Min version {version}'**
  String staffVersionMinVersion(String version);

  /// No description provided for @staffVersionVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String staffVersionVersion(String version);

  /// No description provided for @staffVersionPolicyLabel.
  ///
  /// In en, this message translates to:
  /// **'version policy {version}'**
  String staffVersionPolicyLabel(String version);

  /// No description provided for @staffVersionAllowanceLabel.
  ///
  /// In en, this message translates to:
  /// **'version allowance {version}'**
  String staffVersionAllowanceLabel(String version);

  /// No description provided for @staffVersionWhen.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String staffVersionWhen(String from, String to);

  /// No description provided for @staffVersionNoEnd.
  ///
  /// In en, this message translates to:
  /// **'no end'**
  String get staffVersionNoEnd;

  /// No description provided for @staffVersionRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{title}, {status}, {when}'**
  String staffVersionRowA11y(String title, String status, String when);

  /// No description provided for @staffVersionActiveLower.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get staffVersionActiveLower;

  /// No description provided for @staffVersionInactiveLower.
  ///
  /// In en, this message translates to:
  /// **'inactive'**
  String get staffVersionInactiveLower;

  /// No description provided for @staffVersionActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get staffVersionActive;

  /// No description provided for @staffVersionInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get staffVersionInactive;

  /// No description provided for @staffVersionMandatory.
  ///
  /// In en, this message translates to:
  /// **'Mandatory'**
  String get staffVersionMandatory;

  /// No description provided for @staffVersionNotMandatory.
  ///
  /// In en, this message translates to:
  /// **'Not mandatory'**
  String get staffVersionNotMandatory;

  /// No description provided for @staffVersionMinAcceptable.
  ///
  /// In en, this message translates to:
  /// **'Min acceptable version'**
  String get staffVersionMinAcceptable;

  /// No description provided for @staffVersionMinAcceptableRequired.
  ///
  /// In en, this message translates to:
  /// **'Min acceptable version is required.'**
  String get staffVersionMinAcceptableRequired;

  /// No description provided for @staffVersionExpression.
  ///
  /// In en, this message translates to:
  /// **'Version expression'**
  String get staffVersionExpression;

  /// No description provided for @staffVersionExpressionRequired.
  ///
  /// In en, this message translates to:
  /// **'Version expression is required.'**
  String get staffVersionExpressionRequired;

  /// No description provided for @staffVersionExpressionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a version like 2.2.4 or 2.2.*.'**
  String get staffVersionExpressionInvalid;

  /// No description provided for @staffVersionScope.
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get staffVersionScope;

  /// No description provided for @staffVersionScopeRequired.
  ///
  /// In en, this message translates to:
  /// **'Scope is required.'**
  String get staffVersionScopeRequired;

  /// No description provided for @staffVersionDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get staffVersionDevice;

  /// No description provided for @staffVersionUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get staffVersionUser;

  /// No description provided for @staffVersionPickDevice.
  ///
  /// In en, this message translates to:
  /// **'Pick a device'**
  String get staffVersionPickDevice;

  /// No description provided for @staffVersionPickUser.
  ///
  /// In en, this message translates to:
  /// **'Pick a user'**
  String get staffVersionPickUser;

  /// No description provided for @staffVersionDeviceRequired.
  ///
  /// In en, this message translates to:
  /// **'Device is required.'**
  String get staffVersionDeviceRequired;

  /// No description provided for @staffVersionUserRequired.
  ///
  /// In en, this message translates to:
  /// **'User is required.'**
  String get staffVersionUserRequired;

  /// No description provided for @staffVersionNotPicked.
  ///
  /// In en, this message translates to:
  /// **'not picked'**
  String get staffVersionNotPicked;

  /// No description provided for @staffVersionSearchDevices.
  ///
  /// In en, this message translates to:
  /// **'Search devices'**
  String get staffVersionSearchDevices;

  /// No description provided for @staffVersionSearchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search users'**
  String get staffVersionSearchUsers;

  /// No description provided for @staffVersionEffectiveFrom.
  ///
  /// In en, this message translates to:
  /// **'Effective from'**
  String get staffVersionEffectiveFrom;

  /// No description provided for @staffVersionEffectiveFromRequired.
  ///
  /// In en, this message translates to:
  /// **'Effective from date is required.'**
  String get staffVersionEffectiveFromRequired;

  /// No description provided for @staffVersionEffectiveTo.
  ///
  /// In en, this message translates to:
  /// **'Effective to'**
  String get staffVersionEffectiveTo;

  /// No description provided for @staffVersionEffectiveToOptional.
  ///
  /// In en, this message translates to:
  /// **'Effective to · optional'**
  String get staffVersionEffectiveToOptional;

  /// No description provided for @staffVersionPickDateTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and time'**
  String get staffVersionPickDateTime;

  /// No description provided for @staffVersionNotSet.
  ///
  /// In en, this message translates to:
  /// **'not set'**
  String get staffVersionNotSet;

  /// No description provided for @staffVersionNoEndDate.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get staffVersionNoEndDate;

  /// No description provided for @staffVersionNoEndDateLower.
  ///
  /// In en, this message translates to:
  /// **'no end date'**
  String get staffVersionNoEndDateLower;

  /// No description provided for @staffVersionStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get staffVersionStatus;

  /// No description provided for @staffVersionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get staffVersionNotes;

  /// No description provided for @staffVersionReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get staffVersionReason;

  /// No description provided for @staffVersionNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes · optional'**
  String get staffVersionNotesOptional;

  /// No description provided for @staffVersionReasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason · optional'**
  String get staffVersionReasonOptional;

  /// No description provided for @staffVersionNotesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter note'**
  String get staffVersionNotesPlaceholder;

  /// No description provided for @staffVersionReasonPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter reason'**
  String get staffVersionReasonPlaceholder;

  /// No description provided for @staffVersionActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get staffVersionActivate;

  /// No description provided for @staffVersionDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get staffVersionDeactivate;

  /// No description provided for @staffVersionDeletePolicy.
  ///
  /// In en, this message translates to:
  /// **'Delete version policy'**
  String get staffVersionDeletePolicy;

  /// No description provided for @staffVersionDeleteAllowance.
  ///
  /// In en, this message translates to:
  /// **'Delete version allowance'**
  String get staffVersionDeleteAllowance;

  /// No description provided for @staffVersionActivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Activate {label}?'**
  String staffVersionActivateTitle(String label);

  /// No description provided for @staffVersionDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {label}?'**
  String staffVersionDeactivateTitle(String label);

  /// No description provided for @staffVersionDeactivateBody.
  ///
  /// In en, this message translates to:
  /// **'It stops applying until you activate it again. Enter your passcode.'**
  String get staffVersionDeactivateBody;

  /// No description provided for @staffVersionActivateBody.
  ///
  /// In en, this message translates to:
  /// **'It applies again from its effective dates. Enter your passcode.'**
  String get staffVersionActivateBody;

  /// No description provided for @staffVersionPolicyCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Version policy created successfully.'**
  String get staffVersionPolicyCreatedToast;

  /// No description provided for @staffVersionPolicyUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Version policy updated successfully.'**
  String get staffVersionPolicyUpdatedToast;

  /// No description provided for @staffVersionPolicyDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Version policy deleted successfully.'**
  String get staffVersionPolicyDeletedToast;

  /// No description provided for @staffVersionPolicyActivatedToast.
  ///
  /// In en, this message translates to:
  /// **'Version policy activated successfully.'**
  String get staffVersionPolicyActivatedToast;

  /// No description provided for @staffVersionPolicyDeactivatedToast.
  ///
  /// In en, this message translates to:
  /// **'Version policy deactivated successfully.'**
  String get staffVersionPolicyDeactivatedToast;

  /// No description provided for @staffVersionAllowanceCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Version allowance created successfully.'**
  String get staffVersionAllowanceCreatedToast;

  /// No description provided for @staffVersionAllowanceUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Version allowance updated successfully.'**
  String get staffVersionAllowanceUpdatedToast;

  /// No description provided for @staffVersionAllowanceDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Version allowance deleted successfully.'**
  String get staffVersionAllowanceDeletedToast;

  /// No description provided for @staffVersionAllowanceActivatedToast.
  ///
  /// In en, this message translates to:
  /// **'Version allowance activated successfully.'**
  String get staffVersionAllowanceActivatedToast;

  /// No description provided for @staffVersionAllowanceDeactivatedToast.
  ///
  /// In en, this message translates to:
  /// **'Version allowance deactivated successfully.'**
  String get staffVersionAllowanceDeactivatedToast;

  /// No description provided for @staffDateTimeQuickDates.
  ///
  /// In en, this message translates to:
  /// **'Quick dates'**
  String get staffDateTimeQuickDates;

  /// No description provided for @staffDateTimeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get staffDateTimeTomorrow;

  /// No description provided for @staffDateTimeKeepsApplying.
  ///
  /// In en, this message translates to:
  /// **'Keeps applying'**
  String get staffDateTimeKeepsApplying;

  /// No description provided for @staffDateTimeDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get staffDateTimeDate;

  /// No description provided for @staffDateTimeTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get staffDateTimeTime;

  /// No description provided for @staffDateTimeHour.
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get staffDateTimeHour;

  /// No description provided for @staffDateTimeMinute.
  ///
  /// In en, this message translates to:
  /// **'Minute'**
  String get staffDateTimeMinute;

  /// No description provided for @staffDateTimeUseNoEnd.
  ///
  /// In en, this message translates to:
  /// **'Use no end date'**
  String get staffDateTimeUseNoEnd;

  /// No description provided for @staffDateTimeValue.
  ///
  /// In en, this message translates to:
  /// **'{date} · {time}'**
  String staffDateTimeValue(String date, String time);

  /// No description provided for @staffDateTimeRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{label}, {value}'**
  String staffDateTimeRowA11y(String label, String value);

  /// No description provided for @staffResourcesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search resources'**
  String get staffResourcesSearch;

  /// No description provided for @staffResourcesNew.
  ///
  /// In en, this message translates to:
  /// **'New resource'**
  String get staffResourcesNew;

  /// No description provided for @staffResourcesBack.
  ///
  /// In en, this message translates to:
  /// **'Back to Resources'**
  String get staffResourcesBack;

  /// No description provided for @staffResourcesDateAdded.
  ///
  /// In en, this message translates to:
  /// **'Date added'**
  String get staffResourcesDateAdded;

  /// No description provided for @staffResourcesDateAddedA11y.
  ///
  /// In en, this message translates to:
  /// **'Date added, {period}. Change'**
  String staffResourcesDateAddedA11y(String period);

  /// No description provided for @staffResourcesClearSearchDate.
  ///
  /// In en, this message translates to:
  /// **'Clear search and date'**
  String get staffResourcesClearSearchDate;

  /// No description provided for @staffResourcesNoneInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No resources added in this period'**
  String get staffResourcesNoneInPeriod;

  /// No description provided for @staffResourcesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No resources yet'**
  String get staffResourcesEmptyTitle;

  /// No description provided for @staffResourcesErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load resources'**
  String get staffResourcesErrorTitle;

  /// No description provided for @staffResourcesErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the resources.'**
  String get staffResourcesErrorBody;

  /// No description provided for @staffResourcesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 resource} other{{count} resources}}'**
  String staffResourcesCount(int count);

  /// No description provided for @staffResourceChildren.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 child} other{{count} children}}'**
  String staffResourceChildren(int count);

  /// No description provided for @staffResourceNoLink.
  ///
  /// In en, this message translates to:
  /// **'No link'**
  String get staffResourceNoLink;

  /// No description provided for @staffResourceNoLinkHash.
  ///
  /// In en, this message translates to:
  /// **'No link (#)'**
  String get staffResourceNoLinkHash;

  /// No description provided for @staffResourceRowA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, {meta}, {policy}'**
  String staffResourceRowA11y(String name, String meta, String policy);

  /// No description provided for @staffResourceChildA11y.
  ///
  /// In en, this message translates to:
  /// **'{name}, child of {parent}, {meta}'**
  String staffResourceChildA11y(String name, String parent, String meta);

  /// No description provided for @staffResourceShowChildren.
  ///
  /// In en, this message translates to:
  /// **'Show {count} child resources of {name}'**
  String staffResourceShowChildren(int count, String name);

  /// No description provided for @staffResourceHideChildren.
  ///
  /// In en, this message translates to:
  /// **'Hide {count} child resources of {name}'**
  String staffResourceHideChildren(int count, String name);

  /// No description provided for @staffResourceName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get staffResourceName;

  /// No description provided for @staffResourceParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get staffResourceParent;

  /// No description provided for @staffResourceType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get staffResourceType;

  /// No description provided for @staffResourceAlias.
  ///
  /// In en, this message translates to:
  /// **'Alias'**
  String get staffResourceAlias;

  /// No description provided for @staffResourcePolicyType.
  ///
  /// In en, this message translates to:
  /// **'Policy type'**
  String get staffResourcePolicyType;

  /// No description provided for @staffResourceIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get staffResourceIcon;

  /// No description provided for @staffResourceOrdering.
  ///
  /// In en, this message translates to:
  /// **'Ordering'**
  String get staffResourceOrdering;

  /// No description provided for @staffResourceDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get staffResourceDescription;

  /// No description provided for @staffResourcePermissionTypes.
  ///
  /// In en, this message translates to:
  /// **'Permission types'**
  String get staffResourcePermissionTypes;

  /// No description provided for @staffResourceEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit resource'**
  String get staffResourceEdit;

  /// No description provided for @staffResourceAddChild.
  ///
  /// In en, this message translates to:
  /// **'Add child resource'**
  String get staffResourceAddChild;

  /// No description provided for @staffResourceSwitchPolicy.
  ///
  /// In en, this message translates to:
  /// **'Switch policy type'**
  String get staffResourceSwitchPolicy;

  /// No description provided for @staffResourceDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete resource'**
  String get staffResourceDelete;

  /// No description provided for @staffResourceFormChild.
  ///
  /// In en, this message translates to:
  /// **'New child resource'**
  String get staffResourceFormChild;

  /// No description provided for @staffResourceFormUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update resource'**
  String get staffResourceFormUpdate;

  /// No description provided for @staffResourceFormAdd.
  ///
  /// In en, this message translates to:
  /// **'Add resource'**
  String get staffResourceFormAdd;

  /// No description provided for @staffResourceUnder.
  ///
  /// In en, this message translates to:
  /// **'Under {parent}'**
  String staffResourceUnder(String parent);

  /// No description provided for @staffResourceNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get staffResourceNameRequired;

  /// No description provided for @staffResourceTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Resource type is required.'**
  String get staffResourceTypeRequired;

  /// No description provided for @staffResourcePolicyTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Policy type is required.'**
  String get staffResourcePolicyTypeRequired;

  /// No description provided for @staffResourceAliasRequired.
  ///
  /// In en, this message translates to:
  /// **'Alias is required.'**
  String get staffResourceAliasRequired;

  /// No description provided for @staffResourceIconOptional.
  ///
  /// In en, this message translates to:
  /// **'Icon · optional'**
  String get staffResourceIconOptional;

  /// No description provided for @staffResourceOrderingError.
  ///
  /// In en, this message translates to:
  /// **'Ordering must be 0 or more.'**
  String get staffResourceOrderingError;

  /// No description provided for @staffResourceDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description · optional'**
  String get staffResourceDescriptionOptional;

  /// No description provided for @staffResourceDescriptionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter description'**
  String get staffResourceDescriptionPlaceholder;

  /// No description provided for @staffResourceAddedToast.
  ///
  /// In en, this message translates to:
  /// **'Resource added successfully.'**
  String get staffResourceAddedToast;

  /// No description provided for @staffResourceUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Resource updated successfully.'**
  String get staffResourceUpdatedToast;

  /// No description provided for @staffResourceDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Resource deleted successfully.'**
  String get staffResourceDeletedToast;

  /// No description provided for @staffResourceDeleteChildren.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Its 1 child resource moves to the top level.} other{Its {count} child resources move to the top level.}}'**
  String staffResourceDeleteChildren(int count);

  /// No description provided for @staffResourceSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch {name} to {type}?'**
  String staffResourceSwitchTitle(String name, String type);

  /// No description provided for @staffResourceSwitchBody.
  ///
  /// In en, this message translates to:
  /// **'Every permission on it is replaced. Enter your passcode.'**
  String get staffResourceSwitchBody;

  /// No description provided for @staffResourceSwitchWarning.
  ///
  /// In en, this message translates to:
  /// **'Switching the policy type replaces every permission on this resource with the ones below.'**
  String get staffResourceSwitchWarning;

  /// No description provided for @staffResourcePermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get staffResourcePermissions;

  /// No description provided for @staffResourceUsersPermissions.
  ///
  /// In en, this message translates to:
  /// **'Users and their permissions'**
  String get staffResourceUsersPermissions;

  /// No description provided for @staffResourceRolesPermissions.
  ///
  /// In en, this message translates to:
  /// **'Roles and their permissions'**
  String get staffResourceRolesPermissions;

  /// No description provided for @staffResourceAddUser.
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get staffResourceAddUser;

  /// No description provided for @staffResourceAddRole.
  ///
  /// In en, this message translates to:
  /// **'Add role'**
  String get staffResourceAddRole;

  /// No description provided for @staffResourceUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get staffResourceUser;

  /// No description provided for @staffResourceRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get staffResourceRole;

  /// No description provided for @staffResourceUserN.
  ///
  /// In en, this message translates to:
  /// **'User {index}'**
  String staffResourceUserN(int index);

  /// No description provided for @staffResourceRoleN.
  ///
  /// In en, this message translates to:
  /// **'Role {index}'**
  String staffResourceRoleN(int index);

  /// No description provided for @staffResourcePermissionsFor.
  ///
  /// In en, this message translates to:
  /// **'Permissions for {who}'**
  String staffResourcePermissionsFor(String who);

  /// No description provided for @staffResourceNothingToAssign.
  ///
  /// In en, this message translates to:
  /// **'Nothing to assign.'**
  String get staffResourceNothingToAssign;

  /// No description provided for @staffResourcePolicySwitchedToast.
  ///
  /// In en, this message translates to:
  /// **'Policy type switched successfully.'**
  String get staffResourcePolicySwitchedToast;

  /// No description provided for @staffPermTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission types'**
  String get staffPermTypesTitle;

  /// No description provided for @staffPermTypesOnlyOn.
  ///
  /// In en, this message translates to:
  /// **'Only on {resource}'**
  String staffPermTypesOnlyOn(String resource);

  /// No description provided for @staffPermTypesOnlyOnA11y.
  ///
  /// In en, this message translates to:
  /// **'Permission types only on {resource}'**
  String staffPermTypesOnlyOnA11y(String resource);

  /// No description provided for @staffPermTypesUmoStaff.
  ///
  /// In en, this message translates to:
  /// **'Umo staff'**
  String get staffPermTypesUmoStaff;

  /// No description provided for @staffPermTypesNone.
  ///
  /// In en, this message translates to:
  /// **'None yet.'**
  String get staffPermTypesNone;

  /// No description provided for @staffPermTypesNew.
  ///
  /// In en, this message translates to:
  /// **'New permission type'**
  String get staffPermTypesNew;

  /// No description provided for @staffPermTypesOn.
  ///
  /// In en, this message translates to:
  /// **'On {resource}'**
  String staffPermTypesOn(String resource);

  /// No description provided for @staffPermTypesName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get staffPermTypesName;

  /// No description provided for @staffPermTypesNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get staffPermTypesNameRequired;

  /// No description provided for @staffPermTypesNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be at most 45 characters.'**
  String get staffPermTypesNameTooLong;

  /// No description provided for @staffPermTypesDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This permission type already exists.'**
  String get staffPermTypesDuplicate;

  /// No description provided for @staffPermTypesSavedAs.
  ///
  /// In en, this message translates to:
  /// **'Saved as {code}'**
  String staffPermTypesSavedAs(String code);

  /// No description provided for @staffPermTypesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add permission type'**
  String get staffPermTypesAdd;

  /// No description provided for @staffPermTypesRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String staffPermTypesRemoveTitle(String name);

  /// No description provided for @staffPermTypesRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Every role and user loses it on {resource}. Enter your passcode.'**
  String staffPermTypesRemoveBody(String resource);

  /// No description provided for @staffPermTypesCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Permission type created successfully.'**
  String get staffPermTypesCreatedToast;

  /// No description provided for @staffPermTypesDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Permission type deleted successfully.'**
  String get staffPermTypesDeletedToast;

  /// No description provided for @staffPermTypesErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load permission types'**
  String get staffPermTypesErrorTitle;

  /// Screen-reader label of the Applications list skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading applications'**
  String get staffAppsLoadingA11y;

  /// Passcode sheet line when the application was already deleted.
  ///
  /// In en, this message translates to:
  /// **'This application no longer exists.'**
  String get staffAppGone;

  /// Application sheet: screen-reader label of a link's Open button.
  ///
  /// In en, this message translates to:
  /// **'Open {name} for {platform}'**
  String staffAppOpenForA11y(String name, String platform);

  /// Application form: inline message in place of the platform chips when the lookup failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load platforms'**
  String get staffAppPlatformsError;

  /// Application form: screen-reader label of a link's URL field.
  ///
  /// In en, this message translates to:
  /// **'Link {index}'**
  String staffAppLinkFieldA11y(int index);

  /// Screen-reader label of the Versions list skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading versions'**
  String get staffVersionsLoadingA11y;

  /// Versions screen: error card title.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load versions'**
  String get staffVersionsErrorTitle;

  /// Allowance row: the scope line, e.g. 'Device · Counter tablet 2'.
  ///
  /// In en, this message translates to:
  /// **'{scope} · {name}'**
  String staffVersionScopeTarget(String scope, String name);

  /// Screen-reader label of a version allowance row.
  ///
  /// In en, this message translates to:
  /// **'{title}, {scope} {name}, {status}, {when}'**
  String staffVersionAllowanceRowA11y(
    String title,
    String scope,
    String name,
    String status,
    String when,
  );

  /// Shown when the version policy was already deleted.
  ///
  /// In en, this message translates to:
  /// **'This version policy no longer exists.'**
  String get staffVersionPolicyGone;

  /// Shown when the version allowance was already deleted.
  ///
  /// In en, this message translates to:
  /// **'This version allowance no longer exists.'**
  String get staffVersionAllowanceGone;

  /// Passcode sheet busy label while a version rule is activated.
  ///
  /// In en, this message translates to:
  /// **'Activating'**
  String get staffVersionActivating;

  /// Passcode sheet busy label while a version rule is deactivated.
  ///
  /// In en, this message translates to:
  /// **'Deactivating'**
  String get staffVersionDeactivating;

  /// Device picker: screen-reader label of the skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading devices'**
  String get staffVersionDevicesLoadingA11y;

  /// User picker: screen-reader label of the skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading users'**
  String get staffVersionUsersLoadingA11y;

  /// Device picker: inline error.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load devices'**
  String get staffVersionDevicesError;

  /// User picker: inline error.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load users'**
  String get staffVersionUsersError;

  /// Device picker: nothing at all.
  ///
  /// In en, this message translates to:
  /// **'No devices yet'**
  String get staffVersionNoDevices;

  /// User picker: nothing at all.
  ///
  /// In en, this message translates to:
  /// **'No users yet'**
  String get staffVersionNoUsers;

  /// Device picker: no search results.
  ///
  /// In en, this message translates to:
  /// **'No devices match “{query}”'**
  String staffVersionDevicesNoMatch(String query);

  /// User picker: no search results.
  ///
  /// In en, this message translates to:
  /// **'No users match “{query}”'**
  String staffVersionUsersNoMatch(String query);

  /// Version policy form: Min acceptable version placeholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2.4.0'**
  String get staffVersionMinAcceptablePlaceholder;

  /// Version allowance form: Version expression placeholder (board copy).
  ///
  /// In en, this message translates to:
  /// **'e.g. 2.2.4 or 2.2.*'**
  String get staffVersionExpressionPlaceholder;

  /// Version allowance form: inline message in place of the Scope chips when the lookup failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load scopes'**
  String get staffVersionScopesError;

  /// Screen-reader label of the version form skeleton (edit opened cold).
  ///
  /// In en, this message translates to:
  /// **'Loading version'**
  String get staffVersionFormLoadingA11y;

  /// No description provided for @staffCustomersLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading customers'**
  String get staffCustomersLoadingA11y;

  /// No description provided for @staffCustomerLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading customer'**
  String get staffCustomerLoadingA11y;

  /// Customer details: the Businesses section header while the count loads or after it failed.
  ///
  /// In en, this message translates to:
  /// **'Businesses'**
  String get staffCustomerBusinesses;

  /// Customers export column: the owner's customer codes (names stay on the details screen).
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get staffCustomersColName;

  /// No description provided for @staffCustomersColCode.
  ///
  /// In en, this message translates to:
  /// **'Customer code'**
  String get staffCustomersColCode;

  /// No description provided for @staffCustomersColCreditLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get staffCustomersColCreditLimit;

  /// No description provided for @staffCustomersColNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get staffCustomersColNote;

  /// No description provided for @staffCustomersColStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get staffCustomersColStatus;

  /// No description provided for @staffPlanFormLoadingA11y.
  ///
  /// In en, this message translates to:
  /// **'Loading the plan form'**
  String get staffPlanFormLoadingA11y;

  /// No description provided for @staffPlanFormStatusA11y.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get staffPlanFormStatusA11y;

  /// No description provided for @staffPlanCurrencyA11y.
  ///
  /// In en, this message translates to:
  /// **'{code}, {name}'**
  String staffPlanCurrencyA11y(String code, String name);

  /// No description provided for @staffPlanPartFeaturesA11y.
  ///
  /// In en, this message translates to:
  /// **'Features, {count}'**
  String staffPlanPartFeaturesA11y(int count);

  /// No description provided for @staffPlanPartTiersA11y.
  ///
  /// In en, this message translates to:
  /// **'Tiers, {count}'**
  String staffPlanPartTiersA11y(int count);

  /// No description provided for @staffPlanPartAddOnsA11y.
  ///
  /// In en, this message translates to:
  /// **'Add-ons, {count}'**
  String staffPlanPartAddOnsA11y(int count);

  /// Screen-reader label of the Plans list skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading plans'**
  String get staffPlansLoadingA11y;

  /// Screen-reader label of the plan details skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading plan'**
  String get staffPlanLoadingA11y;

  /// Plan details: notice body when a refetch failed with the plan on screen.
  ///
  /// In en, this message translates to:
  /// **'This plan may be out of date.'**
  String get staffPlanRefreshStaleBody;

  /// Plan price card line when the plan has no billing cycle name.
  ///
  /// In en, this message translates to:
  /// **'Setup fee {amount}'**
  String staffPlanSetupFeeLine(String amount);

  /// Plan price card line when the plan has no billing cycle name and no setup fee.
  ///
  /// In en, this message translates to:
  /// **'No setup fee'**
  String get staffPlanNoSetupFee;

  /// Resources: a resource deleted elsewhere (404) on delete, switch policy type or a deep link.
  ///
  /// In en, this message translates to:
  /// **'This resource no longer exists.'**
  String get staffResourceGone;

  /// Screen-reader label of the Resources tree skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading resources'**
  String get staffResourcesLoadingA11y;

  /// Busy label in the passcode sheet while the policy type is switched.
  ///
  /// In en, this message translates to:
  /// **'Switching'**
  String get staffResourceSwitching;

  /// Screen-reader hint on the dimmed Switch policy type button.
  ///
  /// In en, this message translates to:
  /// **'Pick a different policy type'**
  String get staffResourceSwitchSameHint;

  /// Switch policy type: shown in place of the permission chips when the resource has no scopes.
  ///
  /// In en, this message translates to:
  /// **'No permission types on this resource yet.'**
  String get staffResourceNoScopes;

  /// Busy label in the passcode sheet while a permission type is removed.
  ///
  /// In en, this message translates to:
  /// **'Removing'**
  String get staffPermTypesRemoving;

  /// Remove permission type: it was already removed (404).
  ///
  /// In en, this message translates to:
  /// **'This permission type no longer exists.'**
  String get staffPermTypesGone;

  /// Screen-reader label of the permission types skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading permission types'**
  String get staffPermTypesLoadingA11y;

  /// Meta part on a Home subscription-status sheet row, after the plan and number. Lower case: it follows a ' · '.
  ///
  /// In en, this message translates to:
  /// **'next billing {date}'**
  String staffHomeNextBillingLower(String date);

  /// Meta part on a Home subscription-status sheet row without a next billing date whose end date is today or later.
  ///
  /// In en, this message translates to:
  /// **'ends {date}'**
  String staffHomeEndsLower(String date);

  /// Meta part on a Home subscription-status sheet row without a next billing date whose end date has passed.
  ///
  /// In en, this message translates to:
  /// **'ended {date}'**
  String staffHomeEndedLower(String date);

  /// Screen-reader status while a staff Home list sheet loads its first page.
  ///
  /// In en, this message translates to:
  /// **'Loading the list'**
  String get staffHomeListLoading;

  /// A staff Home list sheet whose list came back empty (the count changed since Home loaded).
  ///
  /// In en, this message translates to:
  /// **'Nothing here right now.'**
  String get staffHomeSheetEmpty;

  /// No description provided for @staffCustomerRefreshStaleBody.
  ///
  /// In en, this message translates to:
  /// **'This customer may be out of date.'**
  String get staffCustomerRefreshStaleBody;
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
