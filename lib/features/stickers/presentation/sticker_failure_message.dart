import 'package:mentorix_app/features/stickers/domain/failures/sticker_failure.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Текст ошибки сохранения стикера (MOB-6.6).
extension StickerFailureMessage on StickerFailure {
  String message(AppLocalizations l10n) => switch (this) {
    StickerNetworkFailure() => l10n.stickerErrorOffline,
    StickerInvalidFailure() => l10n.stickerErrorInvalid,
    StickerServerUnavailableFailure() => l10n.todayErrorServer,
    StickerTooManyRequestsFailure() => l10n.todayErrorTooManyRequests,
    StickerSessionExpiredFailure() => l10n.todayErrorSession,
    StickerUnknownFailure() => l10n.stickerErrorGeneric,
  };
}
