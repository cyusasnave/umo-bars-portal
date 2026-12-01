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
}
