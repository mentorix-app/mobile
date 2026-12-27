import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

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
    Locale('ru'),
  ];

  /// Application name, shown in the task switcher
  ///
  /// In en, this message translates to:
  /// **'Mentorix'**
  String get appTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsOpenAction;

  /// No description provided for @navWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get navWorkouts;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsSectionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsSectionLanguage;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @settingsAboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsAboutVersion;

  /// No description provided for @settingsAboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsAboutPrivacy;

  /// No description provided for @settingsAboutTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get settingsAboutTerms;

  /// No description provided for @settingsLinkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link'**
  String get settingsLinkOpenFailed;

  /// No description provided for @settingsThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeLabel;

  /// No description provided for @themeOptionSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeOptionSystem;

  /// No description provided for @themeOptionLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeOptionLight;

  /// No description provided for @themeOptionDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeOptionDark;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryAction;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get loginSubtitle;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInWithGoogle;

  /// No description provided for @signInWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get signInWithApple;

  /// No description provided for @loginTelegramHint.
  ///
  /// In en, this message translates to:
  /// **'Already training via Telegram? Sign in with Google or Apple, then link Telegram on the next step.'**
  String get loginTelegramHint;

  /// No description provided for @telegramOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you already train via Telegram?'**
  String get telegramOfferTitle;

  /// No description provided for @telegramOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Link it to continue with your existing account and data.'**
  String get telegramOfferBody;

  /// No description provided for @telegramLinkAction.
  ///
  /// In en, this message translates to:
  /// **'Link Telegram'**
  String get telegramLinkAction;

  /// No description provided for @telegramSkipAction.
  ///
  /// In en, this message translates to:
  /// **'No, skip'**
  String get telegramSkipAction;

  /// No description provided for @telegramCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get telegramCodeTitle;

  /// No description provided for @telegramCodeHint.
  ///
  /// In en, this message translates to:
  /// **'8-character code from the bot'**
  String get telegramCodeHint;

  /// No description provided for @telegramStep1.
  ///
  /// In en, this message translates to:
  /// **'Open the bot and tap Start.'**
  String get telegramStep1;

  /// No description provided for @telegramStep2.
  ///
  /// In en, this message translates to:
  /// **'The bot will send you a code valid for 10 minutes.'**
  String get telegramStep2;

  /// No description provided for @telegramStep3.
  ///
  /// In en, this message translates to:
  /// **'Come back here and enter the code.'**
  String get telegramStep3;

  /// No description provided for @telegramOpenBotAction.
  ///
  /// In en, this message translates to:
  /// **'Open bot'**
  String get telegramOpenBotAction;

  /// No description provided for @telegramCodeSpentHint.
  ///
  /// In en, this message translates to:
  /// **'The code was already used or has expired. Get a new one in the bot.'**
  String get telegramCodeSpentHint;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Trainer invitation'**
  String get inviteTitle;

  /// No description provided for @inviteBody.
  ///
  /// In en, this message translates to:
  /// **'Paste the invitation link or code you received from your trainer.'**
  String get inviteBody;

  /// No description provided for @inviteHint.
  ///
  /// In en, this message translates to:
  /// **'Link or code'**
  String get inviteHint;

  /// No description provided for @inviteAcceptAction.
  ///
  /// In en, this message translates to:
  /// **'Accept invitation'**
  String get inviteAcceptAction;

  /// No description provided for @inviteSkipAction.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get inviteSkipAction;

  /// No description provided for @inviteAccepted.
  ///
  /// In en, this message translates to:
  /// **'You are linked to {trainer}'**
  String inviteAccepted(String trainer);

  /// No description provided for @inviteAcceptedNoName.
  ///
  /// In en, this message translates to:
  /// **'Invitation accepted'**
  String get inviteAcceptedNoName;

  /// No description provided for @trainersTitle.
  ///
  /// In en, this message translates to:
  /// **'My trainers'**
  String get trainersTitle;

  /// No description provided for @trainerDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Trainer'**
  String get trainerDefaultName;

  /// No description provided for @trainersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No trainer yet'**
  String get trainersEmptyTitle;

  /// No description provided for @trainersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your trainer\'s invitation link or code to see your program.'**
  String get trainersEmptyBody;

  /// No description provided for @trainersEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Enter invitation'**
  String get trainersEmptyAction;

  /// No description provided for @logoutAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logoutAction;

  /// No description provided for @logoutDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get logoutDialogTitle;

  /// No description provided for @logoutDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Your programs and results are kept. Sign in the same way to come back.'**
  String get logoutDialogBody;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileOpenAction;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileNameLabel;

  /// No description provided for @nameTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get nameTitle;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get nameHint;

  /// No description provided for @nameSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get nameSaveAction;

  /// No description provided for @profileNameEditAction.
  ///
  /// In en, this message translates to:
  /// **'Change name'**
  String get profileNameEditAction;

  /// No description provided for @profileEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmailLabel;

  /// No description provided for @profileLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageRussian.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @profileValueEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get profileValueEmpty;

  /// No description provided for @deleteAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountAction;

  /// No description provided for @deleteAccountDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountDialogTitle;

  /// No description provided for @deleteAccountDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Everything will be deleted: your link with the trainer, programs, workout marks and trainer comments, and the Telegram link. The account and its data cannot be restored.'**
  String get deleteAccountDialogBody;

  /// No description provided for @deleteAccountConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deleteAccountConfirmAction;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection or the server is waking up. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorServerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Try again later.'**
  String get errorServerUnavailable;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a bit and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorSessionExpired;

  /// No description provided for @errorSocialRejected.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Try again.'**
  String get errorSocialRejected;

  /// No description provided for @errorSocialUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is not available right now.'**
  String get errorSocialUnavailable;

  /// No description provided for @errorGoogleNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not configured: run with --dart-define-from-file=config/stage.json'**
  String get errorGoogleNotConfigured;

  /// No description provided for @errorAppleNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in is not configured: run with --dart-define-from-file=config/stage.json'**
  String get errorAppleNotConfigured;

  /// No description provided for @errorAppleStateMismatch.
  ///
  /// In en, this message translates to:
  /// **'Could not verify Apple\'s response. Try signing in again.'**
  String get errorAppleStateMismatch;

  /// No description provided for @errorAppleConfirmationRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm your Apple sign-in. Try again: the Apple window will open once more.'**
  String get errorAppleConfirmationRetry;

  /// No description provided for @errorAppleAccountMismatch.
  ///
  /// In en, this message translates to:
  /// **'You signed in with a different Apple ID than the one this account was created with. Choose the same Apple ID.'**
  String get errorAppleAccountMismatch;

  /// No description provided for @errorAccountDeletionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This account cannot be deleted from the app. Please contact support.'**
  String get errorAccountDeletionUnavailable;

  /// No description provided for @errorAccountDeletionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the account. Try again later.'**
  String get errorAccountDeletionFailed;

  /// No description provided for @errorInvalidRequest.
  ///
  /// In en, this message translates to:
  /// **'The request could not be processed. Check the entered data.'**
  String get errorInvalidRequest;

  /// No description provided for @errorTelegramCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code is incorrect, expired or already used.'**
  String get errorTelegramCodeInvalid;

  /// No description provided for @errorAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'The account no longer exists.'**
  String get errorAccountNotFound;

  /// No description provided for @errorTelegramConflict.
  ///
  /// In en, this message translates to:
  /// **'This Telegram is already linked to another account, and the two cannot be merged.'**
  String get errorTelegramConflict;

  /// No description provided for @errorTelegramAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'Another Telegram is already linked to your account.'**
  String get errorTelegramAlreadyLinked;

  /// No description provided for @errorInviteNotFound.
  ///
  /// In en, this message translates to:
  /// **'Invitation not found. Check the link or code.'**
  String get errorInviteNotFound;

  /// No description provided for @errorInviteExpired.
  ///
  /// In en, this message translates to:
  /// **'This invitation has expired. Ask your trainer for a new one.'**
  String get errorInviteExpired;

  /// No description provided for @errorInviteConsumed.
  ///
  /// In en, this message translates to:
  /// **'This invitation was already used by someone else.'**
  String get errorInviteConsumed;

  /// No description provided for @errorInviteClientLimit.
  ///
  /// In en, this message translates to:
  /// **'Your trainer has no free spots at the moment.'**
  String get errorInviteClientLimit;

  /// No description provided for @errorInviteNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This invitation cannot be accepted with your account.'**
  String get errorInviteNotAllowed;

  /// No description provided for @errorAdminAccount.
  ///
  /// In en, this message translates to:
  /// **'Administrator accounts cannot accept invitations.'**
  String get errorAdminAccount;

  /// No description provided for @errorWorkoutNotLinked.
  ///
  /// In en, this message translates to:
  /// **'You are no longer linked to this trainer.'**
  String get errorWorkoutNotLinked;

  /// No description provided for @errorWorkoutBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your trainer has restricted your access to the program.'**
  String get errorWorkoutBlocked;

  /// No description provided for @errorWorkoutDayNotFound.
  ///
  /// In en, this message translates to:
  /// **'This day is no longer in the program.'**
  String get errorWorkoutDayNotFound;

  /// No description provided for @errorWorkoutAlreadyCompleted.
  ///
  /// In en, this message translates to:
  /// **'This day is already marked as done.'**
  String get errorWorkoutAlreadyCompleted;

  /// No description provided for @errorWorkoutProgramChanged.
  ///
  /// In en, this message translates to:
  /// **'Your trainer has updated the program. Check the day and send your result again.'**
  String get errorWorkoutProgramChanged;

  /// No description provided for @errorWorkoutInvalidResult.
  ///
  /// In en, this message translates to:
  /// **'The result was not accepted. It must not be empty or longer than 1000 characters.'**
  String get errorWorkoutInvalidResult;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnknown;

  /// No description provided for @errorOpenTelegram.
  ///
  /// In en, this message translates to:
  /// **'Could not open Telegram.'**
  String get errorOpenTelegram;

  /// No description provided for @trainerWebOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Trainer tools are in the web dashboard for now'**
  String get trainerWebOnlyTitle;

  /// No description provided for @trainerOpenDashboardAction.
  ///
  /// In en, this message translates to:
  /// **'Open dashboard'**
  String get trainerOpenDashboardAction;

  /// No description provided for @adminWebOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Administration is only available in the web dashboard'**
  String get adminWebOnlyTitle;

  /// No description provided for @errorOpenDashboard.
  ///
  /// In en, this message translates to:
  /// **'Could not open the browser.'**
  String get errorOpenDashboard;

  /// No description provided for @programTitle.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get programTitle;

  /// No description provided for @programNotAssignedTitle.
  ///
  /// In en, this message translates to:
  /// **'No program assigned'**
  String get programNotAssignedTitle;

  /// No description provided for @programNotAssignedBody.
  ///
  /// In en, this message translates to:
  /// **'Your trainer hasn\'t assigned a program yet. Pull down to refresh.'**
  String get programNotAssignedBody;

  /// No description provided for @weekLabel.
  ///
  /// In en, this message translates to:
  /// **'Week {number}'**
  String weekLabel(int number);

  /// No description provided for @dayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day {number}'**
  String dayLabel(int number);

  /// No description provided for @dayRest.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get dayRest;

  /// No description provided for @dayCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get dayCompleted;

  /// No description provided for @programProgress.
  ///
  /// In en, this message translates to:
  /// **'Completed {done} of {total}'**
  String programProgress(int done, int total);

  /// No description provided for @programFinished.
  ///
  /// In en, this message translates to:
  /// **'Program completed. Your trainer will assign the next one.'**
  String get programFinished;

  /// No description provided for @programDayExercises.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 exercise} other{{count} exercises}}'**
  String programDayExercises(int count);

  /// No description provided for @blockTypeSingle.
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get blockTypeSingle;

  /// No description provided for @blockTypeEmom.
  ///
  /// In en, this message translates to:
  /// **'EMOM'**
  String get blockTypeEmom;

  /// No description provided for @blockTypeAmrap.
  ///
  /// In en, this message translates to:
  /// **'AMRAP'**
  String get blockTypeAmrap;

  /// No description provided for @blockTypeForTime.
  ///
  /// In en, this message translates to:
  /// **'For Time'**
  String get blockTypeForTime;

  /// No description provided for @blockTypeIntervals.
  ///
  /// In en, this message translates to:
  /// **'Intervals'**
  String get blockTypeIntervals;

  /// No description provided for @blockTypeChipper.
  ///
  /// In en, this message translates to:
  /// **'Chipper'**
  String get blockTypeChipper;

  /// No description provided for @blockTypeSuperset.
  ///
  /// In en, this message translates to:
  /// **'Superset'**
  String get blockTypeSuperset;

  /// No description provided for @blockTypeSkillWork.
  ///
  /// In en, this message translates to:
  /// **'Skill Work'**
  String get blockTypeSkillWork;

  /// No description provided for @blockTypeStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get blockTypeStrength;

  /// No description provided for @blockTypeConditioning.
  ///
  /// In en, this message translates to:
  /// **'Conditioning'**
  String get blockTypeConditioning;

  /// No description provided for @blockTypeGymnastics.
  ///
  /// In en, this message translates to:
  /// **'Gymnastics'**
  String get blockTypeGymnastics;

  /// No description provided for @blockTypeWeightlifting.
  ///
  /// In en, this message translates to:
  /// **'Weightlifting'**
  String get blockTypeWeightlifting;

  /// No description provided for @blockTypeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockTypeUnknown;

  /// No description provided for @workoutDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Week {week}, day {day}'**
  String workoutDayTitle(int week, int day);

  /// No description provided for @dayRestBody.
  ///
  /// In en, this message translates to:
  /// **'There is no workout on this day.'**
  String get dayRestBody;

  /// No description provided for @exerciseDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get exerciseDefaultName;

  /// No description provided for @exerciseSetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Sets: {value}'**
  String exerciseSetsLabel(String value);

  /// No description provided for @exerciseRepsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reps: {value}'**
  String exerciseRepsLabel(String value);

  /// No description provided for @exerciseRoundsLabel.
  ///
  /// In en, this message translates to:
  /// **'Rounds / minutes: {value}'**
  String exerciseRoundsLabel(String value);

  /// No description provided for @exerciseSetsRepsSemantics.
  ///
  /// In en, this message translates to:
  /// **'Sets {sets}, reps {reps}'**
  String exerciseSetsRepsSemantics(String sets, String reps);

  /// No description provided for @blockRoundsParam.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 round} other{{count} rounds}}'**
  String blockRoundsParam(int count);

  /// No description provided for @blockTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String blockTimeMinutes(int minutes);

  /// No description provided for @blockTimeMinSec.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min {seconds} s'**
  String blockTimeMinSec(int minutes, int seconds);

  /// No description provided for @blockTimeSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String blockTimeSeconds(int seconds);

  /// No description provided for @blockTimeCapParam.
  ///
  /// In en, this message translates to:
  /// **'time cap {time}'**
  String blockTimeCapParam(String time);

  /// No description provided for @blockWorkParam.
  ///
  /// In en, this message translates to:
  /// **'work {time}'**
  String blockWorkParam(String time);

  /// No description provided for @blockRestParam.
  ///
  /// In en, this message translates to:
  /// **'rest {time}'**
  String blockRestParam(String time);

  /// No description provided for @showMoreAction.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMoreAction;

  /// No description provided for @showLessAction.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLessAction;

  /// No description provided for @programContinueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue: week {week}, day {day}'**
  String programContinueAction(int week, int day);

  /// No description provided for @profileTelegramLabel.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get profileTelegramLabel;

  /// No description provided for @profileTelegramLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get profileTelegramLinked;

  /// No description provided for @profileTelegramNotLinked.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get profileTelegramNotLinked;

  /// No description provided for @profileTelegramLinkAction.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get profileTelegramLinkAction;

  /// No description provided for @dayCompleteAction.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get dayCompleteAction;

  /// No description provided for @completeTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout result'**
  String get completeTitle;

  /// No description provided for @completeHint.
  ///
  /// In en, this message translates to:
  /// **'How did it go? Write what you did, with what weights and how you felt.'**
  String get completeHint;

  /// No description provided for @completeFieldHint.
  ///
  /// In en, this message translates to:
  /// **'For example: 5×5 at 80 kg, the last set was hard'**
  String get completeFieldHint;

  /// No description provided for @completeCounter.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String completeCounter(int count, int max);

  /// No description provided for @completeNextAction.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get completeNextAction;

  /// No description provided for @completeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as done?'**
  String get completeConfirmTitle;

  /// No description provided for @completeConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will not be able to undo this or change the result. Your trainer will see:'**
  String get completeConfirmBody;

  /// No description provided for @completeConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get completeConfirmAction;

  /// No description provided for @completeBackAction.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get completeBackAction;

  /// No description provided for @completeSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Workout marked as done'**
  String get completeSavedMessage;

  /// No description provided for @completeSavedRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Marked as done, but the program could not be refreshed. Pull down to refresh.'**
  String get completeSavedRefreshFailed;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statsTitle;

  /// No description provided for @statsOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Workout results'**
  String get statsOpenAction;

  /// No description provided for @statsCurrentProgram.
  ///
  /// In en, this message translates to:
  /// **'Current program'**
  String get statsCurrentProgram;

  /// No description provided for @statsActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get statsActivity;

  /// No description provided for @statsResults.
  ///
  /// In en, this message translates to:
  /// **'Workout results'**
  String get statsResults;

  /// No description provided for @statsTrainerReply.
  ///
  /// In en, this message translates to:
  /// **'Trainer reply'**
  String get statsTrainerReply;

  /// No description provided for @statsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statsTotal;

  /// No description provided for @statsLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get statsLast7Days;

  /// No description provided for @statsLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get statsLast30Days;

  /// No description provided for @statsWeekStreak.
  ///
  /// In en, this message translates to:
  /// **'Week streak'**
  String get statsWeekStreak;

  /// No description provided for @statsEmptyResults.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t marked any workouts yet'**
  String get statsEmptyResults;

  /// No description provided for @statsWeekProgress.
  ///
  /// In en, this message translates to:
  /// **'Week {week}: {done} of {total}'**
  String statsWeekProgress(int week, int done, int total);

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navArena.
  ///
  /// In en, this message translates to:
  /// **'Arena'**
  String get navArena;

  /// No description provided for @shellComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get shellComingSoon;

  /// No description provided for @shellUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update the app'**
  String get shellUpdateTitle;

  /// No description provided for @shellUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'This version of Mentorix is no longer supported. Update the app to keep training — your data is safe.'**
  String get shellUpdateBody;

  /// No description provided for @shellUpdateOpenAppStore.
  ///
  /// In en, this message translates to:
  /// **'Open App Store'**
  String get shellUpdateOpenAppStore;

  /// No description provided for @shellUpdateOpenGooglePlay.
  ///
  /// In en, this message translates to:
  /// **'Open Google Play'**
  String get shellUpdateOpenGooglePlay;

  /// No description provided for @trainersNoProgram.
  ///
  /// In en, this message translates to:
  /// **'Your trainer hasn\'t assigned a program yet'**
  String get trainersNoProgram;

  /// No description provided for @trainersProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get trainersProgressLabel;

  /// No description provided for @trainersProgressValue.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String trainersProgressValue(int done, int total);

  /// No description provided for @trainersNextLabel.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get trainersNextLabel;

  /// No description provided for @trainersNextDay.
  ///
  /// In en, this message translates to:
  /// **'Week {week} · Day {day}'**
  String trainersNextDay(int week, int day);

  /// No description provided for @trainersArenaChip.
  ///
  /// In en, this message translates to:
  /// **'🏆 Arena'**
  String get trainersArenaChip;

  /// No description provided for @trainersLastWorkout.
  ///
  /// In en, this message translates to:
  /// **'Last workout: {when}'**
  String trainersLastWorkout(String when);

  /// No description provided for @trainersLastWorkoutToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get trainersLastWorkoutToday;

  /// No description provided for @trainersLastWorkoutYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get trainersLastWorkoutYesterday;

  /// No description provided for @trainersLastWorkoutDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day ago} other{{count} days ago}}'**
  String trainersLastWorkoutDaysAgo(int count);

  /// No description provided for @trainersAddByCode.
  ///
  /// In en, this message translates to:
  /// **'Add a trainer by code'**
  String get trainersAddByCode;

  /// No description provided for @profileAvatarVisibility.
  ///
  /// In en, this message translates to:
  /// **'Trainers and athletes in your programs see your name and photo'**
  String get profileAvatarVisibility;

  /// No description provided for @profileAvatarEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile photo'**
  String get profileAvatarEdit;

  /// No description provided for @profileAvatarGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get profileAvatarGallery;

  /// No description provided for @profileAvatarCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get profileAvatarCamera;

  /// No description provided for @profileAvatarRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get profileAvatarRemove;

  /// No description provided for @profileAvatarCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop photo'**
  String get profileAvatarCrop;

  /// No description provided for @errorAvatarTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The photo is too large. Choose a smaller image.'**
  String get errorAvatarTooLarge;

  /// No description provided for @errorAvatarUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unsupported photo format. Choose a JPEG or PNG image.'**
  String get errorAvatarUnsupported;

  /// No description provided for @errorAvatarInvalid.
  ///
  /// In en, this message translates to:
  /// **'Could not process the photo. Choose another image.'**
  String get errorAvatarInvalid;

  /// No description provided for @errorAvatarSelection.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera or gallery. Check app permissions.'**
  String get errorAvatarSelection;

  /// No description provided for @healthSharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Health access'**
  String get healthSharingTitle;

  /// No description provided for @healthSharingHint.
  ///
  /// In en, this message translates to:
  /// **'Off by default. A trainer sees your daily steps, calories, heart rate, sleep and weight only if you turn access on. Turn it off and they stop seeing it right away.'**
  String get healthSharingHint;

  /// No description provided for @errorSharingBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your trainer has blocked access. Health sharing cannot be changed.'**
  String get errorSharingBlocked;

  /// No description provided for @profileHealthSharing.
  ///
  /// In en, this message translates to:
  /// **'Trainer access to Health'**
  String get profileHealthSharing;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotifications;

  /// No description provided for @profileHealthApple.
  ///
  /// In en, this message translates to:
  /// **'Apple Health'**
  String get profileHealthApple;

  /// No description provided for @profileHealthConnect.
  ///
  /// In en, this message translates to:
  /// **'Health Connect'**
  String get profileHealthConnect;

  /// No description provided for @timerTitle.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timerTitle;

  /// No description provided for @timerModeForTime.
  ///
  /// In en, this message translates to:
  /// **'For Time'**
  String get timerModeForTime;

  /// No description provided for @timerModeAmrap.
  ///
  /// In en, this message translates to:
  /// **'AMRAP'**
  String get timerModeAmrap;

  /// No description provided for @timerModeEmom.
  ///
  /// In en, this message translates to:
  /// **'EMOM'**
  String get timerModeEmom;

  /// No description provided for @timerModeIntervals.
  ///
  /// In en, this message translates to:
  /// **'Intervals'**
  String get timerModeIntervals;

  /// No description provided for @timerModeStopwatch.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch'**
  String get timerModeStopwatch;

  /// No description provided for @timerModeRest.
  ///
  /// In en, this message translates to:
  /// **'Rest timer'**
  String get timerModeRest;

  /// No description provided for @timerCapParam.
  ///
  /// In en, this message translates to:
  /// **'cap {time}'**
  String timerCapParam(String time);

  /// No description provided for @timerRoundsParam.
  ///
  /// In en, this message translates to:
  /// **'{count} rounds'**
  String timerRoundsParam(int count);

  /// No description provided for @timerIntervalsParam.
  ///
  /// In en, this message translates to:
  /// **'{work} work / {rest} rest'**
  String timerIntervalsParam(String work, String rest);

  /// No description provided for @timerPhaseGetReady.
  ///
  /// In en, this message translates to:
  /// **'GET READY'**
  String get timerPhaseGetReady;

  /// No description provided for @timerPhaseElapsed.
  ///
  /// In en, this message translates to:
  /// **'ELAPSED'**
  String get timerPhaseElapsed;

  /// No description provided for @timerPhaseRemaining.
  ///
  /// In en, this message translates to:
  /// **'REMAINING'**
  String get timerPhaseRemaining;

  /// No description provided for @timerPhaseWork.
  ///
  /// In en, this message translates to:
  /// **'WORK'**
  String get timerPhaseWork;

  /// No description provided for @timerPhaseRest.
  ///
  /// In en, this message translates to:
  /// **'REST'**
  String get timerPhaseRest;

  /// No description provided for @timerPhaseDone.
  ///
  /// In en, this message translates to:
  /// **'DONE'**
  String get timerPhaseDone;

  /// No description provided for @timerPhaseCapped.
  ///
  /// In en, this message translates to:
  /// **'TIME CAP'**
  String get timerPhaseCapped;

  /// No description provided for @timerUntilCap.
  ///
  /// In en, this message translates to:
  /// **'{time} to cap'**
  String timerUntilCap(String time);

  /// No description provided for @timerRoundOf.
  ///
  /// In en, this message translates to:
  /// **'Round {round} of {total}'**
  String timerRoundOf(int round, int total);

  /// No description provided for @timerRoundOpen.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String timerRoundOpen(int round);

  /// No description provided for @timerRoundChip.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get timerRoundChip;

  /// No description provided for @timerRoundsChip.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get timerRoundsChip;

  /// No description provided for @timerTapNextRound.
  ///
  /// In en, this message translates to:
  /// **'tap — next round'**
  String get timerTapNextRound;

  /// No description provided for @timerTapAddRound.
  ///
  /// In en, this message translates to:
  /// **'tap — +1 round'**
  String get timerTapAddRound;

  /// No description provided for @timerRoundCounterHint.
  ///
  /// In en, this message translates to:
  /// **'Tap for the next round, hold to undo'**
  String get timerRoundCounterHint;

  /// No description provided for @timerCountdownLabel.
  ///
  /// In en, this message translates to:
  /// **'Countdown before start'**
  String get timerCountdownLabel;

  /// No description provided for @timerSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String timerSeconds(int seconds);

  /// No description provided for @timerRestLabel.
  ///
  /// In en, this message translates to:
  /// **'Rest length'**
  String get timerRestLabel;

  /// No description provided for @timerRestCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get timerRestCustom;

  /// No description provided for @timerRestLess.
  ///
  /// In en, this message translates to:
  /// **'Shorter rest'**
  String get timerRestLess;

  /// No description provided for @timerRestMore.
  ///
  /// In en, this message translates to:
  /// **'Longer rest'**
  String get timerRestMore;

  /// No description provided for @timerStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get timerStart;

  /// No description provided for @timerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get timerPause;

  /// No description provided for @timerResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get timerResume;

  /// No description provided for @timerFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get timerFinish;

  /// No description provided for @timerFinishHint.
  ///
  /// In en, this message translates to:
  /// **'Record time'**
  String get timerFinishHint;

  /// No description provided for @timerKeepAwakeNote.
  ///
  /// In en, this message translates to:
  /// **'Screen stays on · sound and vibration on intervals'**
  String get timerKeepAwakeNote;

  /// No description provided for @timerSoundOn.
  ///
  /// In en, this message translates to:
  /// **'Sound on'**
  String get timerSoundOn;

  /// No description provided for @timerSoundOff.
  ///
  /// In en, this message translates to:
  /// **'Sound off'**
  String get timerSoundOff;

  /// No description provided for @timerClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get timerClose;

  /// No description provided for @timerInstructionTitle.
  ///
  /// In en, this message translates to:
  /// **'COACH\'S INSTRUCTION'**
  String get timerInstructionTitle;

  /// No description provided for @timerExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop the timer?'**
  String get timerExitTitle;

  /// No description provided for @timerExitBody.
  ///
  /// In en, this message translates to:
  /// **'The time will not be saved.'**
  String get timerExitBody;

  /// No description provided for @timerExitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get timerExitConfirm;

  /// No description provided for @timerExitCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get timerExitCancel;

  /// No description provided for @timerResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get timerResultTitle;

  /// No description provided for @timerResultCapped.
  ///
  /// In en, this message translates to:
  /// **'CAP — time cap reached'**
  String get timerResultCapped;

  /// No description provided for @timerResultRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds: {count}'**
  String timerResultRounds(int count);

  /// No description provided for @timerResultSave.
  ///
  /// In en, this message translates to:
  /// **'Add to result'**
  String get timerResultSave;

  /// No description provided for @timerResultDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get timerResultDone;

  /// No description provided for @timerAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get timerAgain;

  /// No description provided for @timerNotifStart.
  ///
  /// In en, this message translates to:
  /// **'Go!'**
  String get timerNotifStart;

  /// No description provided for @timerNotifWork.
  ///
  /// In en, this message translates to:
  /// **'Work — round {round}'**
  String timerNotifWork(int round);

  /// No description provided for @timerNotifMinute.
  ///
  /// In en, this message translates to:
  /// **'Minute {round}'**
  String timerNotifMinute(int round);

  /// No description provided for @timerNotifRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get timerNotifRest;

  /// No description provided for @timerNotifEnd.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up'**
  String get timerNotifEnd;

  /// No description provided for @programBlockTypeNote.
  ///
  /// In en, this message translates to:
  /// **'Coach\'s note'**
  String get programBlockTypeNote;

  /// No description provided for @programMapWeekShort.
  ///
  /// In en, this message translates to:
  /// **'W{number}'**
  String programMapWeekShort(int number);

  /// No description provided for @programMapDayShort.
  ///
  /// In en, this message translates to:
  /// **'D{number}'**
  String programMapDayShort(int number);

  /// No description provided for @programMapNext.
  ///
  /// In en, this message translates to:
  /// **'next'**
  String get programMapNext;

  /// No description provided for @programMapMoreWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} more week} other{{count} more weeks}}'**
  String programMapMoreWeeks(int count);

  /// No description provided for @programMapShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get programMapShowLess;

  /// No description provided for @programMapLegendDone.
  ///
  /// In en, this message translates to:
  /// **'done, date'**
  String get programMapLegendDone;

  /// No description provided for @programMapLegendRest.
  ///
  /// In en, this message translates to:
  /// **'rest'**
  String get programMapLegendRest;

  /// No description provided for @programMapLegendNext.
  ///
  /// In en, this message translates to:
  /// **'next'**
  String get programMapLegendNext;

  /// No description provided for @programMapLegendArena.
  ///
  /// In en, this message translates to:
  /// **'Arena'**
  String get programMapLegendArena;

  /// No description provided for @programMapLegendNote.
  ///
  /// In en, this message translates to:
  /// **'note'**
  String get programMapLegendNote;

  /// No description provided for @programMapCellLabel.
  ///
  /// In en, this message translates to:
  /// **'Week {week}, day {day}'**
  String programMapCellLabel(int week, int day);

  /// No description provided for @programMapCellDone.
  ///
  /// In en, this message translates to:
  /// **'done {date}'**
  String programMapCellDone(String date);

  /// No description provided for @programMapCellDoneNoDate.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get programMapCellDoneNoDate;

  /// No description provided for @programMapCellRest.
  ///
  /// In en, this message translates to:
  /// **'rest'**
  String get programMapCellRest;

  /// No description provided for @programMapCellNext.
  ///
  /// In en, this message translates to:
  /// **'next workout'**
  String get programMapCellNext;

  /// No description provided for @programMapCellArena.
  ///
  /// In en, this message translates to:
  /// **'Arena workout'**
  String get programMapCellArena;

  /// No description provided for @programMapCellNote.
  ///
  /// In en, this message translates to:
  /// **'coach\'s note'**
  String get programMapCellNote;

  /// No description provided for @programMapSelectWeek.
  ///
  /// In en, this message translates to:
  /// **'Show week {number}'**
  String programMapSelectWeek(int number);

  /// No description provided for @programDayRowDone.
  ///
  /// In en, this message translates to:
  /// **'Done {date}'**
  String programDayRowDone(String date);

  /// No description provided for @programDayRowDoneNoDate.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get programDayRowDoneNoDate;

  /// No description provided for @programDayRowNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get programDayRowNext;

  /// No description provided for @programDayBlocks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} block} other{{count} blocks}}'**
  String programDayBlocks(int count);

  /// No description provided for @programDayRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Day {number} · rest'**
  String programDayRestTitle(int number);

  /// No description provided for @programDayRestNote.
  ///
  /// In en, this message translates to:
  /// **'📝 coach\'s note'**
  String get programDayRestNote;

  /// No description provided for @dayRestBannerBody.
  ///
  /// In en, this message translates to:
  /// **'No need to mark it, it doesn\'t count towards progress'**
  String get dayRestBannerBody;

  /// No description provided for @dayNextWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Next workout'**
  String get dayNextWorkoutTitle;

  /// No description provided for @dayNextWorkoutOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get dayNextWorkoutOpen;

  /// No description provided for @dayTrainerNoteCaption.
  ///
  /// In en, this message translates to:
  /// **'{name} · coach\'s note'**
  String dayTrainerNoteCaption(String name);

  /// No description provided for @dayArenaChip.
  ///
  /// In en, this message translates to:
  /// **'🏆 Arena'**
  String get dayArenaChip;

  /// No description provided for @dayTimerAction.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get dayTimerAction;

  /// No description provided for @dayArenaSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Add result'**
  String get dayArenaSubmitAction;

  /// No description provided for @dayArenaEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get dayArenaEditAction;

  /// No description provided for @dayArenaMyPlace.
  ///
  /// In en, this message translates to:
  /// **'Your place: #{rank} of {total}'**
  String dayArenaMyPlace(int rank, int total);

  /// No description provided for @navTabHasNews.
  ///
  /// In en, this message translates to:
  /// **'{tab}, new'**
  String navTabHasNews(String tab);

  /// No description provided for @dayArenaSubmittedCount.
  ///
  /// In en, this message translates to:
  /// **'{submitted} of {total} done'**
  String dayArenaSubmittedCount(int submitted, int total);

  /// No description provided for @dayCompletedAt.
  ///
  /// In en, this message translates to:
  /// **'Done · {date}'**
  String dayCompletedAt(String date);

  /// No description provided for @dayAwaitingTrainer.
  ///
  /// In en, this message translates to:
  /// **'Your coach hasn\'t replied yet — you\'ll get a notification'**
  String get dayAwaitingTrainer;

  /// No description provided for @exerciseTechnique.
  ///
  /// In en, this message translates to:
  /// **'Technique'**
  String get exerciseTechnique;

  /// No description provided for @exerciseTrainerInstruction.
  ///
  /// In en, this message translates to:
  /// **'Coach\'s instructions'**
  String get exerciseTrainerInstruction;

  /// No description provided for @exerciseOpenYoutube.
  ///
  /// In en, this message translates to:
  /// **'Open in YouTube'**
  String get exerciseOpenYoutube;

  /// No description provided for @exerciseOpenVideo.
  ///
  /// In en, this message translates to:
  /// **'Open video'**
  String get exerciseOpenVideo;

  /// No description provided for @exerciseVideoOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the video'**
  String get exerciseVideoOpenFailed;

  /// No description provided for @exerciseWatchVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch the video: {name}'**
  String exerciseWatchVideo(String name);

  /// No description provided for @exerciseOpenDetails.
  ///
  /// In en, this message translates to:
  /// **'Exercise details: {name}'**
  String exerciseOpenDetails(String name);

  /// No description provided for @arenaTitle.
  ///
  /// In en, this message translates to:
  /// **'Arena'**
  String get arenaTitle;

  /// No description provided for @arenaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Results of workouts from your programs'**
  String get arenaSubtitle;

  /// No description provided for @arenaFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get arenaFilterAll;

  /// No description provided for @arenaNoTrainerTitle.
  ///
  /// In en, this message translates to:
  /// **'No trainer yet'**
  String get arenaNoTrainerTitle;

  /// No description provided for @arenaNoTrainerBody.
  ///
  /// In en, this message translates to:
  /// **'Arena appears when a trainer assigns you a program.'**
  String get arenaNoTrainerBody;

  /// No description provided for @arenaNoBoardsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Arena workouts in your programs yet'**
  String get arenaNoBoardsTitle;

  /// No description provided for @arenaNoBoardsBody.
  ///
  /// In en, this message translates to:
  /// **'When the trainer turns Arena on for a workout, its leaderboard shows up here.'**
  String get arenaNoBoardsBody;

  /// No description provided for @arenaWeekDayShort.
  ///
  /// In en, this message translates to:
  /// **'W{week} D{day}'**
  String arenaWeekDayShort(int week, int day);

  /// No description provided for @arenaScoreTypeTime.
  ///
  /// In en, this message translates to:
  /// **'time'**
  String get arenaScoreTypeTime;

  /// No description provided for @arenaScoreTypeRoundsReps.
  ///
  /// In en, this message translates to:
  /// **'rounds'**
  String get arenaScoreTypeRoundsReps;

  /// No description provided for @arenaScoreTypeReps.
  ///
  /// In en, this message translates to:
  /// **'reps'**
  String get arenaScoreTypeReps;

  /// No description provided for @arenaScoreTypeLoadKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get arenaScoreTypeLoadKg;

  /// No description provided for @arenaScoreTypeDistanceM.
  ///
  /// In en, this message translates to:
  /// **'meters'**
  String get arenaScoreTypeDistanceM;

  /// No description provided for @arenaScoreTypeCalories.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get arenaScoreTypeCalories;

  /// No description provided for @arenaRankOf.
  ///
  /// In en, this message translates to:
  /// **'#{rank} of {total}'**
  String arenaRankOf(int rank, int total);

  /// No description provided for @arenaSubmittedOf.
  ///
  /// In en, this message translates to:
  /// **'{submitted} of {total}'**
  String arenaSubmittedOf(int submitted, int total);

  /// No description provided for @arenaDeltaDown.
  ///
  /// In en, this message translates to:
  /// **'↓{count} overtaken'**
  String arenaDeltaDown(int count);

  /// No description provided for @arenaDeltaUp.
  ///
  /// In en, this message translates to:
  /// **'↑{count}'**
  String arenaDeltaUp(int count);

  /// No description provided for @arenaReactionsNew.
  ///
  /// In en, this message translates to:
  /// **'+{count} 🔥'**
  String arenaReactionsNew(int count);

  /// No description provided for @arenaLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Unlocks after your result'**
  String get arenaLockedHint;

  /// No description provided for @arenaOpenDay.
  ///
  /// In en, this message translates to:
  /// **'Open Week {week} · Day {day}'**
  String arenaOpenDay(int week, int day);

  /// No description provided for @arenaHiddenStatus.
  ///
  /// In en, this message translates to:
  /// **'Removed by the trainer'**
  String get arenaHiddenStatus;

  /// No description provided for @arenaLockedDone.
  ///
  /// In en, this message translates to:
  /// **'{submitted} of {total} already done'**
  String arenaLockedDone(int submitted, int total);

  /// No description provided for @arenaLockedBody.
  ///
  /// In en, this message translates to:
  /// **'The leaderboard opens once you log your result in the workout'**
  String get arenaLockedBody;

  /// No description provided for @arenaEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nobody has done it yet'**
  String get arenaEmptyTitle;

  /// No description provided for @arenaEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'The workout is in Week {week} · Day {day}. The first result sets the bar for everyone else'**
  String arenaEmptyBody(int week, int day);

  /// No description provided for @arenaEmptyParticipants.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant} other{{count} participants}} · {submitted} done so far'**
  String arenaEmptyParticipants(int count, int submitted);

  /// No description provided for @arenaHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'Your result was removed by the trainer'**
  String get arenaHiddenTitle;

  /// No description provided for @arenaHiddenReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: “{reason}”.'**
  String arenaHiddenReason(String reason);

  /// No description provided for @arenaHiddenBody.
  ///
  /// In en, this message translates to:
  /// **'You can fix your result in the workout — the trainer will see the edit and decide whether to restore it.'**
  String get arenaHiddenBody;

  /// No description provided for @arenaHiddenFootnote.
  ///
  /// In en, this message translates to:
  /// **'Your result is not in the leaderboard, but the leaderboard is open to you'**
  String get arenaHiddenFootnote;

  /// No description provided for @arenaNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Not done yet: {count}'**
  String arenaNotSubmitted(int count);

  /// No description provided for @arenaRowHint.
  ///
  /// In en, this message translates to:
  /// **'Tap someone else\'s row — 🔥 or report'**
  String get arenaRowHint;

  /// No description provided for @arenaYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get arenaYou;

  /// No description provided for @arenaNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'The trainer turned this workout off'**
  String get arenaNotFoundTitle;

  /// No description provided for @arenaOpenWorkout.
  ///
  /// In en, this message translates to:
  /// **'Open workout'**
  String get arenaOpenWorkout;

  /// No description provided for @arenaMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get arenaMoreActions;

  /// No description provided for @arenaReactAction.
  ///
  /// In en, this message translates to:
  /// **'Give 🔥'**
  String get arenaReactAction;

  /// No description provided for @arenaUnreactAction.
  ///
  /// In en, this message translates to:
  /// **'Take back 🔥'**
  String get arenaUnreactAction;

  /// No description provided for @arenaReportAction.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get arenaReportAction;

  /// No description provided for @arenaReportTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong?'**
  String get arenaReportTitle;

  /// No description provided for @arenaReportReasonName.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate name'**
  String get arenaReportReasonName;

  /// No description provided for @arenaReportReasonAvatar.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate photo'**
  String get arenaReportReasonAvatar;

  /// No description provided for @arenaReportReasonFake.
  ///
  /// In en, this message translates to:
  /// **'Fake result'**
  String get arenaReportReasonFake;

  /// No description provided for @arenaReportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get arenaReportReasonOther;

  /// No description provided for @arenaReportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent. The trainer will look into it'**
  String get arenaReportSent;

  /// No description provided for @arenaScoreCapped.
  ///
  /// In en, this message translates to:
  /// **'CAP {reps}'**
  String arenaScoreCapped(String reps);

  /// No description provided for @arenaUnitKg.
  ///
  /// In en, this message translates to:
  /// **'{value} kg'**
  String arenaUnitKg(String value);

  /// No description provided for @arenaUnitMeters.
  ///
  /// In en, this message translates to:
  /// **'{value} m'**
  String arenaUnitMeters(String value);

  /// No description provided for @arenaUnitKcal.
  ///
  /// In en, this message translates to:
  /// **'{value} kcal'**
  String arenaUnitKcal(String value);

  /// No description provided for @arenaResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Your result'**
  String get arenaResultTitle;

  /// No description provided for @arenaCapLabel.
  ///
  /// In en, this message translates to:
  /// **'cap {time}'**
  String arenaCapLabel(String time);

  /// No description provided for @arenaTimeFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get arenaTimeFinished;

  /// No description provided for @arenaTimeCapped.
  ///
  /// In en, this message translates to:
  /// **'Hit the cap'**
  String get arenaTimeCapped;

  /// No description provided for @arenaCappedQuestion.
  ///
  /// In en, this message translates to:
  /// **'How many reps did you get in {time}?'**
  String arenaCappedQuestion(String time);

  /// No description provided for @arenaCappedHint.
  ///
  /// In en, this message translates to:
  /// **'Such results rank below everyone who finished, and among themselves by reps'**
  String get arenaCappedHint;

  /// No description provided for @arenaFromTimer.
  ///
  /// In en, this message translates to:
  /// **'⏱ from the timer'**
  String get arenaFromTimer;

  /// No description provided for @arenaMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get arenaMinutesLabel;

  /// No description provided for @arenaSecondsLabel.
  ///
  /// In en, this message translates to:
  /// **'sec'**
  String get arenaSecondsLabel;

  /// No description provided for @arenaRoundsLabel.
  ///
  /// In en, this message translates to:
  /// **'Full rounds'**
  String get arenaRoundsLabel;

  /// No description provided for @arenaRoundRepsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reps in the partial round'**
  String get arenaRoundRepsLabel;

  /// No description provided for @arenaTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {value}'**
  String arenaTotal(String value);

  /// No description provided for @arenaRepsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get arenaRepsLabel;

  /// No description provided for @arenaLoadLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight, kg'**
  String get arenaLoadLabel;

  /// No description provided for @arenaDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance, m'**
  String get arenaDistanceLabel;

  /// No description provided for @arenaCaloriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Calories, kcal'**
  String get arenaCaloriesLabel;

  /// No description provided for @arenaDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get arenaDecrease;

  /// No description provided for @arenaIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get arenaIncrease;

  /// No description provided for @arenaNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note: only you and the trainer see it'**
  String get arenaNoteHint;

  /// No description provided for @arenaVisibilityHint.
  ///
  /// In en, this message translates to:
  /// **'Program athletes and the trainer will see the result'**
  String get arenaVisibilityHint;

  /// No description provided for @arenaSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Submit result'**
  String get arenaSubmitAction;

  /// No description provided for @arenaDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete result'**
  String get arenaDeleteAction;

  /// No description provided for @arenaDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your result?'**
  String get arenaDeleteConfirmTitle;

  /// No description provided for @arenaDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The leaderboard will lock again.'**
  String get arenaDeleteConfirmBody;

  /// No description provided for @arenaDeleted.
  ///
  /// In en, this message translates to:
  /// **'Result deleted'**
  String get arenaDeleted;

  /// No description provided for @arenaErrorMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a result'**
  String get arenaErrorMissing;

  /// No description provided for @arenaErrorTimeRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a time from 0:01 to 24:00:00'**
  String get arenaErrorTimeRange;

  /// No description provided for @arenaErrorTimeOverCap.
  ///
  /// In en, this message translates to:
  /// **'Time can\'t be over the cap {time}'**
  String arenaErrorTimeOverCap(String time);

  /// No description provided for @arenaErrorCapNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This workout has no time cap'**
  String get arenaErrorCapNotAllowed;

  /// No description provided for @arenaErrorCappedReps.
  ///
  /// In en, this message translates to:
  /// **'Enter reps from 0 to 100,000'**
  String get arenaErrorCappedReps;

  /// No description provided for @arenaErrorRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds: from 0 to 1,000'**
  String get arenaErrorRounds;

  /// No description provided for @arenaErrorRoundReps.
  ///
  /// In en, this message translates to:
  /// **'Reps: from 0 to 9,999'**
  String get arenaErrorRoundReps;

  /// No description provided for @arenaErrorReps.
  ///
  /// In en, this message translates to:
  /// **'Enter reps from 1 to 100,000'**
  String get arenaErrorReps;

  /// No description provided for @arenaErrorLoad.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight from 0.25 to 1,000 kg'**
  String get arenaErrorLoad;

  /// No description provided for @arenaErrorLoadStep.
  ///
  /// In en, this message translates to:
  /// **'Weight goes in 0.25 kg steps'**
  String get arenaErrorLoadStep;

  /// No description provided for @arenaErrorDistance.
  ///
  /// In en, this message translates to:
  /// **'Enter a distance from 1 to 1,000,000 m'**
  String get arenaErrorDistance;

  /// No description provided for @arenaErrorCalories.
  ///
  /// In en, this message translates to:
  /// **'Enter calories from 1 to 100,000'**
  String get arenaErrorCalories;

  /// No description provided for @arenaErrorNoteTooLong.
  ///
  /// In en, this message translates to:
  /// **'The note is too long'**
  String get arenaErrorNoteTooLong;

  /// No description provided for @arenaErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The trainer turned this workout off'**
  String get arenaErrorNotFound;

  /// No description provided for @arenaErrorInvalidScore.
  ///
  /// In en, this message translates to:
  /// **'The result was not accepted. Check the value'**
  String get arenaErrorInvalidScore;

  /// No description provided for @arenaErrorProgramChanged.
  ///
  /// In en, this message translates to:
  /// **'The program was updated. Your value is kept — check the day and submit again'**
  String get arenaErrorProgramChanged;

  /// No description provided for @arenaErrorLocked.
  ///
  /// In en, this message translates to:
  /// **'Log your own result first'**
  String get arenaErrorLocked;

  /// No description provided for @arenaErrorOwnResult.
  ///
  /// In en, this message translates to:
  /// **'You can\'t give 🔥 to yourself'**
  String get arenaErrorOwnResult;

  /// No description provided for @arenaRevealPlace.
  ///
  /// In en, this message translates to:
  /// **'{title} · your place'**
  String arenaRevealPlace(String title);

  /// No description provided for @arenaRevealGold.
  ///
  /// In en, this message translates to:
  /// **'Gold!'**
  String get arenaRevealGold;

  /// No description provided for @arenaRevealSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver!'**
  String get arenaRevealSilver;

  /// No description provided for @arenaRevealBronze.
  ///
  /// In en, this message translates to:
  /// **'Bronze!'**
  String get arenaRevealBronze;

  /// No description provided for @arenaRevealBetterThan.
  ///
  /// In en, this message translates to:
  /// **'Better than {percent}% of the program\'s athletes'**
  String arenaRevealBetterThan(int percent);

  /// No description provided for @arenaRevealYourResult.
  ///
  /// In en, this message translates to:
  /// **'Your result'**
  String get arenaRevealYourResult;

  /// No description provided for @arenaRevealToNext.
  ///
  /// In en, this message translates to:
  /// **'To #{rank} ({name})'**
  String arenaRevealToNext(int rank, String name);

  /// No description provided for @arenaRevealLeader.
  ///
  /// In en, this message translates to:
  /// **'Leader ({name})'**
  String arenaRevealLeader(String name);

  /// No description provided for @arenaRevealOpenLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Open leaderboard'**
  String get arenaRevealOpenLeaderboard;

  /// No description provided for @arenaRevealDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get arenaRevealDone;

  /// No description provided for @arenaNotifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell you if someone overtakes you?'**
  String get arenaNotifyTitle;

  /// No description provided for @arenaNotifyPushHint.
  ///
  /// In en, this message translates to:
  /// **'You can change this in your profile'**
  String get arenaNotifyPushHint;

  /// No description provided for @arenaNotifyTelegramHint.
  ///
  /// In en, this message translates to:
  /// **'Notifications arrive in Telegram'**
  String get arenaNotifyTelegramHint;

  /// No description provided for @arenaNotifyPushAction.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get arenaNotifyPushAction;

  /// No description provided for @arenaNotifyTelegramAction.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get arenaNotifyTelegramAction;

  /// No description provided for @arenaOfTotal.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String arenaOfTotal(int total);

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @doneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneAction;

  /// No description provided for @todayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayTitle;

  /// No description provided for @todayWeekRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String todayWeekRange(String from, String to);

  /// No description provided for @todayWeekWorkouts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No workouts this week} =1{1 workout this week} other{{count} workouts this week}}'**
  String todayWeekWorkouts(int count);

  /// No description provided for @todayWeekLegendWorkout.
  ///
  /// In en, this message translates to:
  /// **'workout'**
  String get todayWeekLegendWorkout;

  /// No description provided for @todayWeekLegendSticker.
  ///
  /// In en, this message translates to:
  /// **'sticker'**
  String get todayWeekLegendSticker;

  /// No description provided for @todayWeekLegendTap.
  ///
  /// In en, this message translates to:
  /// **'tap a day for details'**
  String get todayWeekLegendTap;

  /// No description provided for @todayStickerHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a day to add a sticker'**
  String get todayStickerHint;

  /// No description provided for @todayWeekError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the week'**
  String get todayWeekError;

  /// No description provided for @todayWeekPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get todayWeekPrevious;

  /// No description provided for @todayWeekNext.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get todayWeekNext;

  /// No description provided for @todayMyStickerLabel.
  ///
  /// In en, this message translates to:
  /// **'My sticker · today'**
  String get todayMyStickerLabel;

  /// No description provided for @todayNextWorkoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Next workout'**
  String get todayNextWorkoutLabel;

  /// No description provided for @todayNextWorkoutProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String todayNextWorkoutProgress(int done, int total);

  /// No description provided for @todayNextWorkoutDay.
  ///
  /// In en, this message translates to:
  /// **'Week {week} · Day {day}'**
  String todayNextWorkoutDay(int week, int day);

  /// No description provided for @todayNextWorkoutOpen.
  ///
  /// In en, this message translates to:
  /// **'Open workout'**
  String get todayNextWorkoutOpen;

  /// No description provided for @todayNextWorkoutOpenProgram.
  ///
  /// In en, this message translates to:
  /// **'Open program'**
  String get todayNextWorkoutOpenProgram;

  /// No description provided for @todayNextWorkoutNoProgram.
  ///
  /// In en, this message translates to:
  /// **'Your coach hasn\'t assigned a program yet'**
  String get todayNextWorkoutNoProgram;

  /// No description provided for @todayNextWorkoutFinished.
  ///
  /// In en, this message translates to:
  /// **'Program complete — your coach will assign the next one'**
  String get todayNextWorkoutFinished;

  /// No description provided for @todayNextWorkoutNoTrainer.
  ///
  /// In en, this message translates to:
  /// **'No coach yet'**
  String get todayNextWorkoutNoTrainer;

  /// No description provided for @todayNextWorkoutNoTrainerBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your coach\'s code to get a program'**
  String get todayNextWorkoutNoTrainerBody;

  /// No description provided for @todayNextWorkoutEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter coach code'**
  String get todayNextWorkoutEnterCode;

  /// No description provided for @todayNextWorkoutError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the next workout'**
  String get todayNextWorkoutError;

  /// No description provided for @todayHealthBody.
  ///
  /// In en, this message translates to:
  /// **'Steps, active calories and sleep — right here'**
  String get todayHealthBody;

  /// No description provided for @todayArenaTitle.
  ///
  /// In en, this message translates to:
  /// **'Arena · since last time'**
  String get todayArenaTitle;

  /// No description provided for @todayArenaAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get todayArenaAll;

  /// No description provided for @todayArenaRank.
  ///
  /// In en, this message translates to:
  /// **'now #{rank} of {total}'**
  String todayArenaRank(int rank, int total);

  /// No description provided for @todayArenaReactions.
  ///
  /// In en, this message translates to:
  /// **'+{count} 🔥'**
  String todayArenaReactions(int count);

  /// No description provided for @todayLastReplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Latest coach reply'**
  String get todayLastReplyTitle;

  /// No description provided for @todayLastReplyError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load coach replies'**
  String get todayLastReplyError;

  /// No description provided for @todayErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check the internet and try again.'**
  String get todayErrorNetwork;

  /// No description provided for @todayErrorServer.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Try again later.'**
  String get todayErrorServer;

  /// No description provided for @todayErrorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Wait a minute and try again.'**
  String get todayErrorTooManyRequests;

  /// No description provided for @todayErrorSession.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again.'**
  String get todayErrorSession;

  /// No description provided for @todayErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get todayErrorGeneric;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPrevMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonth;

  /// No description provided for @calendarLegendWorkout.
  ///
  /// In en, this message translates to:
  /// **'workout'**
  String get calendarLegendWorkout;

  /// No description provided for @calendarLegendArena.
  ///
  /// In en, this message translates to:
  /// **'Arena'**
  String get calendarLegendArena;

  /// No description provided for @calendarLegendAwaiting.
  ///
  /// In en, this message translates to:
  /// **'awaiting reply'**
  String get calendarLegendAwaiting;

  /// No description provided for @calendarLegendSticker.
  ///
  /// In en, this message translates to:
  /// **'my sticker'**
  String get calendarLegendSticker;

  /// No description provided for @calendarError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the calendar'**
  String get calendarError;

  /// No description provided for @calendarErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This workout is no longer available'**
  String get calendarErrorNotFound;

  /// No description provided for @calendarDayWorkoutsA11y.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no workouts} =1{1 workout} other{{count} workouts}}'**
  String calendarDayWorkoutsA11y(int count);

  /// No description provided for @calendarDayAwaitingA11y.
  ///
  /// In en, this message translates to:
  /// **'awaiting coach reply'**
  String get calendarDayAwaitingA11y;

  /// No description provided for @calendarDayTodayA11y.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get calendarDayTodayA11y;

  /// No description provided for @calendarSheetMySticker.
  ///
  /// In en, this message translates to:
  /// **'My sticker · only you see it'**
  String get calendarSheetMySticker;

  /// No description provided for @calendarSheetWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workout · your coach sees it'**
  String get calendarSheetWorkouts;

  /// No description provided for @calendarSheetNoWorkouts.
  ///
  /// In en, this message translates to:
  /// **'No workouts logged this day'**
  String get calendarSheetNoWorkouts;

  /// No description provided for @calendarCompletionWeekDay.
  ///
  /// In en, this message translates to:
  /// **'Week {week} · Day {day}'**
  String calendarCompletionWeekDay(int week, int day);

  /// No description provided for @calendarCompletionYourReview.
  ///
  /// In en, this message translates to:
  /// **'Your review'**
  String get calendarCompletionYourReview;

  /// No description provided for @calendarCompletionAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the coach\'s reply'**
  String get calendarCompletionAwaiting;

  /// No description provided for @calendarCompletionOpenDay.
  ///
  /// In en, this message translates to:
  /// **'Open day'**
  String get calendarCompletionOpenDay;

  /// No description provided for @calendarCompletionArenaRank.
  ///
  /// In en, this message translates to:
  /// **'🏆 {title} · #{rank} of {total}'**
  String calendarCompletionArenaRank(String title, int rank, int total);

  /// No description provided for @calendarCompletionArenaTitle.
  ///
  /// In en, this message translates to:
  /// **'🏆 {title}'**
  String calendarCompletionArenaTitle(String title);

  /// No description provided for @stickerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a sticker'**
  String get stickerAdd;

  /// No description provided for @stickerA11y.
  ///
  /// In en, this message translates to:
  /// **'sticker: {text}'**
  String stickerA11y(String text);

  /// No description provided for @stickerEditorHint.
  ///
  /// In en, this message translates to:
  /// **'Plans, reminders, your own activity…'**
  String get stickerEditorHint;

  /// No description provided for @stickerEditorDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stickerEditorDone;

  /// No description provided for @stickerEditorRemove.
  ///
  /// In en, this message translates to:
  /// **'Peel off'**
  String get stickerEditorRemove;

  /// No description provided for @stickerEditorRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Peel off the sticker?'**
  String get stickerEditorRemoveTitle;

  /// No description provided for @stickerEditorRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'It will disappear from the week and the calendar.'**
  String get stickerEditorRemoveBody;

  /// No description provided for @stickerEditorCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get stickerEditorCancel;

  /// No description provided for @stickerEditorCounter.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String stickerEditorCounter(int count, int max);

  /// No description provided for @stickerEditorIcons.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get stickerEditorIcons;

  /// No description provided for @stickerEditorColors.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get stickerEditorColors;

  /// No description provided for @stickerColorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get stickerColorYellow;

  /// No description provided for @stickerColorLime.
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get stickerColorLime;

  /// No description provided for @stickerColorSky.
  ///
  /// In en, this message translates to:
  /// **'Sky blue'**
  String get stickerColorSky;

  /// No description provided for @stickerColorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get stickerColorPink;

  /// No description provided for @stickerColorViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get stickerColorViolet;

  /// No description provided for @stickerIconRun.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get stickerIconRun;

  /// No description provided for @stickerIconSwim.
  ///
  /// In en, this message translates to:
  /// **'Swimming'**
  String get stickerIconSwim;

  /// No description provided for @stickerIconFootball.
  ///
  /// In en, this message translates to:
  /// **'Football'**
  String get stickerIconFootball;

  /// No description provided for @stickerIconYoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get stickerIconYoga;

  /// No description provided for @stickerIconBike.
  ///
  /// In en, this message translates to:
  /// **'Cycling'**
  String get stickerIconBike;

  /// No description provided for @stickerIconGym.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get stickerIconGym;

  /// No description provided for @stickerIconHike.
  ///
  /// In en, this message translates to:
  /// **'Hiking'**
  String get stickerIconHike;

  /// No description provided for @stickerIconBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get stickerIconBirthday;

  /// No description provided for @stickerIconWeight.
  ///
  /// In en, this message translates to:
  /// **'Weigh-in'**
  String get stickerIconWeight;

  /// No description provided for @stickerIconSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get stickerIconSleep;

  /// No description provided for @stickerIconTarget.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get stickerIconTarget;

  /// No description provided for @stickerIconSparkles.
  ///
  /// In en, this message translates to:
  /// **'Sparkles'**
  String get stickerIconSparkles;

  /// No description provided for @stickerErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection, sticker not saved'**
  String get stickerErrorOffline;

  /// No description provided for @stickerErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Sticker not saved: text from 1 to 200 characters'**
  String get stickerErrorInvalid;

  /// No description provided for @stickerErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the sticker. Try again.'**
  String get stickerErrorGeneric;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get remindersTitle;

  /// No description provided for @remindersChannelLabel.
  ///
  /// In en, this message translates to:
  /// **'Where notifications arrive'**
  String get remindersChannelLabel;

  /// No description provided for @remindersChannelPush.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get remindersChannelPush;

  /// No description provided for @remindersChannelTelegram.
  ///
  /// In en, this message translates to:
  /// **'In Telegram'**
  String get remindersChannelTelegram;

  /// No description provided for @remindersChannelNone.
  ///
  /// In en, this message translates to:
  /// **'Nowhere — link Telegram'**
  String get remindersChannelNone;

  /// No description provided for @remindersChannelAndroidNone.
  ///
  /// In en, this message translates to:
  /// **'Link Telegram to get notifications'**
  String get remindersChannelAndroidNone;

  /// No description provided for @remindersChannelPushOff.
  ///
  /// In en, this message translates to:
  /// **'Push is off on this iPhone'**
  String get remindersChannelPushOff;

  /// No description provided for @remindersChannelEnablePush.
  ///
  /// In en, this message translates to:
  /// **'Enable push'**
  String get remindersChannelEnablePush;

  /// No description provided for @remindersChannelLinkTelegram.
  ///
  /// In en, this message translates to:
  /// **'Link Telegram'**
  String get remindersChannelLinkTelegram;

  /// No description provided for @remindersCategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'What to notify about'**
  String get remindersCategoriesLabel;

  /// No description provided for @remindersCategoriesNote.
  ///
  /// In en, this message translates to:
  /// **'Applies to both push and Telegram'**
  String get remindersCategoriesNote;

  /// No description provided for @remindersCategoryTrainerReplies.
  ///
  /// In en, this message translates to:
  /// **'Coach replies'**
  String get remindersCategoryTrainerReplies;

  /// No description provided for @remindersCategoryProgramUpdates.
  ///
  /// In en, this message translates to:
  /// **'New or updated program'**
  String get remindersCategoryProgramUpdates;

  /// No description provided for @remindersCategoryLeaderboardNew.
  ///
  /// In en, this message translates to:
  /// **'New Arena workouts'**
  String get remindersCategoryLeaderboardNew;

  /// No description provided for @remindersCategoryLeaderboardOvertaken.
  ///
  /// In en, this message translates to:
  /// **'Someone overtook you'**
  String get remindersCategoryLeaderboardOvertaken;

  /// No description provided for @remindersCategoryLeaderboardReactions.
  ///
  /// In en, this message translates to:
  /// **'🔥 on your results'**
  String get remindersCategoryLeaderboardReactions;

  /// No description provided for @remindersWorkoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Workout reminder'**
  String get remindersWorkoutLabel;

  /// No description provided for @remindersWorkoutSwitch.
  ///
  /// In en, this message translates to:
  /// **'Remind me to train'**
  String get remindersWorkoutSwitch;

  /// No description provided for @remindersWorkoutNote.
  ///
  /// In en, this message translates to:
  /// **'Works on this phone. Programs have no dates, so pick the days you train.'**
  String get remindersWorkoutNote;

  /// No description provided for @remindersWorkoutDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get remindersWorkoutDays;

  /// No description provided for @remindersWorkoutTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get remindersWorkoutTime;

  /// No description provided for @remindersTimeHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get remindersTimeHours;

  /// No description provided for @remindersTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get remindersTimeMinutes;

  /// No description provided for @remindersTimeIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get remindersTimeIncrease;

  /// No description provided for @remindersTimeDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get remindersTimeDecrease;

  /// No description provided for @remindersTimeAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get remindersTimeAm;

  /// No description provided for @remindersTimePm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get remindersTimePm;

  /// No description provided for @remindersPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Mentorix. Turn them on in system settings.'**
  String get remindersPermissionDenied;

  /// No description provided for @remindersChannelName.
  ///
  /// In en, this message translates to:
  /// **'Workout reminders'**
  String get remindersChannelName;

  /// No description provided for @remindersNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to train'**
  String get remindersNotificationTitle;

  /// No description provided for @remindersNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Your next workout is waiting in Mentorix'**
  String get remindersNotificationBody;

  /// No description provided for @healthOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect {source}'**
  String healthOfferTitle(String source);

  /// No description provided for @healthOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Steps, calories and sleep on the home screen, charts in Progress.'**
  String get healthOfferBody;

  /// No description provided for @healthOfferPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Read only. Daily totals are stored on the Mentorix server. A trainer sees them only if you turn on access in your profile.'**
  String get healthOfferPrivacy;

  /// No description provided for @healthMetricSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get healthMetricSteps;

  /// No description provided for @healthMetricEnergy.
  ///
  /// In en, this message translates to:
  /// **'Active calories'**
  String get healthMetricEnergy;

  /// No description provided for @healthMetricHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get healthMetricHeartRate;

  /// No description provided for @healthMetricSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get healthMetricSleep;

  /// No description provided for @healthMetricWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get healthMetricWeight;

  /// No description provided for @healthConnectAction.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get healthConnectAction;

  /// No description provided for @healthLaterAction.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get healthLaterAction;

  /// No description provided for @healthStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get healthStatusConnected;

  /// No description provided for @healthStatusNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get healthStatusNotConnected;

  /// No description provided for @healthSyncedAt.
  ///
  /// In en, this message translates to:
  /// **'Synced: {when}'**
  String healthSyncedAt(String when);

  /// No description provided for @healthSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get healthSyncing;

  /// No description provided for @healthSyncNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get healthSyncNever;

  /// No description provided for @healthSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed. Pull down to try again.'**
  String get healthSyncFailed;

  /// No description provided for @healthReadLabel.
  ///
  /// In en, this message translates to:
  /// **'What we read · 30 days'**
  String get healthReadLabel;

  /// No description provided for @healthHasData.
  ///
  /// In en, this message translates to:
  /// **'has data'**
  String get healthHasData;

  /// No description provided for @healthNoData.
  ///
  /// In en, this message translates to:
  /// **'no data'**
  String get healthNoData;

  /// No description provided for @healthPermissionsHintIos.
  ///
  /// In en, this message translates to:
  /// **'Change permissions in the Health app: profile photo → Apps → Mentorix. Mentorix never writes to Health.'**
  String get healthPermissionsHintIos;

  /// No description provided for @healthPermissionsHintAndroid.
  ///
  /// In en, this message translates to:
  /// **'Change permissions in Health Connect: App permissions → Mentorix. Mentorix never writes to it.'**
  String get healthPermissionsHintAndroid;

  /// No description provided for @healthSharingRow.
  ///
  /// In en, this message translates to:
  /// **'Trainers who see this data'**
  String get healthSharingRow;

  /// No description provided for @healthSharingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String healthSharingCount(int count, int total);

  /// No description provided for @healthGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Step goal'**
  String get healthGoalTitle;

  /// No description provided for @healthDisconnectAction.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Health'**
  String get healthDisconnectAction;

  /// No description provided for @healthDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Health?'**
  String get healthDisconnectTitle;

  /// No description provided for @healthDisconnectBody.
  ///
  /// In en, this message translates to:
  /// **'New data will stop coming in. What is already on the server stays.'**
  String get healthDisconnectBody;

  /// No description provided for @healthDisconnectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get healthDisconnectConfirm;

  /// No description provided for @healthDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Health data from the server'**
  String get healthDeleteAction;

  /// No description provided for @healthDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Health data?'**
  String get healthDeleteTitle;

  /// No description provided for @healthDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'All days are removed from the server, trainers no longer see them, and Health is disconnected. The data on your phone stays.'**
  String get healthDeleteBody;

  /// No description provided for @healthDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get healthDeleteConfirm;

  /// No description provided for @healthDeleted.
  ///
  /// In en, this message translates to:
  /// **'Health data deleted from the server'**
  String get healthDeleted;

  /// No description provided for @healthTodayEnergy.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get healthTodayEnergy;

  /// No description provided for @healthKcal.
  ///
  /// In en, this message translates to:
  /// **'{value} kcal'**
  String healthKcal(String value);

  /// No description provided for @healthSleepValue.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String healthSleepValue(int hours, int minutes);

  /// No description provided for @healthBpm.
  ///
  /// In en, this message translates to:
  /// **'{value} bpm'**
  String healthBpm(int value);

  /// No description provided for @healthKg.
  ///
  /// In en, this message translates to:
  /// **'{value} kg'**
  String healthKg(String value);

  /// No description provided for @healthWeightChange.
  ///
  /// In en, this message translates to:
  /// **'{value} kg over the period'**
  String healthWeightChange(String value);

  /// No description provided for @healthSegmentWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get healthSegmentWorkouts;

  /// No description provided for @healthSegmentHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get healthSegmentHealth;

  /// No description provided for @healthPeriodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get healthPeriodWeek;

  /// No description provided for @healthPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get healthPeriodMonth;

  /// No description provided for @healthGoalShort.
  ///
  /// In en, this message translates to:
  /// **'goal {value}'**
  String healthGoalShort(String value);

  /// No description provided for @healthAveragePerDay.
  ///
  /// In en, this message translates to:
  /// **'daily average'**
  String get healthAveragePerDay;

  /// No description provided for @healthRestingHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate'**
  String get healthRestingHeartRate;

  /// No description provided for @healthLastWeight.
  ///
  /// In en, this message translates to:
  /// **'latest weigh-in'**
  String get healthLastWeight;

  /// No description provided for @healthEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get healthEmptyTitle;

  /// No description provided for @healthEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Check that Mentorix is allowed to read, then pull down to refresh.'**
  String get healthEmptyBody;

  /// No description provided for @healthVisibleTo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Trainer {names} sees this data} other{Trainers {names} see this data}}'**
  String healthVisibleTo(int count, String names);

  /// No description provided for @healthVisibleToNobody.
  ///
  /// In en, this message translates to:
  /// **'Trainers do not see this data'**
  String get healthVisibleToNobody;

  /// No description provided for @healthVisibleChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get healthVisibleChange;

  /// No description provided for @healthErrorNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Install or update Health Connect and try again.'**
  String get healthErrorNotInstalled;

  /// No description provided for @healthErrorNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Health Connect does not work on this device.'**
  String get healthErrorNotSupported;

  /// No description provided for @healthErrorDenied.
  ///
  /// In en, this message translates to:
  /// **'Access was not granted. Allow reading in Health Connect: App permissions → Mentorix.'**
  String get healthErrorDenied;

  /// No description provided for @healthErrorRead.
  ///
  /// In en, this message translates to:
  /// **'Health is not responding. Try again.'**
  String get healthErrorRead;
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
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
