/// Категории серверных уведомлений (F3, BE-3.2). Ключ — имя поля в API.
/// Действуют на оба канала: push и Telegram.
enum NotificationCategory {
  trainerReplies('trainer_replies'),
  programUpdates('program_updates'),
  leaderboardNew('leaderboard_new'),
  leaderboardOvertaken('leaderboard_overtaken'),
  leaderboardReactions('leaderboard_reactions');

  const NotificationCategory(this.key);

  final String key;
}
