import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

extension NotificationCategoryLabel on NotificationCategory {
  String label(AppLocalizations l10n) => switch (this) {
    NotificationCategory.trainerReplies => l10n.remindersCategoryTrainerReplies,
    NotificationCategory.programUpdates => l10n.remindersCategoryProgramUpdates,
    NotificationCategory.leaderboardNew => l10n.remindersCategoryLeaderboardNew,
    NotificationCategory.leaderboardOvertaken =>
      l10n.remindersCategoryLeaderboardOvertaken,
    NotificationCategory.leaderboardReactions =>
      l10n.remindersCategoryLeaderboardReactions,
  };
}
