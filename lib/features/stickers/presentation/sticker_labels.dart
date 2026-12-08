import 'package:mentorix_app/features/stickers/domain/entities/sticker_color.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_icon.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Подписи эмодзи для VoiceOver и TalkBack.
extension StickerIconLabel on StickerIcon {
  String label(AppLocalizations l10n) => switch (this) {
    StickerIcon.run => l10n.stickerIconRun,
    StickerIcon.swim => l10n.stickerIconSwim,
    StickerIcon.football => l10n.stickerIconFootball,
    StickerIcon.yoga => l10n.stickerIconYoga,
    StickerIcon.bike => l10n.stickerIconBike,
    StickerIcon.gym => l10n.stickerIconGym,
    StickerIcon.hike => l10n.stickerIconHike,
    StickerIcon.birthday => l10n.stickerIconBirthday,
    StickerIcon.weight => l10n.stickerIconWeight,
    StickerIcon.sleep => l10n.stickerIconSleep,
    StickerIcon.target => l10n.stickerIconTarget,
    StickerIcon.sparkles => l10n.stickerIconSparkles,
  };
}

extension StickerColorLabel on StickerColor {
  String label(AppLocalizations l10n) => switch (this) {
    StickerColor.yellow => l10n.stickerColorYellow,
    StickerColor.lime => l10n.stickerColorLime,
    StickerColor.sky => l10n.stickerColorSky,
    StickerColor.pink => l10n.stickerColorPink,
    StickerColor.violet => l10n.stickerColorViolet,
  };
}
