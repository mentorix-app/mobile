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
  String get blockTypeLadder => 'Ladder';

  @override
  String get blockTypeDeathBy => 'Death By';

  @override
  String get blockTypeSuperset => 'Superset';

  @override
  String get blockTypeComplex => 'Complex';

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
  String arenaOfTotal(int total) {
    return 'of $total';
  }
}
