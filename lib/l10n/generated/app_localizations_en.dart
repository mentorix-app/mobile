// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Mentorix';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsOpenAction => 'Settings';

  @override
  String get navWorkouts => 'Workouts';

  @override
  String get navProgress => 'Progress';

  @override
  String get navProfile => 'Profile';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsSectionLanguage => 'Language';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutPrivacy => 'Privacy Policy';

  @override
  String get settingsAboutTerms => 'Terms of Use';

  @override
  String get settingsLinkOpenFailed => 'Couldn\'t open the link';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get themeOptionSystem => 'System';

  @override
  String get themeOptionLight => 'Light';

  @override
  String get themeOptionDark => 'Dark';

  @override
  String get retryAction => 'Try again';

  @override
  String get continueAction => 'Continue';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Sign in to continue';

  @override
  String get signInWithGoogle => 'Continue with Google';

  @override
  String get signInWithApple => 'Continue with Apple';

  @override
  String get loginTelegramHint =>
      'Already training via Telegram? Sign in with Google or Apple, then link Telegram on the next step.';

  @override
  String get telegramOfferTitle => 'Do you already train via Telegram?';

  @override
  String get telegramOfferBody =>
      'Link it to continue with your existing account and data.';

  @override
  String get telegramLinkAction => 'Link Telegram';

  @override
  String get telegramSkipAction => 'No, skip';

  @override
  String get telegramCodeTitle => 'Enter the code';

  @override
  String get telegramCodeHint => '8-character code from the bot';

  @override
  String get telegramStep1 => 'Open the bot and tap Start.';

  @override
  String get telegramStep2 =>
      'The bot will send you a code valid for 10 minutes.';

  @override
  String get telegramStep3 => 'Come back here and enter the code.';

  @override
  String get telegramOpenBotAction => 'Open bot';

  @override
  String get telegramCodeSpentHint =>
      'The code was already used or has expired. Get a new one in the bot.';

  @override
  String get inviteTitle => 'Trainer invitation';

  @override
  String get inviteBody =>
      'Paste the invitation link or code you received from your trainer.';

  @override
  String get inviteHint => 'Link or code';

  @override
  String get inviteAcceptAction => 'Accept invitation';

  @override
  String get inviteSkipAction => 'Later';

  @override
  String inviteAccepted(String trainer) {
    return 'You are linked to $trainer';
  }

  @override
  String get inviteAcceptedNoName => 'Invitation accepted';

  @override
  String get trainersTitle => 'My trainers';

  @override
  String get trainerDefaultName => 'Trainer';

  @override
  String get trainersEmptyTitle => 'No trainer yet';

  @override
  String get trainersEmptyBody =>
      'Enter your trainer\'s invitation link or code to see your program.';

  @override
  String get trainersEmptyAction => 'Enter invitation';

  @override
  String get logoutAction => 'Sign out';

  @override
  String get logoutDialogTitle => 'Sign out?';

  @override
  String get logoutDialogBody =>
      'Your programs and results are kept. Sign in the same way to come back.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileOpenAction => 'Profile';

  @override
  String get profileNameLabel => 'Name';

  @override
  String get nameTitle => 'What\'s your name?';

  @override
  String get nameHint => 'Your name';

  @override
  String get nameSaveAction => 'Save';

  @override
  String get profileNameEditAction => 'Change name';

  @override
  String get profileEmailLabel => 'Email';

  @override
  String get profileLanguageLabel => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get profileValueEmpty => 'Not set';

  @override
  String get deleteAccountAction => 'Delete account';

  @override
  String get deleteAccountDialogTitle => 'Delete account?';

  @override
  String get deleteAccountDialogBody =>
      'Everything will be deleted: your link with the trainer, programs, workout marks and trainer comments, and the Telegram link. The account and its data cannot be restored.';

  @override
  String get deleteAccountConfirmAction => 'Delete permanently';

  @override
  String get errorNetwork =>
      'No connection or the server is waking up. Check your connection and try again.';

  @override
  String get errorServerUnavailable =>
      'The service is temporarily unavailable. Try again later.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Wait a bit and try again.';

  @override
  String get errorSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorSocialRejected => 'Sign-in failed. Try again.';

  @override
  String get errorSocialUnavailable =>
      'This sign-in method is not available right now.';

  @override
  String get errorGoogleNotConfigured =>
      'Google sign-in is not configured: run with --dart-define-from-file=config/stage.json';

  @override
  String get errorAppleNotConfigured =>
      'Apple sign-in is not configured: run with --dart-define-from-file=config/stage.json';

  @override
  String get errorAppleStateMismatch =>
      'Could not verify Apple\'s response. Try signing in again.';

  @override
  String get errorAppleConfirmationRetry =>
      'Could not confirm your Apple sign-in. Try again: the Apple window will open once more.';

  @override
  String get errorAppleAccountMismatch =>
      'You signed in with a different Apple ID than the one this account was created with. Choose the same Apple ID.';

  @override
  String get errorAccountDeletionUnavailable =>
      'This account cannot be deleted from the app. Please contact support.';

  @override
  String get errorAccountDeletionFailed =>
      'Could not delete the account. Try again later.';

  @override
  String get errorInvalidRequest =>
      'The request could not be processed. Check the entered data.';

  @override
  String get errorTelegramCodeInvalid =>
      'The code is incorrect, expired or already used.';

  @override
  String get errorAccountNotFound => 'The account no longer exists.';

  @override
  String get errorTelegramConflict =>
      'This Telegram is already linked to another account, and the two cannot be merged.';

  @override
  String get errorTelegramAlreadyLinked =>
      'Another Telegram is already linked to your account.';

  @override
  String get errorInviteNotFound =>
      'Invitation not found. Check the link or code.';

  @override
  String get errorInviteExpired =>
      'This invitation has expired. Ask your trainer for a new one.';

  @override
  String get errorInviteConsumed =>
      'This invitation was already used by someone else.';

  @override
  String get errorInviteClientLimit =>
      'Your trainer has no free spots at the moment.';

  @override
  String get errorInviteNotAllowed =>
      'This invitation cannot be accepted with your account.';

  @override
  String get errorAdminAccount =>
      'Administrator accounts cannot accept invitations.';

  @override
  String get errorWorkoutNotLinked =>
      'You are no longer linked to this trainer.';

  @override
  String get errorWorkoutBlocked =>
      'Your trainer has restricted your access to the program.';

  @override
  String get errorWorkoutDayNotFound => 'This day is no longer in the program.';

  @override
  String get errorWorkoutAlreadyCompleted =>
      'This day is already marked as done.';

  @override
  String get errorWorkoutProgramChanged =>
      'Your trainer has updated the program. Check the day and send your result again.';

  @override
  String get errorWorkoutInvalidResult =>
      'The result was not accepted. It must not be empty or longer than 1000 characters.';

  @override
  String get errorUnknown => 'Something went wrong. Try again.';

  @override
  String get errorOpenTelegram => 'Could not open Telegram.';

  @override
  String get trainerWebOnlyTitle =>
      'Trainer tools are in the web dashboard for now';

  @override
  String get trainerOpenDashboardAction => 'Open dashboard';

  @override
  String get adminWebOnlyTitle =>
      'Administration is only available in the web dashboard';

  @override
  String get errorOpenDashboard => 'Could not open the browser.';

  @override
  String get programTitle => 'Program';

  @override
  String get programNotAssignedTitle => 'No program assigned';

  @override
  String get programNotAssignedBody =>
      'Your trainer hasn\'t assigned a program yet. Pull down to refresh.';

  @override
  String weekLabel(int number) {
    return 'Week $number';
  }

  @override
  String dayLabel(int number) {
    return 'Day $number';
  }

  @override
  String get dayRest => 'Rest day';

  @override
  String get dayCompleted => 'Completed';

  @override
  String programProgress(int done, int total) {
    return 'Completed $done of $total';
  }

  @override
  String get programFinished =>
      'Program completed. Your trainer will assign the next one.';

  @override
  String programDayExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String get blockTypeSingle => 'Single';

  @override
  String get blockTypeEmom => 'EMOM';

  @override
  String get blockTypeAmrap => 'AMRAP';

  @override
  String get blockTypeForTime => 'For Time';

  @override
  String get blockTypeIntervals => 'Intervals';

  @override
  String get blockTypeChipper => 'Chipper';

  @override
  String get blockTypeSuperset => 'Superset';

  @override
  String get blockTypeSkillWork => 'Skill Work';

  @override
  String get blockTypeStrength => 'Strength';

  @override
  String get blockTypeConditioning => 'Conditioning';

  @override
  String get blockTypeGymnastics => 'Gymnastics';

  @override
  String get blockTypeWeightlifting => 'Weightlifting';

  @override
  String get blockTypeUnknown => 'Block';

  @override
  String workoutDayTitle(int week, int day) {
    return 'Week $week, day $day';
  }

  @override
  String get dayRestBody => 'There is no workout on this day.';

  @override
  String get exerciseDefaultName => 'Exercise';

  @override
  String exerciseSetsLabel(String value) {
    return 'Sets: $value';
  }

  @override
  String exerciseRepsLabel(String value) {
    return 'Reps: $value';
  }

  @override
  String exerciseRoundsLabel(String value) {
    return 'Rounds / minutes: $value';
  }

  @override
  String exerciseSetsRepsSemantics(String sets, String reps) {
    return 'Sets $sets, reps $reps';
  }

  @override
  String blockRoundsParam(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String blockTimeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String blockTimeMinSec(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String blockTimeSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String blockTimeCapParam(String time) {
    return 'time cap $time';
  }

  @override
  String blockWorkParam(String time) {
    return 'work $time';
  }

  @override
  String blockRestParam(String time) {
    return 'rest $time';
  }

  @override
  String get showMoreAction => 'Show more';

  @override
  String get showLessAction => 'Show less';

  @override
  String programContinueAction(int week, int day) {
    return 'Continue: week $week, day $day';
  }

  @override
  String get profileTelegramLabel => 'Telegram';

  @override
  String get profileTelegramLinked => 'Linked';

  @override
  String get profileTelegramNotLinked => 'Not linked';

  @override
  String get profileTelegramLinkAction => 'Link';

  @override
  String get dayCompleteAction => 'Mark as done';

  @override
  String get completeTitle => 'Workout result';

  @override
  String get completeHint =>
      'How did it go? Write what you did, with what weights and how you felt.';

  @override
  String get completeFieldHint =>
      'For example: 5×5 at 80 kg, the last set was hard';

  @override
  String completeCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get completeNextAction => 'Next';

  @override
  String get completeConfirmTitle => 'Mark as done?';

  @override
  String get completeConfirmBody =>
      'You will not be able to undo this or change the result. Your trainer will see:';

  @override
  String get completeConfirmAction => 'Mark as done';

  @override
  String get completeBackAction => 'Back';

  @override
  String get completeSavedMessage => 'Workout marked as done';

  @override
  String get completeSavedRefreshFailed =>
      'Marked as done, but the program could not be refreshed. Pull down to refresh.';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsOpenAction => 'Workout results';

  @override
  String get statsCurrentProgram => 'Current program';

  @override
  String get statsActivity => 'Activity';

  @override
  String get statsResults => 'Workout results';

  @override
  String get statsTrainerReply => 'Trainer reply';

  @override
  String get statsTotal => 'Total';

  @override
  String get statsLast7Days => 'Last 7 days';

  @override
  String get statsLast30Days => 'Last 30 days';

  @override
  String get statsWeekStreak => 'Week streak';

  @override
  String get statsEmptyResults => 'You haven\'t marked any workouts yet';

  @override
  String statsWeekProgress(int week, int done, int total) {
    return 'Week $week: $done of $total';
  }

  @override
  String get navToday => 'Today';

  @override
  String get navArena => 'Arena';

  @override
  String get shellComingSoon => 'Coming soon';

  @override
  String get shellUpdateTitle => 'Update the app';

  @override
  String get shellUpdateBody =>
      'This version of Mentorix is no longer supported. Update the app to keep training — your data is safe.';

  @override
  String get shellUpdateOpenAppStore => 'Open App Store';

  @override
  String get shellUpdateOpenGooglePlay => 'Open Google Play';

  @override
  String get trainersNoProgram => 'Your trainer hasn\'t assigned a program yet';

  @override
  String get trainersProgressLabel => 'Progress';

  @override
  String trainersProgressValue(int done, int total) {
    return '$done of $total';
  }

  @override
  String get trainersNextLabel => 'Next';

  @override
  String trainersNextDay(int week, int day) {
    return 'Week $week · Day $day';
  }

  @override
  String get trainersArenaChip => '🏆 Arena';

  @override
  String trainersLastWorkout(String when) {
    return 'Last workout: $when';
  }

  @override
  String get trainersLastWorkoutToday => 'today';

  @override
  String get trainersLastWorkoutYesterday => 'yesterday';

  @override
  String trainersLastWorkoutDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '$count day ago',
    );
    return '$_temp0';
  }

  @override
  String get trainersAddByCode => 'Add a trainer by code';

  @override
  String get profileAvatarVisibility =>
      'Trainers and athletes in your programs see your name and photo';

  @override
  String get profileAvatarEdit => 'Edit profile photo';

  @override
  String get profileAvatarGallery => 'Choose from gallery';

  @override
  String get profileAvatarCamera => 'Take a photo';

  @override
  String get profileAvatarRemove => 'Remove photo';

  @override
  String get profileAvatarCrop => 'Crop photo';

  @override
  String get errorAvatarTooLarge =>
      'The photo is too large. Choose a smaller image.';

  @override
  String get errorAvatarUnsupported =>
      'Unsupported photo format. Choose a JPEG or PNG image.';

  @override
  String get errorAvatarInvalid =>
      'Could not process the photo. Choose another image.';

  @override
  String get errorAvatarSelection =>
      'Could not open the camera or gallery. Check app permissions.';

  @override
  String get healthSharingTitle => 'Health access';

  @override
  String get healthSharingHint =>
      'Off by default. A trainer sees your daily steps, calories, heart rate, sleep and weight only if you turn access on. Turn it off and they stop seeing it right away.';

  @override
  String get errorSharingBlocked =>
      'Your trainer has blocked access. Health sharing cannot be changed.';

  @override
  String get profileHealthSharing => 'Trainer access to Health';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileHealthApple => 'Apple Health';

  @override
  String get profileHealthConnect => 'Health Connect';

  @override
  String get timerTitle => 'Timer';

  @override
  String get timerModeForTime => 'For Time';

  @override
  String get timerModeAmrap => 'AMRAP';

  @override
  String get timerModeEmom => 'EMOM';

  @override
  String get timerModeIntervals => 'Intervals';

  @override
  String get timerModeStopwatch => 'Stopwatch';

  @override
  String get timerModeRest => 'Rest timer';

  @override
  String timerCapParam(String time) {
    return 'cap $time';
  }

  @override
  String timerRoundsParam(int count) {
    return '$count rounds';
  }

  @override
  String timerIntervalsParam(String work, String rest) {
    return '$work work / $rest rest';
  }

  @override
  String get timerPhaseGetReady => 'GET READY';

  @override
  String get timerPhaseElapsed => 'ELAPSED';

  @override
  String get timerPhaseRemaining => 'REMAINING';

  @override
  String get timerPhaseWork => 'WORK';

  @override
  String get timerPhaseRest => 'REST';

  @override
  String get timerPhaseDone => 'DONE';

  @override
  String get timerPhaseCapped => 'TIME CAP';

  @override
  String timerUntilCap(String time) {
    return '$time to cap';
  }

  @override
  String timerRoundOf(int round, int total) {
    return 'Round $round of $total';
  }

  @override
  String timerRoundOpen(int round) {
    return 'Round $round';
  }

  @override
  String get timerRoundChip => 'Round';

  @override
  String get timerRoundsChip => 'Rounds';

  @override
  String get timerTapNextRound => 'tap — next round';

  @override
  String get timerTapAddRound => 'tap — +1 round';

  @override
  String get timerRoundCounterHint => 'Tap for the next round, hold to undo';

  @override
  String get timerCountdownLabel => 'Countdown before start';

  @override
  String timerSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get timerRestLabel => 'Rest length';

  @override
  String get timerRestCustom => 'Custom';

  @override
  String get timerRestLess => 'Shorter rest';

  @override
  String get timerRestMore => 'Longer rest';

  @override
  String get timerStart => 'Start';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerResume => 'Resume';

  @override
  String get timerFinish => 'Finish';

  @override
  String get timerFinishHint => 'Record time';

  @override
  String get timerKeepAwakeNote =>
      'Screen stays on · sound and vibration on intervals';

  @override
  String get timerSoundOn => 'Sound on';

  @override
  String get timerSoundOff => 'Sound off';

  @override
  String get timerClose => 'Close';

  @override
  String get timerInstructionTitle => 'COACH\'S INSTRUCTION';

  @override
  String get timerExitTitle => 'Stop the timer?';

  @override
  String get timerExitBody => 'The time will not be saved.';

  @override
  String get timerExitConfirm => 'Stop';

  @override
  String get timerExitCancel => 'Keep going';

  @override
  String get timerResultTitle => 'Result';

  @override
  String get timerResultCapped => 'CAP — time cap reached';

  @override
  String timerResultRounds(int count) {
    return 'Rounds: $count';
  }

  @override
  String get timerResultSave => 'Add to result';

  @override
  String get timerResultDone => 'Done';

  @override
  String get timerAgain => 'Again';

  @override
  String get timerNotifStart => 'Go!';

  @override
  String timerNotifWork(int round) {
    return 'Work — round $round';
  }

  @override
  String timerNotifMinute(int round) {
    return 'Minute $round';
  }

  @override
  String get timerNotifRest => 'Rest';

  @override
  String get timerNotifEnd => 'Time\'s up';

  @override
  String get programBlockTypeNote => 'Coach\'s note';

  @override
  String programMapWeekShort(int number) {
    return 'W$number';
  }

  @override
  String programMapDayShort(int number) {
    return 'D$number';
  }

  @override
  String get programMapNext => 'next';

  @override
  String programMapMoreWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more weeks',
      one: '$count more week',
    );
    return '$_temp0';
  }

  @override
  String get programMapShowLess => 'Show less';

  @override
  String get programMapLegendDone => 'done, date';

  @override
  String get programMapLegendRest => 'rest';

  @override
  String get programMapLegendNext => 'next';

  @override
  String get programMapLegendArena => 'Arena';

  @override
  String get programMapLegendNote => 'note';

  @override
  String programMapCellLabel(int week, int day) {
    return 'Week $week, day $day';
  }

  @override
  String programMapCellDone(String date) {
    return 'done $date';
  }

  @override
  String get programMapCellDoneNoDate => 'done';

  @override
  String get programMapCellRest => 'rest';

  @override
  String get programMapCellNext => 'next workout';

  @override
  String get programMapCellArena => 'Arena workout';

  @override
  String get programMapCellNote => 'coach\'s note';

  @override
  String programMapSelectWeek(int number) {
    return 'Show week $number';
  }

  @override
  String programDayRowDone(String date) {
    return 'Done $date';
  }

  @override
  String get programDayRowDoneNoDate => 'Done';

  @override
  String get programDayRowNext => 'Next';

  @override
  String programDayBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blocks',
      one: '$count block',
    );
    return '$_temp0';
  }

  @override
  String programDayRestTitle(int number) {
    return 'Day $number · rest';
  }

  @override
  String get programDayRestNote => '📝 coach\'s note';

  @override
  String get dayRestBannerBody =>
      'No need to mark it, it doesn\'t count towards progress';

  @override
  String get dayNextWorkoutTitle => 'Next workout';

  @override
  String get dayNextWorkoutOpen => 'Open';

  @override
  String dayTrainerNoteCaption(String name) {
    return '$name · coach\'s note';
  }

  @override
  String get dayArenaChip => '🏆 Arena';

  @override
  String get dayTimerAction => 'Timer';

  @override
  String get dayArenaSubmitAction => 'Add result';

  @override
  String get dayArenaEditAction => 'Edit';

  @override
  String dayArenaMyPlace(int rank, int total) {
    return 'Your place: #$rank of $total';
  }

  @override
  String navTabHasNews(String tab) {
    return '$tab, new';
  }

  @override
  String dayArenaSubmittedCount(int submitted, int total) {
    return '$submitted of $total done';
  }

  @override
  String dayCompletedAt(String date) {
    return 'Done · $date';
  }

  @override
  String get dayAwaitingTrainer =>
      'Your coach hasn\'t replied yet — you\'ll get a notification';

  @override
  String get exerciseTechnique => 'Technique';

  @override
  String get exerciseTrainerInstruction => 'Coach\'s instructions';

  @override
  String get exerciseOpenYoutube => 'Open in YouTube';

  @override
  String get exerciseOpenVideo => 'Open video';

  @override
  String get exerciseVideoOpenFailed => 'Couldn\'t open the video';

  @override
  String exerciseWatchVideo(String name) {
    return 'Watch the video: $name';
  }

  @override
  String exerciseOpenDetails(String name) {
    return 'Exercise details: $name';
  }

  @override
  String get arenaTitle => 'Arena';

  @override
  String get arenaSubtitle => 'Results of workouts from your programs';

  @override
  String get arenaFilterAll => 'All';

  @override
  String get arenaNoTrainerTitle => 'No trainer yet';

  @override
  String get arenaNoTrainerBody =>
      'Arena appears when a trainer assigns you a program.';

  @override
  String get arenaNoBoardsTitle => 'No Arena workouts in your programs yet';

  @override
  String get arenaNoBoardsBody =>
      'When the trainer turns Arena on for a workout, its leaderboard shows up here.';

  @override
  String arenaWeekDayShort(int week, int day) {
    return 'W$week D$day';
  }

  @override
  String get arenaScoreTypeTime => 'time';

  @override
  String get arenaScoreTypeRoundsReps => 'rounds';

  @override
  String get arenaScoreTypeReps => 'reps';

  @override
  String get arenaScoreTypeLoadKg => 'kg';

  @override
  String get arenaScoreTypeDistanceM => 'meters';

  @override
  String get arenaScoreTypeCalories => 'kcal';

  @override
  String arenaRankOf(int rank, int total) {
    return '#$rank of $total';
  }

  @override
  String arenaSubmittedOf(int submitted, int total) {
    return '$submitted of $total';
  }

  @override
  String arenaDeltaDown(int count) {
    return '↓$count overtaken';
  }

  @override
  String arenaDeltaUp(int count) {
    return '↑$count';
  }

  @override
  String arenaReactionsNew(int count) {
    return '+$count 🔥';
  }

  @override
  String get arenaLockedHint => 'Unlocks after your result';

  @override
  String arenaOpenDay(int week, int day) {
    return 'Open Week $week · Day $day';
  }

  @override
  String get arenaHiddenStatus => 'Removed by the trainer';

  @override
  String arenaLockedDone(int submitted, int total) {
    return '$submitted of $total already done';
  }

  @override
  String get arenaLockedBody =>
      'The leaderboard opens once you log your result in the workout';

  @override
  String get arenaEmptyTitle => 'Nobody has done it yet';

  @override
  String arenaEmptyBody(int week, int day) {
    return 'The workout is in Week $week · Day $day. The first result sets the bar for everyone else';
  }

  @override
  String arenaEmptyParticipants(int count, int submitted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$_temp0 · $submitted done so far';
  }

  @override
  String get arenaHiddenTitle => 'Your result was removed by the trainer';

  @override
  String arenaHiddenReason(String reason) {
    return 'Reason: “$reason”.';
  }

  @override
  String get arenaHiddenBody =>
      'You can fix your result in the workout — the trainer will see the edit and decide whether to restore it.';

  @override
  String get arenaHiddenFootnote =>
      'Your result is not in the leaderboard, but the leaderboard is open to you';

  @override
  String arenaNotSubmitted(int count) {
    return 'Not done yet: $count';
  }

  @override
  String get arenaRowHint => 'Tap someone else\'s row — 🔥 or report';

  @override
  String get arenaYou => 'You';

  @override
  String get arenaNotFoundTitle => 'The trainer turned this workout off';

  @override
  String get arenaOpenWorkout => 'Open workout';

  @override
  String get arenaMoreActions => 'More';

  @override
  String get arenaReactAction => 'Give 🔥';

  @override
  String get arenaUnreactAction => 'Take back 🔥';

  @override
  String get arenaReportAction => 'Report';

  @override
  String get arenaReportTitle => 'What\'s wrong?';

  @override
  String get arenaReportReasonName => 'Inappropriate name';

  @override
  String get arenaReportReasonAvatar => 'Inappropriate photo';

  @override
  String get arenaReportReasonFake => 'Fake result';

  @override
  String get arenaReportReasonOther => 'Something else';

  @override
  String get arenaReportSent => 'Report sent. The trainer will look into it';

  @override
  String arenaScoreCapped(String reps) {
    return 'CAP $reps';
  }

  @override
  String arenaUnitKg(String value) {
    return '$value kg';
  }

  @override
  String arenaUnitMeters(String value) {
    return '$value m';
  }

  @override
  String arenaUnitKcal(String value) {
    return '$value kcal';
  }

  @override
  String get arenaResultTitle => 'Your result';

  @override
  String arenaCapLabel(String time) {
    return 'cap $time';
  }

  @override
  String get arenaTimeFinished => 'Finished';

  @override
  String get arenaTimeCapped => 'Hit the cap';

  @override
  String arenaCappedQuestion(String time) {
    return 'How many reps did you get in $time?';
  }

  @override
  String get arenaCappedHint =>
      'Such results rank below everyone who finished, and among themselves by reps';

  @override
  String get arenaFromTimer => '⏱ from the timer';

  @override
  String get arenaMinutesLabel => 'min';

  @override
  String get arenaSecondsLabel => 'sec';

  @override
  String get arenaRoundsLabel => 'Full rounds';

  @override
  String get arenaRoundRepsLabel => 'Reps in the partial round';

  @override
  String arenaTotal(String value) {
    return 'Total: $value';
  }

  @override
  String get arenaRepsLabel => 'Reps';

  @override
  String get arenaLoadLabel => 'Weight, kg';

  @override
  String get arenaDistanceLabel => 'Distance, m';

  @override
  String get arenaCaloriesLabel => 'Calories, kcal';

  @override
  String get arenaDecrease => 'Decrease';

  @override
  String get arenaIncrease => 'Increase';

  @override
  String get arenaNoteHint => 'Note: only you and the trainer see it';

  @override
  String get arenaVisibilityHint =>
      'Program athletes and the trainer will see the result';

  @override
  String get arenaSubmitAction => 'Submit result';

  @override
  String get arenaDeleteAction => 'Delete result';

  @override
  String get arenaDeleteConfirmTitle => 'Delete your result?';

  @override
  String get arenaDeleteConfirmBody => 'The leaderboard will lock again.';

  @override
  String get arenaDeleted => 'Result deleted';

  @override
  String get arenaErrorMissing => 'Enter a result';

  @override
  String get arenaErrorTimeRange => 'Enter a time from 0:01 to 24:00:00';

  @override
  String arenaErrorTimeOverCap(String time) {
    return 'Time can\'t be over the cap $time';
  }

  @override
  String get arenaErrorCapNotAllowed => 'This workout has no time cap';

  @override
  String get arenaErrorCappedReps => 'Enter reps from 0 to 100,000';

  @override
  String get arenaErrorRounds => 'Rounds: from 0 to 1,000';

  @override
  String get arenaErrorRoundReps => 'Reps: from 0 to 9,999';

  @override
  String get arenaErrorReps => 'Enter reps from 1 to 100,000';

  @override
  String get arenaErrorLoad => 'Enter a weight from 0.25 to 1,000 kg';

  @override
  String get arenaErrorLoadStep => 'Weight goes in 0.25 kg steps';

  @override
  String get arenaErrorDistance => 'Enter a distance from 1 to 1,000,000 m';

  @override
  String get arenaErrorCalories => 'Enter calories from 1 to 100,000';

  @override
  String get arenaErrorNoteTooLong => 'The note is too long';

  @override
  String get arenaErrorNotFound => 'The trainer turned this workout off';

  @override
  String get arenaErrorInvalidScore =>
      'The result was not accepted. Check the value';

  @override
  String get arenaErrorProgramChanged =>
      'The program was updated. Your value is kept — check the day and submit again';

  @override
  String get arenaErrorLocked => 'Log your own result first';

  @override
  String get arenaErrorOwnResult => 'You can\'t give 🔥 to yourself';

  @override
  String arenaRevealPlace(String title) {
    return '$title · your place';
  }

  @override
  String get arenaRevealGold => 'Gold!';

  @override
  String get arenaRevealSilver => 'Silver!';

  @override
  String get arenaRevealBronze => 'Bronze!';

  @override
  String arenaRevealBetterThan(int percent) {
    return 'Better than $percent% of the program\'s athletes';
  }

  @override
  String get arenaRevealYourResult => 'Your result';

  @override
  String arenaRevealToNext(int rank, String name) {
    return 'To #$rank ($name)';
  }

  @override
  String arenaRevealLeader(String name) {
    return 'Leader ($name)';
  }

  @override
  String get arenaRevealOpenLeaderboard => 'Open leaderboard';

  @override
  String get arenaRevealDone => 'Done';

  @override
  String get arenaNotifyTitle => 'Tell you if someone overtakes you?';

  @override
  String get arenaNotifyPushHint => 'You can change this in your profile';

  @override
  String get arenaNotifyTelegramHint => 'Notifications arrive in Telegram';

  @override
  String get arenaNotifyPushAction => 'Turn on';

  @override
  String get arenaNotifyTelegramAction => 'Link';

  @override
  String arenaOfTotal(int total) {
    return 'of $total';
  }

  @override
  String get saveAction => 'Save';

  @override
  String get doneAction => 'Done';

  @override
  String get todayTitle => 'Today';

  @override
  String todayWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String todayWeekWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts this week',
      one: '1 workout this week',
      zero: 'No workouts this week',
    );
    return '$_temp0';
  }

  @override
  String get todayWeekLegendWorkout => 'workout';

  @override
  String get todayWeekLegendSticker => 'sticker';

  @override
  String get todayWeekLegendTap => 'tap a day for details';

  @override
  String get todayStickerHint => 'Tap a day to add a sticker';

  @override
  String get todayWeekError => 'Couldn\'t load the week';

  @override
  String get todayWeekPrevious => 'Previous week';

  @override
  String get todayWeekNext => 'Next week';

  @override
  String get todayMyStickerLabel => 'My sticker · today';

  @override
  String get todayNextWorkoutLabel => 'Next workout';

  @override
  String todayNextWorkoutProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String todayNextWorkoutDay(int week, int day) {
    return 'Week $week · Day $day';
  }

  @override
  String get todayNextWorkoutOpen => 'Open workout';

  @override
  String get todayNextWorkoutOpenProgram => 'Open program';

  @override
  String get todayNextWorkoutNoProgram =>
      'Your coach hasn\'t assigned a program yet';

  @override
  String get todayNextWorkoutFinished =>
      'Program complete — your coach will assign the next one';

  @override
  String get todayNextWorkoutNoTrainer => 'No coach yet';

  @override
  String get todayNextWorkoutNoTrainerBody =>
      'Enter your coach\'s code to get a program';

  @override
  String get todayNextWorkoutEnterCode => 'Enter coach code';

  @override
  String get todayNextWorkoutError => 'Couldn\'t load the next workout';

  @override
  String get todayHealthBody => 'Steps, active calories and sleep — right here';

  @override
  String get todayArenaTitle => 'Arena · since last time';

  @override
  String get todayArenaAll => 'All';

  @override
  String todayArenaRank(int rank, int total) {
    return 'now #$rank of $total';
  }

  @override
  String todayArenaReactions(int count) {
    return '+$count 🔥';
  }

  @override
  String get todayLastReplyTitle => 'Latest coach reply';

  @override
  String get todayLastReplyError => 'Couldn\'t load coach replies';

  @override
  String get todayErrorNetwork =>
      'No connection. Check the internet and try again.';

  @override
  String get todayErrorServer =>
      'The service is temporarily unavailable. Try again later.';

  @override
  String get todayErrorTooManyRequests =>
      'Too many requests. Wait a minute and try again.';

  @override
  String get todayErrorSession => 'Your session has expired. Sign in again.';

  @override
  String get todayErrorGeneric => 'Something went wrong. Try again.';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarPrevMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String get calendarLegendWorkout => 'workout';

  @override
  String get calendarLegendArena => 'Arena';

  @override
  String get calendarLegendAwaiting => 'awaiting reply';

  @override
  String get calendarLegendSticker => 'my sticker';

  @override
  String get calendarError => 'Couldn\'t load the calendar';

  @override
  String get calendarErrorNotFound => 'This workout is no longer available';

  @override
  String calendarDayWorkoutsA11y(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
      zero: 'no workouts',
    );
    return '$_temp0';
  }

  @override
  String get calendarDayAwaitingA11y => 'awaiting coach reply';

  @override
  String get calendarDayTodayA11y => 'today';

  @override
  String get calendarSheetMySticker => 'My sticker · only you see it';

  @override
  String get calendarSheetWorkouts => 'Workout · your coach sees it';

  @override
  String get calendarSheetNoWorkouts => 'No workouts logged this day';

  @override
  String calendarCompletionWeekDay(int week, int day) {
    return 'Week $week · Day $day';
  }

  @override
  String get calendarCompletionYourReview => 'Your review';

  @override
  String get calendarCompletionAwaiting => 'Waiting for the coach\'s reply';

  @override
  String get calendarCompletionOpenDay => 'Open day';

  @override
  String calendarCompletionArenaRank(String title, int rank, int total) {
    return '🏆 $title · #$rank of $total';
  }

  @override
  String calendarCompletionArenaTitle(String title) {
    return '🏆 $title';
  }

  @override
  String get stickerAdd => 'Add a sticker';

  @override
  String stickerA11y(String text) {
    return 'sticker: $text';
  }

  @override
  String get stickerEditorHint => 'Plans, reminders, your own activity…';

  @override
  String get stickerEditorDone => 'Done';

  @override
  String get stickerEditorRemove => 'Peel off';

  @override
  String get stickerEditorRemoveTitle => 'Peel off the sticker?';

  @override
  String get stickerEditorRemoveBody =>
      'It will disappear from the week and the calendar.';

  @override
  String get stickerEditorCancel => 'Cancel';

  @override
  String stickerEditorCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get stickerEditorIcons => 'Emoji';

  @override
  String get stickerEditorColors => 'Colour';

  @override
  String get stickerColorYellow => 'Yellow';

  @override
  String get stickerColorLime => 'Lime';

  @override
  String get stickerColorSky => 'Sky blue';

  @override
  String get stickerColorPink => 'Pink';

  @override
  String get stickerColorViolet => 'Violet';

  @override
  String get stickerIconRun => 'Running';

  @override
  String get stickerIconSwim => 'Swimming';

  @override
  String get stickerIconFootball => 'Football';

  @override
  String get stickerIconYoga => 'Yoga';

  @override
  String get stickerIconBike => 'Cycling';

  @override
  String get stickerIconGym => 'Gym';

  @override
  String get stickerIconHike => 'Hiking';

  @override
  String get stickerIconBirthday => 'Birthday';

  @override
  String get stickerIconWeight => 'Weigh-in';

  @override
  String get stickerIconSleep => 'Sleep';

  @override
  String get stickerIconTarget => 'Goal';

  @override
  String get stickerIconSparkles => 'Sparkles';

  @override
  String get stickerErrorOffline => 'No connection, sticker not saved';

  @override
  String get stickerErrorInvalid =>
      'Sticker not saved: text from 1 to 200 characters';

  @override
  String get stickerErrorGeneric => 'Couldn\'t save the sticker. Try again.';

  @override
  String get remindersTitle => 'Notifications';

  @override
  String get remindersChannelLabel => 'Where notifications arrive';

  @override
  String get remindersChannelPush => 'Push notifications';

  @override
  String get remindersChannelTelegram => 'In Telegram';

  @override
  String get remindersChannelNone => 'Nowhere — link Telegram';

  @override
  String get remindersChannelAndroidNone =>
      'Link Telegram to get notifications';

  @override
  String get remindersChannelPushOff => 'Push is off on this iPhone';

  @override
  String get remindersChannelEnablePush => 'Enable push';

  @override
  String get remindersChannelLinkTelegram => 'Link Telegram';

  @override
  String get remindersCategoriesLabel => 'What to notify about';

  @override
  String get remindersCategoriesNote => 'Applies to both push and Telegram';

  @override
  String get remindersCategoryTrainerReplies => 'Coach replies';

  @override
  String get remindersCategoryProgramUpdates => 'New or updated program';

  @override
  String get remindersCategoryLeaderboardNew => 'New Arena workouts';

  @override
  String get remindersCategoryLeaderboardOvertaken => 'Someone overtook you';

  @override
  String get remindersCategoryLeaderboardReactions => '🔥 on your results';

  @override
  String get remindersWorkoutLabel => 'Workout reminder';

  @override
  String get remindersWorkoutSwitch => 'Remind me to train';

  @override
  String get remindersWorkoutNote =>
      'Works on this phone. Programs have no dates, so pick the days you train.';

  @override
  String get remindersWorkoutDays => 'Days';

  @override
  String get remindersWorkoutTime => 'Time';

  @override
  String get remindersTimeHours => 'Hours';

  @override
  String get remindersTimeMinutes => 'Minutes';

  @override
  String get remindersTimeIncrease => 'Increase';

  @override
  String get remindersTimeDecrease => 'Decrease';

  @override
  String get remindersTimeAm => 'AM';

  @override
  String get remindersTimePm => 'PM';

  @override
  String get remindersPermissionDenied =>
      'Notifications are off for Mentorix. Turn them on in system settings.';

  @override
  String get remindersChannelName => 'Workout reminders';

  @override
  String get remindersNotificationTitle => 'Time to train';

  @override
  String get remindersNotificationBody =>
      'Your next workout is waiting in Mentorix';

  @override
  String healthOfferTitle(String source) {
    return 'Connect $source';
  }

  @override
  String get healthOfferBody =>
      'Steps, calories and sleep on the home screen, charts in Progress.';

  @override
  String get healthOfferPrivacy =>
      'Read only. Daily totals are stored on the Mentorix server. A trainer sees them only if you turn on access in your profile.';

  @override
  String get healthMetricSteps => 'Steps';

  @override
  String get healthMetricEnergy => 'Active calories';

  @override
  String get healthMetricHeartRate => 'Heart rate';

  @override
  String get healthMetricSleep => 'Sleep';

  @override
  String get healthMetricWeight => 'Weight';

  @override
  String get healthConnectAction => 'Connect';

  @override
  String get healthLaterAction => 'Later';

  @override
  String get healthStatusConnected => 'Connected';

  @override
  String get healthStatusNotConnected => 'Not connected';

  @override
  String healthSyncedAt(String when) {
    return 'Synced: $when';
  }

  @override
  String get healthSyncing => 'Syncing…';

  @override
  String get healthSyncNever => 'Not synced yet';

  @override
  String get healthSyncFailed => 'Sync failed. Pull down to try again.';

  @override
  String get healthReadLabel => 'What we read · 30 days';

  @override
  String get healthHasData => 'has data';

  @override
  String get healthNoData => 'no data';

  @override
  String get healthPermissionsHintIos =>
      'Change permissions in the Health app: profile photo → Apps → Mentorix. Mentorix never writes to Health.';

  @override
  String get healthPermissionsHintAndroid =>
      'Change permissions in Health Connect: App permissions → Mentorix. Mentorix never writes to it.';

  @override
  String get healthSharingRow => 'Trainers who see this data';

  @override
  String healthSharingCount(int count, int total) {
    return '$count of $total';
  }

  @override
  String get healthGoalTitle => 'Step goal';

  @override
  String get healthDisconnectAction => 'Disconnect Health';

  @override
  String get healthDisconnectTitle => 'Disconnect Health?';

  @override
  String get healthDisconnectBody =>
      'New data will stop coming in. What is already on the server stays.';

  @override
  String get healthDisconnectConfirm => 'Disconnect';

  @override
  String get healthDeleteAction => 'Delete Health data from the server';

  @override
  String get healthDeleteTitle => 'Delete Health data?';

  @override
  String get healthDeleteBody =>
      'All days are removed from the server, trainers no longer see them, and Health is disconnected. The data on your phone stays.';

  @override
  String get healthDeleteConfirm => 'Delete';

  @override
  String get healthDeleted => 'Health data deleted from the server';

  @override
  String get healthTodayEnergy => 'Active';

  @override
  String healthKcal(String value) {
    return '$value kcal';
  }

  @override
  String healthSleepValue(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String healthBpm(int value) {
    return '$value bpm';
  }

  @override
  String healthKg(String value) {
    return '$value kg';
  }

  @override
  String healthWeightChange(String value) {
    return '$value kg over the period';
  }

  @override
  String get healthSegmentWorkouts => 'Workouts';

  @override
  String get healthSegmentHealth => 'Health';

  @override
  String get healthPeriodWeek => 'Week';

  @override
  String get healthPeriodMonth => 'Month';

  @override
  String healthGoalShort(String value) {
    return 'goal $value';
  }

  @override
  String get healthAveragePerDay => 'daily average';

  @override
  String get healthRestingHeartRate => 'Resting heart rate';

  @override
  String get healthLastWeight => 'latest weigh-in';

  @override
  String get healthEmptyTitle => 'No data yet';

  @override
  String get healthEmptyBody =>
      'Check that Mentorix is allowed to read, then pull down to refresh.';

  @override
  String healthVisibleTo(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trainers $names see this data',
      one: 'Trainer $names sees this data',
    );
    return '$_temp0';
  }

  @override
  String get healthVisibleToNobody => 'Trainers do not see this data';

  @override
  String get healthVisibleChange => 'Change';

  @override
  String get healthErrorNotInstalled =>
      'Install or update Health Connect and try again.';

  @override
  String get healthErrorNotSupported =>
      'Health Connect does not work on this device.';

  @override
  String get healthErrorDenied =>
      'Access was not granted. Allow reading in Health Connect: App permissions → Mentorix.';

  @override
  String get healthErrorRead => 'Health is not responding. Try again.';
}
