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
  String get todayHealthTitleIos => 'Connect Apple Health';

  @override
  String get todayHealthTitleAndroid => 'Connect Health Connect';

  @override
  String get todayHealthBody => 'Steps, active calories and sleep — right here';

  @override
  String get todayHealthSoon => 'Soon';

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
  String get remindersChannelPushOff => 'Push is off in iPhone settings';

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
}
