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

  @override
  String get accountLockedTitle => 'Your account is locked';

  @override
  String accountLockedBody(String phone) {
    return 'This happens after too many wrong tries, or when your business locks it. We can text a code to $phone to unlock it.';
  }

  @override
  String get accountLockedYourPhone => 'your phone';

  @override
  String get accountLockedCardTitle => 'Locked by your business?';

  @override
  String get accountLockedCardBody =>
      'The code won\'t work then. Ask the owner or a manager to unlock you from Administration › Employees.';

  @override
  String get accountLockedSendCode => 'Send unlock code';

  @override
  String get accountLockedNoConnectionBody =>
      'Umo needs a connection to send the code. Check Wi-Fi or mobile data.';

  @override
  String accountLockedCodeSubtitle(String phone) {
    return 'Enter the 6-digit code we sent to $phone to unlock your account.';
  }

  @override
  String firstSignInCodeSubtitle(String phone) {
    return 'First time on this account? We sent a 6-digit code to $phone to confirm it\'s you.';
  }

  @override
  String get firstSignInCodeNotSent => 'We couldn\'t send your code.';

  @override
  String get firstSignInCodeNotSentOffline =>
      'We couldn\'t send your code. Check Wi-Fi or mobile data, then try again.';

  @override
  String get firstSignInPasswordTitle => 'Choose your password';

  @override
  String get firstSignInPasswordSubtitle =>
      'It replaces the temporary one your business gave you.';

  @override
  String get firstSignInSavePassword => 'Save password';

  @override
  String get firstSignInSavingPassword => 'Saving password';

  @override
  String get firstSignInPasswordOffline =>
      'Your new password isn\'t saved yet. Check Wi-Fi or mobile data, then try again.';

  @override
  String get firstSignInPasscodeOffline =>
      'No internet connection. Your passcode isn\'t saved yet.';

  @override
  String get forgotPasswordTitle => 'Forgot your password?';

  @override
  String get forgotPasswordSubtitle =>
      'We\'ll text a code to the phone number on your account.';

  @override
  String get forgotPasswordSendCode => 'Send code';

  @override
  String get forgotPasswordNoConnectionBody =>
      'Umo needs a connection to reset your password. Check Wi-Fi or mobile data.';

  @override
  String forgotPasswordCodeSubtitle(String phone) {
    return 'Enter the 6-digit code we sent to $phone.';
  }

  @override
  String get forgotPasswordNewTitle => 'Choose a new password';

  @override
  String get forgotPasswordNewSubtitle =>
      'You\'ll sign in with it from now on. Your passcode doesn\'t change.';

  @override
  String get forgotPasswordSave => 'Save new password';

  @override
  String get forgotPasswordDoneTitle => 'Password changed';

  @override
  String get forgotPasswordDoneBody =>
      'Sign in with your new password. Other phones signed in to this account will be asked to sign in again.';

  @override
  String get noBusinessTitle => 'You\'re not in a business yet';

  @override
  String noBusinessBody(String phone) {
    return 'Ask your business owner or manager to add $phone as an employee in Umo. Then check again here.';
  }

  @override
  String noBusinessSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get noBusinessCheckAgain => 'Check again';

  @override
  String get noBusinessChecking => 'Checking';

  @override
  String get noBusinessStillNone =>
      'You\'re still not in a business. Check again once you\'ve been added.';

  @override
  String get noBusinessOffline =>
      'No internet connection. Check Wi-Fi or mobile data, then check again.';

  @override
  String get sessionExpirySheetLabel => 'Your sign-in is ending';

  @override
  String get sessionExpiryTitle => 'Still there?';

  @override
  String sessionExpiryBody(String time) {
    return 'Your sign-in ends in $time for security. Stay signed in to keep working; nothing you\'ve typed is lost.';
  }

  @override
  String get sessionExpiryProgressLabel => 'Time left';

  @override
  String sessionExpirySecondsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds left',
      one: '1 second left',
    );
    return '$_temp0';
  }

  @override
  String get sessionExpiryStay => 'Stay signed in';

  @override
  String get sessionExpiryNoConnectionBody =>
      'Umo needs a connection to keep you signed in. Check Wi-Fi or mobile data.';

  @override
  String get setupBusinessTitleFirst => 'About your business';

  @override
  String get setupAddAnotherBusiness => 'Add another business';

  @override
  String get setupBusinessTitleEdit => 'Edit business';

  @override
  String get setupLogoTitleEmpty => 'Add your logo';

  @override
  String get setupLogoTitleAdded => 'Logo added';

  @override
  String get setupLogoSubtitleEmpty =>
      'Optional. Shown on receipts and the POS; until then we use your initials.';

  @override
  String get setupLogoSubtitleAdded =>
      'Shown on receipts and the POS. Tap it to change or remove it.';

  @override
  String get setupLogoUploading => 'Uploading your logo…';

  @override
  String get setupLogoFailed =>
      'Couldn\'t upload the logo. Tap it to try again.';

  @override
  String get setupLogoA11yAdd => 'Add logo, optional';

  @override
  String get setupLogoA11yChange => 'Change logo';

  @override
  String get setupLogoSheetHeader =>
      'Square images look best. Up to 2 MB; we shrink bigger photos for you.';

  @override
  String get setupLogoTakePhoto => 'Take photo';

  @override
  String get setupLogoChoosePhoto => 'Choose from Photos';

  @override
  String get setupLogoRemove => 'Remove logo';

  @override
  String get setupBusinessNameLabel => 'Business name';

  @override
  String get setupTinLabel => 'TIN or registration number';

  @override
  String get setupTinHelp =>
      'The 9-digit TIN from RRA, or your RDB registration number.';

  @override
  String setupTinDuplicate(String name) {
    return '$name already uses this number. Each business needs its own.';
  }

  @override
  String get setupRemoveBusiness => 'Remove this business';

  @override
  String get setupNextContact => 'Next: contact and payments';

  @override
  String get setupContactTitle => 'Contact and payments';

  @override
  String get setupContactSubtitle =>
      'Printed on receipts so clients can reach and pay you.';

  @override
  String setupCopyFrom(String name) {
    return 'Copy from $name';
  }

  @override
  String setupCopiedFrom(String name) {
    return 'Copied from $name';
  }

  @override
  String get setupCopyFromBody =>
      'Phone, currency and MoMo. Address and email stay this business’s own.';

  @override
  String get setupCopiedBody => 'Change anything that is different here.';

  @override
  String get setupAddressLabel => 'Address';

  @override
  String get setupBusinessPhoneLabel => 'Business phone';

  @override
  String get setupEmailLabel => 'Email';

  @override
  String get setupEmailPlaceholder => 'name@business.rw';

  @override
  String get setupEmailHelp => 'Each business needs its own email.';

  @override
  String setupEmailDuplicate(String name) {
    return '$name already uses this email. Each business needs its own.';
  }

  @override
  String get setupCurrencyLabel => 'Currency';

  @override
  String get setupCurrencyMore => 'More';

  @override
  String get setupCurrencySheetTitle => 'Choose a currency';

  @override
  String get setupCurrencyFailed => 'Currencies didn\'t load.';

  @override
  String get setupMomoTitle => 'Mobile money (MoMo)';

  @override
  String get setupMomoCodeLabel => 'MoMo pay code';

  @override
  String get setupMomoCodePlaceholder => 'e.g. 182345';

  @override
  String get setupMomoNameLabel => 'MoMo account name';

  @override
  String get setupMomoNamePlaceholder => 'As registered with MTN or Airtel';

  @override
  String get setupMomoHelp =>
      'Printed on receipts so clients can pay you by MoMo.';

  @override
  String get setupSaveBusiness => 'Save business';

  @override
  String get setupListTitle => 'Your businesses';

  @override
  String get setupListSubtitle =>
      'Add every bar you run. Your plan is priced for all of them.';

  @override
  String setupListMeta(String tin, String address) {
    return 'TIN $tin · $address';
  }

  @override
  String setupListEditA11y(String name) {
    return 'Edit $name';
  }

  @override
  String get setupListFooter =>
      'Tap a business to edit it. After setup you switch between them from your profile.';

  @override
  String setupRemoved(String name) {
    return 'Removed $name';
  }

  @override
  String get setupUndo => 'Undo';

  @override
  String get setupChoosePlan => 'Choose a plan';

  @override
  String get setupSaveFailedLead => 'Not saved yet.';

  @override
  String get setupSaveFailedBody =>
      'Nothing you typed was lost. Check your connection and try again.';

  @override
  String get setupPlanSubtitle =>
      'You can change plan later from Administration.';

  @override
  String setupPricedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Priced for $count businesses',
      one: 'Priced for 1 business',
    );
    return '$_temp0';
  }

  @override
  String get setupEdit => 'Edit';

  @override
  String get setupEditBusinessesA11y => 'Edit businesses';

  @override
  String get setupPlansA11y => 'Plans';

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
    return '$days-day free trial';
  }

  @override
  String get setupCycleDay => 'day';

  @override
  String get setupCycleWeek => 'week';

  @override
  String get setupCycleMonth => 'month';

  @override
  String get setupCycleQuarter => 'quarter';

  @override
  String get setupCycleYear => 'year';

  @override
  String get setupSelectPlan => 'Select a plan';

  @override
  String setupContinueWith(String plan) {
    return 'Continue with $plan';
  }

  @override
  String get setupNoPlans =>
      'No plans are available right now. Try again later.';

  @override
  String get setupPriceFailed => 'The price didn\'t load.';

  @override
  String get setupReviewTrialTitle => 'Start your free trial';

  @override
  String get setupReviewPayTitle => 'Review and pay';

  @override
  String get setupReviewSubtitle => 'Check everything before you start.';

  @override
  String setupReviewBusinessCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count businesses',
      one: 'Business',
    );
    return '$_temp0';
  }

  @override
  String get setupReviewPlan => 'Plan';

  @override
  String get setupDueToday => 'Due today';

  @override
  String get setupTotalToday => 'Total today';

  @override
  String get setupWhatNext => 'What happens next';

  @override
  String get setupTimelineToday => 'Today';

  @override
  String get setupTimelineTodayRest => ' · full access, no payment';

  @override
  String get setupTimelineTrialEndRest => ' · the trial ends';

  @override
  String get setupTimelineAfterLead => 'After that, ';

  @override
  String setupTimelineAfterPriceMany(String price, int count) {
    return '$price for $count businesses';
  }

  @override
  String get setupTimelineAfterRest => ' through IremboPay to keep going';

  @override
  String get setupStartTrial => 'Start free trial';

  @override
  String setupPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String get setupPayFallback => 'Pay';

  @override
  String setupPayNowInstead(String amount) {
    return 'Pay $amount now instead';
  }

  @override
  String get setupIremboNote => 'You\'ll pay securely with IremboPay.';

  @override
  String get setupPaymentNotConfirmedLead => 'Payment not confirmed.';

  @override
  String get setupPaymentNotConfirmedBody =>
      'If you paid, wait a minute and tap Pay to check again.';

  @override
  String get setupStartFailedLead => 'Not started yet.';

  @override
  String get setupStartFailedBody =>
      'Nothing was charged. Check your connection and try again.';

  @override
  String get setupIremboA11y => 'IremboPay checkout';

  @override
  String get setupIremboTitle => 'IremboPay';

  @override
  String get setupIremboSecure => 'Secure page';

  @override
  String get setupIremboLoading => 'Opening IremboPay';

  @override
  String get setupIremboLoadFailedTitle => 'IremboPay didn\'t open';

  @override
  String get setupIremboLoadFailedBody =>
      'Check Wi-Fi or mobile data, then try again. You weren\'t charged.';

  @override
  String get setupConfirmingTitle => 'Confirming your payment';

  @override
  String get setupConfirmingBody =>
      'IremboPay usually answers in a few seconds. Don\'t pay again.';

  @override
  String get setupPayFailedTitle => 'Payment didn\'t go through';

  @override
  String setupPayFailedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You weren\'t charged. Your $count businesses are saved, so you can try again or pick another plan.',
      one: 'You weren\'t charged. Your business details are saved, so you can try again or pick another plan.',
    );
    return '$_temp0';
  }

  @override
  String setupTryAgainAmount(String amount) {
    return 'Try again · $amount';
  }

  @override
  String get setupChooseAnotherPlan => 'Choose another plan';

  @override
  String get setupActCompleting => 'Completing your onboarding';

  @override
  String setupActCreating(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Creating and activating your $count businesses',
      one: 'Creating and activating your business',
    );
    return '$_temp0';
  }

  @override
  String get setupActSubscription => 'Activating your subscription';

  @override
  String get setupActOptimizing =>
      'Optimizing your dashboard for peak performance';

  @override
  String get setupActReady => 'Getting everything ready for you';

  @override
  String get setupActFailedLead => 'Setup didn\'t finish.';

  @override
  String get setupActFailedBody =>
      'Nothing was lost. Check your connection and try again.';

  @override
  String get setupActPaidFailedLead =>
      'Payment received; setup didn\'t finish.';

  @override
  String get setupActPaidFailedBody =>
      'You won\'t be asked to pay again. Check your connection and try again.';

  @override
  String get setupToastTrialTitle => 'Free trial started';

  @override
  String setupToastTrialBody(String date) {
    return 'Full access until $date.';
  }

  @override
  String setupToastPaidTitle(String amount) {
    return 'Payment received · $amount';
  }

  @override
  String setupToastPaidBody(String number) {
    return 'Invoice $number is in Administration.';
  }

  @override
  String setupStepA11y(int step, int total) {
    return 'Business setup · step $step of $total';
  }

  @override
  String setupBusinessStepA11y(int number, int step, int total) {
    return 'Business $number · step $step of $total';
  }

  @override
  String get setupLoading => 'Loading your setup';

  @override
  String get setupOfflineBody =>
      'Umo needs a connection to set up your business. Check Wi-Fi or mobile data.';

  @override
  String get signInSubtitle =>
      'Use the phone number and password your business set up for you.';

  @override
  String get signInForgotPassword => 'Forgot password?';

  @override
  String get signInResetPassword => 'Reset password';

  @override
  String get signInSigningIn => 'Signing in';

  @override
  String get signInWrongPassword =>
      'That password doesn\'t match this phone number. Try again, or reset it.';

  @override
  String get signInFailedLead => 'Couldn\'t sign you in.';

  @override
  String get signInNewToUmo => 'New to Umo?';

  @override
  String get signInCreateAccount => 'Create an account';

  @override
  String signInOpening(String business) {
    return 'Opening $business';
  }

  @override
  String get signInOpeningUmo => 'Opening Umo';

  @override
  String get signInOpenFailedTitle => 'Couldn\'t open Umo';

  @override
  String get signUpNameTitle => 'What\'s your name?';

  @override
  String get signUpFirstNameLabel => 'First name';

  @override
  String get signUpLastNameLabel => 'Last name';

  @override
  String get signUpNameHelp => 'First and last name, as your staff know you.';

  @override
  String signUpNamePreview(String name) {
    return 'You’ll appear as $name.';
  }

  @override
  String get signUpNextPhone => 'Next: phone number';

  @override
  String get signUpPhoneTitle => 'Your phone number';

  @override
  String get signUpPhoneSubtitle =>
      'You\'ll sign in with it. We\'ll text a code to check it\'s yours.';

  @override
  String get signUpPhoneHint => 'A Rwandan mobile number, like 0788 123 456.';

  @override
  String get signUpNextPassword => 'Next: create a password';

  @override
  String get signUpPhoneTaken => 'This number already has an Umo account.';

  @override
  String get signUpSignInInstead => 'Sign in instead';

  @override
  String get signUpForgotPassword => 'Forgot your password?';

  @override
  String get signUpPasswordTitle => 'Choose a password';

  @override
  String get signUpPasswordSubtitle =>
      'You\'ll use it on this app and on the web portal.';

  @override
  String get signUpTerms =>
      'By continuing you agree to the Terms of Service and Privacy Policy.';

  @override
  String get signUpAgree => 'Agree and continue';

  @override
  String get signUpCreating => 'Creating your account';

  @override
  String get signUpNoConnectionBody =>
      'Umo needs a connection to create your account. Check Wi-Fi or mobile data.';

  @override
  String signUpCodeSubtitle(String phone) {
    return 'Enter the 6-digit code we sent to $phone to turn on your account.';
  }

  @override
  String get signUpChangeNumber => 'Change number';

  @override
  String get signUpNotSavedLead => 'Not saved yet.';

  @override
  String get signUpNotSavedBody =>
      'Nothing you typed was lost. Try again in a moment.';

  @override
  String get signUpOpenFailedLead => 'Couldn’t open your account.';

  @override
  String get signUpOpenFailedBody =>
      'Your passcode is saved. Try again in a moment.';

  @override
  String get signUpOpenOfflineBody =>
      'Your passcode is saved. Check Wi-Fi or mobile data, then try again.';

  @override
  String get splashLoading => 'Loading your account';

  @override
  String get splashErrorTitle => 'Couldn’t open your account';

  @override
  String unlockWelcomeBack(String name) {
    return 'Welcome back, $name';
  }

  @override
  String get unlockWelcomeBackNoName => 'Welcome back';

  @override
  String unlockSubtitle(String place) {
    return '$place · your POS passcode';
  }

  @override
  String get unlockSubtitleNoPlace => 'Your POS passcode';

  @override
  String unlockWrongPasscode(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wrong passcode. $count tries left.',
      one: 'Wrong passcode. 1 try left.',
    );
    return '$_temp0';
  }

  @override
  String get unlockTooManyTries => 'Too many wrong tries.';

  @override
  String get unlockLockedOutBody =>
      'For your security, the passcode is off until you sign in with your password.';

  @override
  String get unlockSignInWithPassword => 'Sign in with password';

  @override
  String get unlockForgotPasscode => 'Forgot passcode?';

  @override
  String get unlockUsePassword => 'Use password';

  @override
  String get unlockChecking => 'Checking your passcode';

  @override
  String get unlockNoConnectionBody =>
      'Umo needs a connection to check your passcode. Check Wi-Fi or mobile data.';

  @override
  String get unlockResetSheetLabel => 'Reset your passcode';

  @override
  String get unlockResetSheetTitle => 'Reset your passcode?';

  @override
  String unlockResetSheetBody(String phone) {
    return 'We\'ll text a 6-digit code to $phone. Your password doesn\'t change.';
  }

  @override
  String get unlockSendCode => 'Send code';

  @override
  String get unlockSendNoConnectionBody =>
      'Umo needs a connection to send the code. Check Wi-Fi or mobile data.';

  @override
  String unlockOtpSubtitle(String phone) {
    return 'Enter the 6-digit code we sent to $phone to choose a new passcode.';
  }

  @override
  String get unlockNewPasscodeTitle => 'Choose a new passcode';

  @override
  String get unlockNewPasscodeSubtitle =>
      '4 digits you haven’t used here before.';

  @override
  String get unlockPasscodeMismatch =>
      'Those didn’t match. Choose your new passcode again.';

  @override
  String get unlockUnlockedTitle => 'Unlocked';

  @override
  String get unlockPasscodeChangedTitle => 'Passcode changed';

  @override
  String unlockOpening(String place) {
    return 'Opening $place';
  }

  @override
  String get unlockOpeningNoPlace => 'Opening Umo';

  @override
  String get unlockLoadFailedLead => 'Couldn’t open Umo.';

  @override
  String get unlockLoadNoConnectionBody =>
      'Umo needs a connection to finish unlocking. Check Wi-Fi or mobile data.';

  @override
  String get unlockYourPhone => 'your phone';

  @override
  String get welcomeHeadline => 'Your bar, in your pocket.';

  @override
  String get welcomeSubtitle =>
      'Sales, stock, money and reports for your business, wherever you are.';

  @override
  String get welcomeGetStarted => 'Get started';

  @override
  String welcomeLanguageButtonA11y(String language) {
    return 'Language: $language';
  }

  @override
  String get welcomeLanguageTitle => 'Language';

  @override
  String setupActPaidServerBody(String message) {
    return '$message You won\'t be asked to pay again.';
  }

  @override
  String get authKeyboardDone => 'Done';

  @override
  String get authPreviousField => 'Previous field';

  @override
  String get authNextField => 'Next field';

  @override
  String get signUpPasscodeOfflineBody =>
      'Your passcode isn’t saved yet. Check Wi-Fi or mobile data, then try again.';

  @override
  String labelValueA11y(String label, String value) {
    return '$label, $value';
  }

  @override
  String get retry => 'Retry';

  @override
  String get listLoadingMore => 'Loading more';

  @override
  String get listLoadMoreFailed => 'Couldn’t load more.';

  @override
  String get discardPrompt => 'You have changes that aren\'t saved.';

  @override
  String get discardChanges => 'Discard changes';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get tabBarA11y => 'Main';

  @override
  String get titleNewPurchase => 'New purchase';

  @override
  String get titlePaymentMade => 'Payment made';

  @override
  String get titleClientLoans => 'Client loans';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String homeGreetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String homeSwitchBusinessA11y(String business) {
    return '$business. Switch business';
  }

  @override
  String homeOutOfStockButtonA11y(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Out of stock, $count products',
      one: 'Out of stock, 1 product',
    );
    return '$_temp0';
  }

  @override
  String get homeQuickActionsA11y => 'Quick actions';

  @override
  String get homeQuickOpenTabsFirst => 'Open';

  @override
  String get homeQuickOpenTabsSecond => 'tabs';

  @override
  String get homeQuickNewPurchaseFirst => 'New';

  @override
  String get homeQuickNewPurchaseSecond => 'purchase';

  @override
  String get homeQuickPaymentMadeFirst => 'Payment';

  @override
  String get homeQuickPaymentMadeSecond => 'made';

  @override
  String get homeQuickClientLoansFirst => 'Client';

  @override
  String get homeQuickClientLoansSecond => 'loans';

  @override
  String get homeQuickOpenTabsA11y => 'Open tabs';

  @override
  String homeQuickOpenTabsCountA11y(int count) {
    return 'Open tabs, $count';
  }

  @override
  String get homeQuickNewPurchaseA11y => 'New purchase';

  @override
  String get homeQuickPaymentMadeA11y => 'Record a payment made';

  @override
  String get homeQuickClientLoansA11y => 'Client loans';

  @override
  String get homeSalesTitleToday => 'Today’s sales';

  @override
  String get homeSalesTitleYesterday => 'Yesterday’s sales';

  @override
  String get homeSalesTitle => 'Sales';

  @override
  String get homeTotalSales => 'Total sales';

  @override
  String get homePaid => 'Paid';

  @override
  String get homeCredits => 'Credits';

  @override
  String get homeCreditPayments => 'Credit payments';

  @override
  String homeFigureA11y(String label, String amount) {
    return '$label, $amount. Show breakdown';
  }

  @override
  String get homePaymentMethods => 'Payment methods';

  @override
  String homeShareOfPaid(String share) {
    return '$share of paid';
  }

  @override
  String homePaymentMethodsListA11y(String items) {
    return 'By payment method: $items';
  }

  @override
  String homePaymentMethodRowA11y(String name, String amount, String share) {
    return '$name, $amount, $share of paid. Show categories';
  }

  @override
  String get homeNoPayments => 'No payments received in this period';

  @override
  String get homeServers => 'Servers';

  @override
  String homeServerCredits(String amount) {
    return 'Credits $amount';
  }

  @override
  String homeServerSales(String amount) {
    return 'Sales $amount';
  }

  @override
  String get homeNoSalesRecorded => 'No sales recorded in this period';

  @override
  String homeMinusA11y(String amount) {
    return 'minus $amount';
  }

  @override
  String homePlusA11y(String amount) {
    return 'plus $amount';
  }

  @override
  String get homeNoneA11y => 'none';

  @override
  String get homeLoadingA11y => 'Loading figures';

  @override
  String get homeEmptyTitleToday => 'No sales yet today';

  @override
  String get homeEmptyTitlePeriod => 'No sales in this period';

  @override
  String get homeEmptyBody =>
      'Sales show up here as your servers ring them up on the POS: totals, payment methods and each server\'s takings.';

  @override
  String get homeAddProducts => 'Add your products';

  @override
  String get homeOfflineBody =>
      'Umo needs a connection to show your figures. Earlier numbers aren\'t kept on this phone, so you never act on old ones.';

  @override
  String get homeErrorTitle => 'Couldn\'t load your figures';

  @override
  String get homeErrorBody =>
      'The server didn\'t answer. Your sales are safe on the POS; nothing was lost.';

  @override
  String get homeRefreshFailedLead => 'Couldn’t refresh your figures.';

  @override
  String get homeRefreshOfflineLead => 'No internet connection.';

  @override
  String get homeRefreshStaleBody => 'The figures below may be out of date.';

  @override
  String get homeCreditsServerTag => 'Server';

  @override
  String get homeCreditsClientTag => 'Client';

  @override
  String get homeAllClientLoans => 'All client loans';

  @override
  String homeCreditLine(String server, String note) {
    return '$server · $note';
  }

  @override
  String get homeNoCredits => 'No credits in this period';

  @override
  String get homeOutOfStockTitle => 'Out of stock';

  @override
  String homeOutOfStockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products have run out.',
      one: '1 product has run out.',
    );
    return '$_temp0';
  }

  @override
  String get homePurchase => 'Purchase';

  @override
  String homePurchaseA11y(String product) {
    return 'Purchase $product';
  }

  @override
  String get homeOutOfStockEmpty => 'Nothing is out of stock.';

  @override
  String get homeOutOfStockLoadFailed => 'Couldn’t load out-of-stock products';

  @override
  String get periodSheetTitle => 'Period';

  @override
  String get periodQuickA11y => 'Quick periods';

  @override
  String get periodCustomRange => 'Custom range';

  @override
  String get periodPickADate => 'Pick a date';

  @override
  String get periodFrom => 'From';

  @override
  String get periodTo => 'To';

  @override
  String get periodDate => 'Date';

  @override
  String get periodYear => 'Year';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodDay => 'Day';

  @override
  String get periodAnyYear => 'Any year';

  @override
  String get periodAnyDay => 'Any day';

  @override
  String get periodFromDateA11y => 'From date';

  @override
  String get periodToDateA11y => 'To date';

  @override
  String periodUnavailableA11y(String value) {
    return '$value, unavailable';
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
    return 'Period: $name, $span. Change period';
  }

  @override
  String periodButtonCustomA11y(String span) {
    return 'Period: $span. Change period';
  }

  @override
  String periodShowRange(String span, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'Show $span · $_temp0';
  }

  @override
  String periodUseDate(String date) {
    return 'Use $date';
  }

  @override
  String get periodApplyFilters => 'Apply filters';

  @override
  String get periodToday => 'Today';

  @override
  String get periodYesterday => 'Yesterday';

  @override
  String get periodLast7Days => 'Last 7 days';

  @override
  String get periodLast30Days => 'Last 30 days';

  @override
  String get periodThisWeek => 'This week';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String get periodThisYear => 'This year';

  @override
  String get periodLastYear => 'Last year';

  @override
  String get periodAllTime => 'All time';

  @override
  String get periodAll => 'All';

  @override
  String dateWeekdayShort(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'Mon',
      'tue': 'Tue',
      'wed': 'Wed',
      'thu': 'Thu',
      'fri': 'Fri',
      'sat': 'Sat',
      'sun': 'Sun',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dateWeekdayLong(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'Monday',
      'tue': 'Tuesday',
      'wed': 'Wednesday',
      'thu': 'Thursday',
      'fri': 'Friday',
      'sat': 'Saturday',
      'sun': 'Sunday',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dateMonthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'jan': 'Jan',
      'feb': 'Feb',
      'mar': 'Mar',
      'apr': 'Apr',
      'may': 'May',
      'jun': 'Jun',
      'jul': 'Jul',
      'aug': 'Aug',
      'sep': 'Sep',
      'oct': 'Oct',
      'nov': 'Nov',
      'dec': 'Dec',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dateMonthLong(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'jan': 'January',
      'feb': 'February',
      'mar': 'March',
      'apr': 'April',
      'may': 'May',
      'jun': 'June',
      'jul': 'July',
      'aug': 'August',
      'sep': 'September',
      'oct': 'October',
      'nov': 'November',
      'dec': 'December',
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
  String get settingsBackToHome => 'Back to Home';

  @override
  String get settingsBusiness => 'Business';

  @override
  String settingsActiveBusinesses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Active · $count businesses',
      one: 'Active · 1 business',
    );
    return '$_temp0';
  }

  @override
  String get settingsSwitch => 'Switch';

  @override
  String get settingsYourBusiness => 'Your business';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAppVersion => 'App version';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsChangePassword => 'Change password';

  @override
  String get settingsChangePasscode => 'Change passcode';

  @override
  String get settingsLockNow => 'Lock now';

  @override
  String settingsRoleLine(String role, String phone) {
    return '$role · $phone';
  }

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutBody =>
      'You\'ll need your phone number and password to sign in again on this phone.';

  @override
  String get roleBusinessOwner => 'Business owner';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleCashier => 'Cashier';

  @override
  String get roleSuperAdministrator => 'Super administrator';

  @override
  String get roleSupportStaff => 'Support staff';

  @override
  String get switchBusinessTitle => 'Switch business';

  @override
  String get switchBusinessListA11y => 'Businesses';

  @override
  String switchBusinessToast(String name) {
    return 'Now showing $name';
  }

  @override
  String switchBusinessFailed(String name) {
    return 'Couldn’t switch to $name. Try again.';
  }

  @override
  String switchBusinessOffline(String name) {
    return 'No internet connection. Still showing $name.';
  }

  @override
  String switchBusinessUnavailable(String name) {
    return '$name isn’t available to you any more.';
  }

  @override
  String get switchBusinessLoadFailed => 'Couldn’t load your businesses';

  @override
  String languageToast(String language) {
    return 'Umo now shows in $language';
  }

  @override
  String get changePasswordBackA11y => 'Back to Settings';

  @override
  String get changePasswordSubtitle =>
      'Enter your current password, then choose a new one.';

  @override
  String get changePasswordCurrentLabel => 'Current password';

  @override
  String get changePasswordWrongCurrent =>
      'That isn’t your current password. Check it and try again.';

  @override
  String get changePasswordSave => 'Save new password';

  @override
  String get changePasswordSaving => 'Saving';

  @override
  String get changePasswordDone => 'Done';

  @override
  String get changePasswordToast =>
      'Password changed. Use it next time you sign in.';

  @override
  String get changePasswordOffline =>
      'Your new password isn\'t saved yet. Check Wi-Fi or mobile data, then try again.';

  @override
  String get changePasscodeCurrentTitle => 'Enter your passcode';

  @override
  String get changePasscodeCurrentSubtitle =>
      'The 4 digits you use now, on this app and the POS.';

  @override
  String get changePasscodeNewTitle => 'Choose a new passcode';

  @override
  String get changePasscodeNewSubtitle =>
      'It changes on the POS too, for you only.';

  @override
  String get changePasscodeToast => 'Passcode changed. Use it on the POS too.';

  @override
  String get changePasscodeWrongCurrent =>
      'That isn’t your current passcode. Enter it again.';

  @override
  String get changePasscodeSameAsOld =>
      'Choose a passcode different from the one you use now.';

  @override
  String get changePasscodeFailed =>
      'Couldn’t change your passcode. Try again.';

  @override
  String get changePasscodeOffline =>
      'No internet connection. Your passcode isn\'t saved yet.';

  @override
  String get passcodeConfirmA11y => 'Confirm with your passcode';

  @override
  String get passcodeWrong => 'Wrong passcode. Please try again.';

  @override
  String get homeServerSalesLine => 'Sales';

  @override
  String get homeOutOfStockLoadingA11y => 'Loading out-of-stock products';

  @override
  String get switchBusinessNoConnectionBody =>
      'Umo needs a connection to load your businesses. Check Wi-Fi or mobile data.';

  @override
  String get switchBusinessLoadingA11y => 'Loading your businesses';

  @override
  String authPasswordRuleNotMet(String rule) {
    return '$rule, not yet';
  }

  @override
  String get changePasswordFailedLead => 'Couldn’t change your password.';

  @override
  String get changePasswordFailedBody => 'Nothing was changed. Try again.';

  @override
  String get homeOutOfStockRefreshFailedLead =>
      'Couldn’t refresh out-of-stock products.';

  @override
  String get homeOutOfStockStaleBody => 'This list may be out of date.';

  @override
  String get ordersTitle => 'Orders';

  @override
  String get ordersBackToInventory => 'Back to Inventory';

  @override
  String ordersOpenCount(int count) {
    return '$count open';
  }

  @override
  String get ordersTabOpen => 'Open';

  @override
  String get ordersTabPaid => 'Paid';

  @override
  String get ordersTabClosed => 'Closed';

  @override
  String textTabA11y(String label, int index, int count) {
    return '$label, tab, $index of $count';
  }

  @override
  String get ordersExportOpenTitle => 'Export open tabs';

  @override
  String get ordersExportPaidTitle => 'Export bills';

  @override
  String get ordersExportClosedTitle => 'Export sales';

  @override
  String get ordersSearchTabs => 'Search tab, number or server';

  @override
  String get ordersSearchSales => 'Search sale number or client';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filterButtonA11y => 'Filter';

  @override
  String filterButtonCountA11y(int count) {
    return 'Filter, $count applied';
  }

  @override
  String removeFilterA11y(String filter) {
    return 'Remove filter $filter';
  }

  @override
  String get clearAll => 'Clear all';

  @override
  String ordersChipServer(String name) {
    return 'Server: $name';
  }

  @override
  String ordersChipPaymentMode(String mode) {
    return 'Payment mode: $mode';
  }

  @override
  String get ordersChipSoldOnCreditYes => 'Sold on credit: Yes';

  @override
  String get ordersChipSoldOnCreditNo => 'Sold on credit: No';

  @override
  String ordersChipProduct(String name) {
    return 'Product: $name';
  }

  @override
  String get ordersEarlierDay => 'Earlier day';

  @override
  String ordersEarlierDayOn(String date) {
    return 'Earlier day · $date';
  }

  @override
  String ordersEarlierDayA11y(String date) {
    return 'earlier day $date';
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
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get ordersCredit => 'Credit';

  @override
  String get ordersPlusLoanPayment => '+ Loan payment';

  @override
  String get ordersPlusLoanPaymentA11y => 'plus loan payment';

  @override
  String get ordersDeclared => 'Declared';

  @override
  String get ordersNotDeclared => 'Not declared';

  @override
  String ordersNoResults(String query) {
    return 'No results for “$query”';
  }

  @override
  String get ordersSearchHintTabs =>
      'Tabs are found by name, number or server.';

  @override
  String get ordersSearchHintSales =>
      'Closed sales are found by sale number, client or payment mode.';

  @override
  String get ordersEmptyOpenTitle => 'No open tabs';

  @override
  String get ordersEmptyOpenBody => 'Every tab is paid or closed.';

  @override
  String get ordersEmptyPaidTitle => 'No bills waiting';

  @override
  String get ordersEmptyPaidBody =>
      'Paid bills show here until they are closed.';

  @override
  String get ordersEmptyClosedTitle => 'No sales yet';

  @override
  String get ordersTryLast7Days => 'Try last 7 days';

  @override
  String get ordersEmptyFilteredTitle => 'No sales match these filters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get ordersLoadingA11y => 'Loading orders';

  @override
  String get ordersOfflineBody =>
      'Orders need a connection. Nothing is kept on this phone, so you never act on old figures.';

  @override
  String get ordersErrorTitle => 'Couldn’t load orders';

  @override
  String get listRefreshOfflineLead => 'No internet connection.';

  @override
  String get listRefreshFailedLead => 'Couldn’t load this.';

  @override
  String get listRefreshStaleBody => 'This list may be out of date.';

  @override
  String get ordersFilterTitle => 'Filter sales';

  @override
  String get ordersFilterCategory => 'Category';

  @override
  String get ordersFilterServer => 'Server';

  @override
  String get ordersFilterPaymentMode => 'Payment mode';

  @override
  String get ordersFilterSoldOnCredit => 'Sold on credit';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get ordersFilterCreditStatus => 'Credit payment status';

  @override
  String get ordersFilterProduct => 'Product';

  @override
  String get ordersFilterAnyProduct => 'Any product';

  @override
  String ordersFilterShowSales(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count sales',
      one: 'Show 1 sale',
    );
    return '$_temp0';
  }

  @override
  String get ordersFilterShowSalesNoCount => 'Show sales';

  @override
  String get ordersFilterNoMatch => 'No sales match';

  @override
  String get filterOptionsLoadFailed => 'Couldn’t load these options.';

  @override
  String get ordersProductSearch => 'Search products';

  @override
  String ordersProductNoMatch(String query) {
    return 'No products match “$query”';
  }

  @override
  String get ordersProductsLoadingA11y => 'Loading products';

  @override
  String ordersOpenTabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open tabs',
      one: '1 open tab',
    );
    return '$_temp0';
  }

  @override
  String ordersBillCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String ordersSaleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales',
      one: '1 sale',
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
  String get exportAsPdf => 'Export as PDF';

  @override
  String get exportAsExcel => 'Export as Excel';

  @override
  String get exportAsCsv => 'Export as CSV';

  @override
  String get exportPreparing => 'Preparing';

  @override
  String get exportFailedLead => 'Couldn’t prepare the export.';

  @override
  String get exportFailedBody => 'Nothing was shared.';

  @override
  String get ordersExportFileOpen => 'Open Orders';

  @override
  String get ordersExportFilePaid => 'Paid Orders';

  @override
  String get ordersExportFileClosed => 'Closed Orders';

  @override
  String get exportColNo => 'No';

  @override
  String get exportColDate => 'Date';

  @override
  String get exportColTab => 'Tab';

  @override
  String get exportColItems => 'Items';

  @override
  String get exportColTotalAmount => 'Total Amount';

  @override
  String get exportColServer => 'Server';

  @override
  String get exportColPaymentMode => 'Payment Mode';

  @override
  String get exportColItemsSold => 'Items sold';

  @override
  String get exportColAmountHandedOver => 'Amount handed over';

  @override
  String get exportColDeclared => 'Declared';

  @override
  String get ordersPaymentMode => 'Payment mode';

  @override
  String get ordersPaidBy => 'Paid by';

  @override
  String get ordersLoanRegisteredTo => 'Loan registered to';

  @override
  String ordersItemsCount(int count) {
    return 'Items ($count)';
  }

  @override
  String get ordersDiscount => 'Discount';

  @override
  String get ordersBill => 'Bill';

  @override
  String get ordersPayment => 'Payment';

  @override
  String get ordersTip => 'Tip';

  @override
  String ordersLoanPaymentLine(String client) {
    return 'Loan payment · $client';
  }

  @override
  String ordersLoanPaymentFor(String sale) {
    return 'for $sale';
  }

  @override
  String get ordersOnCredit => 'On credit';

  @override
  String get ordersPaidWith => 'Paid with';

  @override
  String ordersPaidByName(String name) {
    return 'Paid by $name';
  }

  @override
  String ordersTipAmount(String amount) {
    return 'Tip $amount';
  }

  @override
  String get ordersHandedOver => 'Handed over';

  @override
  String get ordersComment => 'Comment';

  @override
  String get ordersToday => 'Today';

  @override
  String amountPlusA11y(String amount) {
    return 'plus $amount';
  }

  @override
  String amountMinusA11y(String amount) {
    return 'minus $amount';
  }

  @override
  String saleTitle(String no) {
    return 'Sale $no';
  }

  @override
  String get saleBackToOrders => 'Back to Orders';

  @override
  String get saleTotal => 'Total';

  @override
  String saleStillToPay(String amount) {
    return '$amount still to pay';
  }

  @override
  String get saleDetails => 'Details';

  @override
  String get saleTab => 'Tab';

  @override
  String get saleServer => 'Server';

  @override
  String saleReceivedBy(String name) {
    return 'Received by $name';
  }

  @override
  String saleItemsUnits(int lines, int units) {
    String _temp0 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units units',
      one: '1 unit',
    );
    return 'Items ($lines) · $_temp0';
  }

  @override
  String get saleReturned => 'Returned';

  @override
  String saleNReturned(String quantity) {
    return '$quantity returned';
  }

  @override
  String get salePartiallyReturned => 'Partially returned';

  @override
  String get salePaid => 'Paid';

  @override
  String get salePartiallyPaid => 'Partially paid';

  @override
  String get saleUnpaid => 'Unpaid';

  @override
  String get saleReceipt => 'Receipt';

  @override
  String get saleNotFound => 'This sale is no longer available';

  @override
  String get saleLoadingA11y => 'Loading sale';

  @override
  String get receiptTitle => 'Receipt';

  @override
  String get receiptShare => 'Share';

  @override
  String get receiptPrint => 'Print';

  @override
  String get receiptNone => 'This sale has no receipt yet.';

  @override
  String receiptA11y(String no, String amount) {
    return 'Receipt for Sale $no, $amount';
  }

  @override
  String get receiptLoadingA11y => 'Loading the receipt';

  @override
  String get receiptLoadFailed => 'Couldn’t load the receipt.';

  @override
  String get clientsTitle => 'Clients';

  @override
  String get clientsBackToOrders => 'Back to Orders';

  @override
  String get clientsNew => 'New client';

  @override
  String get clientsSearchPlaceholder => 'Search name, phone, email or TIN';

  @override
  String clientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients',
      one: '1 client',
    );
    return '$_temp0';
  }

  @override
  String clientsNoMatch(String query) {
    return 'No clients match “$query”';
  }

  @override
  String get clientsClearSearch => 'Clear search';

  @override
  String clientsRowLabel(String name, String last4) {
    return '$name, phone ending $last4';
  }

  @override
  String get clientsLoading => 'Loading clients';

  @override
  String get clientsOfflineBody =>
      'Clients need a connection. Nothing is kept on this phone.';

  @override
  String get clientsEmptyTitle => 'No clients yet';

  @override
  String get clientPhone => 'Phone';

  @override
  String get clientTin => 'TIN';

  @override
  String get clientEmail => 'Email';

  @override
  String get clientAddress => 'Address';

  @override
  String get clientNotAdded => 'Not added';

  @override
  String get clientEdit => 'Edit client';

  @override
  String get clientDelete => 'Delete client';

  @override
  String get clientFormNewTitle => 'New client';

  @override
  String get clientFormEditTitle => 'Edit client';

  @override
  String get clientFormAdd => 'Add client';

  @override
  String get clientFormSave => 'Save changes';

  @override
  String get clientFieldName => 'Name';

  @override
  String get clientFieldPhone => 'Phone number';

  @override
  String get clientFieldTin => 'TIN (optional)';

  @override
  String get clientFieldEmail => 'Email (optional)';

  @override
  String get clientFieldAddress => 'Address (optional)';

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
  String get clientErrName => 'Enter the client’s name.';

  @override
  String get clientErrPhoneEmpty => 'Enter a phone number, like 0788 123 456.';

  @override
  String get clientErrPhoneDigits => 'Use digits only, like 0788 123 456.';

  @override
  String get clientErrPhoneShort => 'Enter all 10 digits, like 0788 123 456.';

  @override
  String clientErrPhoneTaken(String phone) {
    return 'A client with $phone already exists.';
  }

  @override
  String get clientErrEmail => 'Check the email, like name@example.com.';

  @override
  String clientAddedToast(String name) {
    return 'Added $name to your clients.';
  }

  @override
  String clientSavedToast(String name) {
    return 'Saved changes to $name.';
  }

  @override
  String clientDeletedToast(String name) {
    return 'Deleted $name.';
  }

  @override
  String clientDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get clientDeleteBody =>
      'Their past sales keep their name. Enter your passcode to delete.';

  @override
  String get clientDeleting => 'Deleting';

  @override
  String get clientDeleteOffline =>
      'No internet connection. The client isn’t deleted.';

  @override
  String get clientGone => 'This client was deleted on another device.';

  @override
  String listNoResults(String query) {
    return 'No results for “$query”';
  }

  @override
  String get listPickerEmpty => 'Nothing to choose from yet.';

  @override
  String get listLoadingA11y => 'Loading';

  @override
  String get ordersLoanPayment => 'Loan payment';

  @override
  String get receiptShareFailed => 'Couldn’t open sharing. Try again.';

  @override
  String get receiptPrintFailed => 'Couldn’t open printing. Try again.';

  @override
  String get saleRefreshStaleBody => 'This sale may be out of date.';

  @override
  String backTo(String name) {
    return 'Back to $name';
  }

  @override
  String get moreActionsA11y => 'More actions';

  @override
  String get edit => 'Edit';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get saving => 'Saving…';

  @override
  String get deleting => 'Deleting';

  @override
  String get deletingEllipsis => 'Deleting…';

  @override
  String get done => 'Done';

  @override
  String get valueNone => 'None';

  @override
  String get total => 'Total';

  @override
  String get filterAny => 'Any';

  @override
  String get optionalTag => 'optional';

  @override
  String deleteNameTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String deletedNameToast(String name) {
    return 'Deleted $name.';
  }

  @override
  String removeNameA11y(String name) {
    return 'Remove $name';
  }

  @override
  String fewerNameA11y(String name) {
    return 'One fewer $name';
  }

  @override
  String moreNameA11y(String name) {
    return 'One more $name';
  }

  @override
  String get stepperFewer => 'One fewer';

  @override
  String get stepperMore => 'One more';

  @override
  String get tryAnotherName => 'Try another name.';

  @override
  String get addProduct => 'Add product';

  @override
  String get searchNameOrCode => 'Search name or code';

  @override
  String get atLeastOneItem => 'At least one item is required.';

  @override
  String get formUnknownOutcome =>
      'We couldn’t confirm it was saved. Check the list before trying again.';

  @override
  String get formCouldntSave =>
      'Couldn’t save. Check the entries and try again.';

  @override
  String formNothingSaved(String message) {
    return '$message Nothing was saved.';
  }

  @override
  String get formOfflineNotSaved =>
      'No internet connection. Nothing was saved.';

  @override
  String get activityTitle => 'Activity';

  @override
  String stockComesBackOut(String items) {
    return 'Its stock comes back out: $items. Enter your passcode.';
  }

  @override
  String itemsMore(int count) {
    return '+$count more';
  }

  @override
  String itemsLine(String quantity, String name) {
    return '$quantity × $name';
  }

  @override
  String get fileTooBig => 'File size must be less than 2 MB.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get noneSelected => 'none selected';

  @override
  String fieldA11y(String label, String value) {
    return '$label, $value. Change';
  }

  @override
  String pageOf(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String get invNewProductFirst => 'New';

  @override
  String get invNewProductSecond => 'product';

  @override
  String get invNewProductA11y => 'New product';

  @override
  String get invNewAdjustmentFirst => 'New';

  @override
  String get invNewAdjustmentSecond => 'adjustment';

  @override
  String get invNewAdjustmentA11y => 'New stock adjustment';

  @override
  String get invRecordDamageFirst => 'Record';

  @override
  String get invRecordDamageSecond => 'damage';

  @override
  String get invRecordDamageA11y => 'Record a damage';

  @override
  String get invNoAccessTitle => 'No inventory access';

  @override
  String get invNoAccessBody =>
      'Ask the business owner to give your role access to inventory.';

  @override
  String get productsTitle => 'Products';

  @override
  String get productsSetupTitle => 'Product setup';

  @override
  String get productsSetupCategoriesHint => 'Where products show on the POS';

  @override
  String get productsSetupPortionsHint => 'Shots and shares sold from a bottle';

  @override
  String get productsChipAll => 'All';

  @override
  String get productsChipLow => 'Low stock';

  @override
  String get productsChipOut => 'Out of stock';

  @override
  String get productsChipNotForSale => 'Not for sale';

  @override
  String get productsChipNoOpening => 'No opening stock';

  @override
  String productsChipCountA11y(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$label, $_temp0';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String get productsForSale => 'For sale';

  @override
  String get productsFilterTitle => 'Filter products';

  @override
  String get productsFilterCategory => 'Category';

  @override
  String get productsFilterForSale => 'Available for sale';

  @override
  String productsFilterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count products',
      one: 'Show 1 product',
    );
    return '$_temp0';
  }

  @override
  String get productsFilterShowNoCount => 'Show products';

  @override
  String get productsFilterNoMatch => 'No products match';

  @override
  String get productsEmptyTitle => 'No products yet';

  @override
  String get productsEmptyBody =>
      'Add what you sell. Stock items are counted; made-to-order food and coffee are not.';

  @override
  String get productsAddProduct => 'Add a product';

  @override
  String productsNoMatchTitle(String query) {
    return 'Nothing matches “$query”';
  }

  @override
  String get productsSearchHint => 'Search looks at product names and codes.';

  @override
  String get productsViewEmptyTitle => 'No products here';

  @override
  String get productsViewEmptyBody =>
      'Nothing fits this view and your filters.';

  @override
  String get productsNothingInView => 'Nothing in this view';

  @override
  String get productsShowAll => 'Show all products';

  @override
  String get productsOfflineBody =>
      'Products need a connection, so stock is never shown from an old copy.';

  @override
  String get productsErrorTitle => 'Couldn’t load products';

  @override
  String get productsLoadingA11y => 'Loading products';

  @override
  String productPriceFrom(String price) {
    return 'From $price';
  }

  @override
  String productPromotionOn(String category) {
    return 'Promotion · on $category';
  }

  @override
  String get productNoOpeningYet => 'No opening stock yet';

  @override
  String get productKindStock => 'Stock item';

  @override
  String get productKindMadeToOrder => 'Made to order';

  @override
  String get productKindPromotion => 'Promotion';

  @override
  String get productPricingFixed => 'Fixed price';

  @override
  String get productPricingVariable => 'Variable pricing';

  @override
  String get productPricingPortion => 'Portion pricing';

  @override
  String get productInStock => 'In stock';

  @override
  String get productInStockByVariant => 'In stock, by variant';

  @override
  String productOpenBottleHint(String grams) {
    return 'The open bottle should weigh $grams g on the scale.';
  }

  @override
  String get productCanStillSell => 'Can still be sold as';

  @override
  String get productSetOpeningFirst =>
      'Set its opening stock before you can buy or count it.';

  @override
  String get productMadeToOrderNote =>
      'Made to order, so it isn’t counted in stock.';

  @override
  String get productPrice => 'Price';

  @override
  String get productPortionsAndPrices => 'Portions and prices';

  @override
  String get productVariantsAndPrices => 'Variants and prices';

  @override
  String get productUnitPrice => 'Unit price';

  @override
  String get productUnitCost => 'Unit cost';

  @override
  String productUnitCostHint(String unit) {
    return 'Per $unit, from purchases';
  }

  @override
  String get productBottleCostHint => 'Per bottle, from purchases';

  @override
  String productVariantCostHint(String cost) {
    return 'Cost $cost';
  }

  @override
  String productPortionPerBottle(String count) {
    return '$count per bottle';
  }

  @override
  String productPortionMlPerBottle(String ml, String count) {
    return '$ml ml · $count per bottle';
  }

  @override
  String get productWholeBottle => 'the whole bottle';

  @override
  String get productPromotionPrice => 'Promotion price';

  @override
  String get productInThisPromotion => 'In this promotion';

  @override
  String productItemInStock(String quantity) {
    return '$quantity in stock';
  }

  @override
  String productItemTimes(String quantity) {
    return '× $quantity';
  }

  @override
  String get productBottle => 'Bottle';

  @override
  String get productBottleSize => 'Bottle size';

  @override
  String get productFullBottle => 'Full bottle';

  @override
  String get productEmptyBottle => 'Empty bottle';

  @override
  String get productEstimated => 'estimated';

  @override
  String get productDetails => 'Details';

  @override
  String get productCategory => 'Category';

  @override
  String get productShowsOnPosUnder => 'Shows on POS under';

  @override
  String get productCode => 'Code';

  @override
  String get productUnit => 'Unit';

  @override
  String get productDescription => 'Description';

  @override
  String get productSetOpening => 'Set opening stock';

  @override
  String get productBackToProducts => 'Back to Products';

  @override
  String get productMarkNotForSale => 'Mark as not for sale';

  @override
  String get productMakeForSale => 'Make available for sale';

  @override
  String get productDelete => 'Delete product';

  @override
  String productStopSellingTitle(String name) {
    return 'Stop selling $name?';
  }

  @override
  String get productStopSellingBody =>
      'It disappears from the POS straight away. Its stock and history stay, and you can sell it again any time.';

  @override
  String productSellAgainTitle(String name) {
    return 'Sell $name again?';
  }

  @override
  String productSellAgainBody(String category) {
    return 'It shows on the POS under $category straight away.';
  }

  @override
  String get productSellAgainBodyPlain => 'It shows on the POS straight away.';

  @override
  String productNoLongerForSaleToast(String name) {
    return '$name is no longer for sale.';
  }

  @override
  String productOnPosAgainToast(String name) {
    return '$name is on the POS again.';
  }

  @override
  String productForSaleFailed(String name) {
    return 'Couldn’t change $name. Nothing was changed.';
  }

  @override
  String get productDeleteBody =>
      'It leaves the POS and your product list. Enter your passcode to delete.';

  @override
  String get productDeleteBodyPortions =>
      'It leaves the POS and your product list, with all its portions. Enter your passcode to delete.';

  @override
  String get productDeleteBodySizes =>
      'It leaves the POS and your product list, with all its sizes. Enter your passcode to delete.';

  @override
  String get productNotFound => 'This product is no longer available.';

  @override
  String get productLoadingA11y => 'Loading product';

  @override
  String get productRefreshStaleBody => 'This product may be out of date.';

  @override
  String get productFormNewTitle => 'New product';

  @override
  String get productFormEditTitle => 'Edit product';

  @override
  String get pfCategory => 'Category';

  @override
  String get pfChooseCategoryTitle => 'Choose a category';

  @override
  String pfChangeCategoryA11y(String name) {
    return 'Change category, now $name';
  }

  @override
  String get pfCategoryStepStart =>
      'Start here. Each product takes the type of its category.';

  @override
  String pfCategoryStepKeep(String name) {
    return 'Pick another one, or keep $name. Each product takes the type of its category.';
  }

  @override
  String get pfTypeStockHint => 'Counted in stock: bottles, cans, packs.';

  @override
  String get pfTypeServiceHint => 'Not counted: food, coffee and the like.';

  @override
  String get pfTypePromotionHint =>
      'Several products sold together at one price.';

  @override
  String get pfManage => 'Manage';

  @override
  String get pfPromotions => 'Promotions';

  @override
  String get pfPromotionsHint =>
      'Promotions also have their own tab on the POS.';

  @override
  String get pfSameTypeOnly => 'Only categories of the same type.';

  @override
  String get pfChooseCategory => 'Choose a category.';

  @override
  String get pfTypeLocked => 'The type can’t change once a product is saved.';

  @override
  String pfTypePricing(String type, String pricing) {
    return '$type · $pricing';
  }

  @override
  String get pfName => 'Name';

  @override
  String get pfNamePlaceholder => 'Enter name';

  @override
  String get pfNameRequired => 'Give the product a name.';

  @override
  String get pfChooseShowsUnder => 'Choose where it shows on the POS.';

  @override
  String get pfPricing => 'Pricing structure';

  @override
  String get pfPricingRequired => 'Choose a pricing structure.';

  @override
  String pfTileA11y(String label, String hint) {
    return '$label. $hint';
  }

  @override
  String get pfFixedHint =>
      'One price for the whole item, like a beer or a soda sold bottle by bottle.';

  @override
  String get pfVariableHint =>
      'Same drink, different sizes or packs, each with its own price: a single bottle, a six-pack, a crate.';

  @override
  String get pfPortionHint =>
      'One bottle sold as smaller servings, like tots of whisky. Stock stays on the bottle and drops with every serving.';

  @override
  String get pfFixedHintService => 'One price for this product.';

  @override
  String get pfVariableHintService =>
      'Different options, each with its own price, like small and large.';

  @override
  String get pfPrice => 'Price';

  @override
  String pfInRwfA11y(String label) {
    return '$label in RWF';
  }

  @override
  String get pfPriceAboveZero => 'Enter a price above 0.';

  @override
  String get pfVariants => 'Variants';

  @override
  String get pfVariantsHintStock =>
      'Each variant has its own price, cost and stock.';

  @override
  String get pfVariantsHintService => 'Each variant has its own price.';

  @override
  String get pfVariantName => 'Variant name';

  @override
  String pfPriceOf(String name) {
    return 'Price of $name';
  }

  @override
  String get pfPriceOfVariant => 'Price of this variant';

  @override
  String get pfRemoveVariant => 'Remove this variant';

  @override
  String get pfAddVariant => 'Add variant';

  @override
  String get pfAddOneVariant => 'Add at least one variant.';

  @override
  String get pfVariantsIncomplete =>
      'Give every variant a name and a price above 0.';

  @override
  String get pfBottleSizeOther => 'Other';

  @override
  String get pfBottleSizeOtherLabel => 'Size printed on the bottle (ml)';

  @override
  String get pfBottleSizePlaceholder => 'e.g. 375';

  @override
  String get pfPortions => 'Portions';

  @override
  String get pfPortionName => 'Portion name';

  @override
  String get pfPriceOfPortion => 'Price of this portion';

  @override
  String get pfRemovePortion => 'Remove this portion';

  @override
  String get pfFullBottleHint => '1 per bottle · the whole bottle';

  @override
  String pfPortionCountHint(String count) {
    return '$count per bottle · from your portion sizes';
  }

  @override
  String pfPortionCountMlHint(String count, String ml) {
    return '$count per bottle · $ml ml, from your portion sizes';
  }

  @override
  String get pfPickBottleSize => 'Pick the bottle size above';

  @override
  String get pfBiggerThanBottle => 'Bigger than this bottle';

  @override
  String get pfSetSizeFirst => 'Set its size in Portion sizes first.';

  @override
  String get pfFewerPerBottle => 'One fewer per bottle';

  @override
  String get pfMorePerBottle => 'One more per bottle';

  @override
  String pfInOne(String name) {
    return 'in one $name';
  }

  @override
  String get pfBottleWord => 'bottle';

  @override
  String get pfPortionsIncomplete =>
      'Give every portion a name and a price above 0.';

  @override
  String get pfAddFromSizes => 'Add from your portion sizes:';

  @override
  String get pfAddPortion => 'Add portion';

  @override
  String get pfBottleWeight => 'Bottle weight';

  @override
  String get pfBottleWeightHint => 'Lets you count an open bottle on a scale.';

  @override
  String get pfFullWeight => 'Weight of a full bottle (g)';

  @override
  String get pfFullWeightPlaceholder => 'Weigh a sealed bottle, e.g. 1150';

  @override
  String get pfEmptyWeight => 'Weight of an empty bottle (g)';

  @override
  String pfEmptyWeightEstimated(String grams) {
    return 'Estimated $grams';
  }

  @override
  String get pfEmptyWeightPlaceholder => 'e.g. 400';

  @override
  String get pfEmptyWeightHelp =>
      'Leave the empty weight blank and it is estimated from the bottle size.';

  @override
  String pfContent(String grams) {
    return 'Content of one full bottle: $grams g';
  }

  @override
  String pfContentEstimated(String grams) {
    return 'Content of one full bottle: $grams g (empty bottle estimated)';
  }

  @override
  String pfContentPortion(String portion, String grams) {
    return '$portion ≈ $grams g';
  }

  @override
  String get pfAddFullWeight => 'Add the weight of a full bottle too.';

  @override
  String get pfEmptyHeavier =>
      'The empty bottle must weigh less than the full bottle.';

  @override
  String get pfPromotionPriceMin => 'Enter a price of at least RWF 1.';

  @override
  String get pfPromotionItems => 'Promotion items';

  @override
  String get pfPromotionItemsHint => 'Pick products from any category.';

  @override
  String pfItemStockSub(String category, String quantity) {
    return '$category · stock: $quantity';
  }

  @override
  String pfItemMadeToOrderSub(String category) {
    return '$category · made to order';
  }

  @override
  String get pfAddOneProduct => 'Add at least one product.';

  @override
  String get pfAvailableForSale => 'Available for sale';

  @override
  String get pfDescriptionOptional => 'Description · optional';

  @override
  String get pfDescriptionPlaceholder => 'Enter product description';

  @override
  String get pfSave => 'Save product';

  @override
  String pfSavedToast(String name) {
    return 'Saved $name.';
  }

  @override
  String get pfLoadingA11y => 'Loading the product form';

  @override
  String get pickerAddProductTitle => 'Add a product';

  @override
  String get pickerSearchProducts => 'Search products';

  @override
  String get pickerNoProductsToAdd => 'No products to add';

  @override
  String get pickerAdded => 'Added';

  @override
  String get openingPromptTitle => 'Set opening stock for this product?';

  @override
  String get openingPromptA11y => 'Set its opening stock now?';

  @override
  String openingPromptBody(String name) {
    return '$name is saved. Until it has opening stock, it can’t be bought or counted.';
  }

  @override
  String get openingPromptLater => 'Do it later';

  @override
  String openingPromptLaterToast(String name) {
    return 'Saved $name. Set its opening stock from Products.';
  }

  @override
  String get openingPromptVariantsTitle =>
      'Set opening stock for the new variants?';

  @override
  String get openingPromptVariantsBody =>
      'You added variants. Until they have opening stock, they can’t be bought or counted.';

  @override
  String get openingTitle => 'Opening stock';

  @override
  String get openingSubtitle => 'Set the initial stock quantity and unit cost.';

  @override
  String get openingPortions => 'Portions';

  @override
  String get openingFullWeight => 'Full bottle weight';

  @override
  String get openingEmptyWeight => 'Empty bottle weight';

  @override
  String openingEstimatedGrams(String grams) {
    return '$grams g · Estimated';
  }

  @override
  String get openingVariants => 'Variants';

  @override
  String openingMeta(String category, String pricing) {
    return '$category · Stock item · $pricing';
  }

  @override
  String openingFullSealed(String unit) {
    return 'Full $unit (sealed)';
  }

  @override
  String get openingFullSealedHint => 'Bottles nobody has opened.';

  @override
  String get openingFewerSealed => 'One fewer sealed';

  @override
  String get openingMoreSealed => 'One more sealed';

  @override
  String openingOpenUnit(String unit) {
    return 'Open $unit';
  }

  @override
  String get openingOpenHint => 'Ones that have already been poured from.';

  @override
  String openingOpenN(int n) {
    return 'Open $n';
  }

  @override
  String openingRemoveOpenN(int n) {
    return 'Remove open $n';
  }

  @override
  String openingHowToCount(int n) {
    return 'How to count open $n';
  }

  @override
  String get weighIt => 'Weigh it';

  @override
  String get countPortionsLeft => 'Count portions left';

  @override
  String openingWeightLabel(int n) {
    return 'Open $n: weight on the scale (g)';
  }

  @override
  String get openingWeightPlaceholder => 'e.g. 700';

  @override
  String openingCountedIn(int n) {
    return 'Open $n: counted in';
  }

  @override
  String get openingPortion => 'Portion';

  @override
  String get openingHowManyLeft => 'How many are left';

  @override
  String get openingFewerLeft => 'One fewer left';

  @override
  String get openingMoreLeft => 'One more left';

  @override
  String get openingWeighWithCap => 'Weigh the open bottle with its cap.';

  @override
  String bottlePercent(int percent, String grams) {
    return '$percent% of a full one · $grams g of content';
  }

  @override
  String bottleTooHeavy(String grams) {
    return 'Heavier than a full one ($grams g). Check the number.';
  }

  @override
  String bottleTooLight(String grams) {
    return 'Lighter than an empty one ($grams g). Check the number.';
  }

  @override
  String get bottleTooManyPortions =>
      'That is more than a full one. Check the number.';

  @override
  String bottlePortionsLeft(int count, String portion) {
    return '$count $portion left';
  }

  @override
  String bottlePortionLeftLabel(String portion) {
    return '$portion left';
  }

  @override
  String get fillOrRemove => 'Fill this in, or remove the row.';

  @override
  String get openingNoFullWeight =>
      'To count open ones on a scale, add what a full one weighs on the product.';

  @override
  String addOpenUnit(String unit) {
    return 'Add an open $unit';
  }

  @override
  String addAnotherOpenUnit(String unit) {
    return 'Add another open $unit';
  }

  @override
  String get openingCounted => 'Counted';

  @override
  String openingCountedSummary(
    String total,
    String unit,
    String sealed,
    String open,
  ) {
    return '$total $unit · $sealed sealed + $open open';
  }

  @override
  String openingPortionsInAll(int count, String portion) {
    return '$count $portion in all';
  }

  @override
  String openingQuantity(String unit) {
    return 'Opening quantity ($unit)';
  }

  @override
  String get openingEnterQuantity => 'Enter quantity';

  @override
  String get openingQuantityRequired => 'Enter the opening quantity.';

  @override
  String get openingEveryVariant =>
      'Enter the opening quantity of every variant.';

  @override
  String get openingVariantsWithout => 'Variants without opening stock';

  @override
  String get openingVariantsHint => 'Each one has its own quantity and cost.';

  @override
  String get openingCostInfo => 'Cost information';

  @override
  String get openingCostHintBottle =>
      'What you paid for a recent purchase of this bottle.';

  @override
  String get openingCostHint => 'What you paid for a recent purchase.';

  @override
  String get openingCostForQuantity => 'Cost for purchase quantity';

  @override
  String get openingCostForQuantityA11y => 'Cost for purchase quantity in RWF';

  @override
  String get openingPurchaseQuantity => 'Purchase quantity';

  @override
  String get openingCostHelp =>
      'Enter what you paid and for how many to work out the unit cost.';

  @override
  String openingUnitCost(String money) {
    return 'Unit cost: $money per unit';
  }

  @override
  String get openingDoneTitle => 'Opening stock set successfully';

  @override
  String get openingAlreadyTitle => 'This product already has opening stock';

  @override
  String get openingAlreadyBody =>
      'Opening stock is set once. Later changes come from purchases and stock adjustments.';

  @override
  String get openingBackToProducts => 'Back to products';

  @override
  String openingSetToast(String name) {
    return 'Opening stock set for $name.';
  }

  @override
  String get openingOnlyStockItems => 'Opening stock is only for stock items.';

  @override
  String get openingLoadingA11y => 'Loading opening stock';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesSubtitle =>
      'Products are added by category. Each product takes the type of its category.';

  @override
  String get categoriesSearch => 'Search categories';

  @override
  String get categoryAdd => 'Add category';

  @override
  String get categoryUpdate => 'Update category';

  @override
  String categoryRowA11y(String name, String label, String title) {
    return '$name, $label, $title';
  }

  @override
  String get categoryTypeStandard => 'Standard';

  @override
  String get categoryTypeService => 'Service';

  @override
  String get categoryTypeOtherIncome => 'Other Income';

  @override
  String get categoryTitleNotASale => 'Not a sale';

  @override
  String get categoryHintStandard => 'Counted in stock. Bottles, cans, packs.';

  @override
  String get categoryHintService =>
      'Prepared when ordered, no stock count. Food, coffee.';

  @override
  String get categoryHintOtherIncome =>
      'Money received that is not a sale. Holds no product.';

  @override
  String categoryTypeLine(String label, String title) {
    return '$label · $title';
  }

  @override
  String get categoriesEmptyTitle => 'No categories yet';

  @override
  String get categoriesEmptyBody =>
      'Every product goes in a category. Create your first category to start adding products.';

  @override
  String categoriesNoMatch(String query) {
    return 'No categories match “$query”';
  }

  @override
  String get categoriesOfflineBody =>
      'Categories need a connection. Nothing is kept on this phone.';

  @override
  String get categoriesErrorTitle => 'Couldn’t load categories';

  @override
  String get categoryName => 'Name';

  @override
  String get categoryNamePlaceholder => 'e.g. Bar, Kitchen, Cafe';

  @override
  String get categoryNameRequired => 'Give the category a name.';

  @override
  String get categoryNameTaken => 'Another category already has this name.';

  @override
  String get categoryType => 'Type';

  @override
  String get categoryTypeHint => 'Choose the type of this category’s products.';

  @override
  String get categoryOtherIncomeLocked =>
      'An other income category can’t become a product category.';

  @override
  String get categoryProductLocked =>
      'A product category can’t become an other income category. Switching between Standard and Service works only while it holds no products of the other type.';

  @override
  String get categoryDelete => 'Delete category';

  @override
  String categoryAddedToast(String name) {
    return 'Added $name.';
  }

  @override
  String get categoryUpdatedToast => 'Category updated.';

  @override
  String get categoryDeleteBody =>
      'Products can’t be added to it any more. Enter your passcode to delete.';

  @override
  String categoryCantDeleteTitle(String name) {
    return 'Can’t delete $name';
  }

  @override
  String get categoryCantDeleteA11y => 'Can’t delete this category';

  @override
  String categoryCantDeleteBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '‘$name’ still holds $_temp0. Move them to another category or delete them first. Nothing was deleted.';
  }

  @override
  String get categorySeeProducts => 'See products';

  @override
  String get portionSizesTitle => 'Portion sizes';

  @override
  String get portionSizesSubtitle =>
      'Set these once for your bar. Every bottle you add uses them.';

  @override
  String get portionYourPortions => 'Your portions';

  @override
  String get portionYourPortionsHint =>
      'Say how each portion is measured. You never need to count how many fit in a bottle.';

  @override
  String get portionNew => 'New portion';

  @override
  String get portionNotSaved => 'Not saved';

  @override
  String portionUsedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return 'Used by $_temp0';
  }

  @override
  String get portionAdd => 'Add portion size';

  @override
  String get portionFullBottleHint =>
      'The whole bottle. Always 1 per bottle, and always added.';

  @override
  String get portionFixedNoSize => 'Fixed amount · add a size';

  @override
  String get portionHalf => 'Half of the bottle';

  @override
  String get portionThird => 'A third of the bottle';

  @override
  String get portionQuarter => 'A quarter of the bottle';

  @override
  String get portionShare => 'A share of the bottle';

  @override
  String get portionAddedToNew => 'added to new bottles';

  @override
  String get portionGivesTitle => 'What this gives you';

  @override
  String get portionGivesHint =>
      'Worked out from the sizes above. Pick a bottle to see it.';

  @override
  String get portionOnePerBottle => '1 per bottle';

  @override
  String portionMlEach(String ml) {
    return '$ml ml each';
  }

  @override
  String get portionAddSize => 'Add a size';

  @override
  String get portionSetMlAbove => 'Set its ml above';

  @override
  String portionUsedConfirm(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return 'This changes $_temp0 that use $names. Press Save changes again to confirm.';
  }

  @override
  String get portionCheckHighlighted =>
      'Check the highlighted portions before saving.';

  @override
  String get portionSavedToast =>
      'Portion sizes saved. New bottles will use them.';

  @override
  String get portionName => 'Portion name';

  @override
  String get portionNamePlaceholder => 'e.g. Glass';

  @override
  String get portionNameRequired => 'Portion name is required.';

  @override
  String get portionNameTaken => 'Another portion already has this name.';

  @override
  String get portionHowMeasured => 'How it is measured';

  @override
  String get portionFixedAmount => 'A fixed amount, the same for every bottle';

  @override
  String get portionSizeMl => 'Size (ml)';

  @override
  String get portionSizePlaceholder => 'e.g. 30';

  @override
  String get portionNotSure => 'Not sure?';

  @override
  String get portionSizeAboveZero => 'Portion size must be greater than 0.';

  @override
  String get portionSizeNeeded =>
      'Products use this portion, so it needs a size.';

  @override
  String get portionShareOfBottle => 'Share of the bottle';

  @override
  String get portionShareHalf => 'Half';

  @override
  String get portionShareThird => 'Third';

  @override
  String get portionShareQuarter => 'Quarter';

  @override
  String get portionShareRequired => 'Choose how it divides the bottle.';

  @override
  String get portionAddToNew => 'Add to every new bottle';

  @override
  String get portionAddToNewHint => 'New bottles start with this portion.';

  @override
  String portionUsedByHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return 'Used by $_temp0. Changes apply to them when you save.';
  }

  @override
  String get portionRemove => 'Remove portion';

  @override
  String portionWillBeRemoved(String name) {
    return '$name will be removed when you save.';
  }

  @override
  String portionWillBeRemovedUsed(String name) {
    return '$name will be removed when you save. Products that use it keep their portion.';
  }

  @override
  String get portionSizesOfflineBody =>
      'Portion sizes need a connection. Nothing is kept on this phone.';

  @override
  String get portionSizesErrorTitle => 'Couldn’t load portion sizes';

  @override
  String helperTitle(String name) {
    return 'Find the size of your $name';
  }

  @override
  String get helperPortionWord => 'portion';

  @override
  String get helperHowTo => 'How to find it';

  @override
  String get helperWeigh => 'Weigh it with water';

  @override
  String get helperCount => 'Count from one bottle';

  @override
  String get helperStep1 =>
      'Put an empty glass on the scale and set the scale to zero.';

  @override
  String helperStep2(String portion) {
    return 'Pour one $portion of water, as you would serve it.';
  }

  @override
  String get helperStep3 => 'Type the number the scale shows.';

  @override
  String get helperScale => 'What the scale shows (g)';

  @override
  String get helperScalePlaceholder => 'e.g. 25';

  @override
  String get helperBottle => 'Bottle you counted from';

  @override
  String get helperHowMany => 'How many you get from one full bottle';

  @override
  String helperResult(String size) {
    return 'It is $size ml';
  }

  @override
  String helperWaterNote(String grams) {
    return 'Water weighs 1 g for every ml, so $grams g on the scale is $grams ml.';
  }

  @override
  String helperShareNote(String bottle, int count, String size) {
    return '$bottle ml shared between $count is $size ml each.';
  }

  @override
  String get helperOutOfRange =>
      'Most portions are between 15 and 100 ml. Check the number.';

  @override
  String helperUse(String size) {
    return 'Use $size ml';
  }

  @override
  String get helperUseThis => 'Use this size';

  @override
  String get purchasesTitle => 'Purchases';

  @override
  String get purchasesTabPurchases => 'Purchases';

  @override
  String get purchasesTabPending => 'Pending from app';

  @override
  String purchasesPendingCountA11y(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending',
      one: '1 pending',
    );
    return '$_temp0';
  }

  @override
  String get purchasesExportTitle => 'Export purchases';

  @override
  String get purchasesSearch => 'Search purchases';

  @override
  String purchasesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count purchases',
      one: '1 purchase',
    );
    return '$_temp0';
  }

  @override
  String get purchasesExportFiltered => 'filtered';

  @override
  String get purchasesExportFile => 'Purchases';

  @override
  String get exportColSupplier => 'Supplier';

  @override
  String get exportColItemsPurchased => 'Items purchased';

  @override
  String get exportReturnedTag => 'Returned';

  @override
  String get exportPartiallyReturnedTag => 'Partially Returned';

  @override
  String get purchasesEmptyTitle => 'No purchases here';

  @override
  String get purchasesEmptyBody =>
      'Nothing was bought in this period with these filters.';

  @override
  String purchasesNoMatch(String query) {
    return 'No purchases match “$query”';
  }

  @override
  String get purchasesOfflineBody =>
      'Purchases need a connection. Nothing is kept on this phone.';

  @override
  String get purchasesErrorTitle => 'Couldn’t load purchases';

  @override
  String get purchasesLoadingA11y => 'Loading purchases';

  @override
  String get purchasesFilterTitle => 'Filter purchases';

  @override
  String get purchasesFilterSupplier => 'Supplier';

  @override
  String purchasesFilterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count purchases',
      one: 'Show 1 purchase',
    );
    return '$_temp0';
  }

  @override
  String get purchasesFilterShowNoCount => 'Show purchases';

  @override
  String get purchasesFilterNoMatch => 'No purchases match';

  @override
  String pendingPeriodLabel(String period) {
    return 'Received $period';
  }

  @override
  String get pendingPeriodAll => 'Received · Any day';

  @override
  String get pendingPeriodSheetTitle => 'Received between';

  @override
  String pendingPeriodA11y(String period) {
    return 'Received between, $period. Change';
  }

  @override
  String get pendingSearch => 'Search pending';

  @override
  String pendingRowMeta(String when, String name) {
    return '$when · recorded by $name';
  }

  @override
  String get pendingEmptyTitle => 'No pending purchases';

  @override
  String get pendingEmptyBody =>
      'Purchases recorded in the bar app appear here.';

  @override
  String get pendingPeriodEmptyTitle => 'Nothing received in this period';

  @override
  String get pendingShowAnyDay => 'Show any day';

  @override
  String pendingNoMatch(String query) {
    return 'No pending purchases match “$query”';
  }

  @override
  String get draftSheetNote =>
      'Stock was added when it was recorded in the bar app. Complete it to add the supplier and how it was paid.';

  @override
  String get draftComplete => 'Complete purchase';

  @override
  String get draftDiscard => 'Discard';

  @override
  String quantityTimesPrice(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String draftDiscardTitle(String reference) {
    return 'Discard $reference?';
  }

  @override
  String get draftDiscardedToast => 'Purchase discarded and stock reversed.';

  @override
  String draftRefusedTitle(String reference) {
    return 'Can’t discard $reference';
  }

  @override
  String get draftRefusedA11y => 'Can’t discard this delivery';

  @override
  String draftRefusedBody(String message) {
    return '$message Complete it instead. Nothing was changed.';
  }

  @override
  String get draftGoneToast =>
      'This pending purchase was already completed or removed.';

  @override
  String get purchaseBackToPurchases => 'Back to Purchases';

  @override
  String get purchaseDetails => 'Details';

  @override
  String get purchaseDate => 'Date';

  @override
  String get purchaseSupplier => 'Supplier';

  @override
  String get purchasePaidFrom => 'Paid from';

  @override
  String get purchaseAmount => 'Amount';

  @override
  String get purchaseDescription => 'Description';

  @override
  String purchaseItems(int count) {
    return 'Items ($count)';
  }

  @override
  String purchaseItemsReturned(int count, int returned) {
    return 'Items ($count) · $returned returned';
  }

  @override
  String get purchaseAttachments => 'Attachments';

  @override
  String get attachmentView => 'View';

  @override
  String get attachmentsNone => 'No attachments.';

  @override
  String get purchasePreview => 'Preview';

  @override
  String get purchaseReturnToSupplier => 'Return to supplier';

  @override
  String get purchaseDelete => 'Delete purchase';

  @override
  String get purchaseDeletedToast =>
      'Purchase deleted. Its stock came back out.';

  @override
  String get purchaseNotFound => 'This purchase is no longer available.';

  @override
  String get purchaseLoadingA11y => 'Loading purchase';

  @override
  String get purchaseRefreshStaleBody => 'This purchase may be out of date.';

  @override
  String get purchaseDocumentTitle => 'Purchase document';

  @override
  String purchaseDocumentA11y(String no, String supplier, String total) {
    return 'Purchase $no from $supplier, $total';
  }

  @override
  String get purchaseDocumentNone => 'This purchase has no document yet.';

  @override
  String get documentLoadFailed => 'Couldn’t load the document.';

  @override
  String get documentLoadingA11y => 'Loading the document';

  @override
  String get attachmentOpenFailed => 'Couldn’t open this file.';

  @override
  String get purchaseFormCompleteTitle => 'Complete purchase';

  @override
  String get purchaseFormEditTitle => 'Edit purchase';

  @override
  String draftNotice(String reference, String name) {
    return 'Completing purchase $reference, recorded in the bar app by $name. Stock was already added; only changes you make here will adjust stock.';
  }

  @override
  String draftNoticePlain(String reference) {
    return 'Completing purchase $reference, recorded in the bar app. Stock was already added; only changes you make here will adjust stock.';
  }

  @override
  String get voucherDate => 'Voucher date';

  @override
  String get supplierField => 'Supplier';

  @override
  String get selectSupplier => 'Select supplier';

  @override
  String get paidFrom => 'Paid from';

  @override
  String get selectAccount => 'Select account';

  @override
  String currentBalance(String money) {
    return 'Current balance $money';
  }

  @override
  String get purchaseItemsSection => 'Items';

  @override
  String get scan => 'Scan';

  @override
  String get overallAmountPaid => 'Overall amount paid';

  @override
  String quantityUnit(String unit) {
    return 'Quantity ($unit)';
  }

  @override
  String get totalAmountPaid => 'Total amount paid';

  @override
  String totalPaidForA11y(String name) {
    return 'Total amount paid for $name';
  }

  @override
  String currentUnitCost(String money) {
    return 'Current unit cost $money';
  }

  @override
  String get countedInFullBottles => 'Counted in full bottles';

  @override
  String unitCostSame(String money) {
    return 'Unit cost $money, same as now';
  }

  @override
  String unitCostNew(String money, String was) {
    return 'New unit cost $money · was $was';
  }

  @override
  String get updateUnitCost => 'Update unit cost';

  @override
  String updateUnitCostA11y(String name) {
    return 'Update unit cost of $name';
  }

  @override
  String get narrationOptional => 'Narration · optional';

  @override
  String get narration => 'Narration';

  @override
  String get narrationPlaceholder => 'Enter narration';

  @override
  String get attachmentsOptional => 'Attachments · optional';

  @override
  String get attachmentsHint => 'Invoices or delivery notes. Up to 2 MB each.';

  @override
  String get attachCamera => 'Camera';

  @override
  String get attachPhotos => 'Photos';

  @override
  String get attachFiles => 'Files';

  @override
  String get attachUploadFailed => 'Couldn’t upload this file.';

  @override
  String get attachUploadFailedNotice =>
      'A file couldn’t be uploaded. Nothing was saved.';

  @override
  String purchaseCtaAdd(String amount) {
    return 'Add purchase · $amount';
  }

  @override
  String get purchaseCtaAddPlain => 'Add purchase';

  @override
  String purchaseCtaComplete(String amount) {
    return 'Complete purchase · $amount';
  }

  @override
  String purchaseCtaUpdate(String amount) {
    return 'Update purchase · $amount';
  }

  @override
  String get purchaseCtaUpdatePlain => 'Update purchase';

  @override
  String get purchaseCreatedToast => 'Purchase created successfully.';

  @override
  String get purchaseCompletedToast => 'Purchase completed successfully.';

  @override
  String get purchaseUpdatedToast => 'Purchase updated successfully.';

  @override
  String get supplierRequired => 'Supplier is required.';

  @override
  String get accountRequired => 'Account is required.';

  @override
  String get amountPaidRequired => 'Enter the amount paid.';

  @override
  String get draftNotFoundTitle => 'Purchase not found';

  @override
  String draftAlreadyCompleted(String voucherNo) {
    return 'This purchase was already completed as $voucherNo';
  }

  @override
  String get viewPurchase => 'View purchase';

  @override
  String get backToPendingPurchases => 'Back to pending purchases';

  @override
  String get purchaseFormLoadingA11y => 'Loading the purchase';

  @override
  String get searchSuppliers => 'Search suppliers';

  @override
  String get newSupplier => 'New supplier';

  @override
  String get searchAccounts => 'Search accounts';

  @override
  String get newAccount => 'New account';

  @override
  String accountRowSub(String group, String money) {
    return '$group · balance $money';
  }

  @override
  String productRowUnitCost(String category, String money) {
    return '$category · unit cost $money';
  }

  @override
  String productRowVariants(String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count variants',
      one: '1 variant',
    );
    return '$category · $_temp0';
  }

  @override
  String productRowInStock(String category, String stock) {
    return '$category · In stock $stock';
  }

  @override
  String variantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count variants',
      one: '1 variant',
    );
    return '$_temp0';
  }

  @override
  String get searchVariants => 'Search variants';

  @override
  String variantRowSub(String money) {
    return 'Unit cost $money · has opening stock';
  }

  @override
  String variantLineName(String product, String variant) {
    return '$product · $variant';
  }

  @override
  String inStockValue(String stock) {
    return 'In stock $stock';
  }

  @override
  String get pickerAllAdded => 'Every product is already in this list.';

  @override
  String get pickerNoStock => 'No product has stock to take off.';

  @override
  String get pickerNoStockedProducts => 'No products with stock';

  @override
  String get scannerTitle => 'Scan a barcode';

  @override
  String get scannerHint => 'Point the camera at the barcode.';

  @override
  String get scannerTorchOn => 'Turn on the torch';

  @override
  String get scannerTorchOff => 'Turn off the torch';

  @override
  String get scannerCameraDenied =>
      'Allow camera access in Settings to scan barcodes.';

  @override
  String scanAlreadyOnPurchase(String name) {
    return '$name is already on this purchase.';
  }

  @override
  String scanNoMatch(String code) {
    return 'No product with code “$code”.';
  }

  @override
  String get suppliersTitle => 'Suppliers';

  @override
  String get suppliersSearch => 'Search name, phone, TIN or email';

  @override
  String supplierRowTin(String phone, String tin) {
    return '$phone · TIN $tin';
  }

  @override
  String suppliersNoMatch(String query) {
    return 'No suppliers match “$query”';
  }

  @override
  String get suppliersEmptyTitle => 'No suppliers yet';

  @override
  String get suppliersEmptyBody => 'Add the suppliers you buy from.';

  @override
  String get suppliersOfflineBody =>
      'Suppliers need a connection. Nothing is kept on this phone.';

  @override
  String get suppliersErrorTitle => 'Couldn’t load suppliers';

  @override
  String get suppliersLoadingA11y => 'Loading suppliers';

  @override
  String get supplierPhone => 'Phone';

  @override
  String get supplierTin => 'TIN number';

  @override
  String get supplierEmail => 'Email';

  @override
  String get supplierAddress => 'Address';

  @override
  String get supplierEdit => 'Edit supplier';

  @override
  String get supplierDelete => 'Delete supplier';

  @override
  String get supplierFormAdd => 'Add supplier';

  @override
  String get supplierFormUpdate => 'Update supplier';

  @override
  String get supplierName => 'Name';

  @override
  String get supplierNamePlaceholder => 'Enter supplier name';

  @override
  String get supplierPhonePlaceholder => 'e.g. 0788 123 456';

  @override
  String get supplierTinOptional => 'TIN number · optional';

  @override
  String get supplierTinPlaceholder => 'Enter TIN number';

  @override
  String get supplierEmailOptional => 'Email · optional';

  @override
  String get supplierEmailPlaceholder => 'Enter email address';

  @override
  String get supplierAddressOptional => 'Address · optional';

  @override
  String get supplierAddressPlaceholder => 'Enter address';

  @override
  String get supplierNameRequired => 'Name is required.';

  @override
  String get supplierPhoneRequired => 'Phone is required.';

  @override
  String get supplierPhoneInvalid =>
      'Enter a phone number with digits only, like 0788 123 456.';

  @override
  String get supplierEmailInvalid => 'Check the email, like name@example.com.';

  @override
  String get supplierCreatedToast => 'Supplier created successfully.';

  @override
  String get supplierUpdatedToast => 'Supplier updated successfully.';

  @override
  String get supplierDeleteBody =>
      'It can’t be picked on new purchases any more. Enter your passcode to delete.';

  @override
  String get activityLoadingA11y => 'Loading activity';

  @override
  String get activityEmptyTitle => 'No activity logs found';

  @override
  String get activityEmptyBody => 'Changes to this record show here.';

  @override
  String get activityErrorTitle => 'Couldn’t load activity logs';

  @override
  String get activityErrorBody =>
      'Something went wrong while loading the activity logs.';

  @override
  String get activityOfflineBody =>
      'Activity needs a connection. Nothing is kept on this phone.';

  @override
  String get activityEnd => 'You’ve reached the end of the activity logs';

  @override
  String get activityOperationType => 'Operation type';

  @override
  String get activityUser => 'User';

  @override
  String get activityRequestTime => 'Request time';

  @override
  String get activityIpAddress => 'IP address';

  @override
  String get activityUserAgent => 'User agent';

  @override
  String get activityStatus => 'Status';

  @override
  String get activityPrevious => 'Previous';

  @override
  String get activityNew => 'New';

  @override
  String get activityCreate => 'Create';

  @override
  String get activityUpdate => 'Update';

  @override
  String get activityDelete => 'Delete';

  @override
  String get activitySystem => 'System';

  @override
  String activityAllChanges(int count) {
    return 'All changes ($count)';
  }

  @override
  String get activityViewMore => 'View more';

  @override
  String get movTitleCount => 'Stock adjustments';

  @override
  String get movTitleDamage => 'Damages';

  @override
  String get movTitleLoss => 'Thefts and losses';

  @override
  String get movTitleSample => 'Samples and gifts';

  @override
  String get movNewCount => 'New stock adjustment';

  @override
  String get movNewDamage => 'Record a damage';

  @override
  String get movNewLoss => 'Record a theft or loss';

  @override
  String get movNewSample => 'Record a sample or gift';

  @override
  String get movSearch => 'Search product or reason';

  @override
  String get movFilterByDate => 'Filter by date';

  @override
  String movEmptyCount(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'today': 'No stock adjustments today',
      'yesterday': 'No stock adjustments yesterday',
      'other': 'No stock adjustments in this period',
    });
    return '$_temp0';
  }

  @override
  String movEmptyDamage(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'today': 'No damages today',
      'yesterday': 'No damages yesterday',
      'other': 'No damages in this period',
    });
    return '$_temp0';
  }

  @override
  String movEmptyLoss(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'today': 'No thefts and losses today',
      'yesterday': 'No thefts and losses yesterday',
      'other': 'No thefts and losses in this period',
    });
    return '$_temp0';
  }

  @override
  String movEmptySample(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'today': 'No samples and gifts today',
      'yesterday': 'No samples and gifts yesterday',
      'other': 'No samples and gifts in this period',
    });
    return '$_temp0';
  }

  @override
  String get movEmptyBodyCanAdd => 'Try another period, or record one with +.';

  @override
  String get movEmptyBody => 'Try another period.';

  @override
  String get movSearchHint => 'Entries are found by product or reason.';

  @override
  String get movOfflineBody =>
      'Stock movements need a connection. Nothing is kept on this phone.';

  @override
  String get movErrorTitle => 'Couldn’t load stock movements';

  @override
  String get movLoadingA11y => 'Loading stock movements';

  @override
  String get movDetailDate => 'Date';

  @override
  String get movDetailProduct => 'Product';

  @override
  String get movDetailChange => 'Change';

  @override
  String get movDetailCounted => 'Counted';

  @override
  String get movDetailChangeValue => 'Change value';

  @override
  String get movDetailQuantity => 'Quantity';

  @override
  String get movDetailQuantityValue => 'Quantity value';

  @override
  String get movDetailReason => 'Reason';

  @override
  String movCountedFull(int count) {
    return '$count full';
  }

  @override
  String movCountedWeighed(String grams, int percent) {
    return '$grams g ($percent%)';
  }

  @override
  String movCountedPortions(int count, String portion, int percent) {
    return '$count $portion ($percent%)';
  }

  @override
  String get movDeleteAdjustment => 'Delete this adjustment';

  @override
  String get movDeleteEntry => 'Delete this entry';

  @override
  String get movDeleteAdjustmentTitle => 'Delete this adjustment?';

  @override
  String get movDeleteEntryTitle => 'Delete this entry?';

  @override
  String get movDeleteBody => 'Enter your passcode to delete it.';

  @override
  String get movSavedCount => 'Stock adjustment recorded successfully.';

  @override
  String get movSavedDamage => 'Damage recorded successfully.';

  @override
  String get movSavedLoss => 'Theft or loss recorded successfully.';

  @override
  String get movSavedSample => 'Sample or gift recorded successfully.';

  @override
  String get movDeletedCount => 'Stock adjustment deleted successfully.';

  @override
  String get movDeletedDamage => 'Damage deleted successfully.';

  @override
  String get movDeletedLoss => 'Theft or loss deleted successfully.';

  @override
  String get movDeletedSample => 'Sample or gift deleted successfully.';

  @override
  String get movPendingToast =>
      'Recorded. Stock changes once a manager approves it.';

  @override
  String get movFormSubCount =>
      'Enter what is on the shelf. The difference is saved as the adjustment.';

  @override
  String get movFormSubDamage =>
      'Broken or spoiled stock. It comes off the stock and is booked as a damage expense.';

  @override
  String get movFormSubLoss =>
      'Stock that went missing. It comes off the stock and is booked as a loss.';

  @override
  String get movFormSubSample =>
      'Stock given away for free. It comes off the stock and is booked as a gift expense.';

  @override
  String get movFormDate => 'Date';

  @override
  String get movAddEntry => 'Add entry';

  @override
  String movTotalEntries(int count) {
    return 'Total entries: $count';
  }

  @override
  String countSystemQuantity(String quantity) {
    return 'System quantity $quantity';
  }

  @override
  String get countPhysicalQuantity => 'Physical quantity';

  @override
  String countWhatYouCounted(String unit) {
    return 'What you counted, in $unit';
  }

  @override
  String countCounted(String quantity) {
    return 'Counted $quantity';
  }

  @override
  String countChange(String change) {
    return 'Change $change';
  }

  @override
  String get countReason => 'Reason';

  @override
  String get countReasonPlaceholder => 'e.g. Broken, not recorded';

  @override
  String get countReasonRequired => 'Reason is required.';

  @override
  String countMissingOpen(String remainder) {
    return 'The system expects an open one with $remainder left. Add it, or leave it out if it is finished: it will then be taken off the stock.';
  }

  @override
  String get countFinishCounting =>
      'Finish counting the full and open units before saving.';

  @override
  String get countPickerHint =>
      'Opens the product picker. Each product can be counted once per count.';

  @override
  String countFullOpen(String full) {
    return '$full full + 1 open';
  }

  @override
  String countFullOpenWith(String full, String remainder) {
    return '$full full + 1 open ($remainder)';
  }

  @override
  String countCta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adjust stock · $count products',
      one: 'Adjust stock · 1 product',
      zero: 'Adjust stock',
    );
    return '$_temp0';
  }

  @override
  String get removalQuantity => 'Quantity';

  @override
  String removalInUnit(String unit) {
    return 'In $unit';
  }

  @override
  String get removalWholeBottles => 'Whole bottles only';

  @override
  String get removalReasonOptional => 'Reason · optional';

  @override
  String get removalReasonPlaceholderDamage => 'e.g. Dropped crate';

  @override
  String get removalReasonPlaceholderLoss => 'e.g. Missing after the event';

  @override
  String get removalReasonPlaceholderSample => 'e.g. For the DJ';

  @override
  String removalCtaDamage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Record damage · $count entries',
      one: 'Record damage · 1 entry',
      zero: 'Record damage',
    );
    return '$_temp0';
  }

  @override
  String removalCtaLoss(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Record loss · $count entries',
      one: 'Record loss · 1 entry',
      zero: 'Record loss',
    );
    return '$_temp0';
  }

  @override
  String removalCtaSample(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Record gift · $count entries',
      one: 'Record gift · 1 entry',
      zero: 'Record gift',
    );
    return '$_temp0';
  }

  @override
  String get removalPickerHint =>
      'Opens the product picker with in-stock products.';

  @override
  String get removalQuantityRequired => 'Enter a quantity of at least 1.';

  @override
  String get returnsTitle => 'Supplier returns';

  @override
  String get returnsSearch => 'Search notes';

  @override
  String returnsWindowButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Return window, $count days',
      one: 'Return window, 1 day',
    );
    return '$_temp0';
  }

  @override
  String get returnsNew => 'New supplier return';

  @override
  String returnsRowTitle(String no) {
    return 'Return for $no';
  }

  @override
  String get returnsRowTitleFallback => 'Supplier return';

  @override
  String returnsRowMeta(String date, String name) {
    return '$date · by $name';
  }

  @override
  String get returnsEmptyTitle => 'No returns in this period';

  @override
  String get returnsEmptyBody => 'Goods sent back to a supplier show here.';

  @override
  String get returnsSearchHint => 'Returns are found by their notes.';

  @override
  String get returnsOfflineBody =>
      'Supplier returns need a connection. Nothing is kept on this phone.';

  @override
  String get returnsErrorTitle => 'Couldn’t load supplier returns';

  @override
  String get returnsLoadingA11y => 'Loading supplier returns';

  @override
  String get returnDetailsA11y => 'Supplier return details';

  @override
  String get returnDetailDate => 'Date';

  @override
  String get returnDetailReference => 'Reference purchase no.';

  @override
  String get returnDetailTotal => 'Total return amount';

  @override
  String get returnDetailNotes => 'Notes';

  @override
  String get returnDetailCreator => 'Creator';

  @override
  String get returnDetailItems => 'Return items';

  @override
  String get returnDelete => 'Delete return';

  @override
  String get returnDeleteTitle => 'Delete this return?';

  @override
  String returnDeleteBody(String items) {
    return 'The $items go back into stock. Enter your passcode to delete.';
  }

  @override
  String get returnDeletedToast =>
      'Supplier return deleted. Its items are back in stock.';

  @override
  String get returnWindowTitle => 'Return window';

  @override
  String get returnWindowDays => 'Return window days';

  @override
  String get returnWindowRule => 'Whole days, at least 1.';

  @override
  String get returnWindowHelp =>
      'How long after a purchase its goods can go back to the supplier. The same setting covers client returns.';

  @override
  String get returnWindowFewer => 'One day fewer';

  @override
  String get returnWindowMore => 'One day more';

  @override
  String get returnWindowSave => 'Update return window';

  @override
  String returnWindowSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Return window set to $count days.',
      one: 'Return window set to 1 day.',
    );
    return '$_temp0';
  }

  @override
  String get returnNewTitle => 'New return';

  @override
  String get returnFindReceipt => 'Find the purchase receipt';

  @override
  String get returnPurchaseNumber => 'Purchase number';

  @override
  String get returnPurchasePlaceholder => 'e.g. PUV-43';

  @override
  String get returnSearch => 'Search';

  @override
  String get returnEnterNumber => 'Enter a purchase number.';

  @override
  String get returnNotFound =>
      'Purchase not found. Check the number and try again.';

  @override
  String returnNotAPurchase(String no) {
    return 'No purchase with number $no.';
  }

  @override
  String get returnLookupOffline =>
      'No internet connection. Check Wi-Fi or mobile data, then search again.';

  @override
  String get returnEmptyHint =>
      'Enter the purchase number from the receipt, like PUV-43, to see what can go back.';

  @override
  String get returnPurchaseNo => 'Purchase no.';

  @override
  String get returnPurchaseDate => 'Purchase date';

  @override
  String get returnSupplier => 'Supplier';

  @override
  String get returnTotalAmount => 'Total amount';

  @override
  String get returnIneligible => 'Ineligible for return';

  @override
  String returnWindowEnded(int days, String day) {
    return 'The $days-day return window for this purchase ended on $day.';
  }

  @override
  String get returnWindowEndedUnknown =>
      'The return window for this purchase has ended.';

  @override
  String get returnAllReturned =>
      'Everything on this purchase was already returned.';

  @override
  String get returnProductsPurchased => 'Products purchased';

  @override
  String get returnSelectToReturn => 'Select the ones to return.';

  @override
  String returnCounts(String purchased, String returned, String available) {
    return 'Purchased $purchased · Returned $returned · Available $available';
  }

  @override
  String returnUnitPrice(String money) {
    return 'Unit price $money';
  }

  @override
  String get returnQuantity => 'Return quantity';

  @override
  String get returnSelectItem => 'Select at least one item to return.';

  @override
  String get returnPaymentMode => 'Payment mode';

  @override
  String get returnPaymentHelp => 'Where the supplier’s refund goes.';

  @override
  String get returnSelectPayment => 'Select a payment method.';

  @override
  String get returnNotesOptional => 'Notes · optional';

  @override
  String get returnNotesPlaceholder => 'Why it is going back';

  @override
  String returnCtaTo(String amount, String supplier) {
    return 'Return $amount to $supplier';
  }

  @override
  String returnCtaAmount(String amount) {
    return 'Return $amount';
  }

  @override
  String get returnSubmit => 'Submit supplier return';

  @override
  String returnSubmittedToast(String quantity) {
    return 'Supplier return submitted. Stock went down by $quantity.';
  }

  @override
  String get returnLookupA11y => 'Looking up the purchase';

  @override
  String get activityJustNow => 'Just now';

  @override
  String activityMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String activityHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String activityDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String activityMoreChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more changes',
      one: 'and 1 more change',
    );
    return '$_temp0';
  }

  @override
  String activityRelated(int count) {
    return 'Related activities ($count)';
  }

  @override
  String get activityUserName => 'Name';

  @override
  String get activityUserEmail => 'Email';

  @override
  String activityChangeA11y(String field, String from, String to) {
    return '$field, from $from to $to';
  }

  @override
  String get scannerCameraFailed => 'Couldn’t start the camera.';

  @override
  String get productDeleteOffline =>
      'No internet connection. The product isn’t deleted.';

  @override
  String get productsChipGroupA11y => 'Show';

  @override
  String pfMl(String ml) {
    return '$ml ml';
  }

  @override
  String pfSetSizeBeforeUse(String size) {
    return 'Set the size of $size in Portion sizes before using it on a product.';
  }

  @override
  String pfSizeBiggerThanBottle(String size, String ml, String bottle) {
    return '$size ($ml ml) is bigger than this bottle ($bottle ml).';
  }

  @override
  String get openingCtaHint => 'Fill in the missing fields first.';

  @override
  String get categoryDeleteOffline =>
      'No internet connection. The category isn’t deleted.';

  @override
  String get portionSavePartialLead => 'Not every change was saved.';

  @override
  String purchaseReceivedAt(String time) {
    return 'received $time';
  }

  @override
  String purchaseLineReturned(String line, String returned) {
    return '$line · $returned returned';
  }

  @override
  String get draftDiscarding => 'Discarding';

  @override
  String get supplierGone => 'This supplier was deleted on another device.';

  @override
  String get supplierDeleteOffline =>
      'No internet connection. The supplier isn’t deleted.';

  @override
  String pfItemNoPrice(String name) {
    return '$name has no price or cost yet, so it can’t go in a promotion.';
  }

  @override
  String get returnLookupFailed =>
      'Couldn’t look up this purchase. Search again.';

  @override
  String purchaseRecordedQuantity(String quantity) {
    return 'Saved as $quantity';
  }

  @override
  String get repFinancialReports => 'Financial reports';

  @override
  String get repInventoryReport => 'Inventory report';

  @override
  String get repBusinessLoans => 'Business loans';

  @override
  String get repChargedLoans => 'Charged loans';

  @override
  String get repBalanceSheet => 'Balance sheet';

  @override
  String get repIncomeStatement => 'Income statement';

  @override
  String get repCashFlow => 'Cash flow statement';

  @override
  String get repGeneralLedger => 'General ledger';

  @override
  String get repTrialBalance => 'Trial balance';

  @override
  String get repTransactions => 'Transactions';

  @override
  String get repStockAndLoansA11y => 'Stock and loans';

  @override
  String get repNoAccessTitle => 'No reports access';

  @override
  String get repNoAccessBody =>
      'Ask the business owner to give your role access to reports.';

  @override
  String get repSearchLedgers => 'Search ledgers';

  @override
  String get repSearchClients => 'Search clients';

  @override
  String get repSearchClientOrEmployee => 'Search client or employee';

  @override
  String get repSearchNameOrCode => 'Search name or code';

  @override
  String get repSearchTransactions => 'Search transactions';

  @override
  String get repSearchEmployees => 'Search employees';

  @override
  String get repFilter => 'Filter';

  @override
  String get repFilterByProduct => 'Filter by product';

  @override
  String get repFilterByYear => 'Filter by year';

  @override
  String get repFilterByServer => 'Filter by server';

  @override
  String get repFilterBalanceSheet => 'Filter balance sheet';

  @override
  String get repFilterIncomeStatement => 'Filter income statement';

  @override
  String get repFilterCashFlow => 'Filter cash flow statement';

  @override
  String get repFilterTrialBalance => 'Filter trial balance';

  @override
  String get repAnyServer => 'Any server';

  @override
  String get repAllCategories => 'All categories';

  @override
  String get repCategory => 'Category';

  @override
  String get repApplyFilter => 'Apply filter';

  @override
  String get repShowEverything => 'Show everything';

  @override
  String get repNothingMatches => 'Nothing matches';

  @override
  String get repNoLoansByServer => 'No loans by this server';

  @override
  String repChipYear(String year) {
    return 'Year: $year';
  }

  @override
  String repChipCategory(String name) {
    return 'Category: $name';
  }

  @override
  String repChipServer(String name) {
    return 'Server: $name';
  }

  @override
  String repChipProduct(String name) {
    return 'Product: $name';
  }

  @override
  String repShowMovements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count movements',
      one: 'Show 1 movement',
    );
    return '$_temp0';
  }

  @override
  String repShowLedgers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count ledgers',
      one: 'Show 1 ledger',
    );
    return '$_temp0';
  }

  @override
  String repShowClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count clients',
      one: 'Show 1 client',
    );
    return '$_temp0';
  }

  @override
  String repShowCharges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count charges',
      one: 'Show 1 charge',
    );
    return '$_temp0';
  }

  @override
  String get repShowMovementsNoCount => 'Show movements';

  @override
  String get repShowLedgersNoCount => 'Show ledgers';

  @override
  String get repShowClientsNoCount => 'Show clients';

  @override
  String get repShowChargesNoCount => 'Show charges';

  @override
  String repCountMovements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movements',
      one: '1 movement',
    );
    return '$_temp0';
  }

  @override
  String repCountLedgers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ledgers',
      one: '1 ledger',
    );
    return '$_temp0';
  }

  @override
  String repCountClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients',
      one: '1 client',
    );
    return '$_temp0';
  }

  @override
  String repCountLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count loans',
      one: '1 loan',
    );
    return '$_temp0';
  }

  @override
  String repCountCharges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count charges',
      one: '1 charge',
    );
    return '$_temp0';
  }

  @override
  String repCountTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get repTotalLoanBalance => 'Total loan balance';

  @override
  String get repTotalCharged => 'Total charged';

  @override
  String get repOpeningBalance => 'Opening balance';

  @override
  String get repClosingBalance => 'Closing balance';

  @override
  String get repTotalDebits => 'Total debits';

  @override
  String get repTotalCredits => 'Total credits';

  @override
  String get repTotalAssets => 'Total assets';

  @override
  String get repLiabilitiesEquity => 'Liabilities + equity';

  @override
  String get repTotalToCharge => 'Total to charge';

  @override
  String repFigureA11y(String label, String value) {
    return '$label, $value';
  }

  @override
  String get repIn => 'In';

  @override
  String get repOut => 'Out';

  @override
  String repRemaining(String quantity) {
    return 'Remaining $quantity';
  }

  @override
  String get repOpSold => 'Sold';

  @override
  String get repOpPurchased => 'Purchased';

  @override
  String get repOpCorrection => 'Correction';

  @override
  String get repOpConsumption => 'Consumption';

  @override
  String get repOpDamaged => 'Damaged';

  @override
  String get repOpSample => 'Sample';

  @override
  String get repOpLost => 'Lost';

  @override
  String get repOpStockCountIn => 'Stock count (in)';

  @override
  String get repOpStockCountOut => 'Stock count (out)';

  @override
  String get repOpStockReturn => 'Stock return';

  @override
  String get repOpOpeningStock => 'Opening stock';

  @override
  String repBusinessLoanMeta(String total, String paid) {
    return 'Total $total · Paid $paid';
  }

  @override
  String repBusinessLoanA11y(
    String name,
    String balance,
    String total,
    String paid,
  ) {
    return '$name, remaining $balance, Total $total, Paid $paid';
  }

  @override
  String get repShowLess => 'Show less';

  @override
  String repMoreLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count more',
    );
    return '$_temp0';
  }

  @override
  String repMoreLoansA11y(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count more loans',
      one: 'Show 1 more loan',
    );
    return '$_temp0';
  }

  @override
  String repLoansOfA11y(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count loans of $name',
      one: '1 loan of $name',
    );
    return '$_temp0';
  }

  @override
  String repClientTotalA11y(String name, String total) {
    return '$name, total $total';
  }

  @override
  String get repNoClientLoansMatch => 'No client loans match';

  @override
  String get repClearSearchAndFilter => 'Clear search and filter';

  @override
  String get repNoClientLoansPeriod => 'No client loans in this period';

  @override
  String get repNoClientLoans => 'No client loans';

  @override
  String get repNothingInPeriod => 'Nothing in this period';

  @override
  String get repTryLongerPeriod => 'Try a longer period.';

  @override
  String get repShowAllTime => 'Show all time';

  @override
  String get repShowAsOfToday => 'Show as of today';

  @override
  String get repTryAnotherWord => 'Try another word, or a longer period.';

  @override
  String get repTryCategoryOrYear => 'Try another category or year.';

  @override
  String get repTryPeriodOrServer => 'Try a longer period or another server.';

  @override
  String get repNoMovementsYet => 'No stock movements yet';

  @override
  String get repNoBusinessLoans => 'No business loans';

  @override
  String get repRemoveFilter => 'Remove filter';

  @override
  String get repNoActiveCharges => 'No active charges';

  @override
  String get repNoRevertedCharges => 'No reverted charges';

  @override
  String get repCategoryGone => 'That category no longer exists.';

  @override
  String get repLedgerGone => 'This ledger is no longer available.';

  @override
  String get repLoadingInventoryA11y => 'Loading the inventory report';

  @override
  String get repLoadingBusinessLoansA11y => 'Loading business loans';

  @override
  String get repLoadingClientLoansA11y => 'Loading client loans';

  @override
  String get repLoadingChargedLoansA11y => 'Loading charged loans';

  @override
  String get repLoadingBalanceSheetA11y => 'Loading the balance sheet';

  @override
  String get repLoadingIncomeStatementA11y => 'Loading the income statement';

  @override
  String get repLoadingCashFlowA11y => 'Loading the cash flow statement';

  @override
  String get repLoadingTrialBalanceA11y => 'Loading the trial balance';

  @override
  String get repLoadingGeneralLedgerA11y => 'Loading the general ledger';

  @override
  String get repLoadingTransactionsA11y => 'Loading transactions';

  @override
  String get repLoadingLoansA11y => 'Loading loans';

  @override
  String get repLoadingEmployeesA11y => 'Loading employees';

  @override
  String get repExportInventory => 'Export inventory report';

  @override
  String get repExportBusinessLoans => 'Export business loans';

  @override
  String get repExportClientLoans => 'Export client loans';

  @override
  String get repExportChargedLoans => 'Export charged loans';

  @override
  String get repExportBalanceSheet => 'Export balance sheet';

  @override
  String get repExportIncomeStatement => 'Export income statement';

  @override
  String get repExportCashFlow => 'Export cash flow statement';

  @override
  String get repExportGeneralLedger => 'Export general ledger';

  @override
  String get repExportTransactions => 'Export transactions';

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
    return '$period · laid out as on the screen';
  }

  @override
  String repStatementExportSubFiltered(String period) {
    return '$period · filtered · laid out as on the screen';
  }

  @override
  String get repCreatingPdf => 'Creating PDF…';

  @override
  String get repPdfFailed => 'Couldn’t create the PDF. Try again.';

  @override
  String repTransactionsFile(String ledger) {
    return 'Transactions for $ledger';
  }

  @override
  String get repColDate => 'Date';

  @override
  String get repColProductName => 'Product name';

  @override
  String get repColProductCode => 'Product code';

  @override
  String get repColAction => 'Action';

  @override
  String get repColOperation => 'Operation';

  @override
  String get repColQuantity => 'Quantity';

  @override
  String get repColRemainingStock => 'Remaining stock quantity';

  @override
  String get repColLedger => 'Ledger';

  @override
  String get repColTotalLoan => 'Total loan';

  @override
  String get repColPaidLoan => 'Paid loan';

  @override
  String get repColRemainingLoan => 'Remaining loan';

  @override
  String get repColClient => 'Client';

  @override
  String get repColPhone => 'Phone';

  @override
  String get repColLoans => 'Loans';

  @override
  String get repColDateCharged => 'Date charged';

  @override
  String get repColEmployee => 'Employee';

  @override
  String get repColSale => 'Sale';

  @override
  String get repColSaleDate => 'Sale date';

  @override
  String get repColAmountCharged => 'Amount charged';

  @override
  String get repColBalance => 'Balance';

  @override
  String get repTabActive => 'Active';

  @override
  String get repTabReverted => 'Reverted';

  @override
  String get repDateCharged => 'Date charged';

  @override
  String repDateChargedA11y(String period) {
    return 'Date charged, $period. Change';
  }

  @override
  String get repChargeToEmployee => 'Charge to employee';

  @override
  String repChargedRowA11y(String client, String amount, String employee) {
    return '$client, $amount charged to $employee. Details';
  }

  @override
  String repChargedOn(String day) {
    return 'Charged $day';
  }

  @override
  String repPaidAmount(String amount) {
    return 'Paid $amount';
  }

  @override
  String get repChargedLoanDetails => 'Charged loan details';

  @override
  String get repDetailClient => 'Client';

  @override
  String get repDetailPhone => 'Phone number';

  @override
  String get repDetailEmployee => 'Employee';

  @override
  String get repDetailSale => 'Sale';

  @override
  String get repDetailSaleDate => 'Sale date';

  @override
  String get repDetailSaleAmount => 'Sale amount';

  @override
  String get repDetailPaidBefore => 'Paid before charge';

  @override
  String get repDetailAmountCharged => 'Amount charged';

  @override
  String get repDetailNote => 'Note';

  @override
  String get repDetailChargedBy => 'Charged by';

  @override
  String get repDetailChargedOn => 'Charged on';

  @override
  String get repDetailRevertedBy => 'Reverted by';

  @override
  String get repDetailRevertedOn => 'Reverted on';

  @override
  String get repDetailReason => 'Reason';

  @override
  String get repRevertCharge => 'Revert charge';

  @override
  String get repRevertTitle => 'Revert this charge?';

  @override
  String get repRevertBody =>
      'The loan goes back to the client with its balance, and the employee is no longer charged for it. The record is kept under Reverted.';

  @override
  String get repReasonOptional => 'Reason · optional';

  @override
  String get repReasonPlaceholder => 'Why it’s reverted';

  @override
  String get repReasonA11y => 'Reason';

  @override
  String repRevertPasscodeBody(String amount, String employee) {
    return 'Revert $amount charged to $employee. Enter your 4-digit passcode.';
  }

  @override
  String get repReverting => 'Reverting';

  @override
  String get repRevertedToast => 'Charge reverted successfully.';

  @override
  String get repEmployee => 'Employee';

  @override
  String get repSelectEmployee => 'Select employee';

  @override
  String repEmployeeA11y(String name) {
    return 'Employee, $name';
  }

  @override
  String get repEmployeeNoneA11y => 'Employee, none selected';

  @override
  String get repStartDate => 'Start date';

  @override
  String get repEndDate => 'End date';

  @override
  String get repPickDate => 'Pick a date';

  @override
  String repDateFieldA11y(String field, String date) {
    return '$field, $date';
  }

  @override
  String repLoansCount(int count) {
    return 'Loans ($count)';
  }

  @override
  String get repSelectAll => 'Select all';

  @override
  String repLoanRowA11y(String client, String sale, String balance) {
    return '$client, $sale, $balance';
  }

  @override
  String get repChooseEmployeeAndPeriod =>
      'Choose the employee and the period to see the loans';

  @override
  String get repNoOpenLoans => 'No open loans found';

  @override
  String get repNotesOptional => 'Notes · optional';

  @override
  String get repNotesPlaceholder => 'Enter notes';

  @override
  String get repNotesA11y => 'Notes';

  @override
  String repChargeCta(String amount) {
    return 'Charge to employee · $amount';
  }

  @override
  String repChargePasscodeBody(String total, String employee) {
    return 'Charge $total to $employee. Enter your 4-digit passcode.';
  }

  @override
  String get repCharging => 'Charging';

  @override
  String repLoansCharged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Loans charged: $count',
      one: 'Loans charged: 1',
    );
    return '$_temp0';
  }

  @override
  String get repNoLoansCharged => 'No loans charged';

  @override
  String repLoansNotCharged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Loans not charged: $count',
      one: 'Loans not charged: 1',
    );
    return '$_temp0';
  }

  @override
  String repSkippedLine(String client, String sale, String amount) {
    return '$client · $sale · $amount';
  }

  @override
  String get repViewChargedLoans => 'View charged loans';

  @override
  String get repNothingCharged => 'Nothing was charged.';

  @override
  String get repLoanBalance => 'Loan balance';

  @override
  String get repExpandAll => 'Expand all';

  @override
  String get repCollapseAll => 'Collapse all';

  @override
  String get repGroupHint => 'Shows its accounts';

  @override
  String get repGrossProfit => 'Gross profit';

  @override
  String get repGrossLoss => 'Gross loss';

  @override
  String get repOperatingProfit => 'Operating profit';

  @override
  String get repOperatingLoss => 'Operating loss';

  @override
  String get repNetProfit => 'Net profit';

  @override
  String get repNetLoss => 'Net loss';

  @override
  String get repNetIncrease => 'Net increase in cash';

  @override
  String get repNetDecrease => 'Net decrease in cash';

  @override
  String get repCatAssets => 'Assets';

  @override
  String get repCatLiabilities => 'Liabilities';

  @override
  String get repCatEquity => 'Equity';

  @override
  String get repCatIncome => 'Income';

  @override
  String get repCatExpense => 'Expense';

  @override
  String get repCatInflows => 'Cash Inflows';

  @override
  String get repCatOutflows => 'Cash Outflows';

  @override
  String get repRetainedEarnings => 'Retained Earnings';

  @override
  String get repAccumulatedProfit => 'Accumulated Profit';

  @override
  String get repAccumulatedLoss => 'Accumulated Loss';

  @override
  String get repProfitLossAccount => 'Profit / Loss A/C';

  @override
  String get repUncategorized => 'Uncategorized';

  @override
  String get repAsOfSheet => 'As of';

  @override
  String repAsOfToday(String day) {
    return 'As of today · $day';
  }

  @override
  String repAsOfYesterday(String day) {
    return 'As of yesterday · $day';
  }

  @override
  String repAsOfDay(String day) {
    return 'As of $day';
  }

  @override
  String repAsOfCta(String day) {
    return 'Show as of $day';
  }

  @override
  String repAsOfA11y(String name) {
    return 'As of $name. Change';
  }

  @override
  String get repDate => 'Date';

  @override
  String get repDebit => 'Debit';

  @override
  String get repCredit => 'Credit';

  @override
  String get repTotal => 'Total';

  @override
  String get repDebitNone => 'Debit none';

  @override
  String get repCreditNone => 'Credit none';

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
    return 'Code $code';
  }

  @override
  String repDebitsCredits(String debits, String credits) {
    return 'Debits $debits · Credits $credits';
  }

  @override
  String repLedgerRowA11y(String name, String balance) {
    return '$name, balance $balance. Transactions';
  }

  @override
  String repBalanceAmount(String amount) {
    return 'Balance $amount';
  }

  @override
  String get repVoucherPayment => 'Payment made';

  @override
  String get repVoucherReceipt => 'Payment received';

  @override
  String get repVoucherContra => 'Money transfer';

  @override
  String get repVoucherSale => 'Sale';

  @override
  String get repVoucherCreditSale => 'Credit sale';

  @override
  String get repVoucherPurchase => 'Purchase';

  @override
  String get repVoucherJournal => 'Journal';

  @override
  String get repChargePasscodeTitle => 'Confirm your passcode';

  @override
  String get repRevertPasscodeTitle => 'Confirm your passcode';

  @override
  String get repLedgersEmpty => 'No ledger entries yet';

  @override
  String get repTransactionsEmpty => 'No transactions yet';

  @override
  String repGroupCurrent(String category) {
    return 'Current $category';
  }

  @override
  String repGroupNonCurrent(String category) {
    return 'Non Current $category';
  }

  @override
  String repGroupOperating(String category) {
    return 'Operating $category';
  }

  @override
  String repGroupNonOperating(String category) {
    return 'Non Operating $category';
  }

  @override
  String repGroupDirect(String category) {
    return 'Direct $category';
  }

  @override
  String repGroupIndirect(String category) {
    return 'Indirect $category';
  }

  @override
  String repGroupFixed(String category) {
    return 'Fixed $category';
  }

  @override
  String repGroupVariable(String category) {
    return 'Variable $category';
  }

  @override
  String repGroupIntangible(String category) {
    return 'Intangible $category';
  }

  @override
  String repGroupContingent(String category) {
    return 'Contingent $category';
  }

  @override
  String repGroupReserve(String category) {
    return 'Reserve $category';
  }

  @override
  String get finPaymentsMade => 'Payments made';

  @override
  String get finPaymentsReceived => 'Payments received';

  @override
  String get finMoneyTransfers => 'Money transfers';

  @override
  String get finFinancialAccounts => 'Financial accounts';

  @override
  String get finQuickPaymentReceivedFirst => 'Payment';

  @override
  String get finQuickPaymentReceivedSecond => 'received';

  @override
  String get finQuickMoneyTransferFirst => 'Money';

  @override
  String get finQuickMoneyTransferSecond => 'transfer';

  @override
  String get finQuickNewAccountFirst => 'New';

  @override
  String get finQuickNewAccountSecond => 'account';

  @override
  String get finNewPaymentMadeA11y => 'New payment made';

  @override
  String get finNewPaymentReceivedA11y => 'New payment received';

  @override
  String get finNewMoneyTransferA11y => 'New money transfer';

  @override
  String get finNewAccountA11y => 'New financial account';

  @override
  String get finNoAccessTitle => 'No finance access';

  @override
  String get finNoAccessBody =>
      'Ask the business owner to give your role access to payments or accounts.';

  @override
  String get finSearchPayments => 'Search payments';

  @override
  String get finSearchTransfers => 'Search transfers';

  @override
  String get finExportPaymentsMade => 'Export payments made';

  @override
  String get finExportPaymentsReceived => 'Export payments received';

  @override
  String get finExportMoneyTransfers => 'Export money transfers';

  @override
  String finPeriodA11y(String period) {
    return 'Period, $period. Change';
  }

  @override
  String finPaymentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String finTransfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transfers',
      one: '1 transfer',
    );
    return '$_temp0';
  }

  @override
  String finParticularsMore(String names, int count) {
    return '$names +$count more';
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
  String get finEmptyPaymentsMade => 'No payments made yet';

  @override
  String get finEmptyPaymentsReceived => 'No payments received yet';

  @override
  String get finEmptyMoneyTransfers => 'No money transfers yet';

  @override
  String get finEmptyBody => 'They show here once you add one.';

  @override
  String get finAddPayment => 'Add payment';

  @override
  String get finAddTransfer => 'Add transfer';

  @override
  String get finNoResultsBody => 'Try another word, or a longer period.';

  @override
  String get finNothingInPeriod => 'Nothing in this period';

  @override
  String get finNothingInPeriodBody => 'Try a longer period or fewer filters.';

  @override
  String get finShowAll => 'Show all';

  @override
  String get finFilterPaymentsMade => 'Filter payments made';

  @override
  String get finFilterPaymentsReceived => 'Filter payments received';

  @override
  String get finFilterMoneyTransfers => 'Filter money transfers';

  @override
  String get finAnyLedger => 'Any ledger';

  @override
  String finFilterPickA11y(String title, String value) {
    return '$title, $value';
  }

  @override
  String finFilterPickAnyA11y(String title) {
    return '$title, any';
  }

  @override
  String finShowPayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count payments',
      one: 'Show 1 payment',
    );
    return '$_temp0';
  }

  @override
  String finShowTransfers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count transfers',
      one: 'Show 1 transfer',
    );
    return '$_temp0';
  }

  @override
  String get finShowPaymentsNoCount => 'Show payments';

  @override
  String get finShowTransfersNoCount => 'Show transfers';

  @override
  String get finNothingMatches => 'Nothing matches';

  @override
  String get finBackToFilters => 'Back to filters';

  @override
  String get finSearchLedgers => 'Search ledgers';

  @override
  String get finExportFiltered => 'filtered';

  @override
  String finExportSearch(String query) {
    return '“$query”';
  }

  @override
  String get finExportColPaymentFor => 'Payment For';

  @override
  String get finExportColPaymentFrom => 'Payment From';

  @override
  String get finExportColFromAccount => 'From Account';

  @override
  String get finExportColToAccount => 'To Account';

  @override
  String get finExportColAmount => 'Amount';

  @override
  String get finExportColCode => 'Code';

  @override
  String get finExportColName => 'Name';

  @override
  String get finExportColGroup => 'Group';

  @override
  String get finPaymentFor => 'Payment for';

  @override
  String get finPaymentFrom => 'Payment from';

  @override
  String get finPaymentMode => 'Payment mode';

  @override
  String get finFromAccount => 'From account';

  @override
  String get finToAccount => 'To account';

  @override
  String get finAmount => 'Amount';

  @override
  String get finDate => 'Date';

  @override
  String get finDescription => 'Description';

  @override
  String get finDetails => 'Details';

  @override
  String get finPartyName => 'Party name';

  @override
  String get finAttachments => 'Attachments';

  @override
  String get finCreditSalePayment => 'Credit sale payment';

  @override
  String finAmountValueA11y(String amount) {
    return 'Amount, $amount';
  }

  @override
  String finTransferLineA11y(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String finParticularsCount(int count) {
    return 'Particulars ($count)';
  }

  @override
  String get finSlip => 'Slip';

  @override
  String get finDeletePayment => 'Delete payment';

  @override
  String get finDeleteTransfer => 'Delete transfer';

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
  String get finSlipNotReady => 'This slip isn’t ready yet.';

  @override
  String get finSlipLoadFailed => 'Couldn’t load the slip.';

  @override
  String finDeleteMadeLine(String amount, String account) {
    return '$amount goes back into $account.';
  }

  @override
  String finDeleteReceivedLine(String amount, String account) {
    return '$amount comes back out of $account.';
  }

  @override
  String finDeleteTransferLine(String amount, String to, String from) {
    return '$amount moves back from $to to $from.';
  }

  @override
  String finDeleteCreditSaleLine(String party, String sale) {
    return '$party’s unpaid amount on $sale won’t change.';
  }

  @override
  String finDeleteCreditSaleNoSaleLine(String party) {
    return '$party’s unpaid amount won’t change.';
  }

  @override
  String get finEnterPasscode => 'Enter your passcode.';

  @override
  String get finDeletedTransactionToast => 'Transaction deleted successfully.';

  @override
  String get finDeletedTransferToast => 'Money transfer deleted successfully.';

  @override
  String get finAlreadyDeleted => 'Already deleted.';

  @override
  String get finPaymentNotFound => 'This payment is no longer available.';

  @override
  String get finTransferNotFound => 'This transfer is no longer available.';

  @override
  String get finPaymentLoadingA11y => 'Loading the payment';

  @override
  String get finTransferLoadingA11y => 'Loading the transfer';

  @override
  String get finNewPaymentMade => 'New payment made';

  @override
  String get finEditPaymentMade => 'Edit payment made';

  @override
  String get finNewPaymentReceived => 'New payment received';

  @override
  String get finEditPaymentReceived => 'Edit payment received';

  @override
  String get finNewTransfer => 'New transfer';

  @override
  String get finEditTransfer => 'Edit transfer';

  @override
  String finAmountInA11y(String currency) {
    return 'Amount in $currency';
  }

  @override
  String get finSelectPaymentFor => 'Select payment for';

  @override
  String get finSelectPaymentFrom => 'Select payment from';

  @override
  String finBalance(String money) {
    return 'Balance $money';
  }

  @override
  String finPickerFieldA11y(String label, String value) {
    return '$label, $value';
  }

  @override
  String get finPickerNoneSelected => 'none selected';

  @override
  String finPickerBalanceA11y(String money) {
    return 'balance $money';
  }

  @override
  String finPickerAfterA11y(String money) {
    return 'after this $money';
  }

  @override
  String finCodeLine(String code) {
    return 'Code $code';
  }

  @override
  String get finParticulars => 'Particulars';

  @override
  String get finParticularName => 'Name';

  @override
  String get finParticularNamePlaceholder => 'e.g. Ice';

  @override
  String get finParticularDescription => 'Description · optional';

  @override
  String get finAddDetails => 'Add details';

  @override
  String get finAddParticular => 'Add particular';

  @override
  String get finTotalAmount => 'Total amount';

  @override
  String finParticularNameA11y(int index) {
    return 'Particular $index name';
  }

  @override
  String finParticularAmountA11y(int index, String currency) {
    return 'Particular $index amount in $currency';
  }

  @override
  String finParticularDescriptionA11y(int index) {
    return 'Particular $index description';
  }

  @override
  String finRemoveNamedA11y(String name) {
    return 'Remove $name';
  }

  @override
  String finRemoveParticularA11y(int index) {
    return 'Remove particular $index';
  }

  @override
  String finCtaAddPayment(String amount) {
    return 'Add payment · $amount';
  }

  @override
  String finCtaUpdatePayment(String amount) {
    return 'Update payment · $amount';
  }

  @override
  String finCtaAddTransfer(String amount) {
    return 'Add transfer · $amount';
  }

  @override
  String finCtaUpdateTransfer(String amount) {
    return 'Update transfer · $amount';
  }

  @override
  String get finUpdatePayment => 'Update payment';

  @override
  String get finUpdateTransfer => 'Update transfer';

  @override
  String finToastPaymentAddedFrom(String amount, String account) {
    return 'Payment added · $amount from $account';
  }

  @override
  String finToastPaymentAddedInto(String amount, String account) {
    return 'Payment added · $amount into $account';
  }

  @override
  String finToastTransferAdded(String amount, String account) {
    return 'Transfer added · $amount to $account';
  }

  @override
  String finToastPaymentUpdatedFrom(String amount, String account) {
    return 'Payment updated · $amount from $account';
  }

  @override
  String finToastPaymentUpdatedInto(String amount, String account) {
    return 'Payment updated · $amount into $account';
  }

  @override
  String finToastTransferUpdated(String amount, String account) {
    return 'Transfer updated · $amount to $account';
  }

  @override
  String get finAmountRequired => 'Amount is required.';

  @override
  String get finAmountAboveZero => 'Enter an amount above 0.';

  @override
  String get finPaymentForRequired => 'Payment for is required.';

  @override
  String get finPaymentFromRequired => 'Payment from is required.';

  @override
  String get finPaymentModeRequired => 'Payment mode is required.';

  @override
  String get finFromAccountRequired => 'From account is required.';

  @override
  String get finToAccountRequired => 'To account is required.';

  @override
  String get finNameRequired => 'Name is required.';

  @override
  String get finFromToSame => 'From and To must be different accounts.';

  @override
  String finInsufficientBalance(
    String name,
    String available,
    String requested,
  ) {
    return 'Insufficient balance for $name account. Available: $available, Requested: $requested.';
  }

  @override
  String finCreateTimeout(String list) {
    return 'Check $list before trying again.';
  }

  @override
  String get finLookupsFailed => 'Couldn’t load the accounts.';

  @override
  String get finNoAccountsYet => 'No accounts yet';

  @override
  String get finAccountName => 'Name';

  @override
  String get finAccountNamePlaceholder => 'Enter account name';

  @override
  String get finGroup => 'Group';

  @override
  String get finGroupRequired => 'Group is required.';

  @override
  String get finLedgerGroupsLink => 'Ledger groups';

  @override
  String get finLedgerGroupsGuide => 'Accounting ledger groups';

  @override
  String get finAddAccount => 'Add account';

  @override
  String finAccountNameTaken(String name) {
    return '$name already exists. Use another name.';
  }

  @override
  String get finAccountCreatedToast =>
      'Financial account created successfully.';

  @override
  String get finAccountUpdatedToast =>
      'Financial account updated successfully.';

  @override
  String get finAccountDeletedToast =>
      'Financial account deleted successfully.';

  @override
  String get finEditAccount => 'Edit account';

  @override
  String get finAccountGroupPlaceholder => 'Select account group';

  @override
  String finGroupFieldA11y(String value) {
    return 'Group, $value';
  }

  @override
  String get finUpdateAccount => 'Update account';

  @override
  String get finDeleteAccount => 'Delete account';

  @override
  String get finBackToAccountForm => 'Back to the account form';

  @override
  String get finConfirmPasscode => 'Enter your 4-digit passcode to confirm.';

  @override
  String get finExportFinancialAccounts => 'Export financial accounts';

  @override
  String get finSearchNameOrCode => 'Search name or code';

  @override
  String finAccountRowMeta(String group, String code) {
    return '$group · Code $code';
  }

  @override
  String finAccountRowA11y(String name, String group, String code) {
    return '$name, $group, code $code. Edit';
  }

  @override
  String finAccountRowPlainA11y(String name, String group, String code) {
    return '$name, $group, code $code';
  }

  @override
  String finAccountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String get finAccountsNoMatch => 'No accounts match';

  @override
  String get finClearSearchAndFilter => 'Clear search and filter';

  @override
  String get finAccountsEmptyTitle => 'No financial accounts yet';

  @override
  String get finAccountsEmptyBody => 'Accounts you add show here.';

  @override
  String get finFilterByGroup => 'Filter by group';

  @override
  String get finSearchGroups => 'Search groups';

  @override
  String get finAnyGroup => 'Any group';

  @override
  String get finGroupTypeExpenses => 'Expenses';

  @override
  String get finGroupTypeIncome => 'Income';

  @override
  String get finGroupTypeEquity => 'Equity';

  @override
  String get finGroupTypeLiabilities => 'Liabilities';

  @override
  String get finGroupTypeAssets => 'Assets';

  @override
  String finShowAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count accounts',
      one: 'Show 1 account',
    );
    return '$_temp0';
  }

  @override
  String get finShowAccountsNoCount => 'Show accounts';

  @override
  String get finNoAccountsInGroup => 'No accounts in this group';

  @override
  String finNoGroupsMatch(String query) {
    return 'No groups match “$query”';
  }

  @override
  String get finDateCreated => 'Date created';

  @override
  String finDateCreatedA11y(String span) {
    return 'Date created, $span';
  }

  @override
  String get finFilterAccounts => 'Filter accounts';

  @override
  String finCreatedChip(String span) {
    return 'Created $span';
  }

  @override
  String get finAccountsOfflineBody =>
      'Financial accounts need a connection. Nothing is kept on this phone.';

  @override
  String get finAccountDeleteOffline =>
      'No internet connection. The account isn’t deleted.';

  @override
  String get finPaymentsOfflineBody =>
      'Payments need a connection. Nothing is kept on this phone.';

  @override
  String get finTransfersOfflineBody =>
      'Money transfers need a connection. Nothing is kept on this phone.';

  @override
  String get finPaymentsErrorTitle => 'Couldn’t load payments';

  @override
  String get finTransfersErrorTitle => 'Couldn’t load transfers';

  @override
  String finFilterChipFrom(String name) {
    return 'From $name';
  }

  @override
  String finFilterChipTo(String name) {
    return 'To $name';
  }

  @override
  String get finPaymentDetailOfflineBody =>
      'Payments need a connection. Nothing is kept on this phone.';

  @override
  String get finTransferDetailOfflineBody =>
      'Money transfers need a connection. Nothing is kept on this phone.';

  @override
  String get finPaymentStaleBody => 'This payment may be out of date.';

  @override
  String get finTransferStaleBody => 'This transfer may be out of date.';

  @override
  String get finPaymentDeleteOffline =>
      'No internet connection. The payment isn’t deleted.';

  @override
  String get finTransferDeleteOffline =>
      'No internet connection. The transfer isn’t deleted.';

  @override
  String finCantUpdateTitle(String no) {
    return 'Can’t update $no';
  }

  @override
  String get admNewEmployeeFirst => 'New';

  @override
  String get admNewEmployeeSecond => 'employee';

  @override
  String get admNewEmployeeA11y => 'New employee';

  @override
  String get admEditBusinessFirst => 'Edit';

  @override
  String get admEditBusinessSecond => 'business';

  @override
  String get admEditBusinessA11y => 'Edit business profile';

  @override
  String get admBusinessProfile => 'Business profile';

  @override
  String get admEmployees => 'Employees';

  @override
  String get admPermissions => 'Permissions';

  @override
  String get admActivityLogs => 'Activity logs';

  @override
  String get admNoAccessTitle => 'You don’t have access to Administration';

  @override
  String get admNoAccessBody =>
      'Ask the business owner to give your role access to administration.';

  @override
  String get admAccessLost => 'You no longer have access to this screen.';

  @override
  String admBizTin(String number) {
    return 'TIN $number';
  }

  @override
  String get admBizAddress => 'Address';

  @override
  String get admBizContactEmail => 'Contact email';

  @override
  String get admBizContactPhone => 'Contact phone';

  @override
  String get admBizCurrency => 'Currency';

  @override
  String admBizCurrencyValue(String name, String code) {
    return '$name ($code)';
  }

  @override
  String get admBizMomoCode => 'Momo code';

  @override
  String get admBizMomoName => 'Momo name';

  @override
  String get admBizDayEndsAt => 'Day ends at';

  @override
  String get admBizCreditCategory => 'Credit category';

  @override
  String get admBizNone => 'None';

  @override
  String get admBizEmptyValue => '-';

  @override
  String get admBizNoBusinessTitle => 'No active business found';

  @override
  String get admBizNoBusinessBody => 'There is no active business to display.';

  @override
  String get admBizLoadError => 'Couldn’t load the business profile';

  @override
  String get admBizOfflineBody =>
      'The business profile needs a connection. Nothing is kept on this phone.';

  @override
  String get admBizFormTitle => 'Update business profile';

  @override
  String get admBizCancelA11y => 'Cancel and go back';

  @override
  String get admBizLogoA11y => 'Business logo. Change';

  @override
  String get admBizFormName => 'Name';

  @override
  String get admBizFormNameHint => 'Enter business name';

  @override
  String get admBizFormTin => 'TIN number';

  @override
  String get admBizFormTinHint => 'Enter TIN number';

  @override
  String get admBizFormAddress => 'Address';

  @override
  String get admBizFormAddressHint => 'Enter business address';

  @override
  String get admBizFormEmail => 'Contact email address';

  @override
  String get admBizFormEmailHint => 'Enter contact email address';

  @override
  String get admBizFormPhone => 'Contact phone number';

  @override
  String get admBizFormPhoneHint => 'Enter contact phone number';

  @override
  String get admBizFormMomoCode => 'Momo code';

  @override
  String get admBizFormMomoCodeHint => 'Enter Momo code';

  @override
  String get admBizFormMomoName => 'Momo name';

  @override
  String get admBizFormMomoNameHint => 'Enter Momo name';

  @override
  String get admBizOperationCurrency => 'Operation currency';

  @override
  String admBizDayEndA11y(String time) {
    return 'Day ends at $time. Change';
  }

  @override
  String get admBizHourA11y => 'Hour';

  @override
  String admBizUseHour(String time) {
    return 'Use $time';
  }

  @override
  String get admBizSave => 'Update business info';

  @override
  String get admBizSaved => 'Business info updated successfully.';

  @override
  String get admBizSaveFailed => 'Couldn’t update the business profile.';

  @override
  String get admLogoUploadFailed =>
      'Couldn’t upload the logo. Nothing was saved.';

  @override
  String get admBizDuplicate =>
      'This TIN or email is already used by another business.';

  @override
  String get admBizErrName => 'Name must be at least 3 characters long.';

  @override
  String get admBizErrTin => 'TIN number must be at least 3 characters long.';

  @override
  String get admBizErrAddress => 'Address must be at least 3 characters long.';

  @override
  String get admBizErrEmail => 'Enter a valid email address.';

  @override
  String get admBizErrPhone => 'Phone number must be at least 7 digits long.';

  @override
  String get admBizErrMomoCode => 'Momo code is required.';

  @override
  String get admBizErrMomoName => 'Momo name is required.';

  @override
  String get empRolePermissions => 'Role permissions';

  @override
  String get empSearch => 'Search employees';

  @override
  String empCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count employees',
      one: '1 employee',
    );
    return '$_temp0';
  }

  @override
  String get empEmptyPeriod => 'No employees in this period';

  @override
  String get empEmptyTitle => 'No employees yet';

  @override
  String get empClearSearchAndPeriod => 'Clear search and period';

  @override
  String get empLoadError => 'Couldn’t load employees';

  @override
  String get empOfflineBody =>
      'Employees need a connection. Nothing is kept on this phone.';

  @override
  String empRowA11y(String name, String roles, String status) {
    return '$name, $roles, $status';
  }

  @override
  String empRowLockedA11y(String name, String roles, String status) {
    return '$name, $roles, $status, locked';
  }

  @override
  String get empA11yActive => 'active';

  @override
  String get empA11yInactive => 'inactive';

  @override
  String get empStatusActive => 'Active';

  @override
  String get empStatusInactive => 'Inactive';

  @override
  String get empLocked => 'Locked';

  @override
  String empStatusWithLocked(String status) {
    return '$status · Locked';
  }

  @override
  String get empRowNoRoles => 'No roles';

  @override
  String empRowMeta(String phone, String roles) {
    return '$phone · $roles';
  }

  @override
  String get empFirstName => 'First name';

  @override
  String get empLastName => 'Last name';

  @override
  String get empPhone => 'Phone number';

  @override
  String get empRole => 'Role';

  @override
  String get empRoles => 'Roles';

  @override
  String get empStatus => 'Status';

  @override
  String get empEdit => 'Edit';

  @override
  String empEditA11y(String name) {
    return 'Edit $name';
  }

  @override
  String get empManageAccess => 'Manage business access';

  @override
  String get empLockAccount => 'Lock account';

  @override
  String get empUnlockAccount => 'Unlock account';

  @override
  String empLockA11y(String name) {
    return 'Lock $name’s account';
  }

  @override
  String empUnlockA11y(String name) {
    return 'Unlock $name’s account';
  }

  @override
  String get empDelete => 'Delete employee';

  @override
  String get empGone => 'This employee was removed.';

  @override
  String empLockTitle(String name) {
    return 'Lock $name’s account?';
  }

  @override
  String get empLockBody =>
      'They can’t sign in until you unlock it. Enter your passcode.';

  @override
  String empUnlockTitle(String name) {
    return 'Unlock $name’s account?';
  }

  @override
  String get empUnlockBody => 'They can sign in again. Enter your passcode.';

  @override
  String get empDeleteBody =>
      'They lose access to the app and the POS. Enter your passcode.';

  @override
  String get empLocking => 'Locking';

  @override
  String get empUnlocking => 'Unlocking';

  @override
  String get empLockedToast => 'Account locked successfully.';

  @override
  String get empUnlockedToast => 'Account unlocked successfully.';

  @override
  String get empDeletedToast => 'Employee deleted successfully.';

  @override
  String get empChangeOffline => 'No internet connection. Nothing was changed.';

  @override
  String get empDeleteOffline =>
      'No internet connection. The employee isn’t deleted.';

  @override
  String get empFormNewTitle => 'New employee';

  @override
  String get empFormEditTitle => 'Update employee';

  @override
  String get empPhonePlaceholder => '0788 123 456';

  @override
  String get empRoleSection => 'Employee role';

  @override
  String get empAdd => 'Add employee';

  @override
  String get empUpdate => 'Update employee';

  @override
  String get empErrFirstName => 'First name is required.';

  @override
  String get empErrLastName => 'Last name is required.';

  @override
  String get empErrPhoneEmpty => 'Phone number is required.';

  @override
  String get empErrPhoneChars =>
      'Phone number can only contain digits, +, spaces and hyphens.';

  @override
  String get empErrRoles => 'Pick at least one role.';

  @override
  String get empRolesLoadError => 'Couldn’t load roles';

  @override
  String get empNoRoles => 'No roles yet. Add one in Role permissions.';

  @override
  String get empSavedToast => 'Employee saved successfully.';

  @override
  String get empUpdatedToast => 'Employee updated successfully.';

  @override
  String get empCreatePartial =>
      'The account was created but couldn’t be added to this business. Contact Umo support.';

  @override
  String get empHasAccess => 'Has access';

  @override
  String get empWillGetAccess => 'Will get access';

  @override
  String get empTapToGive => 'Tap to give access';

  @override
  String get empAccessSave => 'Save changes';

  @override
  String get empAccessSaved => 'Business assignments updated successfully.';

  @override
  String get empAccessSaveFailed => 'Couldn’t save business access. Try again.';

  @override
  String get empAccessLoadError => 'Couldn’t load businesses';

  @override
  String get empAccessNoneTitle => 'No businesses available';

  @override
  String get empAccessNoneBody =>
      'There are no businesses to assign to this employee.';

  @override
  String get roleNew => 'New role';

  @override
  String roleRowA11y(String name, String description) {
    return '$name, $description. Permissions';
  }

  @override
  String roleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roles',
      one: '1 role',
    );
    return '$_temp0';
  }

  @override
  String get roleLoadError => 'Couldn’t load roles';

  @override
  String get roleEmpty => 'No roles yet';

  @override
  String roleCanOpenA11y(String name) {
    return '$name, can open';
  }

  @override
  String roleCantOpenA11y(String name) {
    return '$name, can’t open';
  }

  @override
  String roleAlsoA11y(String scopes) {
    return 'also $scopes';
  }

  @override
  String get roleGone => 'This role no longer exists.';

  @override
  String get roleTreeEmpty => 'No permissions yet.';

  @override
  String get roleEdit => 'Edit role';

  @override
  String get roleChangePermissions => 'Change permissions';

  @override
  String get roleDelete => 'Delete role';

  @override
  String get roleFormNewTitle => 'New role';

  @override
  String get roleFormEditTitle => 'Update role';

  @override
  String get roleNameLabel => 'Role name';

  @override
  String get roleNamePlaceholder => 'Enter role name';

  @override
  String get roleNameRequired => 'Role name is required.';

  @override
  String get roleNameTaken => 'A role with this name already exists.';

  @override
  String get roleDescriptionLabel => 'Description';

  @override
  String get roleDescriptionPlaceholder => 'Enter role description';

  @override
  String get roleDescriptionRequired => 'Description is required.';

  @override
  String get roleAdd => 'Add role';

  @override
  String get roleUpdate => 'Update role';

  @override
  String get roleAdded => 'Role added successfully.';

  @override
  String get roleUpdated => 'Role updated successfully.';

  @override
  String roleDeleteTitle(String name) {
    return 'Delete the $name role?';
  }

  @override
  String get roleDeleteBody => 'Enter your passcode.';

  @override
  String get roleDeleted => 'Role deleted successfully.';

  @override
  String get roleInUse =>
      'This role is given to employees, so it can’t be deleted. Remove it from them first.';

  @override
  String get permMenuStructure => 'Menu structure';

  @override
  String permAllOf(String name) {
    return 'All of $name';
  }

  @override
  String get permRoles => 'Roles';

  @override
  String get permUsers => 'Users';

  @override
  String permCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count permissions',
      one: '1 permission',
    );
    return '$_temp0';
  }

  @override
  String permSubjectRowA11y(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count permissions',
      one: '1 permission',
    );
    return '$name, $_temp0';
  }

  @override
  String get permNoSubjects => 'No roles have this menu yet.';

  @override
  String get permNoUsers => 'No one has this menu yet.';

  @override
  String get permNoPolicy => 'This menu has no role or user policy yet.';

  @override
  String get permAssignRole => 'Assign role';

  @override
  String get permAssignUser => 'Assign user';

  @override
  String permAssignRoleTitle(String name) {
    return 'Assign role to $name';
  }

  @override
  String permAssignUserTitle(String name) {
    return 'Assign user to $name';
  }

  @override
  String get permPickRole => 'Pick a role';

  @override
  String get permPickUser => 'Pick a person';

  @override
  String permAssignNamed(String name) {
    return 'Assign $name';
  }

  @override
  String get permAllRolesAssigned => 'All roles have been assigned.';

  @override
  String get permAllUsersAssigned => 'Everyone has been assigned.';

  @override
  String get permRoleAssigned => 'Role assigned to menu successfully.';

  @override
  String get permUserAssigned => 'User assigned to menu successfully.';

  @override
  String get permAssignFailed => 'Couldn’t assign. Try again.';

  @override
  String get permNoScopes => 'No permissions available for this menu.';

  @override
  String get permNoScopesAssign => 'No scopes available for this menu.';

  @override
  String get permAssigned => 'Permission assigned successfully.';

  @override
  String get permUnassigned => 'Permission unassigned successfully.';

  @override
  String get permUpdateFailed => 'Couldn’t update the permission.';

  @override
  String get permOn => 'On';

  @override
  String get permOff => 'Off';

  @override
  String get permLoadError => 'Couldn’t load permissions';

  @override
  String get permMenusEmpty => 'No menus to show';

  @override
  String get permScopeRead => 'Read';

  @override
  String get permScopeCreate => 'Create';

  @override
  String get permScopeUpdate => 'Update';

  @override
  String get permScopeDelete => 'Delete';

  @override
  String get permScopeExport => 'Export';

  @override
  String get permScopeViewActivityLogs => 'View activity logs';

  @override
  String get permScopeLockAndUnlock => 'Lock and unlock accounts';

  @override
  String get permScopeAddPermission => 'Add permission';

  @override
  String get permScopeRemovePermission => 'Remove permission';

  @override
  String get permScopeManageUiElements => 'Manage UI elements';

  @override
  String get actSearch => 'Search activities';

  @override
  String get actFilterTitle => 'Filter activity logs';

  @override
  String get actEmptyBody => 'Try another word, filter or period.';

  @override
  String get actClearAll => 'Clear search and filters';

  @override
  String get actPreview => 'Preview';

  @override
  String actPreviewA11y(String field) {
    return 'Preview $field';
  }

  @override
  String get admLogoSheetTitle => 'Business logo';

  @override
  String get admBizStaleBody => 'This profile may be out of date.';

  @override
  String get admBizLoadingA11y => 'Loading the business profile';

  @override
  String get empFormLoadingA11y => 'Loading the employee';

  @override
  String get empRolesLoadingA11y => 'Loading roles';

  @override
  String get empAccessLoadingA11y => 'Loading businesses';

  @override
  String get empLoadingA11y => 'Loading employees';

  @override
  String get roleDeleteOffline =>
      'No internet connection. The role isn’t deleted.';

  @override
  String get staffAppsTitle => 'Applications';

  @override
  String get staffSomethingWrong => 'Something went wrong. Try again.';

  @override
  String get staffOfflineNothingDeleted =>
      'No internet connection. Nothing was deleted.';

  @override
  String get staffOfflineNothingChanged =>
      'No internet connection. Nothing was changed.';

  @override
  String get staffPasscodeCantUndo =>
      'This can’t be undone. Enter your passcode.';

  @override
  String get staffValueTooLong => 'One of the entries is too long.';

  @override
  String get staffUnknownCustomer => 'Unknown customer';

  @override
  String staffBusinessCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count businesses',
      one: '1 business',
    );
    return '$_temp0';
  }

  @override
  String staffDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String staffRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String staffSheetSub(String sub, int count) {
    return '$sub · $count';
  }

  @override
  String staffDueOn(String date) {
    return 'due $date';
  }

  @override
  String staffAmountDue(String amount) {
    return '$amount due';
  }

  @override
  String staffLimitLower(String amount) {
    return 'limit $amount';
  }

  @override
  String staffNextBilling(String date) {
    return 'Next billing $date';
  }

  @override
  String staffEnded(String date) {
    return 'Ended $date';
  }

  @override
  String get staffAutoRenewOn => 'Auto-renew on';

  @override
  String get staffAutoRenewOff => 'Auto-renew off';

  @override
  String get staffAutoRenewOnLower => 'auto-renew on';

  @override
  String get staffAutoRenewOffLower => 'auto-renew off';

  @override
  String staffRemoveName(String name) {
    return 'Remove $name';
  }

  @override
  String staffBackTo(String name) {
    return 'Back to $name';
  }

  @override
  String staffDotJoin(String first, String second) {
    return '$first · $second';
  }

  @override
  String get staffHomeFiguresA11y => 'Umo so far';

  @override
  String get staffHomeFigCustomers => 'Customers';

  @override
  String get staffHomeFigBusinesses => 'Businesses';

  @override
  String get staffHomeFigBusinessesSub => 'On Umo';

  @override
  String get staffHomeFigSubscriptions => 'Subscriptions';

  @override
  String staffHomeFigSubscriptionsSub(int count) {
    return 'Active · $count on trial';
  }

  @override
  String get staffHomeFigPayments => 'Payments';

  @override
  String staffHomeFigFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count failed',
      one: '1 failed',
    );
    return '$_temp0';
  }

  @override
  String get staffHomeFigNoneFailed => 'None failed';

  @override
  String staffHomeFigA11y(String label, String value, String sub) {
    return '$label, $value, $sub';
  }

  @override
  String get staffHomeLoadErrorTitle => 'Couldn’t load the figures';

  @override
  String get staffHomeNeedsAttention => 'Needs attention';

  @override
  String get staffHomeOverdueInvoices => 'Overdue invoices';

  @override
  String get staffHomeFailedPayments => 'Failed payments';

  @override
  String get staffHomeSuspendedCustomers => 'Suspended customers';

  @override
  String staffHomeAttentionA11y(String label, int count) {
    return '$label, $count';
  }

  @override
  String get staffHomeCaughtUpTitle => 'All caught up';

  @override
  String get staffHomeCaughtUpBody =>
      'No overdue invoices, failed payments or suspended customers.';

  @override
  String get staffHomeSubscriptions => 'Subscriptions';

  @override
  String staffHomeStatusA11y(String status, int count) {
    return '$status subscriptions, $count';
  }

  @override
  String staffHomeStatusSheetTitle(String status) {
    return '$status subscriptions';
  }

  @override
  String get staffHomeNewCustomers => 'New customers';

  @override
  String get staffHomeSeeAll => 'See all';

  @override
  String staffHomeNewCustomerA11y(String name, String meta, String date) {
    return '$name, $meta, since $date';
  }

  @override
  String get staffHomeLatestPayments => 'Latest payments';

  @override
  String get staffHomeOverdueSub => 'Unpaid after their due date';

  @override
  String get staffHomeFailedSub => 'Payments that didn’t go through';

  @override
  String get staffHomeSuspendedSub => 'Accounts on hold';

  @override
  String get staffHomeOpenCustomers => 'Open Customers';

  @override
  String get staffHomeWontRenew => 'Will not renew on its own';

  @override
  String get staffCustomersExport => 'Export customers';

  @override
  String get staffCustomersSearch => 'Search customers';

  @override
  String get staffCustomersNoMatch => 'No customers match';

  @override
  String get staffCustomersClearSearchFilters => 'Clear search and filters';

  @override
  String get staffCustomersEmptyTitle => 'No customers yet';

  @override
  String get staffCustomersErrorTitle => 'Couldn’t load customers';

  @override
  String get staffCustomersErrorBody =>
      'Something went wrong while loading the customers.';

  @override
  String staffCustomersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers',
      one: '1 customer',
    );
    return '$_temp0';
  }

  @override
  String get staffCustomersNoBusinesses => 'No businesses';

  @override
  String get staffCustomersBusinessesUnavailable => 'Businesses unavailable';

  @override
  String staffCustomersBalance(String balances) {
    return 'Balance $balances';
  }

  @override
  String staffCustomerRowA11y(
    String name,
    String status,
    String codes,
    String businesses,
    String balances,
  ) {
    return '$name, $status, $codes, $businesses, balance $balances';
  }

  @override
  String get staffCustomersFilterTitle => 'Filter customers';

  @override
  String get staffCustomersAccountStatus => 'Account status';

  @override
  String get staffCustomersCurrency => 'Currency';

  @override
  String get staffCustomersShowResults => 'Show results';

  @override
  String staffCustomerRecordsOneOwner(int count) {
    return '$count customer records, one owner';
  }

  @override
  String get staffCustomerNoContactSaved => 'No contact saved';

  @override
  String get staffCustomerBalances => 'Balances';

  @override
  String get staffCustomerBalance => 'Balance';

  @override
  String staffCustomerLimit(String amount) {
    return 'Limit $amount';
  }

  @override
  String staffCustomerBusinessesTitle(int count) {
    return 'Businesses · $count';
  }

  @override
  String get staffCustomerNoBusinesses => 'No businesses on this account.';

  @override
  String staffCustomerSubscriptionsTitle(int count) {
    return 'Subscriptions · $count';
  }

  @override
  String get staffCustomerSubscriptionTitle => 'Subscription';

  @override
  String get staffCustomerNoSubscriptions => 'No subscriptions.';

  @override
  String get staffCustomerLatestInvoices => 'Latest invoices';

  @override
  String get staffCustomerNoInvoices => 'No invoices yet.';

  @override
  String get staffCustomerLatestPayments => 'Latest payments';

  @override
  String get staffCustomerNoPayments => 'No payments yet.';

  @override
  String get staffCustomerContacts => 'Contacts';

  @override
  String get staffCustomerPrimary => 'Primary';

  @override
  String get staffCustomerNoContacts => 'No contacts saved.';

  @override
  String get staffCustomerPaymentMethods => 'Payment methods';

  @override
  String get staffCustomerNoPaymentMethods => 'No payment methods saved.';

  @override
  String get staffCustomerAccount => 'Account';

  @override
  String get staffCustomerAccountId => 'Account ID';

  @override
  String get staffCustomerCurrency => 'Currency';

  @override
  String get staffCustomerBillingAddress => 'Billing address';

  @override
  String get staffCustomerShippingAddress => 'Shipping address';

  @override
  String get staffCustomerSameAsBilling => 'Same as billing';

  @override
  String get staffCustomerSince => 'Customer since';

  @override
  String staffCustomerNoteFor(String code) {
    return 'Note · $code';
  }

  @override
  String get staffCustomerBack => 'Back to Customers';

  @override
  String get staffMethodMobileMoney => 'Mobile money';

  @override
  String get staffMethodCard => 'Card';

  @override
  String get staffMethodBankTransfer => 'Bank transfer';

  @override
  String staffMethodExpires(String date) {
    return 'expires $date';
  }

  @override
  String get staffMethodDefault => 'Default';

  @override
  String get staffMethodVerified => 'Verified';

  @override
  String get staffPlansSearch => 'Search plans';

  @override
  String get staffPlansNew => 'New plan';

  @override
  String staffPlansCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plans',
      one: '1 plan',
    );
    return '$_temp0';
  }

  @override
  String get staffPlansErrorTitle => 'Couldn’t load plans';

  @override
  String get staffPlansErrorBody =>
      'Something went wrong while loading the plans.';

  @override
  String get staffPlansEmptyTitle => 'No plans yet';

  @override
  String staffPlanTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day trial',
      one: '1-day trial',
    );
    return '$_temp0';
  }

  @override
  String get staffPlanNoTrial => 'No trial';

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
  String get staffPlanBack => 'Back to Plans';

  @override
  String get staffPlanActions => 'Plan actions';

  @override
  String get staffPlanPublic => 'Public';

  @override
  String get staffPlanNotPublic => 'Not public';

  @override
  String staffPlanCycleSetupFee(String cycle, String amount) {
    return '$cycle · Setup fee $amount';
  }

  @override
  String staffPlanCycleNoSetupFee(String cycle) {
    return '$cycle · No setup fee';
  }

  @override
  String get staffPlanCode => 'Plan code';

  @override
  String get staffPlanType => 'Plan type';

  @override
  String get staffPlanBillingCycle => 'Billing cycle';

  @override
  String get staffPlanCurrency => 'Currency';

  @override
  String get staffPlanTrialPeriod => 'Trial period';

  @override
  String get staffPlanMaxUsers => 'Max users';

  @override
  String get staffPlanMaxStorage => 'Max storage';

  @override
  String staffPlanStorageGb(String size) {
    return '$size GB';
  }

  @override
  String get staffPlanOrdering => 'Ordering';

  @override
  String get staffPlanPublicPlan => 'Public plan';

  @override
  String get staffPlanDescription => 'Description';

  @override
  String get staffPlanTerms => 'Terms and conditions';

  @override
  String get staffPlanFeatures => 'Features';

  @override
  String get staffPlanTiers => 'Pricing tiers';

  @override
  String get staffPlanAddOns => 'Add-ons';

  @override
  String staffPlanFeaturesTitle(int count) {
    return 'Features · $count';
  }

  @override
  String staffPlanFeatureMeta(String type, String order) {
    return '$type · Order $order';
  }

  @override
  String get staffPlanHighlighted => 'Highlighted';

  @override
  String staffPlanTiersTitle(int count) {
    return 'Pricing tiers · $count';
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
    return 'From $min to $max';
  }

  @override
  String staffPlanTierFromA11y(String min) {
    return '$min or more';
  }

  @override
  String staffPlanAddOnsTitle(int count) {
    return 'Add-ons · $count';
  }

  @override
  String get staffPlanRecurring => 'Recurring';

  @override
  String get staffPlanOneTime => 'One-time';

  @override
  String get staffPlanActive => 'Active';

  @override
  String get staffPlanNotActive => 'Not active';

  @override
  String get staffPlanGone => 'This plan no longer exists.';

  @override
  String get staffPlanEdit => 'Edit plan';

  @override
  String get staffPlanDelete => 'Delete plan';

  @override
  String get staffPlanDeletedToast => 'Plan deleted successfully.';

  @override
  String get staffPlanFormUpdate => 'Update plan';

  @override
  String get staffPlanFormParts => 'Plan form parts';

  @override
  String get staffPlanPartDetails => 'Details';

  @override
  String staffPlanPartFeatures(int count) {
    return 'Features $count';
  }

  @override
  String staffPlanPartTiers(int count) {
    return 'Tiers $count';
  }

  @override
  String staffPlanPartAddOns(int count) {
    return 'Add-ons $count';
  }

  @override
  String staffPlanPartHasErrors(String part) {
    return '$part, has errors';
  }

  @override
  String get staffPlanName => 'Plan name';

  @override
  String get staffPlanNameRequired => 'Plan name is required.';

  @override
  String get staffPlanTypeRequired => 'Plan type is required.';

  @override
  String get staffPlanCycleRequired => 'Billing cycle is required.';

  @override
  String get staffPlanCurrencyRequired => 'Currency is required.';

  @override
  String get staffPlanBasePrice => 'Base price';

  @override
  String staffPlanBasePriceIn(String code) {
    return 'Base price in $code';
  }

  @override
  String get staffPlanBasePriceRequired => 'Base price is required.';

  @override
  String get staffPlanSetupFeeOptional => 'Setup fee · optional';

  @override
  String staffPlanSetupFeeIn(String code) {
    return 'Setup fee in $code';
  }

  @override
  String get staffPlanAmountPlaceholder => 'amount';

  @override
  String get staffPlanTrialOptional => 'Trial period · optional';

  @override
  String get staffPlanDaysSuffix => 'days';

  @override
  String get staffPlanMaxUsersOptional => 'Max users · optional';

  @override
  String get staffPlanMaxStorageOptional => 'Max storage · optional';

  @override
  String get staffPlanGbSuffix => 'GB';

  @override
  String get staffPlanStatusOptional => 'Status · optional';

  @override
  String get staffPlanDescriptionPlaceholder => 'What the plan is for';

  @override
  String get staffPlanDescriptionRequired => 'Description is required.';

  @override
  String get staffPlanTermsOptional => 'Terms and conditions · optional';

  @override
  String get staffPlanTermsPlaceholder => 'Enter terms and conditions';

  @override
  String get staffPlanFeatureName => 'Name';

  @override
  String get staffPlanFeatureNamePlaceholder => 'e.g. Employees';

  @override
  String staffPlanFeatureNameA11y(int index) {
    return 'Feature $index name';
  }

  @override
  String staffPlanFeatureFallback(int index) {
    return 'feature $index';
  }

  @override
  String get staffPlanFeatureType => 'Type';

  @override
  String staffPlanFeatureTypeOf(String name) {
    return 'Type of $name';
  }

  @override
  String get staffPlanFeatureNameRequired => 'Feature name is required.';

  @override
  String get staffPlanFeatureTypeRequired => 'Feature type is required.';

  @override
  String get staffPlanFeatureValue => 'Value';

  @override
  String get staffPlanFeatureValuePlaceholder => 'e.g. 10';

  @override
  String staffPlanFeatureValueOf(String name) {
    return 'Value of $name';
  }

  @override
  String get staffPlanFeatureOrder => 'Order';

  @override
  String staffPlanFeatureOrderOf(String name) {
    return 'Order of $name';
  }

  @override
  String get staffPlanFeatureValueRequired => 'Feature value is required.';

  @override
  String staffPlanHighlightName(String name) {
    return 'Highlight $name';
  }

  @override
  String get staffPlanNoFeatures => 'No features yet.';

  @override
  String get staffPlanAddFeature => 'Add feature';

  @override
  String get staffPlanTierMin => 'Min quantity';

  @override
  String get staffPlanTierMaxOptional => 'Max · optional';

  @override
  String get staffPlanTierNoLimit => 'No limit';

  @override
  String staffPlanTierMinA11y(int index) {
    return 'Tier $index min quantity';
  }

  @override
  String staffPlanTierMaxA11y(int index) {
    return 'Tier $index max quantity';
  }

  @override
  String staffPlanTierRemove(int index) {
    return 'Remove tier $index';
  }

  @override
  String get staffPlanTierMinError => 'Min quantity must be at least 1.';

  @override
  String get staffPlanTierUnitPrice => 'Unit price';

  @override
  String staffPlanTierUnitPriceA11y(int index, String code) {
    return 'Tier $index unit price in $code';
  }

  @override
  String get staffPlanTierUnitPriceRequired => 'Unit price is required.';

  @override
  String get staffPlanDescriptionOptional => 'Description · optional';

  @override
  String get staffPlanTierDescriptionPlaceholder => 'Who this tier is for';

  @override
  String staffPlanTierDescriptionA11y(int index) {
    return 'Tier $index description';
  }

  @override
  String get staffPlanNoTiers => 'No pricing tiers yet.';

  @override
  String get staffPlanAddTier => 'Add tier';

  @override
  String get staffPlanAddOnNamePlaceholder => 'e.g. Extra POS device';

  @override
  String staffPlanAddOnNameA11y(int index) {
    return 'Add-on $index name';
  }

  @override
  String staffPlanAddOnFallback(int index) {
    return 'add-on $index';
  }

  @override
  String get staffPlanAddOnNameRequired => 'Add-on name is required.';

  @override
  String get staffPlanAddOnPrice => 'Price';

  @override
  String staffPlanAddOnPriceA11y(String name, String code) {
    return 'Price of $name in $code';
  }

  @override
  String get staffPlanAddOnPriceRequired => 'Price is required.';

  @override
  String get staffPlanAddOnDescriptionPlaceholder => 'What it adds';

  @override
  String staffPlanAddOnDescriptionA11y(String name) {
    return 'Description of $name';
  }

  @override
  String staffPlanAddOnRecurringA11y(String name) {
    return '$name is recurring';
  }

  @override
  String staffPlanAddOnActiveA11y(String name) {
    return '$name is active';
  }

  @override
  String get staffPlanNoAddOns => 'No add-ons yet.';

  @override
  String get staffPlanAddAddOn => 'Add add-on';

  @override
  String get staffPlanCreate => 'Create plan';

  @override
  String get staffPlanCreatedToast => 'Plan created successfully.';

  @override
  String get staffPlanUpdatedToast => 'Plan updated successfully.';

  @override
  String get staffAppsSearch => 'Search applications';

  @override
  String get staffAppsNew => 'New application';

  @override
  String staffAppsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications',
      one: '1 application',
    );
    return '$_temp0';
  }

  @override
  String get staffAppsErrorTitle => 'Couldn’t load applications';

  @override
  String get staffAppsErrorBody =>
      'Something went wrong while loading the applications.';

  @override
  String get staffAppsEmptyTitle => 'No applications yet';

  @override
  String staffAppRowA11y(String name, String code, String platforms) {
    return '$name, code $code, $platforms';
  }

  @override
  String get staffAppCode => 'Code';

  @override
  String get staffAppLinks => 'Links';

  @override
  String get staffAppOpenLink => 'Open';

  @override
  String get staffAppVersions => 'Versions';

  @override
  String get staffAppEdit => 'Edit application';

  @override
  String get staffAppDelete => 'Delete application';

  @override
  String get staffAppName => 'Name';

  @override
  String get staffAppNameRequired => 'Name is required.';

  @override
  String get staffAppCodeRequired => 'Code is required.';

  @override
  String get staffAppPlatform => 'Platform';

  @override
  String get staffAppPlatformRequired => 'Platform is required.';

  @override
  String staffAppPlatformForLinkA11y(int index) {
    return 'Platform for link $index';
  }

  @override
  String get staffAppLink => 'Link';

  @override
  String get staffAppLinkPlaceholder => 'https://';

  @override
  String get staffAppLinkRequired => 'Link is required.';

  @override
  String get staffAppLinkInvalid => 'Enter a link that starts with https://';

  @override
  String get staffAppAddLink => 'Add link';

  @override
  String staffAppRemoveLinkA11y(int index) {
    return 'Remove link $index';
  }

  @override
  String get staffAppFormUpdate => 'Update application';

  @override
  String get staffAppFormAdd => 'Add application';

  @override
  String get staffAppCreatedToast => 'Application created successfully.';

  @override
  String get staffAppUpdatedToast => 'Application updated successfully.';

  @override
  String get staffAppDeletedToast => 'Application deleted successfully.';

  @override
  String get staffAppDeleteBlocked =>
      'This application has versions or devices and can’t be deleted.';

  @override
  String get staffAppCodeTaken =>
      'An application with this code already exists.';

  @override
  String get staffAppPlatformTaken => 'Each platform can have only one link.';

  @override
  String get staffVersionsSegmentsA11y => 'Version rules';

  @override
  String get staffVersionPolicy => 'Version policy';

  @override
  String get staffVersionAllowance => 'Version allowance';

  @override
  String get staffVersionsSearch => 'Search versions';

  @override
  String get staffVersionsBack => 'Back to Applications';

  @override
  String get staffVersionBackToVersions => 'Back to Versions';

  @override
  String staffVersionPoliciesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count version policies',
      one: '1 version policy',
    );
    return '$_temp0';
  }

  @override
  String staffVersionAllowancesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count version allowances',
      one: '1 version allowance',
    );
    return '$_temp0';
  }

  @override
  String get staffVersionNoPolicies => 'No version policies yet';

  @override
  String get staffVersionNoAllowances => 'No version allowances yet';

  @override
  String get staffVersionAddPolicy => 'Add version policy';

  @override
  String get staffVersionAddAllowance => 'Add version allowance';

  @override
  String get staffVersionNewPolicy => 'New version policy';

  @override
  String get staffVersionNewAllowance => 'New version allowance';

  @override
  String get staffVersionUpdatePolicy => 'Update version policy';

  @override
  String get staffVersionUpdateAllowance => 'Update version allowance';

  @override
  String staffVersionMinVersion(String version) {
    return 'Min version $version';
  }

  @override
  String staffVersionVersion(String version) {
    return 'Version $version';
  }

  @override
  String staffVersionPolicyLabel(String version) {
    return 'version policy $version';
  }

  @override
  String staffVersionAllowanceLabel(String version) {
    return 'version allowance $version';
  }

  @override
  String staffVersionWhen(String from, String to) {
    return '$from → $to';
  }

  @override
  String get staffVersionNoEnd => 'no end';

  @override
  String staffVersionRowA11y(String title, String status, String when) {
    return '$title, $status, $when';
  }

  @override
  String get staffVersionActiveLower => 'active';

  @override
  String get staffVersionInactiveLower => 'inactive';

  @override
  String get staffVersionActive => 'Active';

  @override
  String get staffVersionInactive => 'Inactive';

  @override
  String get staffVersionMandatory => 'Mandatory';

  @override
  String get staffVersionNotMandatory => 'Not mandatory';

  @override
  String get staffVersionMinAcceptable => 'Min acceptable version';

  @override
  String get staffVersionMinAcceptableRequired =>
      'Min acceptable version is required.';

  @override
  String get staffVersionExpression => 'Version expression';

  @override
  String get staffVersionExpressionRequired =>
      'Version expression is required.';

  @override
  String get staffVersionExpressionInvalid =>
      'Use a version like 2.2.4 or 2.2.*.';

  @override
  String get staffVersionScope => 'Scope';

  @override
  String get staffVersionScopeRequired => 'Scope is required.';

  @override
  String get staffVersionDevice => 'Device';

  @override
  String get staffVersionUser => 'User';

  @override
  String get staffVersionPickDevice => 'Pick a device';

  @override
  String get staffVersionPickUser => 'Pick a user';

  @override
  String get staffVersionDeviceRequired => 'Device is required.';

  @override
  String get staffVersionUserRequired => 'User is required.';

  @override
  String get staffVersionNotPicked => 'not picked';

  @override
  String get staffVersionSearchDevices => 'Search devices';

  @override
  String get staffVersionSearchUsers => 'Search users';

  @override
  String get staffVersionEffectiveFrom => 'Effective from';

  @override
  String get staffVersionEffectiveFromRequired =>
      'Effective from date is required.';

  @override
  String get staffVersionEffectiveTo => 'Effective to';

  @override
  String get staffVersionEffectiveToOptional => 'Effective to · optional';

  @override
  String get staffVersionPickDateTime => 'Pick a date and time';

  @override
  String get staffVersionNotSet => 'not set';

  @override
  String get staffVersionNoEndDate => 'No end date';

  @override
  String get staffVersionNoEndDateLower => 'no end date';

  @override
  String get staffVersionStatus => 'Status';

  @override
  String get staffVersionNotes => 'Notes';

  @override
  String get staffVersionReason => 'Reason';

  @override
  String get staffVersionNotesOptional => 'Notes · optional';

  @override
  String get staffVersionReasonOptional => 'Reason · optional';

  @override
  String get staffVersionNotesPlaceholder => 'Enter note';

  @override
  String get staffVersionReasonPlaceholder => 'Enter reason';

  @override
  String get staffVersionActivate => 'Activate';

  @override
  String get staffVersionDeactivate => 'Deactivate';

  @override
  String get staffVersionDeletePolicy => 'Delete version policy';

  @override
  String get staffVersionDeleteAllowance => 'Delete version allowance';

  @override
  String staffVersionActivateTitle(String label) {
    return 'Activate $label?';
  }

  @override
  String staffVersionDeactivateTitle(String label) {
    return 'Deactivate $label?';
  }

  @override
  String get staffVersionDeactivateBody =>
      'It stops applying until you activate it again. Enter your passcode.';

  @override
  String get staffVersionActivateBody =>
      'It applies again from its effective dates. Enter your passcode.';

  @override
  String get staffVersionPolicyCreatedToast =>
      'Version policy created successfully.';

  @override
  String get staffVersionPolicyUpdatedToast =>
      'Version policy updated successfully.';

  @override
  String get staffVersionPolicyDeletedToast =>
      'Version policy deleted successfully.';

  @override
  String get staffVersionPolicyActivatedToast =>
      'Version policy activated successfully.';

  @override
  String get staffVersionPolicyDeactivatedToast =>
      'Version policy deactivated successfully.';

  @override
  String get staffVersionAllowanceCreatedToast =>
      'Version allowance created successfully.';

  @override
  String get staffVersionAllowanceUpdatedToast =>
      'Version allowance updated successfully.';

  @override
  String get staffVersionAllowanceDeletedToast =>
      'Version allowance deleted successfully.';

  @override
  String get staffVersionAllowanceActivatedToast =>
      'Version allowance activated successfully.';

  @override
  String get staffVersionAllowanceDeactivatedToast =>
      'Version allowance deactivated successfully.';

  @override
  String get staffDateTimeQuickDates => 'Quick dates';

  @override
  String get staffDateTimeTomorrow => 'Tomorrow';

  @override
  String get staffDateTimeKeepsApplying => 'Keeps applying';

  @override
  String get staffDateTimeDate => 'Date';

  @override
  String get staffDateTimeTime => 'Time';

  @override
  String get staffDateTimeHour => 'Hour';

  @override
  String get staffDateTimeMinute => 'Minute';

  @override
  String get staffDateTimeUseNoEnd => 'Use no end date';

  @override
  String staffDateTimeValue(String date, String time) {
    return '$date · $time';
  }

  @override
  String staffDateTimeRowA11y(String label, String value) {
    return '$label, $value';
  }

  @override
  String get staffResourcesSearch => 'Search resources';

  @override
  String get staffResourcesNew => 'New resource';

  @override
  String get staffResourcesBack => 'Back to Resources';

  @override
  String get staffResourcesDateAdded => 'Date added';

  @override
  String staffResourcesDateAddedA11y(String period) {
    return 'Date added, $period. Change';
  }

  @override
  String get staffResourcesClearSearchDate => 'Clear search and date';

  @override
  String get staffResourcesNoneInPeriod => 'No resources added in this period';

  @override
  String get staffResourcesEmptyTitle => 'No resources yet';

  @override
  String get staffResourcesErrorTitle => 'Couldn’t load resources';

  @override
  String get staffResourcesErrorBody =>
      'Something went wrong while loading the resources.';

  @override
  String staffResourcesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resources',
      one: '1 resource',
    );
    return '$_temp0';
  }

  @override
  String staffResourceChildren(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count children',
      one: '1 child',
    );
    return '$_temp0';
  }

  @override
  String get staffResourceNoLink => 'No link';

  @override
  String get staffResourceNoLinkHash => 'No link (#)';

  @override
  String staffResourceRowA11y(String name, String meta, String policy) {
    return '$name, $meta, $policy';
  }

  @override
  String staffResourceChildA11y(String name, String parent, String meta) {
    return '$name, child of $parent, $meta';
  }

  @override
  String staffResourceShowChildren(int count, String name) {
    return 'Show $count child resources of $name';
  }

  @override
  String staffResourceHideChildren(int count, String name) {
    return 'Hide $count child resources of $name';
  }

  @override
  String get staffResourceName => 'Name';

  @override
  String get staffResourceParent => 'Parent';

  @override
  String get staffResourceType => 'Type';

  @override
  String get staffResourceAlias => 'Alias';

  @override
  String get staffResourcePolicyType => 'Policy type';

  @override
  String get staffResourceIcon => 'Icon';

  @override
  String get staffResourceOrdering => 'Ordering';

  @override
  String get staffResourceDescription => 'Description';

  @override
  String get staffResourcePermissionTypes => 'Permission types';

  @override
  String get staffResourceEdit => 'Edit resource';

  @override
  String get staffResourceAddChild => 'Add child resource';

  @override
  String get staffResourceSwitchPolicy => 'Switch policy type';

  @override
  String get staffResourceDelete => 'Delete resource';

  @override
  String get staffResourceFormChild => 'New child resource';

  @override
  String get staffResourceFormUpdate => 'Update resource';

  @override
  String get staffResourceFormAdd => 'Add resource';

  @override
  String staffResourceUnder(String parent) {
    return 'Under $parent';
  }

  @override
  String get staffResourceNameRequired => 'Name is required.';

  @override
  String get staffResourceTypeRequired => 'Resource type is required.';

  @override
  String get staffResourcePolicyTypeRequired => 'Policy type is required.';

  @override
  String get staffResourceAliasRequired => 'Alias is required.';

  @override
  String get staffResourceIconOptional => 'Icon · optional';

  @override
  String get staffResourceOrderingError => 'Ordering must be 0 or more.';

  @override
  String get staffResourceDescriptionOptional => 'Description · optional';

  @override
  String get staffResourceDescriptionPlaceholder => 'Enter description';

  @override
  String get staffResourceAddedToast => 'Resource added successfully.';

  @override
  String get staffResourceUpdatedToast => 'Resource updated successfully.';

  @override
  String get staffResourceDeletedToast => 'Resource deleted successfully.';

  @override
  String staffResourceDeleteChildren(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count child resources move to the top level.',
      one: 'Its 1 child resource moves to the top level.',
    );
    return '$_temp0';
  }

  @override
  String staffResourceSwitchTitle(String name, String type) {
    return 'Switch $name to $type?';
  }

  @override
  String get staffResourceSwitchBody =>
      'Every permission on it is replaced. Enter your passcode.';

  @override
  String get staffResourceSwitchWarning =>
      'Switching the policy type replaces every permission on this resource with the ones below.';

  @override
  String get staffResourcePermissions => 'Permissions';

  @override
  String get staffResourceUsersPermissions => 'Users and their permissions';

  @override
  String get staffResourceRolesPermissions => 'Roles and their permissions';

  @override
  String get staffResourceAddUser => 'Add user';

  @override
  String get staffResourceAddRole => 'Add role';

  @override
  String get staffResourceUser => 'User';

  @override
  String get staffResourceRole => 'Role';

  @override
  String staffResourceUserN(int index) {
    return 'User $index';
  }

  @override
  String staffResourceRoleN(int index) {
    return 'Role $index';
  }

  @override
  String staffResourcePermissionsFor(String who) {
    return 'Permissions for $who';
  }

  @override
  String get staffResourceNothingToAssign => 'Nothing to assign.';

  @override
  String get staffResourcePolicySwitchedToast =>
      'Policy type switched successfully.';

  @override
  String get staffPermTypesTitle => 'Permission types';

  @override
  String staffPermTypesOnlyOn(String resource) {
    return 'Only on $resource';
  }

  @override
  String staffPermTypesOnlyOnA11y(String resource) {
    return 'Permission types only on $resource';
  }

  @override
  String get staffPermTypesUmoStaff => 'Umo staff';

  @override
  String get staffPermTypesNone => 'None yet.';

  @override
  String get staffPermTypesNew => 'New permission type';

  @override
  String staffPermTypesOn(String resource) {
    return 'On $resource';
  }

  @override
  String get staffPermTypesName => 'Name';

  @override
  String get staffPermTypesNameRequired => 'Name is required.';

  @override
  String get staffPermTypesNameTooLong => 'Name must be at most 45 characters.';

  @override
  String get staffPermTypesDuplicate => 'This permission type already exists.';

  @override
  String staffPermTypesSavedAs(String code) {
    return 'Saved as $code';
  }

  @override
  String get staffPermTypesAdd => 'Add permission type';

  @override
  String staffPermTypesRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String staffPermTypesRemoveBody(String resource) {
    return 'Every role and user loses it on $resource. Enter your passcode.';
  }

  @override
  String get staffPermTypesCreatedToast =>
      'Permission type created successfully.';

  @override
  String get staffPermTypesDeletedToast =>
      'Permission type deleted successfully.';

  @override
  String get staffPermTypesErrorTitle => 'Couldn’t load permission types';

  @override
  String get staffAppsLoadingA11y => 'Loading applications';

  @override
  String get staffAppGone => 'This application no longer exists.';

  @override
  String staffAppOpenForA11y(String name, String platform) {
    return 'Open $name for $platform';
  }

  @override
  String get staffAppPlatformsError => 'Couldn’t load platforms';

  @override
  String staffAppLinkFieldA11y(int index) {
    return 'Link $index';
  }

  @override
  String get staffVersionsLoadingA11y => 'Loading versions';

  @override
  String get staffVersionsErrorTitle => 'Couldn’t load versions';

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
  String get staffVersionPolicyGone => 'This version policy no longer exists.';

  @override
  String get staffVersionAllowanceGone =>
      'This version allowance no longer exists.';

  @override
  String get staffVersionActivating => 'Activating';

  @override
  String get staffVersionDeactivating => 'Deactivating';

  @override
  String get staffVersionDevicesLoadingA11y => 'Loading devices';

  @override
  String get staffVersionUsersLoadingA11y => 'Loading users';

  @override
  String get staffVersionDevicesError => 'Couldn’t load devices';

  @override
  String get staffVersionUsersError => 'Couldn’t load users';

  @override
  String get staffVersionNoDevices => 'No devices yet';

  @override
  String get staffVersionNoUsers => 'No users yet';

  @override
  String staffVersionDevicesNoMatch(String query) {
    return 'No devices match “$query”';
  }

  @override
  String staffVersionUsersNoMatch(String query) {
    return 'No users match “$query”';
  }

  @override
  String get staffVersionMinAcceptablePlaceholder => 'e.g. 2.4.0';

  @override
  String get staffVersionExpressionPlaceholder => 'e.g. 2.2.4 or 2.2.*';

  @override
  String get staffVersionScopesError => 'Couldn’t load scopes';

  @override
  String get staffVersionFormLoadingA11y => 'Loading version';

  @override
  String get staffCustomersLoadingA11y => 'Loading customers';

  @override
  String get staffCustomerLoadingA11y => 'Loading customer';

  @override
  String get staffCustomerBusinesses => 'Businesses';

  @override
  String get staffCustomersColName => 'Name';

  @override
  String get staffCustomersColCode => 'Customer code';

  @override
  String get staffCustomersColCreditLimit => 'Credit limit';

  @override
  String get staffCustomersColNote => 'Note';

  @override
  String get staffCustomersColStatus => 'Status';

  @override
  String get staffPlanFormLoadingA11y => 'Loading the plan form';

  @override
  String get staffPlanFormStatusA11y => 'Status';

  @override
  String staffPlanCurrencyA11y(String code, String name) {
    return '$code, $name';
  }

  @override
  String staffPlanPartFeaturesA11y(int count) {
    return 'Features, $count';
  }

  @override
  String staffPlanPartTiersA11y(int count) {
    return 'Tiers, $count';
  }

  @override
  String staffPlanPartAddOnsA11y(int count) {
    return 'Add-ons, $count';
  }

  @override
  String get staffPlansLoadingA11y => 'Loading plans';

  @override
  String get staffPlanLoadingA11y => 'Loading plan';

  @override
  String get staffPlanRefreshStaleBody => 'This plan may be out of date.';

  @override
  String staffPlanSetupFeeLine(String amount) {
    return 'Setup fee $amount';
  }

  @override
  String get staffPlanNoSetupFee => 'No setup fee';

  @override
  String get staffResourceGone => 'This resource no longer exists.';

  @override
  String get staffResourcesLoadingA11y => 'Loading resources';

  @override
  String get staffResourceSwitching => 'Switching';

  @override
  String get staffResourceSwitchSameHint => 'Pick a different policy type';

  @override
  String get staffResourceNoScopes =>
      'No permission types on this resource yet.';

  @override
  String get staffPermTypesRemoving => 'Removing';

  @override
  String get staffPermTypesGone => 'This permission type no longer exists.';

  @override
  String get staffPermTypesLoadingA11y => 'Loading permission types';

  @override
  String staffHomeNextBillingLower(String date) {
    return 'next billing $date';
  }

  @override
  String staffHomeEndsLower(String date) {
    return 'ends $date';
  }

  @override
  String staffHomeEndedLower(String date) {
    return 'ended $date';
  }

  @override
  String get staffHomeListLoading => 'Loading the list';

  @override
  String get staffHomeSheetEmpty => 'Nothing here right now.';

  @override
  String get staffCustomerRefreshStaleBody =>
      'This customer may be out of date.';
}
