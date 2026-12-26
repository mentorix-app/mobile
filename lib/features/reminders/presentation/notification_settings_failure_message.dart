import 'package:mentorix_app/features/reminders/domain/failures/notification_settings_failure.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Локализованный текст ошибки. Список исчерпывающий (без `_`).
extension NotificationSettingsFailureMessage on NotificationSettingsFailure {
  String message(AppLocalizations l10n) => switch (this) {
    NotificationSettingsNetworkFailure() => l10n.errorNetwork,
    NotificationSettingsServerUnavailableFailure() =>
      l10n.errorServerUnavailable,
    NotificationSettingsTooManyRequestsFailure() => l10n.errorTooManyRequests,
    NotificationSettingsSessionExpiredFailure() => l10n.errorSessionExpired,
    NotificationSettingsUnknownFailure() => l10n.errorUnknown,
  };
}
