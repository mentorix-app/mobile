/// Куда приходят серверные уведомления (D-17, MOB-3.3).
enum NotificationChannel {
  /// iOS, уведомления разрешены.
  push,

  /// Push нет (Android или запрещён на iPhone), Telegram привязан.
  telegram,

  /// Push нет и Telegram не привязан: уведомления никуда не приходят.
  none,
}
